async (IN) => {
  const out = { ok: true, now: Date.now(), errors: [] };
  const me = IN.me || 'jadax';
  const meMatrix = JSON.parse(localStorage.getItem('chat:matrix-user-id') || 'null');
  const tokenObj = JSON.parse(localStorage.getItem('chat:access-token') || '{}');
  const token = tokenObj.token;
  const mxBase = 'https://matrix.redditspace.com';
  out.me_matrix = meMatrix;

  async function mx(path, opts) {
    opts = opts || {};
    const res = await fetch(mxBase + path, {
      method: opts.method || 'GET',
      headers: { Authorization: 'Bearer ' + token, 'Content-Type': 'application/json' },
      body: opts.body
    });
    const text = await res.text();
    let body = null;
    try { body = text ? JSON.parse(text) : null; } catch (e) { body = text; }
    return { ok: res.ok, status: res.status, body: body };
  }

  // ---------- Matrix: chat requests and replies ----------
  try {
    if (!token) throw new Error('chat_token_missing');
    const filter = encodeURIComponent(JSON.stringify({
      presence: { not_types: ['*'] },
      account_data: { not_types: ['*'] },
      room: {
        timeline: { limit: 25 },
        state: { lazy_load_members: true },
        summary: { 'm.joined_member_count': true },
        ephemeral: { not_types: ['*'] },
        account_data: { not_types: ['*'] }
      }
    }));
    const synced = await mx('/_matrix/client/v3/sync?timeout=0&filter=' + filter);
    if (!synced.ok) {
      out.errors.push('matrix_sync_' + synced.status + (synced.status === 401 ? '_token_expired' : ''));
    } else {
      const d = synced.body || {};
      const invites = (d.rooms && d.rooms.invite) ? d.rooms.invite : {};
      const invitesCurrent = Object.keys(invites);
      out.invites_current = invitesCurrent;
      out.new_invites = [];
      const known = new Set(IN.known_invites || []);
      for (const rid of invitesCurrent) {
        if (known.has(rid)) continue;
        const evs = (invites[rid].invite_state && invites[rid].invite_state.events) || [];
        let inviterName = '';
        let inviterMatrix = '';
        for (const e of evs) {
          if (e.type === 'm.room.member' && e.state_key && e.state_key !== meMatrix && e.content && (e.content.membership === 'invite' || e.content.membership === 'join')) {
            inviterMatrix = e.state_key;
            if (e.content.displayname) inviterName = e.content.displayname;
          }
        }
        if (!inviterMatrix) {
          for (const e of evs) {
            if (e.sender && e.sender !== meMatrix) { inviterMatrix = e.sender; break; }
          }
        }
        const rec = { room_id: rid, inviter: inviterName, inviter_matrix: inviterMatrix, joined: false, messages: [] };
        if (!IN.join_new_invites) {
          rec.skipped = 'dry_run';
          out.new_invites.push(rec);
          continue;
        }
        const joined = await mx('/_matrix/client/v3/rooms/' + encodeURIComponent(rid) + '/join', { method: 'POST', body: JSON.stringify({}) });
        rec.joined = joined.ok;
        rec.join_status = joined.status;
        if (joined.ok) {
          await new Promise((r) => setTimeout(r, 700));
          const msgs = await mx('/_matrix/client/v3/rooms/' + encodeURIComponent(rid) + '/messages?dir=b&limit=25');
          if (msgs.ok && msgs.body && Array.isArray(msgs.body.chunk)) {
            rec.messages = msgs.body.chunk
              .filter((e) => e.type === 'm.room.message' && e.sender !== meMatrix && e.content && typeof e.content.body === 'string' && e.content.body.trim())
              .map((e) => ({ sender: e.sender, body: e.content.body.slice(0, 600), ts: e.origin_server_ts || 0 }))
              .reverse()
              .slice(-4);
          } else {
            rec.messages_error = 'messages_' + msgs.status;
          }
        } else {
          rec.join_error = (joined.body && joined.body.error) ? String(joined.body.error).slice(0, 160) : ('status ' + joined.status);
        }
        out.new_invites.push(rec);
      }

      out.joined_messages = [];
      const joinedRooms = (d.rooms && d.rooms.join) ? d.rooms.join : {};
      const since = IN.last_event_ts || 0;
      for (const rid of Object.keys(joinedRooms)) {
        const room = joinedRooms[rid];
        const names = {};
        const stateEvs = (room.state && room.state.events) || [];
        let groupName = '';
        for (const e of stateEvs) {
          if (e.type === 'm.room.member' && e.state_key && e.content && e.content.displayname) names[e.state_key] = e.content.displayname;
          if (e.type === 'm.room.name' && e.content && e.content.name) groupName = e.content.name;
        }
        const events = (room.timeline && room.timeline.events) || [];
        for (const e of events) {
          if (e.type === 'm.room.member' && e.state_key && e.content && e.content.displayname) names[e.state_key] = e.content.displayname;
        }
        const memberCount = room.summary && typeof room.summary['m.joined_member_count'] === 'number' ? room.summary['m.joined_member_count'] : null;
        if (groupName) continue;
        if (memberCount !== null && memberCount > 2) continue;
        for (const e of events) {
          if (e.type !== 'm.room.message') continue;
          if (e.sender === meMatrix) continue;
          if (!e.content || typeof e.content.body !== 'string' || !e.content.body.trim()) continue;
          const ts = e.origin_server_ts || 0;
          if (ts <= since) continue;
          out.joined_messages.push({
            room_id: rid,
            sender_matrix: e.sender,
            sender_name: names[e.sender] || '',
            body: e.content.body.slice(0, 400),
            ts: ts
          });
        }
      }
      out.joined_messages.sort((a, b) => b.ts - a.ts);
      out.joined_messages = out.joined_messages.slice(0, 15);
    }
  } catch (e) {
    out.errors.push('matrix_error: ' + String(e && e.message ? e.message : e).slice(0, 200));
  }

  // ---------- Reddit: our posts and their comments ----------
  try {
    const postsRes = await fetch('https://www.reddit.com/user/' + me + '/submitted.json?limit=30&raw_json=1', { headers: { Accept: 'application/json' } });
    const posts = [];
    const threads = new Map();
    if (postsRes.ok) {
      const pj = await postsRes.json();
      const cutoff = Date.now() / 1000 - 60 * 86400;
      for (const ch of ((pj.data && pj.data.children) || [])) {
        const p = ch.data;
        if (!p || !p.id) continue;
        const hay = ((p.title || '') + ' ' + (p.selftext || '')).toLowerCase();
        const postPattern = new RegExp(IN.post_regex || 'snapsquish|heic|200\\s*kb|exact kb', 'i');
        const isMine = postPattern.test(hay);
        const removed = p.removed_by_category || p.removed_by || p.selftext === '[removed]' || p.selftext === '[deleted]';
        const watching = isMine && !removed && p.created_utc > cutoff;
        posts.push({ id: p.id, subreddit: p.subreddit, title: (p.title || '').slice(0, 130), num_comments: p.num_comments, created_utc: p.created_utc, permalink: p.permalink, watching: watching });
        if (watching) {
          threads.set(p.id, { id: p.id, url: 'https://www.reddit.com' + p.permalink, subreddit: p.subreddit, title: p.title || '' });
        }
      }
    } else {
      out.errors.push('submitted_' + postsRes.status);
    }
    for (const extra of (IN.extra_threads || [])) {
      if (extra && extra.url) {
        const id = extra.id || extra.url;
        if (!threads.has(id)) threads.set(id, extra);
      }
    }
    out.posts_count = posts.length;
    out.threads_watched = Array.from(threads.values()).map((t) => ({ id: t.id, subreddit: t.subreddit, title: (t.title || '').slice(0, 70) }));
    out.comments = [];
    const seen = new Set(IN.seen_comments || []);
    const maxAge = Date.now() / 1000 - 30 * 86400;
    for (const th of threads.values()) {
      try {
        const base = th.url.replace(/\/+$/, '');
        const res = await fetch(base + '/.json?limit=300&sort=new&raw_json=1', { headers: { Accept: 'application/json' } });
        if (!res.ok) { out.errors.push('thread_' + th.id + '_' + res.status); continue; }
        const j = await res.json();
        const listing = (j[1] && j[1].data && j[1].data.children) ? j[1].data.children : [];
        const list = [];
        const walk = (node, ancestorAuthors) => {
          if (!node || !node.data) return;
          const c = node.data;
          if (c.author) {
            const author = c.author;
            const parentAuthor = (c.parent_id && c.parent_id.indexOf('t1_') === 0 && ancestorAuthors.length) ? ancestorAuthors[ancestorAuthors.length - 1] : '';
            const bad = author === me || author === '[deleted]' || author === 'AutoModerator' || /bot$/i.test(author);
            if (!bad && c.created_utc > maxAge && !seen.has(c.id)) {
              const repliedToMe = ancestorAuthors.indexOf(me) >= 0 || parentAuthor === me;
              list.push({
                id: c.id,
                author: author,
                body: (c.body || '').slice(0, 350),
                replied_to_me: repliedToMe,
                created_utc: c.created_utc,
                thread_id: th.id,
                subreddit: th.subreddit || c.subreddit || ''
              });
            }
            const replies = (c.replies && c.replies.data && c.replies.data.children) ? c.replies.data.children : [];
            for (const ch of replies) walk(ch, ancestorAuthors.concat([author]));
          } else {
            const replies = (c.replies && c.replies.data && c.replies.data.children) ? c.replies.data.children : [];
            for (const ch of replies) walk(ch, ancestorAuthors);
          }
        };
        for (const top of listing) walk(top, []);
        for (const item of list) out.comments.push(item);
      } catch (e) {
        out.errors.push('thread_error_' + th.id + ': ' + String(e && e.message ? e.message : e).slice(0, 100));
      }
    }
    out.comments.sort((a, b) => b.created_utc - a.created_utc);
    out.comments = out.comments.slice(0, 25);
  } catch (e) {
    out.errors.push('reddit_error: ' + String(e && e.message ? e.message : e).slice(0, 200));
  }

  // Keep the payload under the browser tool output cap. Oldest items are dropped first so the
  // newest requests are handled now and anything dropped is picked up on the next run.
  const size = () => JSON.stringify(out).length;
  while (size() > 6200 && out.comments.length > 1) out.comments.pop();
  if (size() > 6200 && out.joined_messages) {
    while (size() > 6200 && out.joined_messages.length > 1) out.joined_messages.pop();
  }
  if (size() > 6200 && out.new_invites) {
    while (size() > 6200 && out.new_invites.length > 1) out.new_invites.pop();
  }
  if (size() > 6200) {
    for (const c of out.comments) c.body = c.body.slice(0, 160);
    for (const m of (out.joined_messages || [])) m.body = m.body.slice(0, 160);
  }

  return out;
}

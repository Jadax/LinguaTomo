async (IN) => {
  const out = { ok: true, results: [], errors: [] };
  const meMatrix = JSON.parse(localStorage.getItem('chat:matrix-user-id') || 'null');
  const tokenObj = JSON.parse(localStorage.getItem('chat:access-token') || '{}');
  const token = tokenObj.token;
  const mxBase = 'https://matrix.redditspace.com';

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

  async function lookupMatrixId(username) {
    const res = await fetch('https://www.reddit.com/user/' + encodeURIComponent(username) + '/about.json?raw_json=1', { headers: { Accept: 'application/json' } });
    if (!res.ok) return { ok: false, error: 'about_' + res.status };
    const j = await res.json();
    const id = j && j.data ? j.data.id : '';
    if (!id) return { ok: false, error: 'no_user_id' };
    return { ok: true, matrix: '@t2_' + id + ':reddit.com', name: j.data.name || username };
  }

  async function sendMessage(roomId, body) {
    const txn = 'ss' + Date.now() + Math.floor(Math.random() * 1000000);
    return await mx('/_matrix/client/v3/rooms/' + encodeURIComponent(roomId) + '/send/m.room.message/' + txn, {
      method: 'PUT',
      body: JSON.stringify({ msgtype: 'm.text', body: body })
    });
  }

  for (const a of (IN.actions || [])) {
    const rec = { id: a.id || '', type: a.type || '', username: a.username || '' };
    try {
      if (!token) throw new Error('chat_token_missing');
      if (a.type === 'matrix_send_new') {
        let matrixId = a.matrix_user || '';
        if (!matrixId) {
          const look = await lookupMatrixId(a.username);
          if (!look.ok) { rec.error = look.error; rec.ok = false; out.results.push(rec); continue; }
          matrixId = look.matrix;
        }
        rec.matrix_user = matrixId;
        const created = await mx('/_matrix/client/v3/createRoom', {
          method: 'POST',
          body: JSON.stringify({ preset: 'reddit_dm', is_direct: true, invite: [matrixId] })
        });
        rec.create_status = created.status;
        if (!created.ok) {
          rec.stage = 'create';
          rec.error = (created.body && created.body.error) ? String(created.body.error).slice(0, 180) : ('status ' + created.status);
          rec.ok = false;
          out.results.push(rec);
          continue;
        }
        const roomId = created.body && created.body.room_id ? created.body.room_id : '';
        rec.room_id = roomId;
        if (!roomId) { rec.stage = 'create'; rec.error = 'no_room_id'; rec.ok = false; out.results.push(rec); continue; }
        await new Promise((r) => setTimeout(r, 500));
        const sent = await sendMessage(roomId, a.body || '');
        rec.send_status = sent.status;
        if (!sent.ok) {
          rec.stage = 'send';
          rec.error = (sent.body && sent.body.error) ? String(sent.body.error).slice(0, 180) : ('status ' + sent.status);
          rec.ok = false;
          out.results.push(rec);
          continue;
        }
        rec.ok = true;
        out.results.push(rec);
      } else if (a.type === 'matrix_reply') {
        if (!a.room_id) throw new Error('room_id_missing');
        rec.room_id = a.room_id;
        const sent = await sendMessage(a.room_id, a.body || '');
        rec.send_status = sent.status;
        if (!sent.ok) {
          rec.error = (sent.body && sent.body.error) ? String(sent.body.error).slice(0, 180) : ('status ' + sent.status);
          rec.ok = false;
        } else {
          rec.ok = true;
        }
        out.results.push(rec);
      } else if (a.type === 'matrix_leave') {
        if (!a.room_id) throw new Error('room_id_missing');
        rec.room_id = a.room_id;
        const left = await mx('/_matrix/client/v3/rooms/' + encodeURIComponent(a.room_id) + '/leave', { method: 'POST', body: JSON.stringify({}) });
        rec.leave_status = left.status;
        rec.ok = left.ok;
        if (!left.ok) rec.error = 'leave_' + left.status;
        out.results.push(rec);
      } else {
        rec.ok = false;
        rec.error = 'unknown_action_type';
        out.results.push(rec);
      }
    } catch (e) {
      rec.ok = false;
      rec.error = String(e && e.message ? e.message : e).slice(0, 200);
      out.results.push(rec);
    }
  }
  return out;
}

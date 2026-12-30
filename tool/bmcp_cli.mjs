// Minimal Browser MCP thin client: runs one browser command batch via the running daemon.
// Usage:
//   node scripts/bmcp_cli.mjs "<commands>" [timeoutMs]
//   node scripts/bmcp_cli.mjs --file <path> [timeoutMs]
//   ... --stdin reads commands from stdin; --json prints {"isError":bool,"text":"..."}
import { readFileSync, writeFileSync, mkdirSync, existsSync } from "node:fs";
import { homedir } from "node:os";
import path from "node:path";

const args = process.argv.slice(2);
let file = null, stdinMode = false, jsonMode = false, positional = [];
for (let i = 0; i < args.length; i++) {
  const a = args[i];
  if (a === "--file") { file = args[++i]; }
  else if (a === "--stdin") { stdinMode = true; }
  else if (a === "--json") { jsonMode = true; }
  else { positional.push(a); }
}

const home = process.env.BROWSER_MCP_HOME || path.join(homedir(), ".browsermcp");
const infoPath = path.join(home, "daemon.json");
if (!existsSync(infoPath)) {
  console.error("No Browser MCP daemon.json found at " + infoPath);
  process.exit(2);
}
const info = JSON.parse(readFileSync(infoPath, "utf8"));
let commands, timeoutArg;
if (file) {
  commands = readFileSync(file, "utf8").replace(/\r\n/g, "\n");
  timeoutArg = positional[0];
} else if (stdinMode) {
  commands = readFileSync(0, "utf8").replace(/\r\n/g, "\n");
  timeoutArg = positional[0];
} else {
  commands = positional[0];
  timeoutArg = positional[1];
}
if (!commands) {
  console.error("Usage: node scripts/bmcp_cli.mjs \"<commands>\" [timeoutMs] | --file <path> | --stdin [--json]");
  process.exit(2);
}
const timeoutMs = Number(timeoutArg || 120000);
const url = `ws://127.0.0.1:${info.port}/client?token=${encodeURIComponent(info.token)}`;

const ws = new WebSocket(url);
let nextId = 1;
const pending = new Map();

function send(obj) {
  ws.send(JSON.stringify(obj));
}

function rpc(method, params, timeout = timeoutMs) {
  const id = nextId++;
  return new Promise((resolve, reject) => {
    const timer = setTimeout(() => {
      pending.delete(id);
      reject(new Error(`No answer to ${method} in ${timeout} ms`));
    }, timeout);
    pending.set(id, { resolve, reject, timer });
    send({ id, method, params });
  });
}

ws.addEventListener("message", (ev) => {
  let msg;
  try {
    msg = JSON.parse(typeof ev.data === "string" ? ev.data : Buffer.from(ev.data).toString("utf8"));
  } catch {
    return;
  }
  if (msg.type === "welcome") return;
  if (typeof msg.id === "number" && msg.method) {
    // Daemon asking this client to read/write files (used by screenshots, upload and download).
    try {
      if (msg.method === "writeFile") {
        const p = msg.params.path;
        mkdirSync(path.dirname(p), { recursive: true });
        writeFileSync(p, Buffer.from(msg.params.base64, "base64"));
        send({ id: msg.id, result: { path: p } });
        return;
      }
      if (msg.method === "readFile") {
        const p = msg.params.path;
        const buf = readFileSync(p);
        const ext = path.extname(p).toLowerCase();
        const mime = ext === ".jpg" || ext === ".jpeg" ? "image/jpeg"
          : ext === ".png" ? "image/png"
          : ext === ".webp" ? "image/webp"
          : ext === ".pdf" ? "application/pdf"
          : "application/octet-stream";
        send({ id: msg.id, result: { name: path.basename(p), mimeType: mime, base64: buf.toString("base64") } });
        return;
      }
    } catch (e) {
      send({ id: msg.id, error: { message: String(e && e.message ? e.message : e) } });
      return;
    }
    send({ id: msg.id, error: { message: "Unknown method: " + msg.method } });
    return;
  }
  const p = pending.get(msg.id);
  if (!p) return;
  pending.delete(msg.id);
  clearTimeout(p.timer);
  if (msg.error) p.reject(new Error(msg.error.message || JSON.stringify(msg.error)));
  else p.resolve(msg.result);
});

ws.addEventListener("error", (err) => {
  if (!jsonMode) console.error("WebSocket error", err.message || err);
});

ws.addEventListener("open", () => {
  send({
    type: "hello",
    protocol: 1,
    version: "2.5.0",
    client: { name: "reddit-code-bot", version: "1.0" },
    capabilities: [],
    pid: process.pid,
    extensionIds: [],
  });
});

const welcomePromise = new Promise((resolve) => {
  const onMsg = (ev) => {
    try {
      const m = JSON.parse(typeof ev.data === "string" ? ev.data : Buffer.from(ev.data).toString("utf8"));
      if (m.type === "welcome") {
        ws.removeEventListener("message", onMsg);
        resolve(m);
      }
    } catch {}
  };
  ws.addEventListener("message", onMsg);
});

try {
  const welcome = await Promise.race([
    welcomePromise,
    new Promise((_, rej) => setTimeout(() => rej(new Error("No welcome from daemon")), 10000)),
  ]);
  if (!welcome) throw new Error("No welcome from daemon");
  const result = await rpc("tools/call", {
    name: "browser",
    arguments: { commands },
  });
  let text = "";
  if (result && Array.isArray(result.content)) {
    text = result.content.map((c) => (c && typeof c.text === "string" ? c.text : "")).join("\n").trim();
  } else {
    text = JSON.stringify(result);
  }
  const isError = !!(result && result.isError);
  if (isError && commands.includes("tab new")) {
    // The browser tool stops a batch at the first failed step, so the temporary tab can stay open.
    // Close it from this same session, where the tab still counts as ours.
    try {
      await rpc("tools/call", { name: "browser", arguments: { commands: "tab close" } }, 20000);
    } catch {}
  }
  if (jsonMode) {
    console.log(JSON.stringify({ isError, text }));
  } else {
    console.log(text);
  }
  if (isError) process.exitCode = 1;
} catch (e) {
  const message = e && e.message ? e.message : String(e);
  if (jsonMode) console.log(JSON.stringify({ isError: true, text: "", error: message }));
  else console.error("ERROR: " + message);
  process.exitCode = 1;
} finally {
  try { ws.close(); } catch {}
  setTimeout(() => process.exit(process.exitCode || 0), 150);
}

const base = process.env.WORKER_URL;
if (!base) throw new Error("WORKER_URL is required");
const health = await fetch(base + "/health");
if (!health.ok) throw new Error("Health check failed: " + health.status);
const healthBody = await health.json();
if (!healthBody.ok) throw new Error("Unexpected health response: " + JSON.stringify(healthBody));
console.log("HTTP health check passed:", healthBody.service);

const room = "SM" + Math.random().toString(36).slice(2, 6).toUpperCase();
const wsBase = base.replace(/^http/, "ws");
function connect(name, playerId) {
  const ws = new WebSocket(wsBase + "/room/" + room);
  const messages = [];
  ws.addEventListener("message", event => { try { messages.push(JSON.parse(event.data)); } catch {} });
  const opened = new Promise((resolve, reject) => {
    ws.addEventListener("open", resolve, { once: true });
    ws.addEventListener("error", () => reject(new Error("WebSocket connection failed")), { once: true });
  });
  return { ws, messages, opened, playerId, join: async () => {
    await opened;
    ws.send(JSON.stringify({ type: "join", playerId, name, nation: "india" }));
  }};
}
async function waitFor(clients, predicate, label) {
  const end = Date.now() + 12000;
  while (Date.now() < end) {
    for (const c of clients) {
      const found = c.messages.find(predicate);
      if (found) return found;
    }
    await new Promise(r => setTimeout(r, 100));
  }
  throw new Error("Timed out waiting for " + label + ". Messages: " + JSON.stringify(clients.map(c => c.messages)));
}
const clients = Array.from({ length: 6 }, (_, i) => connect("Commander" + (i + 1), "smoke-player-" + (i + 1)));
const overflow = connect("ExtraCommander", "smoke-player-7");
try {
  for (let i = 0; i < clients.length; i++) {
    await clients[i].join();
    await waitFor(clients.slice(0, i + 1), m => m.type === "state" && m.players?.length === i + 1, "player " + (i + 1) + " joining");
  }
  const joined = await waitFor(clients, m => m.type === "state" && m.players?.length === 6, "six-player room state");
  console.log("Six real WebSocket clients joined:", joined.players.map(p => p.name).join(", "));
  await overflow.join();
  const fullRoomError = await waitFor([overflow], m => m.type === "error" && m.message.includes("Room is full"), "7th-player capacity rejection");
  console.log("Room capacity check passed:", fullRoomError.message);
  const host = clients.find(c => c.playerId === joined.hostId);
  if (!host) throw new Error("Host socket not identified");
  host.ws.send(JSON.stringify({ type: "start" }));
  const started = await waitFor(clients, m => m.type === "state" && m.started === true, "match start");
  const actor = clients.find(c => c.playerId === started.currentPlayerId);
  const target = started.players.find(p => p.playerId !== started.currentPlayerId);
  if (!actor || !target) throw new Error("Could not resolve first turn and target");
  actor.ws.send(JSON.stringify({ type: "attack", weapon: "rifle", targetId: target.playerId }));
  const attacked = await waitFor(clients, m => m.type === "state" && m.players?.some(p => p.playerId === target.playerId && p.health < 100), "server-authoritative damage update");
  console.log("Six-player battle test passed: match started; target HP =", attacked.players.find(p => p.playerId === target.playerId).health);
} finally {
  for (const c of [...clients, overflow]) { try { c.ws.close(); } catch {} }
}

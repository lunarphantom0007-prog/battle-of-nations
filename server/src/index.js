const MAX_PLAYERS = 6;
const WEAPONS = {
  rifle: { damage: 18, ammo: 99 },
  sniper: { damage: 34, ammo: 5 },
  artillery: { damage: 27, ammo: 3 }
};
const json = (data, status = 200) => new Response(JSON.stringify(data), {
  status, headers: { "content-type": "application/json", "access-control-allow-origin": "*" }
});

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    if (request.method === "OPTIONS") return new Response(null, { headers: {
      "access-control-allow-origin": "*",
      "access-control-allow-methods": "GET,POST,OPTIONS",
      "access-control-allow-headers": "content-type"
    }});
    if (url.pathname === "/health") return json({ ok: true, service: "Geo Battle multiplayer", protocol: 1 });
    const match = url.pathname.match(/^\/room\/([A-Z0-9]{4,8})$/i);
    if (!match) return json({ error: "Use /room/ROOMCODE" }, 404);
    if (request.headers.get("Upgrade") !== "websocket") return json({ error: "WebSocket upgrade required" }, 426);
    const id = env.BATTLE_ROOMS.idFromName(match[1].toUpperCase());
    return env.BATTLE_ROOMS.get(id).fetch(request);
  }
};

export class BattleRoom {
  constructor(ctx, env) { this.ctx = ctx; this.env = env; this.joinQueue = Promise.resolve(); }
  async fetch(request) {
    const pair = new WebSocketPair();
    const client = pair[0], server = pair[1];
    this.ctx.acceptWebSocket(server);
    server.serializeAttachment({ playerId: null });
    return new Response(null, { status: 101, webSocket: client });
  }
  async webSocketMessage(ws, raw) {
    let msg;
    try { msg = JSON.parse(raw); } catch { return this.send(ws, { type: "error", message: "Invalid message." }); }
    const attachment = ws.deserializeAttachment() || {};
    if (msg.type === "join") return this.join(ws, attachment, msg);
    if (!attachment.playerId) return this.send(ws, { type: "error", message: "Join this room first." });
    if (msg.type === "start") return this.start(ws, attachment);
    if (msg.type === "attack") return this.attack(ws, attachment, msg);
    if (msg.type === "shield") return this.support(ws, attachment, "shield");
    if (msg.type === "medkit") return this.support(ws, attachment, "medkit");
    if (msg.type === "leave") ws.close(1000, "Player left");
  }
  async join(ws, attachment, msg) {
    const operation = this.joinQueue.then(() => this.performJoin(ws, attachment, msg));
    this.joinQueue = operation.catch(() => {});
    return operation;
  }
  async performJoin(ws, attachment, msg) {
    const sockets = this.ctx.getWebSockets();
    const players = sockets.map(s => s.deserializeAttachment() || {}).filter(p => p.playerId);
    if (players.some(p => p.playerId === String(msg.playerId || ""))) {
      ws.serializeAttachment({ playerId: null });
      return this.send(ws, { type: "error", message: "This player is already connected in the room." });
    }
    if (players.length >= MAX_PLAYERS) return this.send(ws, { type: "error", message: "Room is full (6/6)." });
    const player = {
      playerId: String(msg.playerId || crypto.randomUUID()).slice(0, 64),
      name: String(msg.name || "Commander").replace(/[<>]/g, "").slice(0, 18),
      nation: String(msg.nation || "india").slice(0, 16),
      health: 100, max: 100, alive: true, shield: false, medkit: 1,
      ammo: { rifle: 99, sniper: 5, artillery: 3 }, kills: 0
    };
    ws.serializeAttachment(player);
    const state = await this.load();
    if (!state.hostId) state.hostId = player.playerId;
    await this.save(state);
    this.broadcast({ type: "system", message: player.name + " joined (" + (players.length + 1) + "/" + MAX_PLAYERS + ")." });
    this.broadcastState();
  }
  async start(ws, player) {
    const state = await this.load();
    const players = this.players();
    if (state.hostId !== player.playerId) return this.send(ws, { type: "error", message: "Only the room host can start." });
    if (players.length < 2) return this.send(ws, { type: "error", message: "Need at least 2 real players." });
    if (state.started && !state.finished) return this.send(ws, { type: "error", message: "Match already running." });
    state.started = true; state.finished = false; state.turn = 0; state.round = 1;
    for (const p of players) Object.assign(p, { health: 100, max: 100, alive: true, shield: false, medkit: 1, ammo: { rifle: 99, sniper: 5, artillery: 3 }, kills: 0 });
    this.savePlayers(players); await this.save(state);
    this.broadcast({ type: "system", message: "Battle started. Take turns and be the last commander standing." });
    this.broadcastState();
  }
  async attack(ws, player, msg) {
    const state = await this.load(), players = this.players();
    if (!state.started || state.finished) return this.send(ws, { type: "error", message: "The match is not active." });
    const alive = players.filter(p => p.alive), actor = alive[state.turn % alive.length];
    if (!actor || actor.playerId !== player.playerId) return this.send(ws, { type: "error", message: "It is not your turn." });
    const weapon = WEAPONS[msg.weapon], target = players.find(p => p.playerId === msg.targetId && p.alive);
    if (!weapon || !target || target.playerId === player.playerId) return this.send(ws, { type: "error", message: "Invalid target or weapon." });
    if ((actor.ammo[msg.weapon] || 0) < 1) return this.send(ws, { type: "error", message: "No ammunition left." });
    actor.ammo[msg.weapon]--;
    const damage = weapon.damage + Math.floor(Math.random() * 7) - 3;
    this.hit(target, damage, actor);
    this.broadcast({ type: "system", message: actor.name + " hit " + target.name + " with " + msg.weapon.toUpperCase() + " for " + damage + " damage." });
    await this.advance(state, players, actor.playerId);
  }
  async support(ws, player, kind) {
    const state = await this.load(), players = this.players();
    if (!state.started || state.finished) return this.send(ws, { type: "error", message: "The match is not active." });
    const alive = players.filter(p => p.alive), actor = alive[state.turn % alive.length];
    if (!actor || actor.playerId !== player.playerId) return this.send(ws, { type: "error", message: "It is not your turn." });
    if (kind === "shield") {
      if (actor.shield) return this.send(ws, { type: "error", message: "Shield is already active." });
      actor.shield = true;
    } else {
      if (actor.medkit < 1 || actor.health >= actor.max) return this.send(ws, { type: "error", message: "Medkit unavailable." });
      actor.medkit--; actor.health = Math.min(actor.max, actor.health + 30);
    }
    this.broadcast({ type: "system", message: actor.name + (kind === "shield" ? " activated a shield." : " used a medkit.") });
    await this.advance(state, players, actor.playerId);
  }
  hit(target, damage, actor) {
    if (target.shield) { target.shield = false; this.broadcast({ type: "system", message: target.name + "'s shield absorbed the hit." }); return; }
    target.health = Math.max(0, target.health - damage);
    if (!target.health) { target.alive = false; actor.kills++; }
  }
  async advance(state, players, actorId) {
    const alive = players.filter(p => p.alive);
    if (alive.length <= 1) {
      state.finished = true;
      this.broadcast({ type: "system", message: alive.length ? alive[0].name + " wins the battle!" : "Battle ended in a draw." });
    } else {
      // Select the next living commander after the actor in room order.
      const actorIndex = players.findIndex(p => p.playerId === actorId);
      let nextPlayer = null;
      for (let step = 1; step <= players.length; step++) {
        const candidate = players[(actorIndex + step) % players.length];
        if (candidate && candidate.alive) { nextPlayer = candidate; break; }
      }
      state.turn = Math.max(0, alive.findIndex(p => p.playerId === nextPlayer?.playerId));
      if (state.turn === 0) state.round++;
    }
    this.savePlayers(players); await this.save(state); this.broadcastState();
  }
  players() {
    return this.ctx.getWebSockets().map(ws => ws.deserializeAttachment() || {}).filter(p => p.playerId);
  }
  savePlayers(players) {
    const byId = new Map(players.map(p => [p.playerId, p]));
    for (const ws of this.ctx.getWebSockets()) {
      const old = ws.deserializeAttachment() || {};
      if (byId.has(old.playerId)) ws.serializeAttachment(byId.get(old.playerId));
    }
  }
  async load() { return (await this.ctx.storage.get("match")) || { hostId: null, started: false, finished: false, turn: 0, round: 1 }; }
  async save(state) { await this.ctx.storage.put("match", state); }
  broadcastState() {
    this.load().then(state => {
      const players = this.players(), alive = players.filter(p => p.alive);
      const current = state.started && alive.length ? alive[state.turn % alive.length]?.playerId : null;
      this.broadcast({ type: "state", hostId: state.hostId, started: state.started, finished: state.finished, round: state.round, currentPlayerId: current,
        players: players.map(({ playerId, name, nation, health, max, alive, shield, medkit, ammo, kills }) => ({ playerId, name, nation, health, max, alive, shield, medkit, ammo, kills })) });
    });
  }
  broadcast(data) { for (const ws of this.ctx.getWebSockets()) this.send(ws, data); }
  send(ws, data) { try { ws.send(JSON.stringify(data)); } catch {} }
  async webSocketClose(ws) {
    const player = ws.deserializeAttachment() || {};
    if (player.playerId) {
      this.broadcast({ type: "system", message: player.name + " disconnected." });
      const state = await this.load();
      if (state.hostId === player.playerId) state.hostId = this.players()[0]?.playerId || null;
      await this.save(state); this.broadcastState();
    }
  }
  async webSocketError(ws) { await this.webSocketClose(ws); }
}

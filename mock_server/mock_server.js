const http = require('http');
const crypto = require('crypto');

const host = '0.0.0.0';
const port = 3000;

// in-memory stores
let caches = [];
let checkins = [];
let servers = [];
let memberships = [];
let users = []; // { _id, username, password, isAdmin, createdAt }

// Utility: auto-code
function shortCode() {
  const chars = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
  let code = '';
  for (let i = 0; i < 6; i++) code += chars[Math.floor(Math.random() * chars.length)];
  return code;
}

function uid() {
  return crypto.randomUUID();
}

function ms() {
  return Date.now();
}

function json(body, status = 200) {
  return JSON.stringify(body);
}

function cors(res) {
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type');
}

function parseBody(req) {
  return new Promise((resolve, reject) => {
    let data = '';
    req.on('data', chunk => data += chunk);
    req.on('end', () => {
      try { resolve(JSON.parse(data)); }
      catch (e) { reject(new Error('Invalid JSON')); }
    });
  });
}

function send(res, data, status = 200) {
  cors(res);
  res.writeHead(status, { 'Content-Type': 'application/json' });
  res.end(typeof data === 'string' ? data : JSON.stringify(data));
}

function getPath(req) {
  const url = new URL(req.url, `http://${req.headers.host || 'localhost'}`);
  return url.pathname;
}

const server = http.createServer(async (req, res) => {
  const method = req.method.toUpperCase();
  const path = getPath(req);

  // CORS preflight
  if (method === 'OPTIONS') {
    cors(res);
    res.writeHead(204);
    res.end();
    return;
  }

  try {
    // ── POST /auth/register ──
    if (method === 'POST' && path === '/auth/register') {
      const body = await parseBody(req);
      if (!body.username || !body.password) {
        return send(res, { error: 'username and password required' }, 400);
      }
      const existing = users.find(u => u.username === body.username);
      if (existing) return send(res, { error: 'username taken' }, 409);
      const user = {
        _id: uid(),
        username: body.username,
        password: body.password,
        isAdmin: body.username === 'admin',
        createdAt: ms(),
      };
      users.push(user);
      const { password, ...safe } = user;
      return send(res, { user: safe, token: 'mock-token-' + user._id }, 201);
    }

    // ── POST /auth/login ──
    if (method === 'POST' && path === '/auth/login') {
      const body = await parseBody(req);
      const user = users.find(u => u.username === body.username);
      if (!user) return send(res, { error: 'user not found' }, 404);
      if (user.password !== body.password) return send(res, { error: 'wrong password' }, 401);
      const { password, ...safe } = user;
      return send(res, { user: safe, token: 'mock-token-' + user._id }, 200);
    }

    // ── Seed admin user if not exists ──
    if (!users.find(u => u.username === 'admin')) {
      users.push({
        _id: uid(),
        username: 'admin',
        password: 'admin123',
        isAdmin: true,
        createdAt: ms(),
      });
    }

    // ── GET /caches (public, no serverId) ──
    if (method === 'GET' && path === '/caches') {
      const result = caches
        .filter(c => !c.serverId)
        .map(c => ({
          ...c,
          checkInCount: checkins.filter(ch => ch.cacheId === c._id).length,
        }));
      return send(res, result);
    }

    // ── POST /caches ──
    if (method === 'POST' && path === '/caches') {
      const body = await parseBody(req);
      if (!body.username || !body.message) {
        return send(res, { error: 'username and message required' }, 400);
      }
      const cache = {
        _id: uid(),
        username: body.username,
        lat: body.lat,
        lng: body.lng,
        message: body.message,
        emoji: body.emoji || '🌴',
        photo: body.photo || null,
        serverId: body.serverId || null,
        checkInCount: 0,
        createdAt: ms(),
      };
      caches.push(cache);
      return send(res, cache, 201);
    }

    // ── GET /checkins/:cacheId ──
    const checkinsMatch = path.match(/^\/checkins\/(.+)$/);
    if (method === 'GET' && checkinsMatch) {
      const cacheId = checkinsMatch[1];
      const result = checkins.filter(ch => ch.cacheId === cacheId);
      return send(res, result);
    }

    // ── POST /checkins ──
    if (method === 'POST' && path === '/checkins') {
      const body = await parseBody(req);
      if (!body.cacheId || !body.username) {
        return send(res, { error: 'cacheId and username required' }, 400);
      }
      const ci = {
        _id: uid(),
        cacheId: body.cacheId,
        username: body.username,
        note: body.note || '',
        createdAt: ms(),
      };
      checkins.push(ci);
      return send(res, { ok: true }, 201);
    }

    // ── GET /users/:username/stats ──
    const statsMatch = path.match(/^\/users\/([^/]+)\/stats$/);
    if (method === 'GET' && statsMatch) {
      const username = statsMatch[1];
      const dropped = caches.filter(c => c.username === username).length;
      const found = checkins.filter(ch => ch.username === username).length;
      return send(res, { dropped, found });
    }

    // ── POST /servers ──
    if (method === 'POST' && path === '/servers') {
      const body = await parseBody(req);
      if (!body.name || !body.password || !body.creatorUsername) {
        return send(res, { error: 'name, password, and creatorUsername required' }, 400);
      }
      const server = {
        _id: uid(),
        name: body.name,
        code: shortCode(),
        password: body.password,
        creatorUsername: body.creatorUsername,
        memberCount: 1,
        cacheCount: 0,
        createdAt: ms(),
      };
      servers.push(server);
      memberships.push({ serverId: server._id, username: body.creatorUsername, joinedAt: ms() });
      const { password, ...safe } = server;
      return send(res, safe, 201);
    }

    // ── POST /servers/join ──
    if (method === 'POST' && path === '/servers/join') {
      const body = await parseBody(req);
      if (!body.serverId || !body.password || !body.username) {
        return send(res, { error: 'serverId, password, and username required' }, 400);
      }
      const server = servers.find(s => s._id === body.serverId);
      if (!server) return send(res, { error: 'server not found' }, 404);
      if (server.password !== body.password) return send(res, { error: 'wrong password' }, 403);
      const already = memberships.find(m => m.serverId === body.serverId && m.username === body.username);
      if (!already) {
        memberships.push({ serverId: body.serverId, username: body.username, joinedAt: ms() });
        server.memberCount = memberships.filter(m => m.serverId === body.serverId).length;
      }
      const { password, ...safe } = server;
      return send(res, safe, 200);
    }

    // ── GET /users/:username/servers ──
    const userServersMatch = path.match(/^\/users\/([^/]+)\/servers$/);
    if (method === 'GET' && userServersMatch) {
      const username = userServersMatch[1];
      const myServerIds = memberships.filter(m => m.username === username).map(m => m.serverId);
      const myServers = servers
        .filter(s => myServerIds.includes(s._id))
        .map(s => {
          const { password, ...safe } = s;
          return safe;
        });
      return send(res, myServers);
    }

    // ── GET /servers/:serverId ──
    const serverDetailMatch = path.match(/^\/servers\/([^/]+)$/);
    if (method === 'GET' && serverDetailMatch) {
      const serverId = serverDetailMatch[1];
      const server = servers.find(s => s._id === serverId);
      if (!server) return send(res, { error: 'not found' }, 404);
      const { password, ...safe } = server;
      return send(res, safe);
    }

    // ── GET /servers/:serverId/members ──
    const serverMembersMatch = path.match(/^\/servers\/([^/]+)\/members$/);
    if (method === 'GET' && serverMembersMatch) {
      const serverId = serverMembersMatch[1];
      const list = memberships.filter(m => m.serverId === serverId).map(m => m.username);
      return send(res, list);
    }

    // ── GET /servers/:serverId/caches ──
    const serverCachesMatch = path.match(/^\/servers\/([^/]+)\/caches$/);
    if (method === 'GET' && serverCachesMatch) {
      const serverId = serverCachesMatch[1];
      const result = caches
        .filter(c => c.serverId === serverId)
        .map(c => ({
          ...c,
          checkInCount: checkins.filter(ch => ch.cacheId === c._id).length,
        }));
      return send(res, result);
    }

    // 404
    send(res, { error: 'not found' }, 404);
  } catch (e) {
    send(res, { error: e.message }, 500);
  }
});

server.listen(port, host, () => {
  console.log(`Mock Convex server running at http://${host}:${port}`);
  console.log(`Endpoints:`);
  console.log(`  POST /auth/register`);
  console.log(`  POST /auth/login`);
  console.log(`  GET  /caches`);
  console.log(`  POST /caches`);
  console.log(`  GET  /checkins/:cacheId`);
  console.log(`  POST /checkins`);
  console.log(`  GET  /users/:username/stats`);
  console.log(`  POST /servers`);
  console.log(`  POST /servers/join`);
  console.log(`  GET  /users/:username/servers`);
  console.log(`  GET  /servers/:serverId`);
  console.log(`  GET  /servers/:serverId/members`);
  console.log(`  GET  /servers/:serverId/caches`);
});

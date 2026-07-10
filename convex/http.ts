import { httpRouter } from "convex/server";
import { httpAction } from "./_generated/server";
import { api } from "./_generated/api";

const http = httpRouter();

// ─────────────────────────────────────────────────────────────────────────────
// CORS helper
// ─────────────────────────────────────────────────────────────────────────────
function cors(body: string | null, status = 200) {
  return new Response(body, {
    status,
    headers: {
      "Content-Type":                "application/json",
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
      "Access-Control-Allow-Headers": "Content-Type, Authorization",
    },
  });
}

// ── OPTIONS pre-flight ──────────────────────────────────────────────────────
const OPTIONS_PATHS = ["/caches", "/checkins", "/auth/register", "/auth/login", "/terms/accept", "/terms/hasAccepted", "/servers", "/servers/join"];
for (const p of OPTIONS_PATHS) {
  http.route({ path: p, method: "OPTIONS", handler: httpAction(async () => cors(null)) });
}

// ─────────────────────────────────────────────────────────────────────────────
// Auth: POST /auth/register
// ─────────────────────────────────────────────────────────────────────────────
http.route({
  path: "/auth/register",
  method: "POST",
  handler: httpAction(async (ctx, req) => {
    const body = await req.json() as { username: string; password: string };
    if (!body.username || !body.password) {
      return cors(JSON.stringify({ error: "username and password required" }), 400);
    }
    try {
      const result = await ctx.runMutation(api.auth.register, body);
      return cors(JSON.stringify(result), 201);
    } catch (e: any) {
      return cors(JSON.stringify({ error: e.message }), 409);
    }
  }),
});

// ─────────────────────────────────────────────────────────────────────────────
// Auth: POST /auth/login
// ─────────────────────────────────────────────────────────────────────────────
http.route({
  path: "/auth/login",
  method: "POST",
  handler: httpAction(async (ctx, req) => {
    const body = await req.json() as { username: string; password: string };
    if (!body.username || !body.password) {
      return cors(JSON.stringify({ error: "username and password required" }), 400);
    }
    try {
      const result = await ctx.runMutation(api.auth.login, body);
      return cors(JSON.stringify(result), 200);
    } catch (e: any) {
      if (e.message === "User not found") return cors(JSON.stringify({ error: e.message }), 404);
      if (e.message === "Wrong password") return cors(JSON.stringify({ error: e.message }), 401);
      return cors(JSON.stringify({ error: e.message }), 400);
    }
  }),
});

// ─────────────────────────────────────────────────────────────────────────────
// Terms: POST /terms/accept
// ─────────────────────────────────────────────────────────────────────────────
http.route({
  path: "/terms/accept",
  method: "POST",
  handler: httpAction(async (ctx, req) => {
    const body = await req.json() as { username: string; termsVersion: string };
    if (!body.username || !body.termsVersion) {
      return cors(JSON.stringify({ error: "username and termsVersion required" }), 400);
    }
    try {
      await ctx.runMutation(api.terms.accept, body);
      return cors(JSON.stringify({ ok: true }), 200);
    } catch (e: any) {
      return cors(JSON.stringify({ error: e.message }), 400);
    }
  }),
});

// ─────────────────────────────────────────────────────────────────────────────
// Terms: POST /terms/hasAccepted
// ─────────────────────────────────────────────────────────────────────────────
http.route({
  path: "/terms/hasAccepted",
  method: "POST",
  handler: httpAction(async (ctx, req) => {
    const body = await req.json() as { username: string; termsVersion: string };
    if (!body.username || !body.termsVersion) {
      return cors(JSON.stringify({ error: "username and termsVersion required" }), 400);
    }
    const accepted = await ctx.runQuery(api.terms.hasAccepted, body);
    return cors(JSON.stringify({ accepted }), 200);
  }),
});

// ─────────────────────────────────────────────────────────────────────────────
// GET /caches — return all caches
// ─────────────────────────────────────────────────────────────────────────────
http.route({
  path: "/caches",
  method: "GET",
  handler: httpAction(async (ctx) => {
    const caches = await ctx.runQuery(api.caches.getAll);
    return cors(JSON.stringify(caches));
  }),
});

// ─────────────────────────────────────────────────────────────────────────────
// POST /caches — drop a new cache
// ─────────────────────────────────────────────────────────────────────────────
http.route({
  path: "/caches",
  method: "POST",
  handler: httpAction(async (ctx, req) => {
    const body = await req.json() as {
      username: string;
      lat: number;
      lng: number;
      message: string;
      emoji: string;
      photo?: string;
      serverId?: string;
    };

    if (!body.username || !body.message) {
      return cors(JSON.stringify({ error: "username and message required" }), 400);
    }

    const cache = await ctx.runMutation(api.caches.create, body);
    return cors(JSON.stringify(cache), 201);
  }),
});

// ─────────────────────────────────────────────────────────────────────────────
// GET /caches/servers/:serverId — get caches for a server
// ─────────────────────────────────────────────────────────────────────────────
http.route({
  path: "/servers/:serverId/caches",
  method: "GET",
  handler: httpAction(async (ctx, req) => {
    const url = new URL(req.url);
    const segments = url.pathname.split("/");
    const serverId = segments[2];
    const caches = await ctx.runQuery(api.caches.getByServerId, { serverId });
    return cors(JSON.stringify(caches));
  }),
});

// ─────────────────────────────────────────────────────────────────────────────
// GET /checkins/:cacheId — get check-ins for a cache
// ─────────────────────────────────────────────────────────────────────────────
http.route({
  path: "/checkins/:cacheId",
  method: "GET",
  handler: httpAction(async (ctx, req) => {
    const url = new URL(req.url);
    const segments = url.pathname.split("/");
    const cacheId = segments[segments.length - 1];
    const checkins = await ctx.runQuery(api.checkins.getByCacheId, { cacheId });
    return cors(JSON.stringify(checkins));
  }),
});

// ─────────────────────────────────────────────────────────────────────────────
// POST /checkins — add a check-in
// ─────────────────────────────────────────────────────────────────────────────
http.route({
  path: "/checkins",
  method: "POST",
  handler: httpAction(async (ctx, req) => {
    const body = await req.json() as {
      cacheId: string;
      username: string;
      note: string;
    };

    if (!body.cacheId || !body.username) {
      return cors(JSON.stringify({ error: "cacheId and username required" }), 400);
    }

    await ctx.runMutation(api.checkins.create, body);
    return cors(JSON.stringify({ ok: true }), 201);
  }),
});

// ─────────────────────────────────────────────────────────────────────────────
// GET /users/:username/stats
// ─────────────────────────────────────────────────────────────────────────────
http.route({
  path: "/users/:username/stats",
  method: "GET",
  handler: httpAction(async (ctx, req) => {
    const url = new URL(req.url);
    const segments = url.pathname.split("/");
    const username = segments[2];
    const stats = await ctx.runQuery(api.caches.getUserStats, { username });
    return cors(JSON.stringify(stats));
  }),
});

// ─────────────────────────────────────────────────────────────────────────────
// GET /users/:username/servers — get user's servers
// ─────────────────────────────────────────────────────────────────────────────
http.route({
  path: "/users/:username/servers",
  method: "GET",
  handler: httpAction(async (ctx, req) => {
    const url = new URL(req.url);
    const segments = url.pathname.split("/");
    const username = segments[2];
    const servers = await ctx.runQuery(api.servers.getUserServers, { username });
    return cors(JSON.stringify(servers));
  }),
});

// ─────────────────────────────────────────────────────────────────────────────
// POST /servers — create a server
// ─────────────────────────────────────────────────────────────────────────────
http.route({
  path: "/servers",
  method: "POST",
  handler: httpAction(async (ctx, req) => {
    const body = await req.json() as {
      name: string;
      password: string;
      creatorUsername: string;
    };
    if (!body.name || !body.password || !body.creatorUsername) {
      return cors(JSON.stringify({ error: "name, password, and creatorUsername required" }), 400);
    }
    try {
      const server = await ctx.runMutation(api.servers.create, body);
      return cors(JSON.stringify(server), 201);
    } catch (e: any) {
      return cors(JSON.stringify({ error: e.message }), 400);
    }
  }),
});

// ─────────────────────────────────────────────────────────────────────────────
// POST /servers/join — join a server
// ─────────────────────────────────────────────────────────────────────────────
http.route({
  path: "/servers/join",
  method: "POST",
  handler: httpAction(async (ctx, req) => {
    const body = await req.json() as {
      serverId: string;
      password: string;
      username: string;
    };
    if (!body.serverId || !body.password || !body.username) {
      return cors(JSON.stringify({ error: "serverId, password, and username required" }), 400);
    }
    try {
      const server = await ctx.runMutation(api.servers.join, body);
      return cors(JSON.stringify(server), 200);
    } catch (e: any) {
      if (e.message === "Server not found") return cors(JSON.stringify({ error: e.message }), 404);
      if (e.message === "Wrong password") return cors(JSON.stringify({ error: e.message }), 403);
      return cors(JSON.stringify({ error: e.message }), 400);
    }
  }),
});

// ─────────────────────────────────────────────────────────────────────────────
// GET /servers/:serverId — get server by id
// ─────────────────────────────────────────────────────────────────────────────
http.route({
  path: "/servers/:serverId",
  method: "GET",
  handler: httpAction(async (ctx, req) => {
    const url = new URL(req.url);
    const segments = url.pathname.split("/");
    const serverId = segments[2];
    try {
      const server = await ctx.runQuery(api.servers.getById, { serverId });
      return cors(JSON.stringify(server));
    } catch (e: any) {
      return cors(JSON.stringify({ error: e.message }), 404);
    }
  }),
});

export default http;

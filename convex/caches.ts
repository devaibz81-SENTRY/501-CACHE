import { query, mutation } from "./_generated/server";
import { v } from "convex/values";

// ── Get all caches ─────────────────────────────────────────────────────────────
export const getAll = query({
  args: {},
  handler: async (ctx) => {
    const caches = await ctx.db
      .query("caches")
      .withIndex("by_createdAt")
      .order("desc")
      .collect();

    return caches.map((c) => ({
      _id:          c._id,
      username:     c.username,
      lat:          c.lat,
      lng:          c.lng,
      message:      c.message,
      emoji:        c.emoji,
      photo:        c.photo,
      checkInCount: c.checkInCount,
      createdAt:    c.createdAt,
      serverId:     c.serverId,
    }));
  },
});

// ── Get caches for a server ────────────────────────────────────────────────────
export const getByServerId = query({
  args: { serverId: v.string() },
  handler: async (ctx, args) => {
    const caches = await ctx.db
      .query("caches")
      .withIndex("by_serverId", (q) => q.eq("serverId", args.serverId))
      .order("desc")
      .collect();
    return caches.map((c) => ({
      _id:          c._id,
      username:     c.username,
      lat:          c.lat,
      lng:          c.lng,
      message:      c.message,
      emoji:        c.emoji,
      photo:        c.photo,
      checkInCount: c.checkInCount,
      createdAt:    c.createdAt,
      serverId:     c.serverId,
    }));
  },
});

// ── Create a cache ─────────────────────────────────────────────────────────────
export const create = mutation({
  args: {
    username: v.string(),
    lat:      v.number(),
    lng:      v.number(),
    message:  v.string(),
    emoji:    v.string(),
    photo:    v.optional(v.string()),
    serverId: v.optional(v.string()),
  },
  handler: async (ctx, args) => {
    const now = Date.now();
    const id = await ctx.db.insert("caches", {
      username:     args.username,
      lat:          args.lat,
      lng:          args.lng,
      message:      args.message,
      emoji:        args.emoji,
      photo:        args.photo,
      serverId:     args.serverId,
      checkInCount: 0,
      createdAt:    now,
    });

    const cache = await ctx.db.get(id);
    return {
      _id:          id,
      username:     cache!.username,
      lat:          cache!.lat,
      lng:          cache!.lng,
      message:      cache!.message,
      emoji:        cache!.emoji,
      photo:        cache!.photo,
      checkInCount: cache!.checkInCount,
      createdAt:    cache!.createdAt,
      serverId:     cache!.serverId,
    };
  },
});

// ── Increment check-in count ────────────────────────────────────────────────────
export const incrementCheckIn = mutation({
  args: { cacheId: v.string() },
  handler: async (ctx, args) => {
    const cache = await ctx.db.get(args.cacheId as any);
    if (!cache) throw new Error("Cache not found");
    await ctx.db.patch(cache._id, {
      checkInCount: (cache.checkInCount ?? 0) + 1,
    });
  },
});

// ── User stats ──────────────────────────────────────────────────────────────────
export const getUserStats = query({
  args: { username: v.string() },
  handler: async (ctx, args) => {
    const dropped = await ctx.db
      .query("caches")
      .withIndex("by_username", (q) => q.eq("username", args.username))
      .collect();

    const found = await ctx.db
      .query("checkins")
      .withIndex("by_username", (q) => q.eq("username", args.username))
      .collect();

    return { dropped: dropped.length, found: found.length };
  },
});

import { query, mutation } from "./_generated/server";
import { v } from "convex/values";
import { api } from "./_generated/api";

// ── Get check-ins for a cache ──────────────────────────────────────────────────
export const getByCacheId = query({
  args: { cacheId: v.string() },
  handler: async (ctx, args) => {
    const checkins = await ctx.db
      .query("checkins")
      .withIndex("by_cacheId", (q) => q.eq("cacheId", args.cacheId))
      .order("desc")
      .collect();

    return checkins.map((ci) => ({
      _id:       ci._id,
      cacheId:   ci.cacheId,
      username:  ci.username,
      note:      ci.note,
      createdAt: ci.createdAt,
    }));
  },
});

// ── Create a check-in ──────────────────────────────────────────────────────────
export const create = mutation({
  args: {
    cacheId:  v.string(),
    username: v.string(),
    note:     v.string(),
  },
  handler: async (ctx, args) => {
    // Prevent duplicate check-ins by same user on same cache
    const existing = await ctx.db
      .query("checkins")
      .withIndex("by_cacheId", (q) => q.eq("cacheId", args.cacheId))
      .filter((q) => q.eq(q.field("username"), args.username))
      .first();

    if (existing) {
      throw new Error("Already checked in");
    }

    await ctx.db.insert("checkins", {
      cacheId:   args.cacheId,
      username:  args.username,
      note:      args.note,
      createdAt: Date.now(),
    });

    // Increment the cache's check-in count
    await ctx.runMutation(api.caches.incrementCheckIn, { cacheId: args.cacheId });
  },
});

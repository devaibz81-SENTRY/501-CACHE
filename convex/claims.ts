import { v } from "convex/values";
import { mutation, query } from "./_generated/server";

export const claim = mutation({
  args: {
    cacheId:  v.string(),
    username: v.string(),
    lat:      v.number(),
    lng:      v.number(),
    photo:    v.optional(v.string()),
  },
  handler: async (ctx, args) => {
    const cache = await ctx.db.get(args.cacheId as any);
    if (!cache) throw new Error("Cache not found");

    // Prevent self-claim
    if (cache.username === args.username) throw new Error("Cannot claim your own cache");

    // Check if already claimed by this user
    const existing = await ctx.db
      .query("claims")
      .withIndex("by_cacheId", (q) => q.eq("cacheId", args.cacheId))
      .filter((q) => q.eq(q.field("username"), args.username))
      .first();
    if (existing) throw new Error("Already claimed");

    await ctx.db.insert("claims", {
      cacheId:   args.cacheId,
      username:  args.username,
      claimedAt: Date.now(),
      claimLat:  args.lat,
      claimLng:  args.lng,
      verificationPhoto: args.photo,
    });

    return { ok: true };
  },
});

export const getByCacheId = query({
  args: { cacheId: v.string() },
  handler: async (ctx, args) => {
    return await ctx.db
      .query("claims")
      .withIndex("by_cacheId", (q) => q.eq("cacheId", args.cacheId))
      .collect();
  },
});

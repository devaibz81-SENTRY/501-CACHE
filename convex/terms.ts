import { v } from "convex/values";
import { mutation, query } from "./_generated/server";

export const accept = mutation({
  args: { username: v.string(), termsVersion: v.string() },
  handler: async (ctx, args) => {
    const user = await ctx.db
      .query("users")
      .withIndex("by_username", (q) => q.eq("username", args.username))
      .first();
    if (!user) throw new Error("User not found");

    await ctx.db.insert("termsAcceptance", {
      userId:       user._id,
      username:     args.username,
      termsVersion: args.termsVersion,
      acceptedAt:   Date.now(),
    });
    return { ok: true };
  },
});

export const hasAccepted = query({
  args: { username: v.string(), termsVersion: v.string() },
  handler: async (ctx, args) => {
    const acceptances = await ctx.db
      .query("termsAcceptance")
      .withIndex("by_username", (q) => q.eq("username", args.username))
      .collect();
    return acceptances.some((a) => a.termsVersion === args.termsVersion);
  },
});

import { v } from "convex/values";
import { mutation, query } from "./_generated/server";

function shortCode() {
  const chars = "ABCDEFGHJKMNPQRSTUVWXYZ23456789";
  let code = "";
  for (let i = 0; i < 6; i++) code += chars[Math.floor(Math.random() * chars.length)];
  return code;
}

export const create = mutation({
  args: { name: v.string(), password: v.string(), creatorUsername: v.string() },
  handler: async (ctx, args) => {
    const id = await ctx.db.insert("servers", {
      name: args.name,
      code: shortCode(),
      password: args.password,
      creatorUsername: args.creatorUsername,
      memberCount: 1,
      cacheCount: 0,
      createdAt: Date.now(),
    });
    await ctx.db.insert("memberships", {
      serverId: id,
      username: args.creatorUsername,
      joinedAt: Date.now(),
    });
    const s = await ctx.db.get(id);
    const { password, ...safe } = s!;
    return safe;
  },
});

export const join = mutation({
  args: { serverId: v.string(), password: v.string(), username: v.string() },
  handler: async (ctx, args) => {
    const server = await ctx.db.get(args.serverId as any);
    if (!server) throw new Error("Server not found");
    if (server.password !== args.password) throw new Error("Wrong password");

    const existing = await ctx.db
      .query("memberships")
      .withIndex("by_serverId", (q) => q.eq("serverId", args.serverId))
      .filter((q) => q.eq(q.field("username"), args.username))
      .first();
    if (!existing) {
      await ctx.db.insert("memberships", {
        serverId: args.serverId,
        username: args.username,
        joinedAt: Date.now(),
      });
      const count = await ctx.db
        .query("memberships")
        .withIndex("by_serverId", (q) => q.eq("serverId", args.serverId))
        .collect();
      await ctx.db.patch(server._id, { memberCount: count.length });
    }
    const updated = await ctx.db.get(server._id);
    const { password, ...safe } = updated!;
    return safe;
  },
});

export const getUserServers = query({
  args: { username: v.string() },
  handler: async (ctx, args) => {
    const ms = await ctx.db
      .query("memberships")
      .withIndex("by_username", (q) => q.eq("username", args.username))
      .collect();
    const serverIds = ms.map((m) => m.serverId);
    if (serverIds.length === 0) return [];
    const all = await ctx.db.query("servers").collect();
    const myServers = all.filter((s) => serverIds.includes(s._id));
    return myServers.map((s) => {
      const { password, ...safe } = s;
      return safe;
    });
  },
});

export const getById = query({
  args: { serverId: v.string() },
  handler: async (ctx, args) => {
    const s = await ctx.db.get(args.serverId as any);
    if (!s) throw new Error("Server not found");
    const { password, ...safe } = s;
    return safe;
  },
});

export const getMembers = query({
  args: { serverId: v.string() },
  handler: async (ctx, args) => {
    const ms = await ctx.db
      .query("memberships")
      .withIndex("by_serverId", (q) => q.eq("serverId", args.serverId))
      .collect();
    return ms.map((m) => m.username);
  },
});

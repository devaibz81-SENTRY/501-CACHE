import { v } from "convex/values";
import { mutation, query } from "./_generated/server";

export const register = mutation({
  args: { username: v.string(), password: v.string() },
  handler: async (ctx, args) => {
    const existing = await ctx.db
      .query("users")
      .withIndex("by_username", (q) => q.eq("username", args.username))
      .first();
    if (existing) throw new Error("Username taken");

    const id = await ctx.db.insert("users", {
      username:  args.username,
      password:  args.password,
      isAdmin:   args.username === "admin",
      createdAt: Date.now(),
    });

    const user = await ctx.db.get(id);
    return {
      user: {
        _id:       id,
        username:  user!.username,
        isAdmin:   user!.isAdmin,
        createdAt: user!.createdAt,
      },
      token: "tok-" + id,
    };
  },
});

export const login = mutation({
  args: { username: v.string(), password: v.string() },
  handler: async (ctx, args) => {
    const user = await ctx.db
      .query("users")
      .withIndex("by_username", (q) => q.eq("username", args.username))
      .first();
    if (!user) throw new Error("User not found");
    if (user.password !== args.password) throw new Error("Wrong password");

    return {
      user: {
        _id:       user._id,
        username:  user.username,
        isAdmin:   user.isAdmin,
        createdAt: user.createdAt,
      },
      token: "tok-" + user._id,
    };
  },
});

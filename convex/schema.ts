import { defineSchema, defineTable } from "convex/server";
import { v } from "convex/values";

export default defineSchema({
  users: defineTable({
    username:  v.string(),
    password:  v.string(),
    isAdmin:   v.boolean(),
    createdAt: v.number(),
  })
    .index("by_username", ["username"]),

  caches: defineTable({
    username:     v.string(),
    lat:          v.number(),
    lng:          v.number(),
    message:      v.string(),
    emoji:        v.string(),
    photo:        v.optional(v.string()),
    serverId:     v.optional(v.string()),
    checkInCount: v.number(),
    createdAt:    v.number(),
    expiresAt:    v.optional(v.number()),
    status:       v.optional(v.string()),
  })
    .index("by_username",   ["username"])
    .index("by_createdAt",  ["createdAt"])
    .index("by_serverId",   ["serverId"]),

  checkins: defineTable({
    cacheId:   v.string(),
    username:  v.string(),
    note:      v.string(),
    createdAt: v.number(),
  })
    .index("by_cacheId",  ["cacheId"])
    .index("by_username", ["username"]),

  claims: defineTable({
    cacheId:            v.string(),
    username:           v.string(),
    claimedAt:          v.number(),
    claimLat:           v.number(),
    claimLng:           v.number(),
    verificationPhoto:  v.optional(v.string()),
  })
    .index("by_cacheId",  ["cacheId"])
    .index("by_username", ["username"]),

  servers: defineTable({
    name:            v.string(),
    code:            v.string(),
    password:        v.string(),
    creatorUsername: v.string(),
    memberCount:     v.number(),
    cacheCount:      v.number(),
    createdAt:       v.number(),
  })
    .index("by_code", ["code"]),

  memberships: defineTable({
    serverId: v.string(),
    username: v.string(),
    joinedAt: v.number(),
  })
    .index("by_serverId", ["serverId"])
    .index("by_username", ["username"]),

  termsAcceptance: defineTable({
    userId:        v.string(),
    username:      v.string(),
    termsVersion:  v.string(),
    acceptedAt:    v.number(),
  })
    .index("by_username", ["username"]),

  dropConfirmations: defineTable({
    userId:      v.string(),
    cacheId:     v.string(),
    confirmedAt: v.number(),
  })
    .index("by_cacheId", ["cacheId"]),
});

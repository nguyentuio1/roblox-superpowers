--!strict
--[[
    Shared type aliases used across client, server, and tests.
    Add new types here rather than inline so they are discoverable and testable.
]]

export type PlayerState = {
    userId: number,
    coins: number,
    lastSeen: number,
}

export type RemoteResult<T> = {
    ok: true,
    value: T,
} | {
    ok: false,
    error: string,
}

return {}

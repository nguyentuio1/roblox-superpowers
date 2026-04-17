--!strict
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local process = require("@lune/process")

describe("compliance-artifact aggregator", function()
    test("produces a PR body from all artifact types", function()
        -- Seed a run-id with all four artifact types
        local runId = "test-" .. tostring(os.time())
        local dir = ".roblox-superpowers/checkpoints/" .. runId
        fs.writeDir(dir)
        fs.writeFile(dir .. "/tier-classification.json", serde.encode("json", {
            recommended_tier = 2,
            hits = {
                tier2 = { "src/server/Main.luau :: game:GetService" },
                tier3 = {},
            },
            files_analyzed = 1,
        }))
        fs.writeFile(dir .. "/tests.json", serde.encode("json", {
            lune = { passed = 5, total = 5 },
            studio = { passed = 3, total = 3, duration_ms = 850 },
        }))
        fs.writeFile(dir .. "/security.json", serde.encode("json", {
            allPassed = true,
            checks = {
                { tool = "selene", passed = true, violations = 0, output = "" },
                { tool = "gitleaks", passed = true, violations = 0, output = "" },
            },
        }))
        fs.writeFile(dir .. "/visual-tier.json", serde.encode("json", {
            required = false,
            confirmations = {},
        }))

        -- Run the aggregator with that run-id
        local r = process.spawn("lune", {
            "run", "skills/roblox-commit-flow/scripts/build-pr-body.luau",
        }, {
            env = { ROBLOX_SUPERPOWERS_RUN_ID = runId, PATH = process.env.PATH },
        })
        local out = r.stdout or ""
        expect(out:find("Checkpoint log") ~= nil):toBe(true)
        expect(out:find("Tier classification") ~= nil):toBe(true)
        expect(out:find("Tests") ~= nil):toBe(true)
        expect(out:find("Security") ~= nil):toBe(true)
        expect(out:find("Lune tests: **5/5**") ~= nil):toBe(true)
        expect(out:find("Studio") ~= nil):toBe(true)
    end)
end)

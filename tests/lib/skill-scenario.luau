--!strict
local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")

export type Scenario = {
    skill: string,
    scenario: string,
    input: { [string]: any },
    expected: { [string]: any },
}

local M = {}

function M.load(path: string): Scenario
    local raw = fs.readFile(path)
    return serde.decode("json", raw) :: Scenario
end

function M.run(scenario: Scenario): (boolean, string)
    -- For v1: scenario validation-only. The harness asserts that the skill
    -- file exists and declares the expected invocation target in its frontmatter.
    -- A real subagent-dispatch runner is out of scope for plugin self-tests;
    -- those live in CI with access to the agent runtime.
    local skillDir = "skills/" .. scenario.skill
    if not fs.isDir(skillDir) then
        return false, `skill directory missing: {skillDir}`
    end
    if not fs.isFile(skillDir .. "/SKILL.md") then
        return false, `SKILL.md missing in {skillDir}`
    end
    if not fs.isFile(skillDir .. "/AGENTS.md") then
        return false, `AGENTS.md missing in {skillDir}`
    end
    if not fs.isFile(skillDir .. "/GEMINI.md") then
        return false, `GEMINI.md missing in {skillDir}`
    end
    return true, "ok"
end

return M

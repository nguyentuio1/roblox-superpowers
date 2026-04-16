--!strict
local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")
local scenario = require("./lib/skill-scenario")
local reporter = require("./lib/reporter")

print("roblox-superpowers self-tests")
print("=============================")

local function collect(dir: string): { string }
    local out = {}
    if not fs.isDir(dir) then return out end
    for _, entry in fs.readDir(dir) do
        local full = dir .. "/" .. entry
        if fs.isDir(full) then
            for _, sub in collect(full) do
                table.insert(out, sub)
            end
        elseif full:match("%.json$") then
            table.insert(out, full)
        end
    end
    return out
end

local files = collect("tests/fixtures")
for _, f in files do
    local sc = scenario.load(f)
    -- Skip non-scenario JSON files (e.g. Rojo project files inside fixture cwds).
    if sc.skill == nil or sc.scenario == nil then
        continue
    end
    -- Shell-hook fixtures are handled by a separate loop below.
    if sc.skill == "hooks-session-start" then
        continue
    end
    local ok, reason = scenario.run(sc)
    reporter.record(`{sc.skill} / {sc.scenario}`, ok, reason)
end

-- Shell-hook scenarios: skill == "hooks-session-start"
-- On Windows, prefer git-bash (handles MSYS paths) over a possibly-present
-- WSL bash in PATH. On other platforms, use bash from PATH.
local function pickBash(): string
    if process.os == "windows" then
        local candidates = {
            "C:/Program Files/Git/bin/bash.exe",
            "C:/Program Files (x86)/Git/bin/bash.exe",
        }
        for _, c in candidates do
            if fs.isFile(c) then
                return c
            end
        end
    end
    return "bash"
end

local bashExe = pickBash()

-- Absolute repo-root path in a form bash understands on the current platform.
-- On Windows git-bash, "C:\\foo\\bar\\" becomes "/c/foo/bar".
local function bashRepoRoot(): string
    local raw = (process.cwd :: string):gsub("\\", "/")
    -- Strip trailing slash so callers can append "/..." unambiguously.
    raw = (raw:gsub("/+$", ""))
    if process.os == "windows" then
        raw = (raw:gsub("^(%a):", function(d) return "/" .. d:lower() end))
    end
    return raw
end

local repoRoot = bashRepoRoot()

local function runHook(cwd: string): (number, string)
    local script = repoRoot .. "/hooks/session-start/detect-roblox.sh"
    local r = process.spawn(bashExe, { script }, { cwd = cwd })
    return (if r.ok then 0 else 1), r.stdout
end

local hookFixtures = {
    "tests/fixtures/session-start-no-project.json",
    "tests/fixtures/session-start-with-project.json",
}
for _, f in hookFixtures do
    if fs.isFile(f) then
        local sc = serde.decode("json", fs.readFile(f))
        local code, out = runHook(sc.input.cwd)
        local expectedContains = sc.expected.stdout_contains or ""
        local passed = code == sc.expected.exit_code
            and (expectedContains == "" or out:find(expectedContains, 1, true) ~= nil)
        local reason = if passed then "ok"
            else `exit {code}, stdout: {out}`
        reporter.record(`{sc.skill} / {sc.scenario}`, passed, reason)
    end
end

process.exit(reporter.summary())

--!strict
local process = require("@lune/process")
local fs = require("@lune/fs")
local checkpoint = require("../../../scripts/checkpoint")
local robloxRules = require("./rules")

type CheckResult = {
    tool: string,
    passed: boolean,
    violations: number,
    output: string,
}

local function run(tool: string, args: { string }): CheckResult
    local ok, r = pcall(process.spawn, tool, args, { stdio = "default" })
    if not ok then
        return {
            tool = tool,
            passed = false,
            violations = 1,
            output = `tool unavailable: {tostring(r)}`,
        }
    end
    return {
        tool = tool,
        passed = r.ok,
        violations = if r.ok then 0 else 1,
        output = r.stdout .. r.stderr,
    }
end

local function strictLuauScan(root: string): CheckResult
    local missing = {} :: { string }
    local function walk(dir: string)
        for _, e in fs.readDir(dir) do
            local p = dir .. "/" .. e
            if fs.isDir(p) then walk(p)
            elseif p:match("%.luau?$") then
                local src = fs.readFile(p)
                local firstLine = src:match("^[^\n]*") or ""
                if not firstLine:match("^%-%-!strict") then
                    table.insert(missing, p)
                end
            end
        end
    end
    if fs.isDir(root) then walk(root) end
    return {
        tool = "strict-luau-scan",
        passed = #missing == 0,
        violations = #missing,
        output = table.concat(missing, "\n"),
    }
end

local function collectLuauFiles(root: string): { string }
    local out = {}
    local function walk(d: string)
        if not fs.isDir(d) then return end
        for _, e in fs.readDir(d) do
            local p = d .. "/" .. e
            if fs.isDir(p) then walk(p)
            elseif p:match("%.luau?$") then table.insert(out, p) end
        end
    end
    walk(root)
    return out
end

local target = process.args[1] or "src"

local results = {
    run("selene", { target }),
    run("stylua", { "--check", target }),
    run("gitleaks", { "detect", "--no-banner", "--source=." }),
    strictLuauScan(target),
}

-- Roblox AST security rules
local files = collectLuauFiles(target)
local robloxViolations = robloxRules.checkAll(files)
local robloxResult: CheckResult = {
    tool = "roblox-ast-rules",
    passed = #robloxViolations == 0,
    violations = #robloxViolations,
    output = table.concat(robloxViolations, "\n"),
}
table.insert(results, robloxResult)

local report = { checks = results, allPassed = true }
for _, r in results do if not r.passed then report.allPassed = false end end

checkpoint.write("security", report)

print(`Security check: {if report.allPassed then "PASS" else "FAIL"} ({#results} tools ran)`)
for _, r in results do
    print(`  {r.tool}: {if r.passed then "PASS" else `FAIL ({r.violations} violations)`}`)
end
process.exit(if report.allPassed then 0 else 1)

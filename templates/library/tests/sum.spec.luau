--!strict
local Lib = require("../src/init")

describe("sum", function()
    test("adds positive numbers", function()
        expect(Lib.sum(2, 3)):toBe(5)
    end)

    test("handles zero", function()
        expect(Lib.sum(0, 0)):toBe(0)
    end)

    test("handles negatives", function()
        expect(Lib.sum(-4, 1)):toBe(-3)
    end)
end)

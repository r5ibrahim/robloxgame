--!strict
local Modules = require("./SharedModules")
local Codes = Modules.CodeRedeem
local Schema = Modules.ProfileSchema

local data = Schema.new(0)
assert(Codes.normalize("  release ") == "RELEASE", "trims and upper-cases")
assert(Codes.normalize(42) == nil and Codes.normalize("") == nil, "rejects non-strings and blanks")
assert(Codes.normalize("RE LEASE") == nil, "rejects spaces inside")
assert(Codes.normalize(string.rep("A", 100)) == nil, "rejects long input")

assert((Codes.check(data, "NOPE", 0)) == "invalid")
local outcome, entry = Codes.check(data, "release", 0)
assert(outcome == "ok" and entry, "RELEASE works in any case")
local before = data.tokens
Codes.apply(data, entry)
assert(data.tokens == before + 25, "RELEASE gives 25 Star Tokens")
assert((Codes.check(data, "RELEASE", 0)) == "used", "only once per player")

print("CodeRedeem spec passed")

-- Only translate display strings. Saved profiles, texture IDs, commands and
-- imports keep the same keys in every language. Avoid AceLocale missing-key
-- warnings for descriptions intentionally falling back to source text.
local CG = LibStub("AceAddon-3.0"):GetAddon("CursorGlow")
local strings = LibStub("AceLocale-3.0"):GetLocale("CursorGlow", true) or {}
function CG.Translate(value)
    if type(value) ~= "string" then return value end
    return rawget(strings, value) or value
end

local translated = {}
for key, value in pairs(strings) do
    if type(value) == "string" and key ~= value then translated[value] = true end
end
function CG.HasHint(value) return translated[value] end

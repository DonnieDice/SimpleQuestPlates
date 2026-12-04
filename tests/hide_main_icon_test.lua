local settings = {}
local sqp = { db = { global = settings }, CHIP_TEXTURES = { square = "coin" } }
assert(loadfile("data/nameplates.lua"))("SimpleQuestPlates", sqp)

local function texture()
    return {
        SetVertexColor = function(self, _, _, _, alpha) self.vertexAlpha = alpha end,
        SetTexture = function() end,
        SetTexCoord = function() end,
        SetAlpha = function(self, alpha) self.animationAlpha = alpha end,
    }
end

local icon = texture()
local chip = {
    background = texture(),
    Show = function(self) self.shown = true end,
    ClearAllPoints = function() end,
    SetPoint = function() end,
    SetSize = function() end,
}
local plate = {
    levelChip = chip,
    iconText = {
        IsShown = function() return true end,
        GetText = function() return "2/5" end,
    },
}

local function check(typeKey, expectedAlpha, textMode)
    icon.animationAlpha = 0.6
    sqp:ApplyMainIconVisibility(icon, typeKey)
    sqp:UpdateUnifiedChip(plate, typeKey)
    assert(icon.vertexAlpha == expectedAlpha, typeKey .. ": classic background visibility")
    assert(chip.background.vertexAlpha == expectedAlpha, typeKey .. ": coin background visibility")
    assert(icon.animationAlpha == 0.6 and chip.background.animationAlpha == 0.85, "base animation alpha is preserved")
    assert(sqp:UsesTextMode(typeKey) == textMode and chip.shown, "text mode and chip geometry are preserved")
end

check("kill", 1, false)
settings.hideMainIcon = true
settings.killHideMainIcon = false
settings.lootShowIconBackground = false
check("kill", 1, false)
check("loot", 0, true)
check("percent", 0, false)
settings.hideMainIcon = false
settings.percentHideMainIcon = true
check("percent", 0, false)
check("loot", 1, true)
settings.percentHideMainIcon = nil
check("percent", 1, false)
print("Hide Main Icon: classic and coin artwork, inheritance, overrides, and independent Text Mode")

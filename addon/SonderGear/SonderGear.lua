local function export()
    local fields = {"SG1", UnitName("player")}
    for slot = 1, 18 do
        local link = GetInventoryItemLink("player", slot)
        if link then
            local id, enchant = link:match("item:(%d+):(%d*):")
            local name = link:match("%[(.-)%]")
            local _, _, _, kind = C_Item.GetItemInfoInstant(link)
            if not id or not name or not kind or kind == "" then return end
            fields[#fields + 1] = table.concat({slot, id, enchant, kind, (name:gsub(";", ","))}, ":")
        elseif GetInventoryItemID("player", slot) then
            return -- Item data is still loading.
        end
    end
    if #fields > 2 then return table.concat(fields, ";") .. ";END" end
end

local box
SLASH_SONDERGEAR1 = "/sg"
SlashCmdList.SONDERGEAR = function()
    if box then box:Hide() end
    if InCombatLockdown() then
        print("Sonder Gear: Export after combat.")
        return
    end
    local ok, data = pcall(export)
    if not ok or not data then
        print("Sonder Gear: Unable to read equipment. Wait for items to load and try again outside combat.")
        return
    end
    if not box then
        box = CreateFrame("Frame", "SonderGearWindow", UIParent, "BackdropTemplate")
        box:SetSize(460, 116)
        box:SetPoint("CENTER")
        box:SetFrameStrata("DIALOG")
        box:SetBackdrop({bgFile = "Interface\\Buttons\\WHITE8X8"})
        box:SetBackdropColor(0.06, 0.06, 0.09, 0.98)
        local title = box:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        title:SetPoint("TOP", 0, -14)
        title:SetText("Sonder Gear")
        local hint = box:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        hint:SetPoint("BOTTOM", 0, 14)
        hint:SetText("Ctrl+C to copy   /   Paste into the planner   /   Esc to close")
        local close = CreateFrame("Button", nil, box, "UIPanelCloseButton")
        close:SetPoint("TOPRIGHT")
        local edit = CreateFrame("EditBox", nil, box, "InputBoxTemplate")
        edit:SetSize(414, 30)
        edit:SetPoint("CENTER")
        edit:SetMaxLetters(0)
        edit:SetScript("OnEscapePressed", function() box:Hide() end)
        edit:SetScript("OnMouseUp", function(self) self:HighlightText() end)
        box.edit = edit
    end
    box:Show()
    box.edit:SetText(data)
    box.edit:SetFocus()
    box.edit:HighlightText()
end

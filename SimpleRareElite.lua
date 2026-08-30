local SRE_VERSION = "|cFF00FF00SimpleRareElite v1.28 (3.3.5 Backport)|r"
local SimpleRareElite = CreateFrame("Frame", "SimpleRareElite", UIParent)
local TargetFrame

-- GUI variables
local SREGui
local skinOptions = {"Blurry", "Classic", "Modern", "Tiny"}
local levelOptions = {"Above", "Below"}

-- Texture updating logic
local function SetSimpleRareElite(Texture)
    if not TargetFrame then return end
    
    local currentSkin = SimpleRareEliteDB.skin
    SimpleRareElite.Texture:SetTexture("Interface\\AddOns\\SimpleRareElite\\Textures\\" .. currentSkin .. "\\" .. Texture)
    SimpleRareElite:ClearAllPoints()
    
    if currentSkin == "blurry" then
        SimpleRareElite:SetWidth(120); SimpleRareElite:SetHeight(120)
        SimpleRareElite:SetPoint("TOPRIGHT", TargetFrame, "TOPRIGHT", 47, 25)
    elseif currentSkin == "classic" then
        SimpleRareElite:SetWidth(256); SimpleRareElite:SetHeight(128)
        SimpleRareElite:SetPoint("TOPRIGHT", TargetFrame, "TOPRIGHT", 100, 15)
    elseif currentSkin == "modern" or currentSkin == "tiny" then
        SimpleRareElite:SetWidth(100); SimpleRareElite:SetHeight(100)
        SimpleRareElite:SetPoint("TOPRIGHT", TargetFrame, "TOPRIGHT", 35, 8)
    end
    SimpleRareElite:Show()
end

-- GUI Creation (Called only after variables load)
local function CreateSimpleRareElite_GUI()
    SREGui = CreateFrame("Frame", "SREGui", UIParent)
    SREGui.name = "SimpleRareElite"
    InterfaceOptions_AddCategory(SREGui)

    local SRETitle = SREGui:CreateFontString(nil, "OVERLAY")
    SRETitle:SetFont("Fonts\\MORPHEUS.ttf", 25)
    SRETitle:SetTextColor(1, 0.82, 0)
    SRETitle:SetPoint("TOPLEFT", 20, -15)
    SRETitle:SetText("SimpleRareElite")

    -- --- Skin Dropdown ---
    local SRETitle1 = SREGui:CreateFontString(nil, "OVERLAY", "GameTooltipText")
    SRETitle1:SetTextColor(1, 0.82, 0)
    SRETitle1:SetPoint("TOPLEFT", 20, -55)
    SRETitle1:SetText("Set Textures")

    local ddmSkin = CreateFrame("Frame", "SRE_SkinDropDown", SREGui, "UIDropDownMenuTemplate")
    ddmSkin:SetPoint("TOPLEFT", 0, -75)

    local function OnSkinClick(self)
        UIDropDownMenu_SetSelectedID(ddmSkin, self:GetID())
        SimpleRareEliteDB.skin = string.lower(skinOptions[self:GetID()])
        UIDropDownMenu_SetText(ddmSkin, skinOptions[self:GetID()])
        DEFAULT_CHAT_FRAME:AddMessage("SimpleRareElite: Texture set to " .. skinOptions[self:GetID()])
        DEFAULT_CHAT_FRAME:AddMessage("|cFF00FF00Change target to load texture|r")
    end

    local function InitSkin(self, level)
        for k, v in ipairs(skinOptions) do
            local info = UIDropDownMenu_CreateInfo()
            info.text = v
            info.value = string.lower(v)
            info.func = OnSkinClick
            UIDropDownMenu_AddButton(info, level)
        end
    end

    UIDropDownMenu_Initialize(ddmSkin, InitSkin)
    UIDropDownMenu_SetWidth(ddmSkin, 100)
    
    -- Map saved string to dropdown ID
    local skinMap = {blurry = 1, classic = 2, modern = 3, tiny = 4}
    local savedSkinID = skinMap[SimpleRareEliteDB.skin] or 3
    UIDropDownMenu_SetSelectedID(ddmSkin, savedSkinID)
    UIDropDownMenu_SetText(ddmSkin, skinOptions[savedSkinID])

    -- --- Frame Level Dropdown ---
    local SRETitle2 = SREGui:CreateFontString(nil, "OVERLAY", "GameTooltipText")
    SRETitle2:SetTextColor(1, 0.82, 0)
    SRETitle2:SetPoint("TOPLEFT", 20, -115)
    SRETitle2:SetText("Set Frame Level")

    local ddmLevel = CreateFrame("Frame", "SRE_LevelDropDown", SREGui, "UIDropDownMenuTemplate")
    ddmLevel:SetPoint("TOPLEFT", 0, -135)

    local function OnLevelClick(self)
        UIDropDownMenu_SetSelectedID(ddmLevel, self:GetID())
        SimpleRareEliteDB.fl = (self:GetID() == 1) and 12 or 1
        UIDropDownMenu_SetText(ddmLevel, levelOptions[self:GetID()])
        StaticPopup_Show("SRE_RELOADUI")
    end

    local function InitLevel(self, level)
        for k, v in ipairs(levelOptions) do
            local info = UIDropDownMenu_CreateInfo()
            info.text = v
            info.value = v
            info.func = OnLevelClick
            UIDropDownMenu_AddButton(info, level)
        end
    end

    UIDropDownMenu_Initialize(ddmLevel, InitLevel)
    UIDropDownMenu_SetWidth(ddmLevel, 100)
    
    local savedLevelID = (SimpleRareEliteDB.fl == 12) and 1 or 2
    UIDropDownMenu_SetSelectedID(ddmLevel, savedLevelID)
    UIDropDownMenu_SetText(ddmLevel, levelOptions[savedLevelID])

    -- --- Reload UI Popup ---
    StaticPopupDialogs["SRE_RELOADUI"] = {
        text = "Changing this setting requires a UI Reload.",
        button1 = "Accept",
        button2 = "Cancel",
        OnAccept = function() ReloadUI() end,
        timeout = 0,
        whileDead = true,
        hideOnEscape = true,
    }
end

-- Core Events
SimpleRareElite:RegisterEvent("ADDON_LOADED")
SimpleRareElite:RegisterEvent("PLAYER_LOGIN")

SimpleRareElite:SetScript("OnEvent", function(self, event, arg1)
    if event == "ADDON_LOADED" and arg1 == "SimpleRareElite" then
        -- Initialize SavedVariables
        SimpleRareEliteDB = SimpleRareEliteDB or { skin = "modern", fl = 12 }
        
        -- Build the GUI only after variables are verified/loaded
        CreateSimpleRareElite_GUI()
        self:UnregisterEvent("ADDON_LOADED")
        
    elseif event == "PLAYER_LOGIN" then
        -- Added standard _G["TargetFrame"] fallback for users without custom UFs
        TargetFrame = ElvUF_Target or oUF_TukuiTarget or SUFUnittarget or _G["TargetFrame"]
        if not TargetFrame then return end
        
        self:SetParent(TargetFrame)
        self.Texture = self:CreateTexture(nil, "ARTWORK")
        self:SetFrameLevel(SimpleRareEliteDB.fl)
        self.Texture:SetAllPoints()
        
        self:RegisterEvent("PLAYER_TARGET_CHANGED")
        self:Hide()
        
    elseif event == "PLAYER_TARGET_CHANGED" then
        local classification = UnitClassification("target")
        if classification == "worldboss" then SetSimpleRareElite("worldboss.tga")
        elseif classification == "elite" then SetSimpleRareElite("elite.tga")
        elseif classification == "rare" then SetSimpleRareElite("rare.tga")
        elseif classification == "rareelite" then SetSimpleRareElite("rareelite.tga")
        else self:Hide() end
    end
end)

-- Slash Commands
SLASH_SRE1 = "/sre"
SLASH_SRE2 = "/simplerareelite"
SlashCmdList["SRE"] = function(msg)
    -- WotLK workaround: Requires double call to reliably open directly to the category
    InterfaceOptionsFrame_OpenToCategory(SREGui)
    InterfaceOptionsFrame_OpenToCategory(SREGui)
end
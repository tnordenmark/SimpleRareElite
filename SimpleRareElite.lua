SRE_VERSION = "|cFF00FF00SimpleRareElite v1.28 (3.3.5 Backport)|r";
local SimpleRareElite = CreateFrame('Frame', 'SimpleRareElite', UIParent)
local TargetFrame

-- Option GUI
function SimpleRareElite_GUI()
	SREGui = CreateFrame( "Frame", "SREGui", UIParent );
	SREGui.name = "SimpleRareElite";
	
	InterfaceOptions_AddCategory(SREGui);

	local SRETitle = SREGui:CreateFontString(nil, "OVERLAY")
	SRETitle:SetFont("Fonts\\MORPHEUS.ttf", 25)
	SRETitle:SetTextColor(1, 0.82, 0)
	SRETitle:SetPoint("TOPLEFT", 20, -5)
	SRETitle:SetText("SimpleRareElite")	
	
	SimpleRareElite_GUI_Skin()	
	SimpleRareElite_GUI_Frame_Level()
	SimpleRareElite_GUI_ReloadUI();	
end

function SimpleRareElite_GUI_Skin()
	local SRETitle1 = SREGui:CreateFontString(nil, "OVERLAY", "GameTooltipText")
	SRETitle1:SetTextColor(1, 0.82, 0)
	SRETitle1:SetPoint("TOPLEFT", 20, -50)
	SRETitle1:SetText("Set Textures")	
	
	if not DDM then
		CreateFrame("Button", "DDM", SREGui, "UIDropDownMenuTemplate")
	end
	 
	DDM:ClearAllPoints()
	DDM:SetPoint("TOPLEFT", 2, -70)
	 
	local items = {"Blurry", "Classic", "Modern", "Tiny"}
	 
	local function OnClick(self)
		UIDropDownMenu_SetSelectedID(DDM, self:GetID())	
		local id = self:GetID()
		if (id == 1) then skin = "blurry"
		elseif (id == 2) then skin = "classic"
		elseif (id == 3) then skin = "modern"
		elseif (id == 4) then skin = "tiny"
		end
		DEFAULT_CHAT_FRAME:AddMessage("SimpleRareElite: Texture set to " .. items[id]);
		DEFAULT_CHAT_FRAME:AddMessage("|cFF00FF00Change target to load texture|r");
	end
	 
	local function initialize(self, level)
	   for k, v in pairs(items) do
		  local info = UIDropDownMenu_CreateInfo()
		  info.text = v
		  info.value = v
		  info.func = OnClick
		  UIDropDownMenu_AddButton(info, level)
	   end
	end
	 
	UIDropDownMenu_Initialize(DDM, initialize)
	UIDropDownMenu_SetWidth(DDM, 100);
	UIDropDownMenu_SetSelectedID(DDM, 2)
end

function SimpleRareElite_GUI_Frame_Level()
	local SRETitle2 = SREGui:CreateFontString(nil, "OVERLAY", "GameTooltipText")
	SRETitle2:SetTextColor(1, 0.82, 0)
	SRETitle2:SetPoint("TOPLEFT", 20, -110)
	SRETitle2:SetText("Set Frame Level")	
	
	if not DDM1 then
		CreateFrame("Button", "DDM1", SREGui, "UIDropDownMenuTemplate")
	end
	 
	DDM1:ClearAllPoints()
	DDM1:SetPoint("TOPLEFT", 2, -130)
	 
	local items1 = {"Above", "Below"}
	 
	local function OnClick1(self)
		UIDropDownMenu_SetSelectedID(DDM1, self:GetID())	
		if (self:GetID() == 1) then fl = 12 else fl = 1 end
		StaticPopup_Show("RELOADUI")		
	end
	 
	local function initialize1(self, level)
	   for k, v in pairs(items1) do
		  local info1 = UIDropDownMenu_CreateInfo()
		  info1.text = v
		  info1.value = v
		  info1.func = OnClick1
		  UIDropDownMenu_AddButton(info1, level)
	   end
	end
	 
	UIDropDownMenu_Initialize(DDM1, initialize1)
	UIDropDownMenu_SetWidth(DDM1, 100);
	UIDropDownMenu_SetSelectedID(DDM1, 1)
end

function SimpleRareElite_GUI_ReloadUI()
	StaticPopupDialogs["RELOADUI"] = {
		text = "Changing this setting requires a UI Reload.",
		button1 = "Accept",
		button2 = "Cancel",
		OnAccept = function() ReloadUI(); end,
		timeout = 0,
		whileDead = true,
		hideOnEscape = true,
	}
end

local function SetSimpleRareElite(Texture)
	SimpleRareElite.Texture:SetTexture('Interface\\AddOns\\SimpleRareElite\\Textures\\'.. skin ..'\\'..Texture)
	SimpleRareElite:ClearAllPoints()	
	
	if skin == 'blurry' then
		SimpleRareElite:SetWidth(120); SimpleRareElite:SetHeight(120)
		SimpleRareElite:SetPoint('TOPRIGHT', TargetFrame, 'TOPRIGHT', 47, 25)
	elseif skin == 'classic' then
		SimpleRareElite:SetWidth(256); SimpleRareElite:SetHeight(128)
		SimpleRareElite:SetPoint('TOPRIGHT', TargetFrame, 'TOPRIGHT', 100, 15)
	elseif skin == 'modern' or skin == 'tiny' then
		SimpleRareElite:SetWidth(100); SimpleRareElite:SetHeight(100)
		SimpleRareElite:SetPoint('TOPRIGHT', TargetFrame, 'TOPRIGHT', 35, 8)
	end
	SimpleRareElite:Show()	
end

local function CreateSimpleRareElite()	
	SimpleRareElite:RegisterEvent('PLAYER_LOGIN')
	SimpleRareElite:RegisterEvent("ADDON_LOADED")
	
	SimpleRareElite:SetScript('OnEvent', function(self, event, arg1)		
		if event == "ADDON_LOADED" and arg1 =="SimpleRareElite" then
			skin = skin or "modern"
			fl = fl or 12
		end
		
		if event == 'PLAYER_LOGIN' then	
			-- Support for SUF, ElvUI, or Tukui
			TargetFrame = ElvUF_Target or oUF_TukuiTarget or SUFUnittarget
			if not TargetFrame then return end					
		
			SimpleRareElite:SetParent(TargetFrame)
			SimpleRareElite.Texture = SimpleRareElite:CreateTexture(nil, 'ARTWORK')				
			SimpleRareElite:SetFrameLevel(fl)
			SimpleRareElite.Texture:SetAllPoints()					
			self:RegisterEvent('PLAYER_TARGET_CHANGED')
			self:Hide()
		elseif event == "PLAYER_TARGET_CHANGED" then
			local classification = UnitClassification('target')
			if classification == 'worldboss' then SetSimpleRareElite('worldboss.tga')
			elseif classification == 'elite' then SetSimpleRareElite('elite.tga')
			elseif classification == 'rare' then SetSimpleRareElite('rare.tga')
			elseif classification == 'rareelite' then SetSimpleRareElite('rareelite.tga')
			else self:Hide() end
		end
	end)	
end

-- Slash Commands
SLASH_SRE1 = '/sre'
SLASH_SRE2 = '/simplerareelite'
SlashCmdList["SRE"] = function(msg)
	InterfaceOptionsFrame_OpenToCategory(SREGui)
end

CreateSimpleRareElite()
SimpleRareElite_GUI()
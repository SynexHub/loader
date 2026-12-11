local repo = "https://raw.githubusercontent.com/deividcomsono/Obsidian/main/"
local Library = loadstring(game:HttpGet(repo .. "Library.lua"))()
local ThemeManager = loadstring(game:HttpGet(repo .. "addons/ThemeManager.lua"))()
local SaveManager = loadstring(game:HttpGet(repo .. "addons/SaveManager.lua"))()

local Options = Library.Options
local Toggles = Library.Toggles

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualInputManager = game:GetService("VirtualInputManager")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local unpackFn = table.unpack or unpack

local Net = ReplicatedStorage:WaitForChild("packages"):WaitForChild("Net")
local CastRemote = Net:WaitForChild("RF/FishingRod/Cast")
local ReelFinishEvent = Net:WaitForChild("RE/Reel/Finish")

local TemplateSafezone = ReplicatedStorage
	:WaitForChild("resources")
	:WaitForChild("replicated")
	:WaitForChild("fishing")
	:WaitForChild("shakeui")
	:WaitForChild("safezone")

local REEL_CONFIG = {
	ErrorMargin = 4,
	VelocityGain = 0.025,
	PulseDuration = 0.02,
	PulseInterval = 0.09,
	AutoSellInterval = 15,
	FloorVerticalSpeed = 18,
	AnchorMaxDrift = 14,
	AutoReelDelay = 2.2,
	SmartFarmAutoReelDelay = 2.2,
	AutoShakeDelay = 0,
	AutoCastDelay = 0.08,
	AutoEquipCooldown = 0.25,
	AutoBaitCooldown = 0.6,
	AutoCrateCooldown = 0.15,
	HideReelAfterFinishDelay = 0.25,
	MaxStuckFishingTime = 6.0,
}

local BAIT_LIST = {
	"Worm",
	"Minnow",
	"Maggot",
	"Squid",
	"Shrimp",
	"Night Crawler",
	"Fish Head",
	"Truffle Worm",
	"Coral",
	"Weird Algae",
	"Deep Coral",
	"Super Flakes",
	"Shark Head",
	"Magnet",
	"Flakes",
	"Insect",
	"Bagel",
	"Seaweed",
	"Garbage",
	"Instant Catcher",
	"Rapid Catcher",
	"Golden Worm",
	"Holly Berry",
	"Peppermint Worm",
}

local CRATE_KEYWORDS = { "crate", "geode", "box", "chest", "present", "gift" }

-- ==========================================
-- ALL ISLANDS, LIVING GARDEN & ZONES
-- ==========================================
local ALL_LOCATIONS_MASTER = {
	{ Name = "Living Garden", CFrame = CFrame.new(-1078, 150, -567) },
	{ Name = "Calm Zone", CFrame = CFrame.new(-4360, -11175, 3715) },
	{ Name = "Calm Zone (Rainbow Pond)", CFrame = CFrame.new(-4285, -11175, 3685) },
	{ Name = "Moosewood", CFrame = CFrame.new(380, 138, 250) },
	{ Name = "Roslit Bay", CFrame = CFrame.new(-1475, 138, 725) },
	{ Name = "Roslit Volcano", CFrame = CFrame.new(-1925, 218, 290) },
	{ Name = "Snowcap Island", CFrame = CFrame.new(2625, 146, 2420) },
	{ Name = "Statue of Sovereignty", CFrame = CFrame.new(20, 164, -1025) },
	{ Name = "Sunstone Island", CFrame = CFrame.new(-935, 136, -1120) },
	{ Name = "Terrapin Island", CFrame = CFrame.new(-145, 149, 1920) },
	{ Name = "Mushgrove Swamp", CFrame = CFrame.new(2500, 136, -720) },
	{ Name = "Forsaken Shores", CFrame = CFrame.new(-2495, 138, 1555) },
	{ Name = "Ancient Isle", CFrame = CFrame.new(5825, 138, 415) },
	{ Name = "Desolate Deep", CFrame = CFrame.new(-980, -234, -2700) },
	{ Name = "The Depths", CFrame = CFrame.new(950, -694, 1250) },
	{ Name = "Vertigo", CFrame = CFrame.new(-110, -504, 1040) },
	{ Name = "Keepers Altar", CFrame = CFrame.new(1300, -794, -290) },
	{ Name = "Northern Expedition", CFrame = CFrame.new(-1700, 199, 3850) },
	{ Name = "Ocean (Open Sea)", CFrame = CFrame.new(0, 136, 0) },
	{ Name = "Grand Reef", CFrame = CFrame.new(-3570, 152, 520) },
	{ Name = "Mariana's Veil", CFrame = CFrame.new(-1500, 125, 530) },
	{ Name = "Volcanic Vents", CFrame = CFrame.new(-3175, -2035, 4020) },
	{ Name = "Challenger's Deep", CFrame = CFrame.new(740, -3355, -1530) },
	{ Name = "Abyssal Zenith", CFrame = CFrame.new(-13625, -11035, 355) },
	{ Name = "Astral Cavern", CFrame = CFrame.new(-13800, -11230, 165) },
	{ Name = "Veil of the Forsaken", CFrame = CFrame.new(-2300, -11190, 7140) },
	{ Name = "Obsidian Trench", CFrame = CFrame.new(-1629, -12355, 83) },
	{ Name = "Atlantis", CFrame = CFrame.new(-4300, -580, 1800) },
	{ Name = "Wrath of Olympus", CFrame = CFrame.new(-4265, -1117, 1825) },
	{ Name = "Boreal Pines", CFrame = CFrame.new(21400, 135, 4123) },
	{ Name = "Drylands", CFrame = CFrame.new(-6200, 180, -1500) },
	{ Name = "Everturn Forest", CFrame = CFrame.new(2365, 130, -2330) },
	{ Name = "Lost Jungle", CFrame = CFrame.new(-2680, 154, -2078) },
	{ Name = "Toxic Grove", CFrame = CFrame.new(-2680, 154, -2078) },
	{ Name = "Nectar Den", CFrame = CFrame.new(-2680, 154, -2078) },
	{ Name = "Mossjaw Rest", CFrame = CFrame.new(-2680, 154, -2078) },
	{ Name = "Scoria Reach", CFrame = CFrame.new(-4781, 138, -1378) },
	{ Name = "Tidefall", CFrame = CFrame.new(3223, 130, 850) },
	{ Name = "The Deep", CFrame = CFrame.new(-194, 130, -4669) },
	{ Name = "Treasure Island", CFrame = CFrame.new(8582, 175, -17304) },
	{ Name = "Trade Plaza", CFrame = CFrame.new(535, 82, 775) },
	{ Name = "Aquarium", CFrame = CFrame.new(3699, 4252, 2999) },
	{ Name = "Castaway Cliffs", CFrame = CFrame.new(690, 135, -1693) },
	{ Name = "Cursed Isle", CFrame = CFrame.new(1860, 135, 1210) },
	{ Name = "Crystal Cavern", CFrame = CFrame.new(1930, -390, 1315) },
	{ Name = "Cryogenic Canal", CFrame = CFrame.new(1985, 95, 2750) },
	{ Name = "Glacial Grotto", CFrame = CFrame.new(1865, 155, 2860) },
	{ Name = "Frigid Cavern", CFrame = CFrame.new(2030, 115, 3195) },
	{ Name = "Heaven's Rod Cave", CFrame = CFrame.new(2005, -525, 2465) },
	{ Name = "Altar", CFrame = CFrame.new(1295, -805, -305) },
	{ Name = "Harvesters Spike", CFrame = CFrame.new(-1255, 138, 1560) },
	{ Name = "Isle of New Beginnings", CFrame = CFrame.new(240, 138, -1420) },
	{ Name = "Brine Pool", CFrame = CFrame.new(-1795, -145, -3300) },
	{ Name = "Trident Rod Door", CFrame = CFrame.new(-1480, -225, -2190) },
	{ Name = "Birch Cay", CFrame = CFrame.new(1650, 132, -2150) },
	{ Name = "Earmark Island", CFrame = CFrame.new(1225, 132, 530) },
	{ Name = "Haddock Rock", CFrame = CFrame.new(-490, 132, 680) },
	{ Name = "The Arch", CFrame = CFrame.new(1120, 132, -1160) },
	{ Name = "Blue Moon Pool", CFrame = CFrame.new(2650, 145, 2430) },
	{ Name = "Carrot Garden", CFrame = CFrame.new(2450, 135, -690) },
	{ Name = "Oscar's Locker", CFrame = CFrame.new(840, 132, -1250) },
}

table.sort(ALL_LOCATIONS_MASTER, function(a, b)
	return tostring(a.Name):lower() < tostring(b.Name):lower()
end)

local FISHING_ZONE_NAMES = {}
local FISHING_ZONE_MAP = {}
local ALL_ISLAND_NAMES = {}
local ALL_ISLAND_MAP = {}

for _, loc in ipairs(ALL_LOCATIONS_MASTER) do
	table.insert(FISHING_ZONE_NAMES, loc.Name)
	FISHING_ZONE_MAP[loc.Name] = loc.CFrame
	table.insert(ALL_ISLAND_NAMES, loc.Name)
	ALL_ISLAND_MAP[loc.Name] = loc.CFrame
end

local CustomZoneSpots = {}

-- ==========================================
-- ADJUSTED ITEMS LIST
-- ==========================================
local ITEMS_LIST = {
	{ Name = "Aurora Totem", CFrame = CFrame.new(-1811, -137, -3282) },
	{ Name = "Crab Cage", CFrame = CFrame.new(474, 150, 231) },
	{ Name = "Enchant Relic", CFrame = CFrame.new(1309, -805, -295) },
	{ Name = "Fish Radar", CFrame = CFrame.new(365, 135, 274) },
	{ Name = "Flippers", CFrame = CFrame.new(-1490, -225, -2195) },
	{ Name = "Glider", CFrame = CFrame.new(-1705, 198, 3845) },
	{ Name = "GPS", CFrame = CFrame.new(515, 151, 240) },
	{ Name = "Sundial Totem", CFrame = CFrame.new(-1148, 135, -1075) },
	{ Name = "Tempest Totem", CFrame = CFrame.new(33, 133, 1943) },
	{ Name = "Meteor Totem", CFrame = CFrame.new(-1945, 275, 230) },
	{ Name = "Smokescreen Totem", CFrame = CFrame.new(2788, 140, 2625) },
	{ Name = "Windset Totem", CFrame = CFrame.new(2848, 178, 2701) },
	{ Name = "Zeus Storm Totem", CFrame = CFrame.new(-132, -515, 1140) },
	{ Name = "Basic Diving Gear", CFrame = CFrame.new(-1495, -225, -2185) },
	{ Name = "Advanced Diving Gear", CFrame = CFrame.new(-1500, -225, -2175) },
}

table.sort(ITEMS_LIST, function(a, b)
	return tostring(a.Name):lower() < tostring(b.Name):lower()
end)

local ITEM_NAMES = {}
local ITEM_MAP = {}
for _, itm in ipairs(ITEMS_LIST) do
	table.insert(ITEM_NAMES, itm.Name)
	ITEM_MAP[itm.Name] = itm.CFrame
end

local RODS_LIST = {
	{ Name = "Carbon Rod", CFrame = CFrame.new(454, 151, 226), Info = "Moosewood" },
	{ Name = "Fast Rod", CFrame = CFrame.new(447, 148, 222), Info = "Moosewood" },
	{ Name = "Flimsy Rod", CFrame = CFrame.new(471, 150, 231), Info = "Moosewood" },
	{ Name = "Fungal Rod", CFrame = CFrame.new(2582, 135, -720), Info = "Mushgrove" },
	{ Name = "Kings Rod", CFrame = CFrame.new(1375, -810, -303), Info = "Keepers Altar" },
	{ Name = "Lucky Rod", CFrame = CFrame.new(446, 148, 222), Info = "Moosewood" },
	{ Name = "Magma Rod", CFrame = CFrame.new(-1878, 166, 323), Info = "Roslit Volcano" },
	{ Name = "Midas Rod", CFrame = CFrame.new(-935, 136, -1120), Info = "Sunstone" },
	{ Name = "Mythical Rod", CFrame = CFrame.new(2095, -195, 580), Info = "The Depths" },
	{ Name = "No-Life Rod", CFrame = CFrame.new(-942, -245, -2760), Info = "Desolate Deep" },
	{ Name = "Plastic Rod", CFrame = CFrame.new(454, 151, 225), Info = "Moosewood" },
	{ Name = "Rod of the Depths", CFrame = CFrame.new(1689, -902, 1437), Info = "The Depths" },
	{ Name = "Steady Rod", CFrame = CFrame.new(-1512, 141, 761), Info = "Roslit" },
	{ Name = "Trident Rod", CFrame = CFrame.new(-1484, -225, -2193), Info = "Desolate" },
	{ Name = "Aurora Rod", CFrame = CFrame.new(-1811, -137, -3282), Info = "Brine Pool" },
	{ Name = "Sunken Rod", CFrame = CFrame.new(-1375, -110, -305), Info = "Treasure" },
	{ Name = "Ethereal Prism Rod", CFrame = CFrame.new(-4360, -11175, 3715), Info = "Calm Zone" },
}

table.sort(RODS_LIST, function(a, b)
	return tostring(a.Name):lower() < tostring(b.Name):lower()
end)

local ROD_NAMES = {}
local ROD_MAP = {}
local ROD_INFO_MAP = {}
for _, rod in ipairs(RODS_LIST) do
	table.insert(ROD_NAMES, rod.Name)
	ROD_MAP[rod.Name] = rod.CFrame
	ROD_INFO_MAP[rod.Name] = rod.Info
end

-- ==========================================
-- NPC LIST & SCANNER
-- ==========================================
local FALLBACK_NPCS = {
	{ Name = "Marc Merchant", CFrame = CFrame.new(465, 152, 224) },
	{ Name = "Appraiser", CFrame = CFrame.new(453, 152, 207) },
	{ Name = "Inn Keeper (Moosewood)", CFrame = CFrame.new(488, 152, 232) },
	{ Name = "Shipwright (Moosewood)", CFrame = CFrame.new(362, 136, 258) },
	{ Name = "Angler (Moosewood)", CFrame = CFrame.new(480, 152, 295) },
	{ Name = "Merlin", CFrame = CFrame.new(-942, 224, -988) },
	{ Name = "Synph (Living Garden)", CFrame = CFrame.new(-1078, 150, -567) },
}

local NPC_NAMES = {}
local NPC_OBJECT_MAP = {}
local NPC_FALLBACK_MAP = {}

local function GetModelPrimaryCFrame(inst)
	if not inst then return nil end
	if inst:IsA("BasePart") then
		return inst.CFrame + Vector3.new(0, 3.5, 0)
	elseif inst:IsA("Model") then
		local root = inst:FindFirstChild("HumanoidRootPart") or inst:FindFirstChildWhichIsA("BasePart", true)
		if root then
			return root.CFrame + Vector3.new(0, 3.5, 0)
		end
		local ok, cf = pcall(function() return inst:GetPivot() end)
		if ok and cf then
			return cf + Vector3.new(0, 3.5, 0)
		end
	end
	return nil
end

local function ScanAllGameNPCs()
	table.clear(NPC_NAMES)
	table.clear(NPC_OBJECT_MAP)
	table.clear(NPC_FALLBACK_MAP)

	local seen = {}

	local function AddNPCEntry(displayName, inst, fallbackCF)
		if not displayName or displayName == "" or seen[displayName] then
			return
		end
		seen[displayName] = true
		table.insert(NPC_NAMES, displayName)
		if inst then
			NPC_OBJECT_MAP[displayName] = inst
		end
		if fallbackCF then
			NPC_FALLBACK_MAP[displayName] = fallbackCF
		end
	end

	local worldFolder = workspace:FindFirstChild("world")
	local npcsFolder = worldFolder and worldFolder:FindFirstChild("npcs")
	if npcsFolder then
		for _, desc in ipairs(npcsFolder:GetDescendants()) do
			if desc:IsA("Model") and not Players:GetPlayerFromCharacter(desc) then
				local hasPart = desc:FindFirstChild("HumanoidRootPart") or desc:FindFirstChildWhichIsA("BasePart", true)
				if hasPart then
					local label = desc.Name
					if seen[label] and desc.Parent and desc.Parent ~= npcsFolder then
						label = desc.Name .. " (" .. desc.Parent.Name .. ")"
					end
					AddNPCEntry(label, desc, nil)
				end
			end
		end
	end

	for _, item in ipairs(FALLBACK_NPCS) do
		AddNPCEntry(item.Name, nil, item.CFrame)
	end

	table.sort(NPC_NAMES, function(a, b)
		return tostring(a):lower() < tostring(b):lower()
	end)
end

ScanAllGameNPCs()

local Window = Library:CreateWindow({
	Title = "Synex Hub",
	Footer = "by tyfezer",
	NotifySide = "Right",
	ShowCustomCursor = false,
})

local Tabs = {
	Main = Window:AddTab("Tab Main", "fish"),
	Movement = Window:AddTab("Tab Movement", "footprints"),
	Teleport = Window:AddTab("Tab Teleport", "map-pin"),
	Misc = Window:AddTab("Tab Misc", "layers"),
	About = Window:AddTab("About", "info"),
	Settings = Window:AddTab("Tab Settings", "settings"),
}

local MainLeft = Tabs.Main:AddLeftGroupbox("Fishing Controls")
local MainRight = Tabs.Main:AddRightGroupbox("Zone Auto Farm & Items")

local UI_FONT = Enum.Font.GothamMedium
local StyleConnection = nil

local function StyleHubUI()
	task.defer(function()
		local pg = LocalPlayer:FindFirstChild("PlayerGui")
		local obs = pg and pg:FindFirstChild("Obsidian")
		if not obs then return end

		for _, obj in ipairs(obs:GetDescendants()) do
			if obj:IsA("UIStroke") then
				obj.Transparency = 0.88
			elseif obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
				pcall(function()
					obj.Font = UI_FONT
				end)
			end
		end

		if not StyleConnection then
			StyleConnection = obs.DescendantAdded:Connect(function(desc)
				if desc:IsA("TextLabel") or desc:IsA("TextButton") or desc:IsA("TextBox") then
					pcall(function()
						desc.Font = UI_FONT
					end)
				elseif desc:IsA("UIStroke") then
					desc.Transparency = 0.88
				end
			end)
		end
	end)
end

-- ==========================================
-- MAIN TAB
-- ==========================================
MainLeft:AddToggle("AutoCast", {
	Text = "Auto Cast",
	Default = false,
	Tooltip = "Fires the cast remote automatically whenever not fishing"
})

MainLeft:AddToggle("AutoShake", {
	Text = "Auto Shake",
	Default = false,
	Tooltip = "Virtual button clicker inside shakeui without disturbing your UI"
})

MainLeft:AddToggle("AutoReel", {
	Text = "Auto Reel",
	Default = false,
	Tooltip = "Starts countdown as soon as minigame opens and fires RE/Reel/Finish"
})

MainLeft:AddToggle("AutoEquipRod", {
	Text = "Auto Equip Rod",
	Default = false,
	Tooltip = "Quickly equips your fishing rod when not fishing"
})

MainLeft:AddToggle("WalkOnWater", {
	Text = "Walk On Water",
	Default = false,
	Tooltip = "Creates a solid water platform while pausing collision during active casting/reeling"
})

MainLeft:AddToggle("AutoSell", {
	Text = "Auto Sell",
	Default = false,
	Tooltip = "Automatically fires SellAll every 15s when not reeling"
})

MainLeft:AddButton({
	Text = "Sell All",
	Func = function()
		local npcsFolder = workspace:FindFirstChild("world")
			and workspace.world:FindFirstChild("npcs")
			and workspace.world.npcs:FindFirstChild("Merchants")
		local marc = npcsFolder and npcsFolder:FindFirstChild("Marc Merchant") or nil
		local sellEvent = ReplicatedStorage:FindFirstChild("events")
			and ReplicatedStorage.events:FindFirstChild("SellAll")

		if sellEvent then
			local idleAnim = marc and marc:FindFirstChild("description") and marc.description:FindFirstChild("idle")
			local ok, res = pcall(function()
				return sellEvent:InvokeServer({
					attr = {
						NpcType = "Merchant",
						UID = "merchant_moosewood"
					},
					uid = "merchant_moosewood",
					idle = idleAnim,
					tags = { "NewNpc" },
					voice = 12,
					npc = marc
				})
			end)
			if ok and res ~= false then
				Library:Notify("Inventory sold!", 2)
				return
			end
		end
		Library:Notify("Unable to sell right now.", 2)
	end
})

local CastInProgress = false
local ActiveReelGuiRef = nil
local ReelOpenedAt = nil
local ReelFinishSentForCurrentGui = false
local FishingStateStartTime = nil
local ForcedUnlockState = false

local DefaultJumpPower = nil

local function ResetFishingCycleFlags()
	CastInProgress = false
	FishingStateStartTime = nil
	ForcedUnlockState = false
	ActiveReelGuiRef = nil
	ReelOpenedAt = nil
	ReelFinishSentForCurrentGui = false
end

LocalPlayer.CharacterAdded:Connect(function(char)
	DefaultJumpPower = nil
	ResetFishingCycleFlags()
	task.defer(function()
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum and not DefaultJumpPower then
			DefaultJumpPower = hum.JumpPower
		end
	end)
end)

local function GetZoneCFrame(zoneName)
	if not zoneName then return nil end
	return CustomZoneSpots[zoneName] or FISHING_ZONE_MAP[zoneName]
end

local function IsCrateTool(tool)
	if not (tool and tool:IsA("Tool")) then return false end
	local n = tool.Name:lower()
	for _, kw in ipairs(CRATE_KEYWORDS) do
		if n:find(kw, 1, true) then
			return true
		end
	end
	return false
end

local function EquipFishingRodIfNeeded()
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not (char and hum) then
		return nil
	end

	local equipped = char:FindFirstChildOfClass("Tool")
	if equipped and (equipped.Name:lower():find("rod") or equipped.Name:lower():find("vara")) then
		return equipped
	end

	local backpack = LocalPlayer:FindFirstChild("Backpack")
	if backpack then
		for _, item in ipairs(backpack:GetChildren()) do
			if item:IsA("Tool") and (item.Name:lower():find("rod") or item.Name:lower():find("vara")) then
				pcall(function()
					hum:EquipTool(item)
				end)
				break
			end
		end
	end

	local elapsed = 0
	while elapsed < 0.25 do
		equipped = char:FindFirstChildOfClass("Tool")
		if equipped and (equipped.Name:lower():find("rod") or equipped.Name:lower():find("vara")) then
			return equipped
		end
		elapsed += task.wait(0.03)
	end

	return char:FindFirstChildOfClass("Tool")
end

local function EquipSelectedBait()
	local baitName = Options.SelectedBait and Options.SelectedBait.Value
	if not baitName or baitName == "" then return end

	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local backpack = LocalPlayer:FindFirstChild("Backpack")
	if not (char and hum and backpack) then return end

	local currentBait = LocalPlayer:GetAttribute("Bait")
		or (LocalPlayer:FindFirstChild("playerstats") and LocalPlayer.playerstats:FindFirstChild("bait") and LocalPlayer.playerstats.bait.Value)
	if currentBait and tostring(currentBait):lower() == baitName:lower() then
		return
	end

	local baitRemote = Net:FindFirstChild("RE/Bait/Equip")
		or Net:FindFirstChild("RF/Bait/Equip")
		or (ReplicatedStorage:FindFirstChild("events") and ReplicatedStorage.events:FindFirstChild("equipbait"))
	if baitRemote then
		pcall(function()
			if baitRemote:IsA("RemoteEvent") then
				baitRemote:FireServer(baitName)
			elseif baitRemote:IsA("RemoteFunction") then
				baitRemote:InvokeServer(baitName)
			end
		end)
	end

	local targetLower = baitName:lower()
	for _, item in ipairs(backpack:GetChildren()) do
		if item:IsA("Tool") and item.Name:lower():find(targetLower, 1, true) then
			pcall(function()
				hum:EquipTool(item)
				task.wait(0.04)
				item:Activate()
			end)
			break
		end
	end
end

-- ==========================================
-- SHORE GROUND NEAR WATER & DIRECT TARGET HELPERS
-- ==========================================
local function FindShoreGroundNearWater(pos, maxRadius)
	local bestWater = nil
	local bestDist = maxRadius or 110

	for _, desc in ipairs(workspace:GetDescendants()) do
		if desc:IsA("BasePart") and desc.Size.X >= 4 and desc.Size.Z >= 4 then
			local n = desc.Name:lower()
			if n:find("water") or n:find("ocean") or n:find("pond") or n:find("lake") or n:find("fish") then
				local d = (desc.Position - pos).Magnitude
				if d <= bestDist then
					bestDist = d
					bestWater = desc
				end
			end
		end
	end

	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	local excludeList = {}
	if LocalPlayer.Character then
		table.insert(excludeList, LocalPlayer.Character)
	end
	rayParams.FilterDescendantsInstances = excludeList

	if bestWater then
		local topY = bestWater.Position.Y + (bestWater.Size.Y * 0.5)
		local awayFromWater = Vector3.new(pos.X - bestWater.Position.X, 0, pos.Z - bestWater.Position.Z)
		if awayFromWater.Magnitude < 0.1 then
			awayFromWater = Vector3.new(0, 0, -1)
		else
			awayFromWater = awayFromWater.Unit
		end

		for stepDist = 6, 26, 4 do
			local candidateXZ = Vector3.new(
				bestWater.Position.X + awayFromWater.X * stepDist,
				topY + 25,
				bestWater.Position.Z + awayFromWater.Z * stepDist
			)
			local hit = workspace:Raycast(candidateXZ, Vector3.new(0, -60, 0), rayParams)
			if hit and hit.Instance then
				local hitName = hit.Instance.Name:lower()
				local isWaterPart = hitName:find("water") or hitName:find("ocean") or hitName:find("pond") or hitName:find("lake")
				if not isWaterPart and hit.Instance.CanCollide then
					local standPos = hit.Position + Vector3.new(0, 3.0, 0)
					return CFrame.lookAt(standPos, Vector3.new(bestWater.Position.X, topY + 1.0, bestWater.Position.Z))
				end
			end
		end
	end

	local groundHit = workspace:Raycast(Vector3.new(pos.X, pos.Y + 20, pos.Z), Vector3.new(0, -50, 0), rayParams)
	if groundHit and groundHit.Instance and groundHit.Instance.CanCollide then
		local hName = groundHit.Instance.Name:lower()
		if not (hName:find("water") or hName:find("ocean")) then
			return CFrame.new(groundHit.Position + Vector3.new(0, 3.0, 0))
		end
	end

	return nil
end

local function ClampSafePosition(pos)
	if pos.Y < -14000 or pos.Y > 6000 then
		return Vector3.new(math.clamp(pos.X, -25000, 25000), 140, math.clamp(pos.Z, -25000, 25000))
	end
	return pos
end

local function TeleportNearWater(cf, keepExactOrientation)
	local char = LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not (root and cf) then
		return false
	end

	local safePos = ClampSafePosition(cf.Position)
	local shoreCF = FindShoreGroundNearWater(safePos, 110)
	local finalCF = shoreCF or (keepExactOrientation and CFrame.lookAt(safePos + Vector3.new(0, 2.5, 0), safePos + Vector3.new(0, 2.5, 0) + cf.LookVector) or CFrame.new(safePos + Vector3.new(0, 2.5, 0)))

	pcall(function()
		root.Anchored = false
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
		root.CFrame = finalCF
	end)
	return true
end

local function TeleportDirectlyOnto(cf)
	local char = LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not (root and cf) then
		return false
	end

	local safePos = ClampSafePosition(cf.Position + Vector3.new(0, 3.2, 0))
	pcall(function()
		root.Anchored = false
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
		root.CFrame = CFrame.new(safePos)
	end)
	return true
end

local function FindWorldObjectCFrameByName(queryName)
	if not queryName or queryName == "" then return nil end
	local clean = queryName:gsub("%s*%[.-%]%s*", ""):gsub("%s*%(.-%)%s*", ""):lower()
	if clean == "" then return nil end

	for _, desc in ipairs(workspace:GetDescendants()) do
		local n = desc.Name:lower()
		if n == clean or n:find(clean, 1, true) then
			if desc:IsA("BasePart") then
				return desc.CFrame + Vector3.new(0, 3.2, 0)
			elseif desc:IsA("Model") then
				local root = desc:FindFirstChild("HumanoidRootPart") or desc:FindFirstChildWhichIsA("BasePart", true)
				if root then
					return root.CFrame + Vector3.new(0, 3.2, 0)
				end
				local ok, cf = pcall(function() return desc:GetPivot() end)
				if ok and cf then
					return cf + Vector3.new(0, 3.2, 0)
				end
			end
		end
	end
	return nil
end

local defaultZoneIndex = 1

MainRight:AddToggle("AutoFarmZoneAnchor", {
	Text = "Auto Farm Zone (Anchor)",
	Default = false,
	Tooltip = "Teleports to shore ground near water, equips rod quickly, then runs Cast -> Shake -> Auto Reel"
})

MainRight:AddDropdown("SelectedFishingZone", {
	Values = FISHING_ZONE_NAMES,
	Default = defaultZoneIndex,
	Multi = false,
	Text = "Fishing Zone",
	Tooltip = "Select the island/zone to farm"
})

MainRight:AddButton({
	Text = "TP to Water Spot",
	Func = function()
		local zoneName = Options.SelectedFishingZone and Options.SelectedFishingZone.Value
		local cf = GetZoneCFrame(zoneName)
		if cf and TeleportNearWater(cf, true) then
			EquipFishingRodIfNeeded()
			Library:Notify("Moved near water at " .. tostring(zoneName) .. "!", 2)
		else
			Library:Notify("Could not move to zone.", 3)
		end
	end
})

MainRight:AddButton({
	Text = "Save Current Water Spot",
	Func = function()
		local zoneName = Options.SelectedFishingZone and Options.SelectedFishingZone.Value
		local char = LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if zoneName and root then
			CustomZoneSpots[zoneName] = root.CFrame
			Library:Notify("Saved spot for " .. tostring(zoneName) .. "!", 2)
		else
			Library:Notify("Character or zone not found.", 3)
		end
	end
})

MainRight:AddButton({
	Text = "Reset Zone Spot",
	Func = function()
		local zoneName = Options.SelectedFishingZone and Options.SelectedFishingZone.Value
		if zoneName and CustomZoneSpots[zoneName] then
			CustomZoneSpots[zoneName] = nil
			Library:Notify("Reset spot for " .. tostring(zoneName) .. "!", 2)
		else
			Library:Notify("Already using default spot.", 2)
		end
	end
})

MainRight:AddToggle("AutoEquipBait", {
	Text = "Auto Equip Bait",
	Default = false,
	Tooltip = "Automatically equips the selected bait from your inventory"
})

MainRight:AddDropdown("SelectedBait", {
	Values = BAIT_LIST,
	Default = 1,
	Multi = false,
	Text = "Select Bait",
	Tooltip = "Choose which bait to auto equip"
})

MainRight:AddToggle("AutoOpenCrate", {
	Text = "Auto Open Crate",
	Default = false,
	Tooltip = "Automatically equips and opens crates/geodes in your inventory"
})

if Toggles.AutoFarmZoneAnchor and Toggles.AutoFarmZoneAnchor.OnChanged then
	Toggles.AutoFarmZoneAnchor:OnChanged(function(val)
		if val then
			local zoneName = Options.SelectedFishingZone and Options.SelectedFishingZone.Value
			local cf = GetZoneCFrame(zoneName)
			if cf then
				TeleportNearWater(cf, true)
			end
			EquipFishingRodIfNeeded()
			Library:Notify("Smart Farm active: " .. tostring(zoneName or "Zone"), 2)
		else
			local char = LocalPlayer.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if root and root.Anchored then
				pcall(function() root.Anchored = false end)
			end
		end
	end)
end

if Options.SelectedFishingZone and Options.SelectedFishingZone.OnChanged then
	Options.SelectedFishingZone:OnChanged(function(val)
		if Toggles.AutoFarmZoneAnchor and Toggles.AutoFarmZoneAnchor.Value and val then
			local cf = GetZoneCFrame(val)
			if cf then
				TeleportNearWater(cf, true)
			end
			EquipFishingRodIfNeeded()
		end
	end)
end

local function IsFishing()
	if ForcedUnlockState then
		return false
	end

	local pg = LocalPlayer:FindFirstChild("PlayerGui")
	if pg then
		for _, gui in ipairs(pg:GetChildren()) do
			if gui:IsA("ScreenGui") and gui.Enabled then
				local n = gui.Name:lower()
				if n:find("shake") or n:find("reel") then
					return true
				end
			end
		end
	end

	local char = LocalPlayer.Character
	local tool = char and char:FindFirstChildOfClass("Tool")
	if tool and tool:FindFirstChild("values") and tool.values:FindFirstChild("casted") then
		return tool.values.casted.Value
	end
	return false
end

local function IsInsideShakeGui(obj)
	local pg = LocalPlayer:FindFirstChild("PlayerGui")
	if not (obj and pg) then return false end
	if obj:IsDescendantOf(pg:FindFirstChild("Obsidian") or Instance.new("Folder")) then
		return false
	end
	local gui = obj:FindFirstAncestorOfClass("ScreenGui")
	return gui ~= nil and gui.Enabled and gui.Name:lower():find("shake") ~= nil
end

local function GetActiveSafezone()
	local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
	if not playerGui then return nil end

	for _, gui in ipairs(playerGui:GetChildren()) do
		if gui:IsA("ScreenGui") and gui.Enabled and gui.Name ~= "Obsidian" then
			if gui.Name:lower():find("shake") then
				local found = gui:FindFirstChild(TemplateSafezone.Name, true)
				if found then
					return found
				end
				return gui
			end
		end
	end
	return nil
end

local function IsShakeTarget(obj)
	if not IsInsideShakeGui(obj) then
		return false
	end
	if not (obj:IsA("GuiButton") or obj:IsA("ImageLabel")) then
		return false
	end
	if not obj.Visible or obj.AbsoluteSize.X <= 4 or obj.AbsoluteSize.Y <= 4 then
		return false
	end

	local pg = LocalPlayer:FindFirstChild("PlayerGui")
	local parent = obj.Parent
	while parent and parent ~= pg do
		if parent:IsA("GuiObject") and not parent.Visible then
			return false
		end
		parent = parent.Parent
	end

	return true
end

local function ClickShakeTargetVirtually(obj)
	if not IsShakeTarget(obj) then
		return false
	end

	local firedSignal = false
	if type(getconnections) == "function" then
		pcall(function()
			if obj:IsA("GuiButton") then
				for _, conn in ipairs(getconnections(obj.Activated)) do
					conn:Fire()
					firedSignal = true
				end
				for _, conn in ipairs(getconnections(obj.MouseButton1Click)) do
					conn:Fire()
					firedSignal = true
				end
				for _, conn in ipairs(getconnections(obj.MouseButton1Down)) do
					conn:Fire()
					firedSignal = true
				end
			end
		end)
	end

	if firedSignal then
		return true
	end

	if VirtualInputManager then
		local centerX = obj.AbsolutePosition.X + (obj.AbsoluteSize.X * 0.5)
		local centerY = obj.AbsolutePosition.Y + (obj.AbsoluteSize.Y * 0.5)
		pcall(function()
			VirtualInputManager:SendMouseButtonEvent(centerX, centerY, 0, true, game, 1)
			VirtualInputManager:SendMouseButtonEvent(centerX, centerY, 0, false, game, 1)
		end)
		return true
	end

	return false
end

local function GetActiveReel()
	local pg = LocalPlayer:FindFirstChild("PlayerGui")
	if not pg then return nil end

	for _, gui in ipairs(pg:GetChildren()) do
		if gui:IsA("ScreenGui") and gui.Enabled and gui.Name ~= "Obsidian" and gui.Name:lower():find("reel") then
			return gui
		end
	end
	return nil
end

local function ForceHideReel(reelGui)
	pcall(function()
		if reelGui and reelGui.Parent then
			if reelGui:IsA("ScreenGui") then
				reelGui.Enabled = false
			elseif reelGui:IsA("GuiObject") then
				reelGui.Visible = false
			end
		end
	end)
end

local function SendReelFinishPayload()
	local ok = pcall(function()
		ReelFinishEvent:FireServer({
			e = 100.23564590141177,
			p = false,
			l = {},
			d = {
				SlashCount = 0
			}
		})
	end)
	if not ok then
		pcall(function()
			ReelFinishEvent:FireServer(100, false, {}, { SlashCount = 0 })
		end)
	end
end

local function FireReelFinishOnce(reelGui)
	if ReelFinishSentForCurrentGui then
		return
	end
	ReelFinishSentForCurrentGui = true

	SendReelFinishPayload()

	task.delay(0.12, function()
		if reelGui and reelGui.Parent and reelGui.Enabled then
			SendReelFinishPayload()
		end
	end)

	task.delay(REEL_CONFIG.HideReelAfterFinishDelay, function()
		if reelGui and reelGui.Parent and reelGui.Enabled then
			ForceHideReel(reelGui)
		end
		ForcedUnlockState = true
		ResetFishingCycleFlags()
		task.delay(0.15, function()
			ForcedUnlockState = false
		end)
	end)
end

local function IsSmartFarmActive()
	return Toggles.AutoFarmZoneAnchor and Toggles.AutoFarmZoneAnchor.Value
end

local function TryCastRodOnce()
	if CastInProgress then
		return false
	end

	ForcedUnlockState = false
	CastInProgress = true
	FishingStateStartTime = os.clock()

	task.spawn(function()
		local ok = pcall(function()
			CastRemote:InvokeServer(unpackFn({ 100, true }))
		end)
		if not ok then
			pcall(function()
				CastRemote:InvokeServer(100, true)
			end)
		end
		task.wait(0.25)
		CastInProgress = false
	end)
	return true
end

local function TryShakeOnce()
	local safezone = GetActiveSafezone()
	if not safezone then
		return false
	end
	local clickedAny = false
	for _, desc in ipairs(safezone:GetDescendants()) do
		if IsShakeTarget(desc) then
			if ClickShakeTargetVirtually(desc) then
				clickedAny = true
			end
		end
	end
	return clickedAny
end

-- Instant shake listener: triggers virtual click inside shakeui as soon as a shake button spawns
task.defer(function()
	local pg = LocalPlayer:WaitForChild("PlayerGui", 10)
	if not pg then return end
	pg.DescendantAdded:Connect(function(desc)
		local shakeEnabled = (Toggles.AutoShake and Toggles.AutoShake.Value) or IsSmartFarmActive()
		if not shakeEnabled then return end
		if IsInsideShakeGui(desc) then
			if IsShakeTarget(desc) then
				ClickShakeTargetVirtually(desc)
			end
			task.defer(function()
				if desc and desc.Parent and IsShakeTarget(desc) then
					ClickShakeTargetVirtually(desc)
				end
			end)
		end
	end)
end)

local function GetMarcMerchant()
	local npcsFolder = workspace:FindFirstChild("world")
		and workspace.world:FindFirstChild("npcs")
		and workspace.world.npcs:FindFirstChild("Merchants")
	return npcsFolder and npcsFolder:FindFirstChild("Marc Merchant") or nil
end

local function SellAllItems()
	local marc = GetMarcMerchant()
	local sellEvent = ReplicatedStorage:FindFirstChild("events")
		and ReplicatedStorage.events:FindFirstChild("SellAll")

	if not sellEvent then
		return false
	end

	local idleAnim = marc and marc:FindFirstChild("description") and marc.description:FindFirstChild("idle")

	local ok, res = pcall(function()
		return sellEvent:InvokeServer({
			attr = {
				NpcType = "Merchant",
				UID = "merchant_moosewood"
			},
			uid = "merchant_moosewood",
			idle = idleAnim,
			tags = { "NewNpc" },
			voice = 12,
			npc = marc
		})
	end)

	return ok and res ~= false
end

-- ==========================================
-- MOVEMENT TAB
-- ==========================================
local MoveLeft = Tabs.Movement:AddLeftGroupbox("Flight & Speed")
local MoveRight = Tabs.Movement:AddRightGroupbox("Jump, Floor & Collision")

MoveLeft:AddToggle("CFlyToggle", {
	Text = "CFly",
	Default = false,
	Tooltip = "Camera-based CFrame flight (PC & Mobile)"
})

MoveLeft:AddSlider("CFlySpeed", {
	Text = "CFly Speed",
	Default = 50,
	Min = 10,
	Max = 180,
	Rounding = 0,
	Tooltip = "Flight speed for CFly"
})

MoveLeft:AddToggle("TPWalkToggle", {
	Text = "TPWalk",
	Default = false,
	Tooltip = "Moves in short CFrame steps along your movement direction"
})

MoveLeft:AddSlider("TPWalkSpeed", {
	Text = "TPWalk Speed",
	Default = 35,
	Min = 5,
	Max = 120,
	Rounding = 0,
	Tooltip = "TPWalk step intensity"
})

MoveRight:AddToggle("InfJump", {
	Text = "Inf Jump",
	Default = false,
	Tooltip = "Allows jumping infinitely in mid-air"
})

local function RestoreDefaultJumpPower()
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		pcall(function()
			hum.JumpPower = DefaultJumpPower or 50
		end)
	end
end

MoveRight:AddToggle("JumpPowerToggle", {
	Text = "Jump Power",
	Default = false,
	Tooltip = "Applies custom jump power to your character",
	Callback = function(val)
		if not val then
			RestoreDefaultJumpPower()
		end
	end
})

MoveRight:AddSlider("JumpPowerValue", {
	Text = "Jump Power Value",
	Default = 65,
	Min = 25,
	Max = 200,
	Rounding = 0,
	Tooltip = "Custom JumpPower value"
})

local FloorPart = nil
local FloorOffsetY = -3.5

local function RemoveFloor()
	if FloorPart and FloorPart.Parent then
		pcall(function()
			FloorPart:Destroy()
		end)
	end
	FloorPart = nil
	FloorOffsetY = -3.5
end

local function UpdateFloor(active, dt)
	if not active then
		RemoveFloor()
		return
	end
	if not FloorPart or not FloorPart.Parent then
		local part = Instance.new("Part")
		part.Name = "SynexHubFloor"
		part.Size = Vector3.new(12, 1, 12)
		part.Anchored = true
		part.CanCollide = true
		part.Transparency = 0.65
		part.Material = Enum.Material.SmoothPlastic
		part.Parent = workspace
		FloorPart = part
		FloorOffsetY = -3.5
	end

	local stepDelta = REEL_CONFIG.FloorVerticalSpeed * (dt or 0.016)
	local goUp = UserInputService:IsKeyDown(Enum.KeyCode.Space)
	local goDown = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)

	if goUp and not goDown then
		FloorOffsetY += stepDelta
	elseif goDown and not goUp then
		FloorOffsetY -= stepDelta
	end

	local char = LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if root and FloorPart then
		if goUp then
			pcall(function()
				root.CFrame = root.CFrame + Vector3.new(0, stepDelta * 0.85, 0)
			end)
		elseif goDown then
			pcall(function()
				root.CFrame = root.CFrame - Vector3.new(0, stepDelta * 0.85, 0)
			end)
		end
		FloorPart.CFrame = CFrame.new(root.Position.X, root.Position.Y + FloorOffsetY, root.Position.Z)
	end
end

local WaterPart = nil
local function UpdateWalkOnWater(active)
	if not active then
		if WaterPart and WaterPart.Parent then
			pcall(function() WaterPart:Destroy() end)
		end
		WaterPart = nil
		return
	end

	local char = LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end

	if not WaterPart or not WaterPart.Parent then
		local part = Instance.new("Part")
		part.Name = "SynexHubWaterWalk"
		part.Size = Vector3.new(18, 1, 18)
		part.Anchored = true
		part.CanCollide = true
		part.Transparency = 1
		part.Parent = workspace
		WaterPart = part
	end

	local pauseForFishing = IsFishing() or CastInProgress or (GetActiveReel() ~= nil)
	WaterPart.CanCollide = not pauseForFishing
	WaterPart.CFrame = CFrame.new(root.Position.X, 126.5, root.Position.Z)
end

MoveRight:AddToggle("FloorUnderFeet", {
	Text = "Floor Under Feet",
	Default = false,
	Tooltip = "Keeps a platform under your feet (Space = Up, Ctrl = Down)",
	Callback = function(Value)
		UpdateFloor(Value, 0.016)
	end
})

MoveRight:AddToggle("NoClipToggle", {
	Text = "NoClip",
	Default = false,
	Tooltip = "Disables character collisions to pass through obstacles cleanly"
})

-- ==========================================
-- TELEPORT TAB
-- ==========================================
local TpLeft = Tabs.Teleport:AddLeftGroupbox("Islands & Items")
local TpRight = Tabs.Teleport:AddRightGroupbox("Rods & NPCs")

TpLeft:AddDropdown("SelectedAllIslandTP", {
	Values = ALL_ISLAND_NAMES,
	Default = 1,
	Multi = false,
	Text = "All Islands & Spots",
	Tooltip = "Teleports onto solid ground near the water edge of the selected island"
})

TpLeft:AddButton({
	Text = "TP Ilha",
	Func = function()
		local locName = Options.SelectedAllIslandTP and Options.SelectedAllIslandTP.Value
		local cf = locName and ALL_ISLAND_MAP[locName]
		if cf and TeleportNearWater(cf, false) then
			Library:Notify("Teleported near water at " .. tostring(locName), 2)
		else
			Library:Notify("Could not teleport to location.", 2)
		end
	end
})

TpLeft:AddDropdown("SelectedItemTP", {
	Values = ITEM_NAMES,
	Default = 1,
	Multi = false,
	Text = "Items",
	Tooltip = "Teleports directly onto the selected item"
})

TpLeft:AddButton({
	Text = "TP Item",
	Func = function()
		local itemName = Options.SelectedItemTP and Options.SelectedItemTP.Value
		local worldCF = FindWorldObjectCFrameByName(itemName)
		local cf = worldCF or (itemName and ITEM_MAP[itemName])
		if cf and TeleportDirectlyOnto(cf) then
			Library:Notify("Teleported onto item: " .. tostring(itemName), 2)
		else
			Library:Notify("Could not teleport to item.", 2)
		end
	end
})

TpRight:AddDropdown("SelectedRodTP", {
	Values = ROD_NAMES,
	Default = 1,
	Multi = false,
	Text = "Teleport Rods",
	Tooltip = "Teleports directly onto the selected rod"
})

TpRight:AddButton({
	Text = "TP Rod",
	Func = function()
		local rodName = Options.SelectedRodTP and Options.SelectedRodTP.Value
		local info = rodName and ROD_INFO_MAP[rodName]
		local worldCF = FindWorldObjectCFrameByName(rodName)
		local cf = worldCF or (rodName and ROD_MAP[rodName])
		if cf and TeleportDirectlyOnto(cf) then
			local extra = info and (" (" .. info .. ")") or ""
			Library:Notify("TP Rod: " .. tostring(rodName) .. extra, 3)
		else
			Library:Notify("Could not teleport to rod.", 2)
		end
	end
})

TpRight:AddDropdown("SelectedNPCTP", {
	Values = NPC_NAMES,
	Default = 1,
	Multi = false,
	Text = "TP NPCs",
	Tooltip = "Teleports directly onto the selected NPC"
})

TpRight:AddButton({
	Text = "TP NPC",
	Func = function()
		local npcName = Options.SelectedNPCTP and Options.SelectedNPCTP.Value
		if not npcName then
			Library:Notify("Select an NPC first.", 2)
			return
		end

		local npcObj = NPC_OBJECT_MAP[npcName]
		local cf = (npcObj and npcObj.Parent and GetModelPrimaryCFrame(npcObj))
			or FindWorldObjectCFrameByName(npcName)
			or NPC_FALLBACK_MAP[npcName]

		if cf and TeleportDirectlyOnto(cf) then
			Library:Notify("Teleported onto NPC: " .. tostring(npcName), 2)
		else
			Library:Notify("NPC not currently loaded in workspace.", 2)
		end
	end
})

TpRight:AddButton({
	Text = "Refresh NPCs",
	Func = function()
		ScanAllGameNPCs()
		if Options.SelectedNPCTP and Options.SelectedNPCTP.SetValues then
			Options.SelectedNPCTP:SetValues(NPC_NAMES)
			if #NPC_NAMES > 0 then
				Options.SelectedNPCTP:SetValue(NPC_NAMES[1])
			end
		end
		Library:Notify("NPC list updated (" .. tostring(#NPC_NAMES) .. " NPCs)!", 2)
	end
})

-- ==========================================
-- UI TOGGLE SAVE / LOAD SYSTEM
-- ==========================================
local CONFIG_FILE = "SynexHub/ui_toggles.json"

local function SaveUIToggles()
	if type(writefile) ~= "function" then
		return false
	end
	local data = {}
	for name, toggle in pairs(Toggles) do
		if toggle and type(toggle.Value) == "boolean" then
			data[name] = toggle.Value
		end
	end
	local ok = pcall(function()
		if type(isfolder) == "function" and type(makefolder) == "function" then
			if not isfolder("SynexHub") then
				makefolder("SynexHub")
			end
		end
		writefile(CONFIG_FILE, HttpService:JSONEncode(data))
	end)
	return ok
end

-- ==========================================
-- MISC TAB
-- ==========================================
local MiscBox = Tabs.Misc:AddLeftGroupbox("Utilities & Config")

MiscBox:AddToggle("SaveConfigToggle", {
	Text = "Save Config",
	Default = true,
	Tooltip = "Automatically saves UI toggle states so they restore next time"
})

MiscBox:AddToggle("AutoExecuteSynex", {
	Text = "Auto Execute",
	Default = false,
	Tooltip = "Saves Synex Hub loader to executor autoexec when enabled"
})

MiscBox:AddToggle("AntiAFK", {
	Text = "Anti AFK",
	Default = true,
	Tooltip = "Prevents idle disconnection from the server"
})

-- ==========================================
-- ABOUT TAB (PT-BR LEFT / EN RIGHT)
-- ==========================================
local AboutLeft = Tabs.About:AddLeftGroupbox("Sobre (Português - BR)")
local AboutRight = Tabs.About:AddRightGroupbox("About (English - EN)")

AboutLeft:AddLabel("Script: Synex Hub", true)
AboutLeft:AddLabel("Desenvolvedor: tyfezer", true)
AboutLeft:AddLabel("Versão: Alpha (1ª Versão)", true)
AboutLeft:AddLabel("Este script está na versão Alpha — é a primeira versão e vários bugs ainda estão sendo corrigidos.", true)
AboutLeft:AddLabel("Fique ligado: ainda vai ter muitas atualizações, melhorias e novidades!", true)

AboutRight:AddLabel("Script: Synex Hub", true)
AboutRight:AddLabel("Developer: tyfezer", true)
AboutRight:AddLabel("Version: Alpha (1st Version)", true)
AboutRight:AddLabel("This script is in Alpha — it is the first version and bugs are still being fixed.", true)
AboutRight:AddLabel("Stay tuned: there will be plenty more updates, fixes, and new features!", true)

-- ==========================================
-- LOOPS & SYSTEMS
-- ==========================================
local lastNoClipSweep = 0

local function RunShakeTick()
	local shakeEnabled = (Toggles.AutoShake and Toggles.AutoShake.Value) or IsSmartFarmActive()
	if not shakeEnabled then
		return
	end
	TryShakeOnce()
end

RunService.RenderStepped:Connect(function()
	RunShakeTick()
end)

RunService.Heartbeat:Connect(function(dt)
	RunShakeTick()

	local char = LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local cam = workspace.CurrentCamera

	if root and root.Anchored and not (Toggles.FloorUnderFeet and Toggles.FloorUnderFeet.Value) then
		pcall(function() root.Anchored = false end)
	end

	if IsSmartFarmActive() and root then
		local zoneName = Options.SelectedFishingZone and Options.SelectedFishingZone.Value
		local targetCF = GetZoneCFrame(zoneName)
		if targetCF and not GetActiveReel() then
			if (root.Position - targetCF.Position).Magnitude > REEL_CONFIG.AnchorMaxDrift then
				TeleportNearWater(targetCF, true)
			end
		end
	end

	if Toggles.FloorUnderFeet and Toggles.FloorUnderFeet.Value then
		UpdateFloor(true, dt)
	elseif FloorPart then
		RemoveFloor()
	end

	UpdateWalkOnWater(Toggles.WalkOnWater and Toggles.WalkOnWater.Value)

	local now = os.clock()

	if not (char and root and hum) then
		return
	end

	if DefaultJumpPower == nil then
		DefaultJumpPower = hum.JumpPower
	end

	if Toggles.NoClipToggle and Toggles.NoClipToggle.Value then
		if (now - lastNoClipSweep) >= 0.1 then
			lastNoClipSweep = now
			for _, part in ipairs(char:GetDescendants()) do
				if part:IsA("BasePart") then
					part.CanCollide = false
				end
			end
		end
	end

	if Toggles.JumpPowerToggle and Toggles.JumpPowerToggle.Value then
		local jpVal = (Options.JumpPowerValue and Options.JumpPowerValue.Value) or 65
		pcall(function()
			hum.UseJumpPower = true
			hum.JumpPower = jpVal
		end)
	elseif hum.JumpPower ~= (DefaultJumpPower or 50) then
		pcall(function()
			hum.UseJumpPower = true
			hum.JumpPower = DefaultJumpPower or 50
		end)
	end

	if Toggles.TPWalkToggle and Toggles.TPWalkToggle.Value and hum.MoveDirection.Magnitude > 0.05 then
		local tpSpeed = (Options.TPWalkSpeed and Options.TPWalkSpeed.Value) or 35
		local step = hum.MoveDirection.Unit * (tpSpeed * 0.035) * math.clamp(dt * 60, 0.5, 2)
		pcall(function()
			root.CFrame = root.CFrame + step
		end)
	end

	if Toggles.CFlyToggle and Toggles.CFlyToggle.Value and cam then
		local cSpeed = (Options.CFlySpeed and Options.CFlySpeed.Value) or 50
		local moveVec = Vector3.zero
		local moving = hum.MoveDirection.Magnitude > 0.05

		if moving then
			local look = cam.CFrame.LookVector
			local right = cam.CFrame.RightVector
			local flatLook = Vector3.new(look.X, 0, look.Z)
			if flatLook.Magnitude > 0.001 then
				flatLook = flatLook.Unit
			end
			local flatRight = Vector3.new(right.X, 0, right.Z)
			if flatRight.Magnitude > 0.001 then
				flatRight = flatRight.Unit
			end

			local forwardAmt = hum.MoveDirection:Dot(flatLook)
			local rightAmt = hum.MoveDirection:Dot(flatRight)
			moveVec += (flatLook * forwardAmt) + (flatRight * rightAmt)

			if UserInputService.TouchEnabled or math.abs(look.Y) > 0.12 then
				moveVec += Vector3.new(0, look.Y * forwardAmt, 0)
			end
		end

		if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveVec += cam.CFrame.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveVec -= cam.CFrame.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveVec += cam.CFrame.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveVec -= cam.CFrame.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveVec += Vector3.new(0, 1, 0) end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then moveVec -= Vector3.new(0, 1, 0) end

		pcall(function()
			root.AssemblyLinearVelocity = Vector3.zero
			if moveVec.Magnitude > 0.01 then
				root.CFrame = root.CFrame + (moveVec.Unit * cSpeed * dt)
			end
		end)
	end
end)

UserInputService.JumpRequest:Connect(function()
	if Toggles.InfJump and Toggles.InfJump.Value then
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then
			pcall(function()
				hum:ChangeState(Enum.HumanoidStateType.Jumping)
			end)
		end
	end
end)

task.spawn(function()
	while task.wait(3) do
		if Toggles.SaveConfigToggle and Toggles.SaveConfigToggle.Value then
			SaveUIToggles()
		end
	end
end)

task.spawn(function()
	while task.wait(REEL_CONFIG.AutoBaitCooldown) do
		if Toggles.AutoEquipBait and Toggles.AutoEquipBait.Value and not IsFishing() then
			EquipSelectedBait()
		end
	end
end)

task.spawn(function()
	while task.wait(REEL_CONFIG.AutoCrateCooldown) do
		if Toggles.AutoOpenCrate and Toggles.AutoOpenCrate.Value and not IsFishing() and not GetActiveReel() then
			local char = LocalPlayer.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local backpack = LocalPlayer:FindFirstChild("Backpack")
			if char and hum and backpack then
				local equipped = char:FindFirstChildOfClass("Tool")
				if IsCrateTool(equipped) then
					pcall(function()
						equipped:Activate()
					end)
				else
					for _, item in ipairs(backpack:GetChildren()) do
						if IsCrateTool(item) then
							pcall(function()
								hum:EquipTool(item)
								item:Activate()
							end)
							break
						end
					end
				end
			end
		end
	end
end)

task.spawn(function()
	while task.wait(REEL_CONFIG.AutoEquipCooldown) do
		local openingCrate = Toggles.AutoOpenCrate and Toggles.AutoOpenCrate.Value
		local backpack = LocalPlayer:FindFirstChild("Backpack")
		local hasCrate = false
		if openingCrate and backpack then
			for _, item in ipairs(backpack:GetChildren()) do
				if IsCrateTool(item) then
					hasCrate = true
					break
				end
			end
		end

		local needEquip = ((Toggles.AutoEquipRod and Toggles.AutoEquipRod.Value) or IsSmartFarmActive()) and not hasCrate
		if needEquip and not IsFishing() then
			local char = LocalPlayer.Character
			local equipped = char and char:FindFirstChildOfClass("Tool")
			if char and (not equipped or not (equipped.Name:lower():find("rod") or equipped.Name:lower():find("vara"))) then
				EquipFishingRodIfNeeded()
			end
		end
	end
end)

task.spawn(function()
	while task.wait(0.25) do
		local activeFishing = IsFishing() or CastInProgress
		if activeFishing then
			if not FishingStateStartTime then
				FishingStateStartTime = os.clock()
			elseif (os.clock() - FishingStateStartTime) >= REEL_CONFIG.MaxStuckFishingTime then
				ForcedUnlockState = true
				ResetFishingCycleFlags()
				task.delay(0.25, function()
					ForcedUnlockState = false
				end)
			end
		else
			FishingStateStartTime = nil
		end
	end
end)

local AutoExecSaved = false
task.spawn(function()
	while task.wait(0.5) do
		if Toggles.AutoExecuteSynex and Toggles.AutoExecuteSynex.Value and not AutoExecSaved then
			local wrote = false
			if type(writefile) == "function" then
				local loaderCode = [[
if not game:IsLoaded() then game.Loaded:Wait() end
print("Synex Hub Auto Execute active")
]]
				local ok = pcall(function()
					if isfolder and not isfolder("autoexec") then
						makefolder("autoexec")
					end
					writefile("autoexec/SynexHub.lua", loaderCode)
				end)
				wrote = ok
			end
			if type(queue_on_teleport) == "function" then
				pcall(function()
					queue_on_teleport([[
if not game:IsLoaded() then game.Loaded:Wait() end
print("Synex Hub Auto Execute active")
]])
				end)
				wrote = true
			end
			AutoExecSaved = true
			Library:Notify(wrote and "Auto Execute enabled!" or "Executor does not support file writing.", 3)
		elseif Toggles.AutoExecuteSynex and not Toggles.AutoExecuteSynex.Value then
			AutoExecSaved = false
		end
	end
end)

LocalPlayer.Idled:Connect(function()
	if Toggles.AntiAFK and Toggles.AntiAFK.Value then
		pcall(function()
			if VirtualInputManager then
				VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.RightBracket, false, game)
				task.wait(0.05)
				VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.RightBracket, false, game)
			end
		end)
	end
end)

task.spawn(function()
	while true do
		task.wait(REEL_CONFIG.AutoCastDelay)

		local castEnabled = (Toggles.AutoCast and Toggles.AutoCast.Value) or IsSmartFarmActive()
		if castEnabled and not CastInProgress and not IsFishing() then
			if Toggles.AutoEquipBait and Toggles.AutoEquipBait.Value then
				EquipSelectedBait()
			end
			if IsSmartFarmActive() or (Toggles.AutoEquipRod and Toggles.AutoEquipRod.Value) then
				EquipFishingRodIfNeeded()
			end
			TryCastRodOnce()
		end
	end
end)

task.spawn(function()
	while RunService.Heartbeat:Wait() do
		local smartActive = IsSmartFarmActive()
		local reelEnabled = (Toggles.AutoReel and Toggles.AutoReel.Value) or smartActive
		if reelEnabled then
			local reelGui = GetActiveReel()
			if reelGui then
				if ActiveReelGuiRef ~= reelGui then
					ActiveReelGuiRef = reelGui
					ReelOpenedAt = os.clock()
					ReelFinishSentForCurrentGui = false
				end

				local totalDelay = smartActive and REEL_CONFIG.SmartFarmAutoReelDelay or REEL_CONFIG.AutoReelDelay

				if ReelOpenedAt and not ReelFinishSentForCurrentGui and (os.clock() - ReelOpenedAt) >= totalDelay then
					if reelGui.Parent and reelGui.Enabled then
						FireReelFinishOnce(reelGui)
					end
				end
			else
				if ActiveReelGuiRef ~= nil then
					ResetFishingCycleFlags()
				end
			end
		else
			ActiveReelGuiRef = nil
			ReelOpenedAt = nil
			ReelFinishSentForCurrentGui = false
		end
	end
end)

task.spawn(function()
	local lastSell = 0
	while task.wait(1) do
		if Toggles.AutoSell and Toggles.AutoSell.Value then
			local now = os.clock()
			if (now - lastSell) >= REEL_CONFIG.AutoSellInterval and not GetActiveReel() then
				lastSell = now
				SellAllItems()
			end
		end
	end
end)

-- ==========================================
-- THEME LIST + JESTER DEFAULT & SETTINGS
-- ==========================================
ThemeManager:SetLibrary(Library)
SaveManager:SetLibrary(Library)

SaveManager:IgnoreThemeSettings()
SaveManager:SetIgnoreIndexes({ "MenuKeybind" })

ThemeManager:SetFolder("SynexHub")
SaveManager:SetFolder("SynexHub/configs")

local CustomThemes = {
	["Jester"] = {
		BackgroundColor = Color3.fromRGB(16, 12, 24),
		MainColor = Color3.fromRGB(25, 19, 38),
		AccentColor = Color3.fromRGB(192, 68, 255),
		OutlineColor = Color3.fromRGB(58, 40, 82),
		FontColor = Color3.fromRGB(246, 242, 255),
	},
	["Synex Dark"] = {
		BackgroundColor = Color3.fromRGB(14, 15, 19),
		MainColor = Color3.fromRGB(20, 22, 28),
		AccentColor = Color3.fromRGB(138, 92, 246),
		OutlineColor = Color3.fromRGB(36, 39, 48),
		FontColor = Color3.fromRGB(242, 244, 248),
	},
	["Panda Contrast"] = {
		BackgroundColor = Color3.fromRGB(12, 12, 12),
		MainColor = Color3.fromRGB(22, 22, 22),
		AccentColor = Color3.fromRGB(245, 245, 245),
		OutlineColor = Color3.fromRGB(45, 45, 45),
		FontColor = Color3.fromRGB(250, 250, 250),
	},
	["Crimson Night"] = {
		BackgroundColor = Color3.fromRGB(16, 12, 14),
		MainColor = Color3.fromRGB(25, 18, 21),
		AccentColor = Color3.fromRGB(225, 55, 85),
		OutlineColor = Color3.fromRGB(52, 32, 38),
		FontColor = Color3.fromRGB(245, 240, 242),
	},
	["Oceanic Blue"] = {
		BackgroundColor = Color3.fromRGB(11, 17, 24),
		MainColor = Color3.fromRGB(17, 26, 36),
		AccentColor = Color3.fromRGB(56, 189, 248),
		OutlineColor = Color3.fromRGB(30, 48, 66),
		FontColor = Color3.fromRGB(238, 246, 252),
	},
}

local ThemeNames = { "Jester", "Synex Dark", "Panda Contrast", "Crimson Night", "Oceanic Blue" }

local function ApplySynexTheme(themeName)
	local palette = CustomThemes[themeName]
	if not palette then return end
	pcall(function()
		Library.BackgroundColor = palette.BackgroundColor
		Library.MainColor = palette.MainColor
		Library.AccentColor = palette.AccentColor
		Library.OutlineColor = palette.OutlineColor
		Library.FontColor = palette.FontColor
		if type(Library.UpdateColors) == "function" then
			Library:UpdateColors()
		end
	end)
end

SaveManager:BuildConfigSection(Tabs.Settings)
ThemeManager:ApplyToTab(Tabs.Settings)

local MenuGroup = Tabs.Settings:AddLeftGroupbox("Menu & Themes")
MenuGroup:AddDropdown("SynexThemeList", {
	Values = ThemeNames,
	Default = 1,
	Multi = false,
	Text = "Theme List",
	Tooltip = "Choose a preset theme for Synex Hub",
	Callback = function(val)
		ApplySynexTheme(val)
	end
})

MenuGroup:AddLabel("Menu Keybind"):AddKeyPicker("MenuKeybind", {
	Default = "RightShift",
	NoUI = true,
	Text = "Menu keybind"
})

Library.ToggleKeybind = Options.MenuKeybind

ApplySynexTheme("Jester")
StyleHubUI()
Library:Notify("Synex Hub loaded!", 3)

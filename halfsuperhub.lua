local PlaceId = 73547227876007

if game.PlaceId ~= PlaceId then
	if type(getgenv) == "function" then
		local env = getgenv()
		if type(env.__HPHubStop) == "function" then
			pcall(env.__HPHubStop)
			env.__HPHubStop = nil
		end
	end
	warn(("[Half Super] Wrong game. This hub only runs on PlaceId %d (current: %d)."):format(PlaceId, game.PlaceId))
	return
end

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService        = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local UserInputService  = game:GetService("UserInputService")
local Camera            = workspace.CurrentCamera

local LocalPlayer = Players.LocalPlayer

local repo         = "https://raw.githubusercontent.com/deividcomsono/Obsidian/main/"
local Library      = loadstring(game:HttpGet(repo .. "Library.lua"))()
local SaveManager  = loadstring(game:HttpGet(repo .. "addons/SaveManager.lua"))()
local ThemeManager = loadstring(game:HttpGet(repo .. "addons/ThemeManager.lua"))()
local Toggles      = Library.Toggles
local Options      = Library.Options

Library.ForceCheckbox = true
SaveManager:SetLibrary(Library)
ThemeManager:SetLibrary(Library)
SaveManager:SetFolder("HalfSuperHub/Configs")
ThemeManager:SetFolder("HalfSuperHub/Themes")

local env = (type(getgenv) == "function" and getgenv()) or _G

if type(env.__HPHubStop) == "function" then
	pcall(env.__HPHubStop)
end

local HalfPunch  = ReplicatedStorage:WaitForChild("HalfPunch")
local Config     = require(HalfPunch:WaitForChild("Config"))
local Controller = require(HalfPunch:WaitForChild("Controller"))
local RagdollRig = require(HalfPunch:WaitForChild("RagdollRig"))

local setro       = setreadonly or (make_writeable and function(t, ro)
	if ro then if make_readonly then make_readonly(t) end
	else make_writeable(t) end
end)
local isFrozen    = table.isfrozen or function() return false end
local getUpvalues = (debug and debug.getupvalues) or (type(getupvalues) == "function" and getupvalues)
local setUpvalue  = (debug and debug.setupvalue)  or (type(setupvalue)  == "function" and setupvalue)

local function makeWritable(tbl)
	if type(tbl) ~= "table" then return false end
	if isFrozen(tbl) and setro then pcall(setro, tbl, false) end
	return not isFrozen(tbl)
end

local function deepClone(tbl, seen)
	if type(tbl) ~= "table" then return tbl end
	seen = seen or {}
	if seen[tbl] then return seen[tbl] end
	local copy = {}
	seen[tbl] = copy
	for k, v in pairs(tbl) do copy[k] = deepClone(v, seen) end
	return copy
end

local function swapCfgUpvalues(origCfg, newCfg)
	if newCfg == origCfg or not getUpvalues or not setUpvalue then return end
	local visited = {}
	local function swapFn(fn)
		if type(fn) ~= "function" or visited[fn] then return end
		visited[fn] = true
		local ok, ups = pcall(getUpvalues, fn)
		if not ok or type(ups) ~= "table" then return end
		for i, v in pairs(ups) do

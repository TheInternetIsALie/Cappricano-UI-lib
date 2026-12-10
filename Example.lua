local URL = "https://raw.githubusercontent.com/TheInternetIsALie/Cappricano-UI-lib/main/Lib.lua"
local Mod = loadstring(game:HttpGet(URL))()

local Players = game:GetService("Players")
local plr = Players.LocalPlayer

-- Core objects the library reads from the DEX app
local Main = {
	DisplayOrders = {SideWindow = 8, Window = 10, Menu = 100000, Core = 101000},
}

-- Theme: any missing color falls back to a neutral gray instead of erroring
local Theme = setmetatable({}, {__index = function() return Color3.fromRGB(60, 60, 60) end})
Theme.Text = Color3.new(1, 1, 1)
local Settings = {Theme = Theme, Window = {Transparency = 0, Scale = 1}}

Mod.InitDeps({
	Main = Main,
	Apps = {},
	Settings = Settings,
	API = {Classes = {}, Enums = {}},
	RMD = {Classes = {}, Enums = {}, PropertyOrders = {}},
	env = getfenv and getfenv() or _G,
	service = setmetatable({}, {__index = function(t, k)
		local s = game:GetService(k)
		t[k] = s
		return s
	end}),
	plr = plr,
	create = function(data)
		local insts = {}
		for _, v in pairs(data) do insts[v[1]] = Instance.new(v[2]) end
		for _, v in pairs(data) do
			for prop, val in pairs(v[3]) do
				if type(val) == "table" then
					insts[v[1]][prop] = insts[val[1]]
				else
					insts[v[1]][prop] = val
				end
			end
		end
		return insts[1]
	end,
	createSimple = function(class, props)
		local inst = Instance.new(class)
		for k, v in pairs(props) do inst[k] = v end
		return inst
	end,
})

local Lib = Mod.Main()
Lib.Window.Init()

-- Example window
local win = Lib.Window.new()
win:SetTitle("Example")
win:Resize(300, 200)

local label = Lib.Label.new()
label.Text = "Clicks: 0"
label.Size = UDim2.new(1, -20, 0, 24)
label.Position = UDim2.fromOffset(10, 10)
win:Add(label, "Label")

local button = Lib.Button.new()
button.Text = "Click me"
button.Size = UDim2.new(1, -20, 0, 30)
button.Position = UDim2.fromOffset(10, 50)
win:Add(button, "Button")

local clicks = 0
button.OnClick:Connect(function()
	clicks += 1
	label.Text = "Clicks: " .. clicks
end)

win:Show()

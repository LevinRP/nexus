--// NEXUS HUB - Purple UI Framework
--// Safe GUI template for your own game

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

--// CONFIG SAVE SYSTEM
local CONFIG_FILE = "NexusHub_Config.json"
local Config = {
	SpeedBoost = false,
	SpeedValue = 20,
	SpinBot = false,
	SpinSpeed = 5,
	JumpPower = 50,
}

--// Load Config
pcall(function()
	if isfile and isfile(CONFIG_FILE) then
		Config = HttpService:JSONDecode(readfile(CONFIG_FILE))
	end
end)

local function SaveConfig()
	if writefile then
		writefile(CONFIG_FILE, HttpService:JSONEncode(Config))
	end
end

--// UI Creation
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "NexusHub"
ScreenGui.Parent = playerGui

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 500, 0, 350)
Main.Position = UDim2.new(0.5, -250, 0.5, -175)
Main.BackgroundColor3 = Color3.fromRGB(35, 0, 60)
Main.BorderSizePixel = 0
Main.Parent = ScreenGui
Main.Active = true
Main.Draggable = true

local UICorner = Instance.new("UICorner", Main)
UICorner.CornerRadius = UDim.new(0, 15)

--// Title
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 40)
Title.Text = "Nexus Hub"
Title.TextColor3 = Color3.fromRGB(200, 150, 255)
Title.BackgroundTransparency = 1
Title.TextScaled = true
Title.Parent = Main

--// Minimize Button
local Minimize = Instance.new("TextButton")
Minimize.Size = UDim2.new(0, 30, 0, 30)
Minimize.Position = UDim2.new(1, -35, 0, 5)
Minimize.Text = "-"
Minimize.BackgroundColor3 = Color3.fromRGB(80, 0, 120)
Minimize.TextColor3 = Color3.new(1,1,1)
Minimize.Parent = Main

local minimized = false
Minimize.MouseButton1Click:Connect(function()
	minimized = not minimized
	if minimized then
		TweenService:Create(Main, TweenInfo.new(0.3), {
			Size = UDim2.new(0, 200, 0, 50)
		}):Play()
	else
		TweenService:Create(Main, TweenInfo.new(0.3), {
			Size = UDim2.new(0, 500, 0, 350)
		}):Play()
	end
end)

--// Utility: Create Toggle
local function CreateToggle(text, default, callback, posY)
	local Toggle = Instance.new("TextButton")
	Toggle.Size = UDim2.new(0, 200, 0, 40)
	Toggle.Position = UDim2.new(0, 20, 0, posY)
	Toggle.BackgroundColor3 = Color3.fromRGB(70, 0, 120)
	Toggle.TextColor3 = Color3.new(1,1,1)
	Toggle.Text = text .. ": " .. (default and "ON" or "OFF")
	Toggle.Parent = Main
	
	local state = default
	
	Toggle.MouseButton1Click:Connect(function()
		state = not state
		Toggle.Text = text .. ": " .. (state and "ON" or "OFF")
		callback(state)
		SaveConfig()
	end)
end

--// Utility: Create Slider
local function CreateSlider(text, min, max, value, callback, posY)
	local Slider = Instance.new("TextLabel")
	Slider.Size = UDim2.new(0, 200, 0, 40)
	Slider.Position = UDim2.new(0, 250, 0, posY)
	Slider.BackgroundColor3 = Color3.fromRGB(60, 0, 100)
	Slider.TextColor3 = Color3.new(1,1,1)
	Slider.Text = text .. ": " .. value
	Slider.Parent = Main
	
	Slider.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			value += 5
			if value > max then value = min end
			Slider.Text = text .. ": " .. value
			callback(value)
			SaveConfig()
		end
	end)
end

--// CHARACTER LOGIC
local function GetHumanoid()
	local char = player.Character or player.CharacterAdded:Wait()
	return char:WaitForChild("Humanoid")
end

--// SPEED BOOST
CreateToggle("Speed Boost", Config.SpeedBoost, function(state)
	Config.SpeedBoost = state
	local humanoid = GetHumanoid()
	if state then
		humanoid.WalkSpeed = Config.SpeedValue
	else
		humanoid.WalkSpeed = 16
	end
end, 60)

CreateSlider("Speed", 16, 100, Config.SpeedValue, function(val)
	Config.SpeedValue = val
	if Config.SpeedBoost then
		GetHumanoid().WalkSpeed = val
	end
end, 60)

--// SPINBOT (Visual Only for Your Game)
CreateToggle("Spin", Config.SpinBot, function(state)
	Config.SpinBot = state
end, 120)

CreateSlider("Spin Speed", 1, 20, Config.SpinSpeed, function(val)
	Config.SpinSpeed = val
end, 120)

--// SPIN LOOP
game:GetService("RunService").RenderStepped:Connect(function()
	if Config.SpinBot then
		local char = player.Character
		if char and char:FindFirstChild("HumanoidRootPart") then
			char.HumanoidRootPart.CFrame *= CFrame.Angles(0, math.rad(Config.SpinSpeed), 0)
		end
	end
end)

--// JUMP POWER
CreateSlider("Jump Power", 50, 150, Config.JumpPower, function(val)
	Config.JumpPower = val
	GetHumanoid().JumpPower = val
end, 180)

--// KEYBINDS
UserInputService.InputBegan:Connect(function(input, gp)
	if gp then return end
	
	if input.KeyCode == Enum.KeyCode.LeftShift then
		Config.SpeedBoost = not Config.SpeedBoost
		GetHumanoid().WalkSpeed = Config.SpeedBoost and Config.SpeedValue or 16
	end
	
	if input.KeyCode == Enum.KeyCode.R then
		Config.SpinBot = not Config.SpinBot
	end
end)
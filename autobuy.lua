local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local INTERVAL = 0.8

local enabled = false
local running = false

-- 既存UIがあれば消して重複防止
local parentGui = (gethui and gethui()) or game:GetService("CoreGui")
pcall(function()
	local old = parentGui:FindFirstChild("HundredChooseToggleUI")
	if old then old:Destroy() end
end)

local gui = Instance.new("ScreenGui")
gui.Name = "HundredChooseToggleUI"
gui.ResetOnSpawn = false
gui.Parent = parentGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 176, 0, 76)
frame.Position = UDim2.new(0, 20, 0, 210)
frame.BackgroundColor3 = Color3.fromRGB(28, 28, 32)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = gui

local frameCorner = Instance.new("UICorner")
frameCorner.CornerRadius = UDim.new(0, 10)
frameCorner.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -12, 0, 24)
title.Position = UDim2.new(0, 6, 0, 4)
title.BackgroundTransparency = 1
title.Text = "Hundred Choose (0.8s)"
title.TextColor3 = Color3.fromRGB(235, 235, 240)
title.TextSize = 13
title.Font = Enum.Font.GothamBold
title.Parent = frame

local btn = Instance.new("TextButton")
btn.Size = UDim2.new(1, -16, 0, 34)
btn.Position = UDim2.new(0, 8, 0, 33)
btn.BackgroundColor3 = Color3.fromRGB(180, 60, 60)
btn.Text = "OFF"
btn.TextColor3 = Color3.new(1, 1, 1)
btn.TextSize = 15
btn.Font = Enum.Font.GothamBold
btn.AutoButtonColor = true
btn.Parent = frame

local btnCorner = Instance.new("UICorner")
btnCorner.CornerRadius = UDim.new(0, 8)
btnCorner.Parent = btn

local function runLoop()
	if running then return end
	running = true
	task.spawn(function()
		while enabled do
			local remotes = ReplicatedStorage:FindFirstChild("Remotes")
			local hundred = remotes and remotes:FindFirstChild("HundredRequest")

			if hundred and hundred:IsA("RemoteFunction") then
				local ok, res = pcall(function()
					return hundred:InvokeServer("choose", 1)
				end)
				print(string.format("[Hundred] ok=%s res=%s", tostring(ok), tostring(res)))
			else
				warn("[Hundred] HundredRequest が見つからないよ")
			end

			local elapsed = 0
			while enabled and elapsed < INTERVAL do
				elapsed += task.wait(0.1)
			end
		end
		running = false
	end)
end

btn.MouseButton1Click:Connect(function()
	enabled = not enabled
	if enabled then
		btn.Text = "ON"
		btn.BackgroundColor3 = Color3.fromRGB(55, 170, 90)
		runLoop()
	else
		btn.Text = "OFF"
		btn.BackgroundColor3 = Color3.fromRGB(180, 60, 60)
	end
end)

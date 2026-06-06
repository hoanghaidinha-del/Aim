-- =======================================================
-- SCRIPT V28: TRIGGER AIM + FOV LOCKED
-- =======================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- [1] VÒNG FOV
local FOV_RADIUS = 200
local FovCircle = Drawing.new("Circle")
FovCircle.Radius = FOV_RADIUS
FovCircle.Color = Color3.new(1, 1, 1)
FovCircle.Thickness = 1
FovCircle.Filled = false
FovCircle.Visible = false

-- [2] GIAO DIỆN (Bền vững)
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
if PlayerGui:FindFirstChild("UltimateAim") then PlayerGui.UltimateAim:Destroy() end

local ScreenGui = Instance.new("ScreenGui", PlayerGui)
ScreenGui.Name = "UltimateAim"; ScreenGui.ResetOnSpawn = false 

local Main = Instance.new("Frame", ScreenGui)
Main.Size = UDim2.new(0, 160, 0, 50); Main.Position = UDim2.new(0, 20, 0, 20)
Main.BackgroundColor3 = Color3.fromRGB(25, 25, 25); Main.Active = true; Main.Draggable = true
Instance.new("UICorner", Main)

local AimBtn = Instance.new("TextButton", Main)
AimBtn.Size = UDim2.new(1, 0, 1, 0); AimBtn.Text = "TRIGGER AIM: OFF"
AimBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 45); AimBtn.TextColor3 = Color3.new(1,1,1)
Instance.new("UICorner", AimBtn)

local AimEnabled = false
AimBtn.MouseButton1Click:Connect(function()
    AimEnabled = not AimEnabled
    FovCircle.Visible = AimEnabled
    AimBtn.Text = AimEnabled and "TRIGGER AIM: ON" or "TRIGGER AIM: OFF"
end)

-- [3] LOGIC TRIGGER (Chỉ aim khi bắn)
local IsFiring = false
UserInputService.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then IsFiring = true end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then IsFiring = false end
end)

RunService.RenderStepped:Connect(function()
    FovCircle.Position = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
    
    if AimEnabled and IsFiring then
        local closest, shortest = nil, FOV_RADIUS -- CHỈ AIM TRONG BÁN KÍNH FOV
        for _, plr in pairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("Head") and plr.Character:FindFirstChild("Humanoid") and plr.Character.Humanoid.Health > 0 then
                local pos, onScreen = Camera:WorldToViewportPoint(plr.Character.Head.Position)
                local dist = (Vector2.new(pos.X, pos.Y) - Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)).Magnitude
                
                -- Chỉ chọn người gần nhất và ĐANG Ở TRONG VÒNG
                if onScreen and dist < shortest then
                    closest = plr.Character.Head
                    shortest = dist
                end
            end
        end

        if closest then
            -- Smoothing Lerp
            Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, closest.Position), 0.2)
        end
    end
end)

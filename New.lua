-- TSUM Beta Phantom Menu v8 - Simple & Reliable Mobile
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer
local camera = Workspace.CurrentCamera

-- Настройки
local ESP_ENABLED = false
local SHOW_NAMES = true
local SHOW_RARITY = true
local MAX_DISTANCE = 10000

local RARITY_FILTER = { Common = true, Rare = true, Epic = true, Legendary = true }

local ESP_COLORS = {
    Common = Color3.fromRGB(255, 255, 255),
    Rare = Color3.fromRGB(0, 255, 0),
    Epic = Color3.fromRGB(0, 0, 255),
    Legendary = Color3.fromRGB(255, 0, 255)
}

local espDrawings = {}

local function getRarityAndName(item)
    local name = item.Name or "Unknown"
    local lower = string.lower(name)
    if lower:find("legendary") or lower:find("leg") then return "Legendary", name
    elseif lower:find("epic") then return "Epic", name
    elseif lower:find("rare") then return "Rare", name
    else return "Common", name end
end

local function createESP(item)
    if espDrawings[item] then return end
    local text = Drawing.new("Text")
    text.Size = 16
    text.Center = true
    text.Outline = true
    text.OutlineColor = Color3.new(0,0,0)
    text.Visible = false
    espDrawings[item] = text
end

local function updateESP()
    if not ESP_ENABLED then
        for _, v in pairs(espDrawings) do v.Visible = false end
        return
    end

    for _, item in ipairs(Workspace:GetDescendants()) do
        if (item:IsA("Model") or item:IsA("Part")) and not item:FindFirstChild("Humanoid") then
            local root = item:FindFirstChildWhichIsA("BasePart") or item.PrimaryPart
            if root and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                local dist = (root.Position - player.Character.HumanoidRootPart.Position).Magnitude
                if dist < MAX_DISTANCE then
                    local rarity, itemName = getRarityAndName(item)
                    if not RARITY_FILTER[rarity] then continue end

                    createESP(item)
                    local draw = espDrawings[item]
                    local color = ESP_COLORS[rarity] or Color3.new(1,1,1)

                    local screenPos, onScreen = camera:WorldToViewportPoint(root.Position + Vector3.new(0, 2, 0))
                    if onScreen then
                        draw.Position = Vector2.new(screenPos.X, screenPos.Y)
                        draw.Text = (SHOW_RARITY and rarity .. " | " or "") .. itemName
                        draw.Color = color
                        draw.Visible = SHOW_NAMES
                    else
                        draw.Visible = false
                    end
                end
            end
        end
    end
end

-- ==================== ПРОСТОЕ МЕНЮ v8 ====================
local menuGui = nil
local buttons = {}

local function createMenu()
    if menuGui then menuGui:Destroy() end
    
    menuGui = Instance.new("ScreenGui")
    menuGui.ResetOnSpawn = false
    menuGui.IgnoreGuiInset = true
    menuGui.DisplayOrder = 999999
    menuGui.Parent = player:WaitForChild("PlayerGui")

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 250, 0, 380)
    frame.Position = UDim2.new(0.5, -125, 0.5, -190)
    frame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    frame.BackgroundTransparency = 0.3
    frame.BorderSizePixel = 0
    frame.Parent = menuGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = frame

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 40)
    title.BackgroundTransparency = 1
    title.Text = "TSUM Phantom Menu"
    title.TextColor3 = Color3.new(1,1,1)
    title.TextScaled = true
    title.Parent = frame

    local function addButton(text, yPos, callback)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0.9, 0, 0, 40)
        btn.Position = UDim2.new(0.05, 0, 0, yPos)
        btn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
        btn.BackgroundTransparency = 0.2
        btn.Text = text
        btn.TextColor3 = Color3.new(1,1,1)
        btn.TextScaled = true
        btn.Font = Enum.Font.GothamSemibold
        btn.Parent = frame

        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 6)
        c.Parent = btn

        btn.MouseButton1Click:Connect(callback)
        btn.Activated:Connect(callback)
        return btn
    end

    -- Кнопки
    buttons.espBtn = addButton("ESP: OFF", 50, function()
        ESP_ENABLED = not ESP_ENABLED
        buttons.espBtn.Text = "ESP: " .. (ESP_ENABLED and "ON" or "OFF")
        print("ESP = " .. tostring(ESP_ENABLED))
    end)

    buttons.namesBtn = addButton("Show Names: ON", 100, function()
        SHOW_NAMES = not SHOW_NAMES
        buttons.namesBtn.Text = "Show Names: " .. (SHOW_NAMES and "ON" or "OFF")
        print("Names = " .. tostring(SHOW_NAMES))
    end)

    buttons.rarityBtn = addButton("Show Rarity: ON", 150, function()
        SHOW_RARITY = not SHOW_RARITY
        buttons.rarityBtn.Text = "Show Rarity: " .. (SHOW_RARITY and "ON" or "OFF")
        print("Rarity = " .. tostring(SHOW_RARITY))
    end)

    local y = 200
    for r in pairs(RARITY_FILTER) do
        buttons[r] = addButton(r .. ": ON", y, function()
            RARITY_FILTER[r] = not RARITY_FILTER[r]
            buttons[r].Text = r .. ": " .. (RARITY_FILTER[r] and "ON" or "OFF")
            print(r .. " = " .. tostring(RARITY_FILTER[r]))
        end)
        y = y + 45
    end

    addButton("Close Menu", 340, function()
        menuGui.Enabled = false
    end).BackgroundColor3 = Color3.fromRGB(150, 0, 0)

end

UserInputService.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.KeyCode == Enum.KeyCode.Insert or i.KeyCode == Enum.KeyCode.F then
        if menuGui then menuGui.Enabled = not menuGui.Enabled end
    end
end)

createMenu()
print("TSUM Phantom Menu v8 loaded - Press INSERT or F")
RunService.RenderStepped:Connect(updateESP)

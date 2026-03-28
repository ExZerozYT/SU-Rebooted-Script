-- [[ 1. ระบบเคลียร์สคริปต์เก่า ]] --
local oldGui = game.CoreGui:FindFirstChild("AutoRollWebhookUI")
if oldGui then
    _G.AutoRoll = false
    oldGui:Destroy()
    task.wait(0.5)
end

-- [[ 2. เริ่มต้นสคริปต์ใหม่ ]] --
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "AutoRollWebhookUI"
ScreenGui.Parent = game.CoreGui

local MainFrame = Instance.new("Frame")
local StartBtn = Instance.new("TextButton")
local StatusLabel = Instance.new("TextLabel")
local DropdownBtn = Instance.new("TextButton")
local ScrollFrame = Instance.new("ScrollingFrame")
local UIList = Instance.new("UIListLayout")
local WebhookInput = Instance.new("TextBox")

_G.AutoRoll = false
_G.TargetAttribute = "Godly"

-- UI Setup (ปรับขนาดให้รองรับช่องใส่ Link)
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
MainFrame.Size = UDim2.new(0, 260, 0, 260)
MainFrame.Position = UDim2.new(0.5, -130, 0.5, -130)
MainFrame.Active = true
MainFrame.Draggable = true

StatusLabel.Parent = MainFrame
StatusLabel.Size = UDim2.new(1, 0, 0, 40)
StatusLabel.Text = "S: None | A: None"
StatusLabel.TextColor3 = Color3.new(1, 1, 1)

-- ช่องใส่ Webhook URL
WebhookInput.Parent = MainFrame
WebhookInput.Position = UDim2.new(0.05, 0, 0.18, 0)
WebhookInput.Size = UDim2.new(0.9, 0, 0, 35)
WebhookInput.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
WebhookInput.PlaceholderText = "วาง Discord Webhook ที่นี่..."
WebhookInput.Text = ""
WebhookInput.TextColor3 = Color3.new(1, 1, 1)
WebhookInput.ClearTextOnFocus = false

-- Dropdown Button
DropdownBtn.Parent = MainFrame
DropdownBtn.Position = UDim2.new(0.05, 0, 0.35, 0)
DropdownBtn.Size = UDim2.new(0.9, 0, 0, 35)
DropdownBtn.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
DropdownBtn.Text = "Target: " .. _G.TargetAttribute
DropdownBtn.TextColor3 = Color3.fromRGB(255, 255, 0)

-- Scrolling Frame
ScrollFrame.Parent = MainFrame
ScrollFrame.Position = UDim2.new(0.05, 0, 0.5, 0)
ScrollFrame.Size = UDim2.new(0.9, 0, 0, 0) 
ScrollFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, 450)
ScrollFrame.ZIndex = 5
ScrollFrame.Visible = false

UIList.Parent = ScrollFrame

local attrList = {"Legendary", "Scourge", "Hacker", "Invincible", "Daemon", "Godly", "Lethargic", "Enrage", "Manic", "Powerful", "Sloppy", "Tough", "Strong"}

for _, name in pairs(attrList) do
    local btn = Instance.new("TextButton")
    btn.Parent = ScrollFrame
    btn.Size = UDim2.new(1, 0, 0, 30)
    btn.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    btn.Text = name
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.ZIndex = 6
    btn.MouseButton1Click:Connect(function()
        _G.TargetAttribute = name
        DropdownBtn.Text = "Target: " .. name
        ScrollFrame.Visible = false
        ScrollFrame.Size = UDim2.new(0.9, 0, 0, 0)
    end)
end

DropdownBtn.MouseButton1Click:Connect(function()
    ScrollFrame.Visible = not ScrollFrame.Visible
    ScrollFrame.Size = ScrollFrame.Visible and UDim2.new(0.9, 0, 0, 100) or UDim2.new(0.9, 0, 0, 0)
end)

StartBtn.Parent = MainFrame
StartBtn.Position = UDim2.new(0.1, 0, 0.78, 0)
StartBtn.Size = UDim2.new(0.8, 0, 0, 45)
StartBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
StartBtn.Text = "START AUTO ROLL"
StartBtn.TextColor3 = Color3.new(1, 1, 1)

-- ฟังก์ชันส่ง Webhook
local function sendWebhook(stand, attr)
    local url = WebhookInput.Text
    if url == "" or not url:find("discord.com/api/webhooks") then return end
    
    local data = {
        ["content"] = "@everyone 🎯 **FOUND TARGET!**",
        ["embeds"] = {{
            ["title"] = "Stand Upright: Rebooted",
            ["color"] = 65280,
            ["fields"] = {
                {["name"] = "Stand", ["value"] = stand, ["inline"] = true},
                {["name"] = "Attribute", ["value"] = attr, ["inline"] = true},
                {["name"] = "Player", ["value"] = game.Players.LocalPlayer.Name, ["inline"] = true}
            }
        }}
    }
    
    local jsonData = game:GetService("HttpService"):JSONEncode(data)
    request({
        Url = url,
        Method = "POST",
        Headers = {["Content-Type"] = "application/json"},
        Body = jsonData
    })
end

-- ฟังก์ชันดึงค่าจาก Data
local function getData(name)
    local lp = game.Players.LocalPlayer
    if lp:FindFirstChild("Data") and lp.Data:FindFirstChild(name) then
        return tostring(lp.Data[name].Value)
    end
    return "None"
end

-- ฟังก์ชันใช้ไอเทม
local function forceUse(itemName)
    local lp = game.Players.LocalPlayer
    local char = lp.Character
    local hum = char and char:FindFirstChild("Humanoid")
    local backpack = lp:FindFirstChild("Backpack")
    
    if hum and backpack then
        hum:UnequipTools()
        task.wait(0.3)
        local item = backpack:FindFirstChild(itemName)
        if item then
            item.Parent = char
            task.wait(0.5)
            game:GetService("ReplicatedStorage").Events.UseItem:FireServer()
            game:GetService("VirtualUser"):Button1Down(Vector2.new(0,0))
            task.wait(0.5)
            hum:UnequipTools()
            return true
        end
    end
    return false
end

StartBtn.MouseButton1Click:Connect(function()
    _G.AutoRoll = not _G.AutoRoll
    StartBtn.Text = _G.AutoRoll and "STOP" or "START AUTO ROLL"
    StartBtn.BackgroundColor3 = _G.AutoRoll and Color3.fromRGB(150, 0, 0) or Color3.fromRGB(60, 60, 60)
end)

-- Loop หลัก
task.spawn(function()
    while ScreenGui and ScreenGui.Parent do 
        if _G.AutoRoll then
            local currentStand = getData("Stand")
            local currentAttr = getData("Attri")
            StatusLabel.Text = "S: " .. currentStand .. " | A: " .. currentAttr

            if currentAttr:lower():find(_G.TargetAttribute:lower()) and currentStand ~= "None" then
                StatusLabel.Text = "🎯 SUCCESS: " .. currentAttr
                _G.AutoRoll = false
                StartBtn.Text = "FINISHED"
                StartBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
                sendWebhook(currentStand, currentAttr)
            elseif currentStand == "None" or currentStand == "" then
                forceUse("Stand Arrow")
                task.wait(6.5)
            else
                forceUse("Rokakaka")
                task.wait(3.5)
            end
        end
        task.wait(1)
    end
end)

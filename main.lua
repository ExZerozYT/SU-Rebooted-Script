-- [[ SU: Rebooted - Parallel Hybrid UI by ExZerozYT ]] --

local oldGui = game.CoreGui:FindFirstChild("ExZeroz_Parallel_Final")
if oldGui then _G.AutoRoll = false _G.AutoGrab = false oldGui:Destroy() task.wait(0.5) end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ExZeroz_Parallel_Final"
ScreenGui.Parent = game.CoreGui

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 260, 0, 420)
MainFrame.Position = UDim2.new(0.5, -130, 0.5, -210)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, 0, 0, 45)
StatusLabel.Text = "Status: Parallel Ready"
StatusLabel.TextColor3 = Color3.new(1, 1, 1)
StatusLabel.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
StatusLabel.Font = Enum.Font.SourceSansBold
StatusLabel.TextSize = 16
StatusLabel.Parent = MainFrame

-- [[ 1. WEBHOOK & DROPDOWN (เหมือนเดิมเพื่อให้ใช้งานง่าย) ]] --
local WebhookInput = Instance.new("TextBox")
WebhookInput.Size = UDim2.new(0.9, 0, 0, 35)
WebhookInput.Position = UDim2.new(0.05, 0, 0.12, 0)
WebhookInput.PlaceholderText = "Discord Webhook URL..."
WebhookInput.Text = ""
WebhookInput.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
WebhookInput.TextColor3 = Color3.new(1, 1, 1)
WebhookInput.Parent = MainFrame

local DropdownBtn = Instance.new("TextButton")
DropdownBtn.Size = UDim2.new(0.9, 0, 0, 35)
DropdownBtn.Position = UDim2.new(0.05, 0, 0.22, 0)
DropdownBtn.Text = "Target: Godly"
DropdownBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
DropdownBtn.TextColor3 = Color3.new(1, 1, 0)
DropdownBtn.Parent = MainFrame

local ScrollFrame = Instance.new("ScrollingFrame")
ScrollFrame.Size = UDim2.new(0.9, 0, 0, 0)
ScrollFrame.Position = UDim2.new(0.05, 0, 0.31, 0)
ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, 520)
ScrollFrame.Visible = false
ScrollFrame.ZIndex = 10
ScrollFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
ScrollFrame.Parent = MainFrame

local UIList = Instance.new("UIListLayout")
UIList.Parent = ScrollFrame

_G.TargetAttr = "Godly"
local attrList = {"Godly", "Hacker", "Legendary", "Scourge", "Invincible", "Daemon", "Glass Cannon", "Powerful", "Strong", "Supportive"}

for _, name in pairs(attrList) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 30)
    btn.Text = name
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    btn.ZIndex = 11
    btn.Parent = ScrollFrame
    btn.MouseButton1Click:Connect(function()
        _G.TargetAttr = name
        DropdownBtn.Text = "Target: " .. name
        ScrollFrame.Visible = false
        ScrollFrame.Size = UDim2.new(0.9, 0, 0, 0)
    end)
end

DropdownBtn.MouseButton1Click:Connect(function()
    ScrollFrame.Visible = not ScrollFrame.Visible
    ScrollFrame.Size = ScrollFrame.Visible and UDim2.new(0.9, 0, 0, 150) or UDim2.new(0.9, 0, 0, 0)
end)

-- [[ 2. SEPARATED BUTTONS ]] --
local GrabBtn = Instance.new("TextButton")
GrabBtn.Size = UDim2.new(0.9, 0, 0, 45)
GrabBtn.Position = UDim2.new(0.05, 0, 0.65, 0)
GrabBtn.Text = "AUTO GRAB: OFF"
GrabBtn.BackgroundColor3 = Color3.fromRGB(60, 40, 40)
GrabBtn.TextColor3 = Color3.new(1, 1, 1)
GrabBtn.Font = Enum.Font.SourceSansBold
GrabBtn.Parent = MainFrame

local RollBtn = Instance.new("TextButton")
RollBtn.Size = UDim2.new(0.9, 0, 0, 55)
RollBtn.Position = UDim2.new(0.05, 0, 0.82, 0)
RollBtn.Text = "START AUTO REROLL"
RollBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
RollBtn.TextColor3 = Color3.new(1, 1, 1)
RollBtn.Font = Enum.Font.SourceSansBold
RollBtn.TextSize = 18
RollBtn.Parent = MainFrame

-- [[ 3. LOGIC: PARALLEL AUTO GRAB ]] --
_G.AutoGrab = false
GrabBtn.MouseButton1Click:Connect(function()
    _G.AutoGrab = not _G.AutoGrab
    GrabBtn.Text = _G.AutoGrab and "AUTO GRAB: ON" or "AUTO GRAB: OFF"
    GrabBtn.BackgroundColor3 = _G.AutoGrab and Color3.fromRGB(40, 80, 40) or Color3.fromRGB(60, 40, 40)
end)

task.spawn(function()
    while true do
        if _G.AutoGrab then
            local lp = game.Players.LocalPlayer
            local char = lp.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            
            -- เช็คว่า "ไม่ได้ถือของ" ถึงจะวาร์ปไปเก็บ เพื่อไม่ให้บัคตอน Reroll
            local holdingArrow = char and char:FindFirstChild("Stand Arrow")
            local holdingRoka = char and char:FindFirstChild("Rokakaka")

            if root and not holdingArrow and not holdingRoka then
                for _, obj in pairs(game.Workspace:GetChildren()) do
                    if not _G.AutoGrab then break end
                    if obj.Name == "ItemPromptHolder" then
                        local prompt = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
                        if prompt and prompt.Parent then
                            local oldPos = root.CFrame
                            root.CFrame = prompt.Parent.CFrame
                            task.wait(0.1)
                            fireproximityprompt(prompt)
                            task.wait(0.2)
                            root.CFrame = oldPos
                            task.wait(0.3)
                        end
                    end
                end
            end
        end
        task.wait(0.5)
    end
end)

-- [[ 4. LOGIC: AUTO REROLL (WEBHOOK & FIX) ]] --
_G.AutoRoll = false
RollBtn.MouseButton1Click:Connect(function()
    _G.AutoRoll = not _G.AutoRoll
    RollBtn.Text = _G.AutoRoll and "STOP AUTO REROLL" or "START AUTO REROLL"
    RollBtn.BackgroundColor3 = _G.AutoRoll and Color3.fromRGB(150, 0, 0) or Color3.fromRGB(40, 40, 40)
end)

task.spawn(function()
    while true do
        if _G.AutoRoll then
            local lp = game.Players.LocalPlayer
            local char = lp.Character
            local hum = char and char:FindFirstChild("Humanoid")
            local currentStand = tostring(lp.Data.Stand.Value)
            local currentAttr = tostring(lp.Data.Attri.Value)
            StatusLabel.Text = "S: " .. currentStand .. " | A: " .. currentAttr

            if currentAttr:lower():find(_G.TargetAttr:lower()) and currentStand ~= "None" then
                -- Webhook Notification
                local url = WebhookInput.Text
                if url ~= "" and url:find("discord") then
                    local data = {["content"] = "@everyone Found!", ["embeds"] = {{["title"] = "Reroll Success", ["fields"] = {{["name"] = "Stand", ["value"] = currentStand, ["inline"] = true}, {["name"] = "Attr", ["value"] = currentAttr, ["inline"] = true}}}}}
                    local req = (syn and syn.request) or request
                    if req then req({Url = url, Method = "POST", Headers = {["Content-Type"] = "application/json"}, Body = game:GetService("HttpService"):JSONEncode(data)}) end
                end
                _G.AutoRoll = false
                RollBtn.Text = "FINISHED!"
                break
            end

            local arrow = lp.Backpack:FindFirstChild("Stand Arrow")
            local roka = lp.Backpack:FindFirstChild("Rokakaka")

            if currentStand == "None" or currentStand == "" then
                if arrow then
                    if hum then hum:UnequipTools() end
                    task.wait(0.2)
                    arrow.Parent = char
                    task.wait(0.4)
                    game:GetService("ReplicatedStorage").Events.UseItem:FireServer()
                    game:GetService("VirtualUser"):Button1Down(Vector2.new(0,0))
                    
                    local timeout = 0
                    while char:FindFirstChild("Stand Arrow") and timeout < 10 do task.wait(0.5) timeout = timeout + 1 end
                    task.wait(1)
                end
            else
                if roka then
                    if hum then hum:UnequipTools() end
                    task.wait(0.2)
                    roka.Parent = char
                    task.wait(0.4)
                    game:GetService("ReplicatedStorage").Events.UseItem:FireServer()
                    game:GetService("VirtualUser"):Button1Down(Vector2.new(0,0))
                    
                    local timeout = 0
                    while char:FindFirstChild("Rokakaka") and timeout < 10 do task.wait(0.5) timeout = timeout + 1 end
                    task.wait(1)
                end
            end
        end
        task.wait(0.5)
    end
end)

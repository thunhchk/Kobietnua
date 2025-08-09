-- ⚠ Chỉ dùng trong game bạn tự tạo hoặc Roblox Studio
local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local humanoidRootPart = character:WaitForChild("HumanoidRootPart")
local toolName = "Sword"
local attackDistance = 4
local farm = false
local autoQuest = false
local bossFarm = false
local selectedZone = nil

-- ================== DATA ==================
-- Khu farm thường
local farmZones = {
    {name = "Bandit Area", mobName = "Bandit", spawnPos = Vector3.new(50, 5, 100), questNPC = "Bandit Quest Giver"},
    {name = "Monkey Area", mobName = "Monkey", spawnPos = Vector3.new(500, 5, -200), questNPC = "Monkey Quest Giver"},
    {name = "Pirate Area", mobName = "Pirate", spawnPos = Vector3.new(-300, 5, 700), questNPC = "Pirate Quest Giver"},
}

-- Boss list
local bosses = {
    {name = "Sea Boss", spawnPos = Vector3.new(1000, 5, 200)},
    {name = "Sky Boss", spawnPos = Vector3.new(-500, 5, 900)}
}

-- ================== FUNCTIONS ==================
local function getNearestMob(mobName)
    local nearestMob = nil
    local shortestDistance = math.huge
    for _, mob in pairs(workspace.Enemies:GetChildren()) do
        if mob.Name == mobName and mob:FindFirstChild("Humanoid") and mob.Humanoid.Health > 0 then
            local distance = (mob.HumanoidRootPart.Position - humanoidRootPart.Position).Magnitude
            if distance < shortestDistance then
                shortestDistance = distance
                nearestMob = mob
            end
        end
    end
    return nearestMob
end

local function getNearestBoss()
    for _, boss in ipairs(bosses) do
        local bossMob = workspace.Enemies:FindFirstChild(boss.name)
        if bossMob and bossMob:FindFirstChild("Humanoid") and bossMob.Humanoid.Health > 0 then
            return bossMob
        end
    end
    return nil
end

local function moveToTarget(target)
    humanoidRootPart.CFrame = target.HumanoidRootPart.CFrame * CFrame.new(0, 0, -attackDistance)
end

local function attack()
    local tool = player.Backpack:FindFirstChild(toolName) or character:FindFirstChild(toolName)
    if tool and tool:FindFirstChild("Activate") then
        tool:Activate()
    end
end

local function autoHeal()
    if humanoid.Health < humanoid.MaxHealth * 0.3 then
        humanoid:MoveTo(Vector3.new(0, 5, 0))
        repeat task.wait(1) until humanoid.Health >= humanoid.MaxHealth * 0.9
    end
end

-- Giả lập nhận quest
local function takeQuest(npcName)
    local npc = workspace.NPCs:FindFirstChild(npcName)
    if npc then
        humanoidRootPart.CFrame = npc.HumanoidRootPart.CFrame * CFrame.new(0, 0, -3)
        print("Nhận quest từ:", npcName)
        task.wait(1) -- delay cho hợp lý
    end
end

-- ================== GUI ==================
local screenGui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))

local frame = Instance.new("Frame", screenGui)
frame.Size = UDim2.new(0, 200, 0, 260)
frame.Position = UDim2.new(0, 20, 0, 100)
frame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)

local toggleFarm = Instance.new("TextButton", frame)
toggleFarm.Size = UDim2.new(1, 0, 0, 40)
toggleFarm.Text = "Start Auto Farm"
toggleFarm.BackgroundColor3 = Color3.fromRGB(60, 200, 60)

local toggleQuest = Instance.new("TextButton", frame)
toggleQuest.Size = UDim2.new(1, 0, 0, 40)
toggleQuest.Position = UDim2.new(0, 0, 0, 50)
toggleQuest.Text = "Auto Quest: OFF"
toggleQuest.BackgroundColor3 = Color3.fromRGB(200, 200, 60)

local toggleBoss = Instance.new("TextButton", frame)
toggleBoss.Size = UDim2.new(1, 0, 0, 40)
toggleBoss.Position = UDim2.new(0, 0, 0, 100)
toggleBoss.Text = "Boss Farm: OFF"
toggleBoss.BackgroundColor3 = Color3.fromRGB(200, 60, 200)

local zoneDropdown = Instance.new("TextButton", frame)
zoneDropdown.Size = UDim2.new(1, 0, 0, 40)
zoneDropdown.Position = UDim2.new(0, 0, 0, 150)
zoneDropdown.Text = "Select Zone"
zoneDropdown.BackgroundColor3 = Color3.fromRGB(80, 80, 200)

local zoneListFrame = Instance.new("Frame", frame)
zoneListFrame.Size = UDim2.new(1, 0, 0, 110)
zoneListFrame.Position = UDim2.new(0, 0, 0, 200)
zoneListFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
zoneListFrame.Visible = false

for i, zone in ipairs(farmZones) do
    local btn = Instance.new("TextButton", zoneListFrame)
    btn.Size = UDim2.new(1, 0, 0, 30)
    btn.Position = UDim2.new(0, 0, 0, (i - 1) * 30)
    btn.Text = zone.name
    btn.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
    btn.MouseButton1Click:Connect(function()
        selectedZone = zone
        zoneDropdown.Text = "Zone: " .. zone.name
        zoneListFrame.Visible = false
    end)
end

toggleFarm.MouseButton1Click:Connect(function()
    farm = not farm
    toggleFarm.Text = farm and "Stop Auto Farm" or "Start Auto Farm"
    toggleFarm.BackgroundColor3 = farm and Color3.fromRGB(200, 60, 60) or Color3.fromRGB(60, 200, 60)
end)

toggleQuest.MouseButton1Click:Connect(function()
    autoQuest = not autoQuest
    toggleQuest.Text = "Auto Quest: " .. (autoQuest and "ON" or "OFF")
end)

toggleBoss.MouseButton1Click:Connect(function()
    bossFarm = not bossFarm
    toggleBoss.Text = "Boss Farm: " .. (bossFarm and "ON" or "OFF")
end)

zoneDropdown.MouseButton1Click:Connect(function()
    zoneListFrame.Visible = not zoneListFrame.Visible
end)

-- ================== MAIN LOOP ==================
task.spawn(function()
    while true do
        if farm and selectedZone then
            autoHeal()

            if bossFarm then
                local boss = getNearestBoss()
                if boss then
                    print("Đánh boss:", boss.Name)
                    moveToTarget(boss)
                    attack()
                    task.wait(0.2)
                    continue
                end
            end

            if autoQuest then
                takeQuest(selectedZone.questNPC)
            end

            if (humanoidRootPart.Position - selectedZone.spawnPos).Magnitude > 50 then
                humanoidRootPart.CFrame = CFrame.new(selectedZone.spawnPos)
            end

            local mob = getNearestMob(selectedZone.mobName)
            if mob then
                moveToTarget(mob)
                attack()
            end
        end
        task.wait(0.2)
    end
end)
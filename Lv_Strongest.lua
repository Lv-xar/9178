-- ============================================
-- Fisch 脚本 - Fenglib UI 完整版
-- 作者：Lv_xar
-- 请先确保 Fenglib.lua 已上传并替换下面链接
-- ============================================

local Fenglib = loadstring(game:HttpGet("https://raw.githubusercontent.com/Lv-xar/Lv-/refs/heads/Lv-Script%2C-Roblox%2C-Fishing/Fenglib.lua"))()
local VirtualInputManager = game:GetService("VirtualInputManager")
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ============================================
-- 创建窗口
-- ============================================
local Window = Fenglib:CreateWindow({
    Title = "Fisch 助手",
    Subtitle = "Lv_xar | QQ群:1018356396",
    Icon = "rbxassetid://78229538488090",
    Keybind = Enum.KeyCode.RightControl
})

-- ============================================
-- 工具函数
-- ============================================
local function simulateClick(instance)
    if not instance or not instance.Visible then return false end
    local pos = instance.AbsolutePosition
    local size = instance.AbsoluteSize
    VirtualInputManager:SendMouseButtonEvent(pos.X + size.X/2, pos.Y + size.Y/2, 0, true, game, 1)
    task.wait(0.05)
    VirtualInputManager:SendMouseButtonEvent(pos.X + size.X/2, pos.Y + size.Y/2, 0, false, game, 1)
    return true
end

local function findButton(names)
    for _, name in ipairs(names) do
        local btn = playerGui:FindFirstChild(name, true)
        if btn and (btn:IsA("TextButton") or btn:IsA("ImageButton")) and btn.Visible then
            return btn
        end
    end
    return nil
end

local function teleportTo(pos, name)
    local char = player.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    root.CFrame = CFrame.new(pos)
    if name then Window:Notification("已传送到 " .. name) end
end

-- ============================================
-- 功能状态
-- ============================================
local autoCastActive = false
local autoShakeActive = false
local instantModeActive = false
local instantModeType = nil

-- 核心功能实现
local function startAutoCast()
    if autoCastActive then return end
    autoCastActive = true
    task.spawn(function()
        while autoCastActive do
            local castBtn = findButton({"Cast", "Throw", "ThrowRod"})
            if castBtn then simulateClick(castBtn) end
            task.wait(2)
        end
    end)
end

local function stopAutoCast()
    autoCastActive = false
end

local function startAutoShake()
    if autoShakeActive then return end
    autoShakeActive = true
    task.spawn(function()
        while autoShakeActive do
            local shakeBtn = findButton({"Shake", "ShakeButton", "ShakeBtn"})
            if shakeBtn then simulateClick(shakeBtn) task.wait(0.05) end
            task.wait(0.05)
        end
    end)
end

local function stopAutoShake()
    autoShakeActive = false
end

local function stopInstantMode()
    instantModeActive = false
    instantModeType = nil
end

local function setInstantMode(mode)
    stopInstantMode()
    instantModeActive = true
    instantModeType = mode
    task.spawn(function()
        while instantModeActive do
            local bar = findButton({"FishingBar", "ProgressBar"})
            if bar then
                if mode == "track" then
                    local target = bar:FindFirstChild("Target", true)
                    local slider = bar:FindFirstChild("Slider", true)
                    if target and slider then slider.Position = target.Position end
                elseif mode == "instant" then
                    local fill = bar:FindFirstChild("Fill", true) or bar
                    if fill and fill:IsA("GuiObject") then fill.Size = UDim2.new(1,0,1,0) end
                elseif mode == "fullbar" then
                    local char = player.Character
                    if char then
                        local rod = char:FindFirstChildOfClass("Tool")
                        if rod then
                            local control = rod:FindFirstChild("Control") or rod:FindFirstChild("ControlStat")
                            if control then
                                if control:IsA("NumberValue") then control.Value = 0.6
                                elseif control:IsA("IntValue") then control.Value = 0.6 end
                            end
                        end
                    end
                end
            end
            task.wait(0.1)
        end
    end)
end

-- ============================================
-- 标签页 1：主要
-- ============================================
local MainTab = Window:Tab("主要", 6031091004)

local Fishing = MainTab:Section("自动钓鱼", {Y = 6031091004, F = 6031091004}, true)
Fishing:Button("手动抛竿（安全）", function()
    stopAutoCast()
    local castBtn = findButton({"Cast", "Throw", "ThrowRod"})
    if castBtn then simulateClick(castBtn) end
    Window:Notification("已手动抛竿")
end)

Fishing:Toggle("自动抛竿（循环）", false, function(state)
    if state then startAutoCast() Window:Notification("自动抛竿已开启")
    else stopAutoCast() Window:Notification("自动抛竿已关闭") end
end)

Fishing:Toggle("自动摆动（点击Shake）", false, function(state)
    if state then startAutoShake() Window:Notification("自动摆动已开启")
    else stopAutoShake() Window:Notification("自动摆动已关闭") end
end)

local CatchMode = MainTab:Section("一秒上鱼模式", {Y = 6031091004, F = 6031091004}, true)
CatchMode:Dropdown("选择模式", {"白条跟踪", "直接秒上", "全满白条"}, function(opt)
    stopInstantMode()
    if opt == "白条跟踪" then setInstantMode("track") Window:Notification("白条跟踪")
    elseif opt == "直接秒上" then setInstantMode("instant") Window:Notification("直接秒上")
    elseif opt == "全满白条" then setInstantMode("fullbar") Window:Notification("全满白条 (Control=0.6)") end
end)
CatchMode:Button("关闭一秒上鱼", function() stopInstantMode() Window:Notification("已关闭") end)

-- ============================================
-- 标签页 2：工具
-- ============================================
local ToolTab = Window:Tab("工具", 6031091004)
local SellSection = ToolTab:Section("自动卖鱼 & 鉴定", {Y = 6031091004, F = 6031091004}, true)

SellSection:Button("自动卖鱼（保留收藏）", function()
    task.spawn(function()
        teleportTo(Vector3.new(375, 135, 320), "商人")
        task.wait(1.5)
        local sellBtn = findButton({"Sell", "SellFish", "SellAll"})
        if sellBtn then
            simulateClick(sellBtn)
            task.wait(0.5)
            local confirmBtn = findButton({"Confirm", "Yes"})
            if confirmBtn then simulateClick(confirmBtn) end
        end
        Window:Notification("卖鱼完成")
    end)
end)

SellSection:Button("自动鉴定", function()
    task.spawn(function()
        teleportTo(Vector3.new(-4450, -600, 1875), "鉴定师")
        task.wait(1.5)
        local appraiseBtn = findButton({"Appraise", "Appraiser", "Evaluate"})
        if appraiseBtn then simulateClick(appraiseBtn) end
        Window:Notification("鉴定完成")
    end)
end)

-- ============================================
-- 标签页 3：传送（双栏）
-- ============================================
local TeleportTab = Window:DualTab("传送", 6031091004)
local Islands = TeleportTab:section("Left", "岛屿传送", {Y = 6031091004, F = 6031091004}, true)
local NpcTp = TeleportTab:section("Right", "NPC & 特殊", {Y = 6031091004, F = 6031091004}, true)

-- 完整岛屿坐标（包含所有之前补充的地点）
local islandData = {
    {"🌲 Moosewood 新手村", Vector3.new(400, 135, 250)},
    {"🪸 Roslit Bay 珊瑚湾", Vector3.new(-1600, 130, 500)},
    {"🐢 Terrapin Island 龟岛", Vector3.new(-95, 130, 1875)},
    {"🍄 Mushgrove Swamp 沼泽", Vector3.new(2420, 135, -750)},
    {"🏔️ Snowcap Island 雪顶岛", Vector3.new(2625, 135, 2370)},
    {"🌅 Sunstone Island 日暮岛", Vector3.new(-870, 135, -1100)},
    {"☠️ Forsaken Shore 遗忘海岸", Vector3.new(-2750, 130, 1450)},
    {"🗽 Statue of Sovereignty 主权雕像", Vector3.new(35, 135, -1010)},
    {"🏛️ Ancient Isle 远古岛", Vector3.new(6000, 200, 300)},
    {"🏛️ The Arch 拱门岛", Vector3.new(1100, 130, -1250)},
    {"🌳 Birch Cay 桦木礁", Vector3.new(1650, 130, -2350)},
    {"👂 Earmark Island 耳标岛", Vector3.new(1200, 130, 530)},
    {"🪨 Haddock Rock 黑线礁", Vector3.new(-500, 125, -505)},
    {"🌾 Harvesters Spike 丰收尖礁", Vector3.new(-1260, 135, 1550)},
    {"🏝️ Castaway Cliffs 漂流者悬崖", Vector3.new(657, 133, -1623)},
    {"🌿 Lost Jungle 失落丛林", Vector3.new(-2710, 150, -2050)},
    {"🔱 Grand Reef 大堡礁", Vector3.new(-3555, 150, 510)},
    {"🔮 Atlantis 亚特兰蒂斯入口", Vector3.new(-4270, -600, 1830)},
    {"🌀 Vertigo 眩晕深渊", Vector3.new(-110, -515, 1040)},
    {"🌑 The Depths 深渊", Vector3.new(-75, -530, 1285)},
    {"💎 Crystal Cove 水晶湾入口", Vector3.new(1302, -701, 1604)},
    {"💎 Crystal Cove 内部", Vector3.new(1364, -612, 2472)},
    {"🎵 Underground Music Venue 地下音乐场", Vector3.new(1350, -604, 2329)},
    {"🌊 Desolate Deep 荒芜深渊", Vector3.new(-800, 130, -3100)},
    {"🧂 Brine Pool 盐水池", Vector3.new(-1720, -175, -3115)},
    {"❄️ Northern Expedition 北境入口", Vector3.new(-1750, 130, 3750)},
    {"🌋 Volcanic Vents 火山喷口", Vector3.new(-2745, -2325, 865)},
    {"❄️ Challenger's Deep 挑战者深渊", Vector3.new(-2630, -3830, 755)},
    {"✨ Abyssal Zenith 深渊之巅", Vector3.new(-13420, -11050, 110)},
    {"🕊️ Calm Zone 平静区", Vector3.new(-4145, -11210, 1395)},
    {"🌫️ Veil of the Forsaken 遗忘之幕", Vector3.new(-4360, -11090, 7140)},
    {"⚡ Zeus Trial 宙斯试炼", Vector3.new(-4295, -583, 2021)},
    {"🌊 Poseidon Temple 波塞冬神殿", Vector3.new(-4299, -604, 1587)},
    {"🌌 Ethereal Abyss 虚空深渊", Vector3.new(-4107, -603, 1823)},
    {"🌀 Sunken Depths 沉没深渊", Vector3.new(-4615, -596, 1843)},
    {"🐙 Kraken Pool 海妖池", Vector3.new(-4295, -991, 1792)},
    {"⚔️ Layer 1 Bellona Frenzy", Vector3.new(-8663, -2361, 734)},
    {"☀️ Layer 2 Apollo Light", Vector3.new(-6355, -3995, 220)},
    {"🌊 Layer 3 Poseidon Storm", Vector3.new(-4370, -3779, 109)},
    {"闪电 Layer 4 Zeus Thunder", Vector3.new(-5523, -3411, 856)},
    {"💀 Layer 5 Hades Underworld", Vector3.new(-8649, -4243, 434)},
    {"🏆 Layer 6 Olympian Fissure", Vector3.new(-8649, -4243, 434)},
    {"⛏️ Keepers Altar 守护者祭坛", Vector3.new(30, 144, -1025)},
    {"🏺 Archaeological Site 考古遗址", Vector3.new(4050, 130, 50)},
}

local npcData = {
    {"💰 Merchant 商人", Vector3.new(375, 135, 320)},
    {"🔍 Appraiser 鉴定师", Vector3.new(400, 135, 250)},
    {"🧙‍♂️ Merlin 魔法师", Vector3.new(-931, 223, -988)},
    {"✨ Enchant Altar 附魔台", Vector3.new(1313, -805, -99)},
    {"⚫ Blacksmith 铁匠", Vector3.new(-1710, 148, 726)},
    {"🐋 Whale Migration 鲸鱼迁徙", Vector3.new(5761, 131, 940)},
}

for _, data in ipairs(islandData) do
    Islands:Button(data[1], function() teleportTo(data[2], data[1]) end)
end
for _, data in ipairs(npcData) do
    NpcTp:Button(data[1], function() teleportTo(data[2], data[1]) end)
end

-- ============================================
-- 标签页 4：玩家
-- ============================================
local PlayerTab = Window:Tab("玩家", 6031091004)
local LocalSection = PlayerTab:Section("本地玩家", {Y = 6031091004, F = 6031091004}, true)

LocalSection:Button("步行速度 ×1.5 (24)", function()
    local hum = player.Character and player.Character:FindFirstChild("Humanoid")
    if hum then hum.WalkSpeed = 24 Window:Notification("速度已改为 24") end
end)

LocalSection:Button("无限跳跃", function()
    local hum = player.Character and player.Character:FindFirstChild("Humanoid")
    if hum then hum.JumpPower = 100 Window:Notification("跳跃高度已改为 100") end
end)

LocalSection:Toggle("穿墙模式", false, function(state)
    if state then
        pcall(function()
            local char = player.Character
            if char then
                for _, part in ipairs(char:GetDescendants()) do
                    if part:IsA("BasePart") then part.CanCollide = false end
                end
            end
        end)
        Window:Notification("穿墙已开启")
    end
end)

LocalSection:Toggle("冻结位置", false, function(state)
    local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if root then root.Anchored = state Window:Notification(state and "已冻结" or "已解冻") end
end)

local InteractSection = PlayerTab:Section("玩家交互", {Y = 6031091004, F = 6031091004}, true)

InteractSection:Button("玩家列表", function()
    local tempGui = Instance.new("ScreenGui", playerGui)
    local bg = Instance.new("Frame", tempGui)
    bg.Size = UDim2.new(0, 200, 0, 300)
    bg.Position = UDim2.new(0.7, 0, 0.3, 0)
    bg.BackgroundColor3 = Color3.fromRGB(30,30,30)
    Instance.new("UICorner", bg).CornerRadius = UDim.new(0,8)
    Instance.new("UIListLayout", bg)
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player then
            local b = Instance.new("TextButton", bg)
            b.Size = UDim2.new(1,0,0,30)
            b.Text = p.Name
            b.TextColor3 = Color3.new(1,1,1)
            b.BackgroundColor3 = Color3.fromRGB(50,50,50)
            b.MouseButton1Click:Connect(function()
                local char = p.Character
                if char and char:FindFirstChild("HumanoidRootPart") then
                    teleportTo(char.HumanoidRootPart.Position, p.Name)
                end
                tempGui:Destroy()
            end)
        end
    end
    Window:Notification("玩家列表已打开")
end)

InteractSection:Button("服务器跳转", function()
    game:GetService("TeleportService"):Teleport(game.PlaceId, player)
end)

Window:Notification("欢迎使用 Fisch 脚本 | Lv_xar")
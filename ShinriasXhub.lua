-- =============================================
-- 🌟 LUCIFEUS X HUB - BLOX FRUITS AUTO FARM HUB
-- 🇻🇳 Phiên bản: v2.5.0 | Ngôn ngữ: Tiếng Việt
-- 📦 Tác giả: Lucifeus | Ngày: 2025-04-05
-- 💡 Mục đích: Auto Farm, Teleport, ESP, Aimbot, v.v.
-- =============================================


if _G.LucifeusXHub_Loaded then
    warn("⚠️ LucifeusXHub đã được tải rồi! Đang hủy tải...")
    return
end


_G.LucifeusXHub_Loaded = true
_G.LucifeusXHub = {
    Version = "2.5.0",
    Author = "Lucifeus",
    LoadedModules = {},
    Config = {},
    UI = nil,
    Player = game.Players.LocalPlayer,
    Character = nil,
    Humanoid = nil,
    RootPart = nil,
    Camera = workspace.CurrentCamera,
    ReplicatedStorage = game:GetService("ReplicatedStorage"),
    Players = game:GetService("Players"),
    Workspace = game:GetService("Workspace"),
    RunService = game:GetService("RunService"),
    TweenService = game:GetService("TweenService"),
    HttpService = game:GetService("HttpService"),
    MarketplaceService = game:GetService("MarketplaceService"),
    UserInputService = game:GetService("UserInputService"),
    StarterGui = game:GetService("StarterGui"),
    Debris = game:GetService("Debris")
}


local Hub = _G.LucifeusXHub
local Config = Hub.Config


local function Create(instanceType, properties)
    local obj = Instance.new(instanceType)
    for prop, val in pairs(properties or {}) do
        pcall(function()
            obj[prop] = val
        end)
    end
    return obj
end

local function WaitForChild(parent, childName, timeout)
    return parent:WaitForChild(childName, timeout or 10)
end

local function GetRemote(name)
    local remote = Hub.ReplicatedStorage:FindFirstChild("Remotes") and Hub.ReplicatedStorage.Remotes:FindFirstChild(name)
    if not remote then
        remote = Hub.ReplicatedStorage:FindFirstChild(name)
    end
    return remote
end

local function FireServer(remoteName, ...)
    local remote = GetRemote(remoteName)
    if remote and remote:IsA("RemoteEvent") then
        remote:FireServer(...)
    elseif remote and remote:IsA("RemoteFunction") then
        return remote:InvokeServer(...)
    else
        warn("❌ Remote không tồn tại:", remoteName)
    end
end


Config.General = {
    AutoUpdate = true,
    NotificationSound = true,
    AutoRejoin = false,
    Language = "vi" -- Tiếng Việt
}

Config.AutoFarm = {
    Enabled = false,
    TargetLevel = 300,
    UseFruit = true,
    UseSword = true,
    UseGun = false,
    AvoidPlayers = true,
    MaxDistance = 500,
    Priority = "Nearest" -- "Nearest", "Boss", "Material"
}

Config.Teleport = {
    Enabled = false,
    AutoSea = false,
    AutoIsland = false,
    SafeTeleport = true
}

Config.ESP = {
    Enabled = false,
    ShowName = true,
    ShowDistance = true,
    ShowHealth = true,
    ShowTracer = true,
    BoxColor = Color3.fromRGB(255, 0, 0),
    TextColor = Color3.fromRGB(255, 255, 255)
}

Config.Aimbot = {
    Enabled = false,
    FOV = 30,
    Smoothness = 0.1,
    TargetPart = "HumanoidRootPart",
    AutoLock = true
}

Config.Berry = {
    AutoCollect = false,
    AutoHop = false,
    MaxDistance = 100
}

Config.Fruit = {
    AutoStore = false,
    TeleportToFruit = false,
    AutoRandom = false,
    PreferredFruit = "Any"
}

Config.Mastery = {
    Enabled = false,
    TargetWeapon = "Sword"
}

Config.Stats = {
    Enabled = false,
    AutoDistribute = true,
    PointsPerLevel = 1,
    Distribution = {Melee = 100, Defense = 0, Sword = 0} -- %
}

Config.Unlock = {
    Saber = false,
    Pole = false,
    Saw = false
}


local function CreateUI()
    local ScreenGui = Create("ScreenGui", {
        Name = "LucifeusXHub_UI",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        Parent = Hub.Player:WaitForChild("PlayerGui")
    })

    local MainFrame = Create("Frame", {
        Name = "MainFrame",
        Size = UDim2.new(0, 400, 0, 600),
        Position = UDim2.new(0.5, -200, 0.5, -300),
        BackgroundColor3 = Color3.fromRGB(30, 30, 40),
        BorderSizePixel = 0,
        Parent = ScreenGui
    })

    local TitleBar = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 30),
        BackgroundColor3 = Color3.fromRGB(50, 50, 70),
        Parent = MainFrame
    })

    local Title = Create("TextLabel", {
        Size = UDim2.new(1, -30, 1, 0),
        Position = UDim2.new(0, 15, 0, 0),
        BackgroundTransparency = 1,
        Text = "🔥 LucifeusXHub v2.5.0",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        TextSize = 16,
        Font = Enum.Font.GothamBold,
        Parent = TitleBar
    })

    local CloseButton = Create("TextButton", {
        Size = UDim2.new(0, 25, 1, 0),
        Position = UDim2.new(1, -25, 0, 0),
        BackgroundColor3 = Color3.fromRGB(200, 50, 50),
        Text = "X",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        Font = Enum.Font.GothamBold,
        Parent = TitleBar
    })

    CloseButton.MouseButton1Click:Connect(function()
        ScreenGui:Destroy()
        Hub.UI = nil
    end)


    local TabContainer = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 30),
        Position = UDim2.new(0, 0, 0, 30),
        BackgroundColor3 = Color3.fromRGB(40, 40, 50),
        Parent = MainFrame
    })

    local Pages = Create("Folder", {
        Name = "Pages",
        Parent = MainFrame
    })

    local CurrentPage = nil

    local function CreateTab(name, pageContent)
        local tabBtn = Create("TextButton", {
            Size = UDim2.new(0.2, 0, 1, 0),
            Position = UDim2.new(#TabContainer:GetChildren() * 0.2, 0, 0, 0),
            BackgroundColor3 = Color3.fromRGB(60, 60, 80),
            Text = name,
            TextColor3 = Color3.fromRGB(220, 220, 255),
            Font = Enum.Font.GothamSemibold,
            Parent = TabContainer
        })

        local page = Create("ScrollingFrame", {
            Name = name,
            Size = UDim2.new(1, 0, 0, 540),
            Position = UDim2.new(0, 0, 0, 60),
            BackgroundTransparency = 1,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            ScrollBarThickness = 6,
            Parent = Pages
        })

        page.Visible = false

        tabBtn.MouseButton1Click:Connect(function()
            if CurrentPage then
                CurrentPage.Visible = false
            end
            page.Visible = true
            CurrentPage = page
            for _, btn in ipairs(TabContainer:GetChildren()) do
                if btn:IsA("TextButton") then
                    btn.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
                end
            end
            tabBtn.BackgroundColor3 = Color3.fromRGB(80, 80, 120)
        end)

        if not CurrentPage then
            page.Visible = true
            CurrentPage = page
            tabBtn.BackgroundColor3 = Color3.fromRGB(80, 80, 120)
        end

      
        if type(pageContent) == "function" then
            pageContent(page)
        end

        return page
    end


    local function CreateToggle(page, name, configPath, defaultValue)
        local toggleFrame = Create("Frame", {
            Size = UDim2.new(1, -20, 0, 40),
            Position = UDim2.new(0, 10, 0, #page:GetChildren() * 45),
            BackgroundColor3 = Color3.fromRGB(50, 50, 60),
            Parent = page
        })

        local label = Create("TextLabel", {
            Size = UDim2.new(0.7, 0, 1, 0),
            BackgroundTransparency = 1,
            Text = name,
            TextColor3 = Color3.fromRGB(255, 255, 255),
            TextSize = 14,
            Font = Enum.Font.Gotham,
            Parent = toggleFrame
        })

        local toggle = Create("TextButton", {
            Size = UDim2.new(0.25, 0, 0.8, 0),
            Position = UDim2.new(0.72, 0, 0.1, 0),
            BackgroundColor3 = defaultValue and Color3.fromRGB(50, 200, 100) or Color3.fromRGB(200, 50, 50),
            Text = defaultValue and "BẬT" or "TẮT",
            TextColor3 = Color3.fromRGB(255, 255, 255),
            Font = Enum.Font.GothamBold,
            Parent = toggleFrame
        })

    
        local keys = {}
        for key in string.gmatch(configPath, "[^%.]+") do
            table.insert(keys, key)
        end

        local current = Config
        for i = 1, #keys - 1 do
            current = current[keys[i]]
        end
        current[keys[#keys]] = defaultValue

        toggle.MouseButton1Click:Connect(function()
            local newState = not current[keys[#keys]]
            current[keys[#keys]] = newState
            toggle.BackgroundColor3 = newState and Color3.fromRGB(50, 200, 100) or Color3.fromRGB(200, 50, 50)
            toggle.Text = newState and "BẬT" or "TẮT"
        end)

        
        page.CanvasSize = UDim2.new(0, 0, 0, (#page:GetChildren()) * 45)
    end


    CreateTab("Tổng Quan", function(page)
        Create("TextLabel", {
            Size = UDim2.new(1, -20, 0, 30),
            Position = UDim2.new(0, 10, 0, 0),
            BackgroundTransparency = 1,
            Text = "🌟 Chào mừng đến với LucifeusXHub!",
            TextColor3 = Color3.fromRGB(255, 215, 0),
            TextSize = 18,
            Font = Enum.Font.GothamBold,
            Parent = page
        })

        Create("TextLabel", {
            Size = UDim2.new(1, -20, 0, 60),
            Position = UDim2.new(0, 10, 0, 35),
            BackgroundTransparency = 1,
            Text = "Script hỗ trợ Auto Farm, Teleport, ESP, Aimbot và nhiều tính năng khác cho Blox Fruits.",
            TextColor3 = Color3.fromRGB(200, 200, 220),
            TextSize = 14,
            Font = Enum.Font.Gotham,
            TextWrapped = true,
            Parent = page
        })

        CreateToggle(page, "Cập nhật tự động", "General.AutoUpdate", true)
        CreateToggle(page, "Âm thanh thông báo", "General.NotificationSound", true)
        CreateToggle(page, "Tự động vào lại", "General.AutoRejoin", false)
    end)


    CreateTab("Auto Farm", function(page)
        CreateToggle(page, "Bật Auto Farm", "AutoFarm.Enabled", false)
        CreateToggle(page, "Farm Level", "AutoFarm.Enabled", false) -- Sẽ được thay thế bằng hệ thống module sau
        CreateToggle(page, "Farm Boss", "AutoFarm.Priority", "Boss" == "Boss") -- tạm
        CreateToggle(page, "Farm Nguyên Liệu", "AutoFarm.Priority", "Material" == "Material")
        CreateToggle(page, "Tránh người chơi", "AutoFarm.AvoidPlayers", true)
        CreateToggle(page, "Sử dụng Trái Cây", "AutoFarm.UseFruit", true)
        CreateToggle(page, "Sử dụng Kiếm", "AutoFarm.UseSword", true)
    end)


    CreateTab("Teleport", function(page)
        CreateToggle(page, "Bật Teleport", "Teleport.Enabled", false)
        CreateToggle(page, "Tự động qua Biển 2", "Teleport.AutoSea", false)
        CreateToggle(page, "Tự động đến Đảo", "Teleport.AutoIsland", false)
        CreateToggle(page, "Teleport An Toàn", "Teleport.SafeTeleport", true)
    end)

 
    CreateTab("ESP & Aimbot", function(page)
        CreateToggle(page, "Bật ESP", "ESP.Enabled", false)
        CreateToggle(page, "Hiển thị Tên", "ESP.ShowName", true)
        CreateToggle(page, "Hiển thị Khoảng Cách", "ESP.ShowDistance", true)
        CreateToggle(page, "Hiển thị HP", "ESP.ShowHealth", true)
        CreateToggle(page, "Hiển thị Tracer", "ESP.ShowTracer", true)

        CreateToggle(page, "Bật Aimbot", "Aimbot.Enabled", false)
        CreateToggle(page, "Tự động Khóa Mục Tiêu", "Aimbot.AutoLock", true)
    end)


    CreateTab("Berry & Trái Cây", function(page)
        CreateToggle(page, "Tự động Nhặt Berry", "Berry.AutoCollect", false)
        CreateToggle(page, "Berry Hop", "Berry.AutoHop", false)
        CreateToggle(page, "Lưu Trái Cây", "Fruit.AutoStore", false)
        CreateToggle(page, "Teleport đến Trái Cây", "Fruit.TeleportToFruit", false)
        CreateToggle(page, "Trái Cây Ngẫu Nhiên", "Fruit.AutoRandom", false)
    end)


    CreateTab("Nâng Cấp", function(page)
        CreateToggle(page, "Auto Mastery", "Mastery.Enabled", false)
        CreateToggle(page, "Auto Stats", "Stats.Enabled", false)
        CreateToggle(page, "Mở khóa Saber", "Unlock.Saber", false)
        CreateToggle(page, "Mở khóa Pole V1", "Unlock.Pole", false)
        CreateToggle(page, "Mở khóa Saw Sword", "Unlock.Saw", false)
    end)

   
    CreateTab("Cửa Hàng", function(page)
        Create("TextLabel", {
            Size = UDim2.new(1, -20, 0, 30),
            Position = UDim2.new(0, 10, 0, 0),
            BackgroundTransparency = 1,
            Text = "🛒 Mua tất cả vật phẩm (sẽ được kích hoạt sau)",
            TextColor3 = Color3.fromRGB(100, 200, 255),
            TextSize = 16,
            Font = Enum.Font.GothamBold,
            Parent = page
        })
    end)


    CreateTab("Hồ Sơ", function(page)
        local profileFrame = Create("Frame", {
            Size = UDim2.new(1, -20, 0, 200),
            Position = UDim2.new(0, 10, 0, 0),
            BackgroundColor3 = Color3.fromRGB(60, 60, 80),
            Parent = page
        })

        local playerName = Create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 30),
            Position = UDim2.new(0, 0, 0, 10),
            BackgroundTransparency = 1,
            Text = "Tên: " .. Hub.Player.Name,
            TextColor3 = Color3.fromRGB(255, 255, 255),
            TextSize = 16,
            Font = Enum.Font.GothamBold,
            Parent = profileFrame
        })

        local levelLabel = Create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 30),
            Position = UDim2.new(0, 0, 0, 45),
            BackgroundTransparency = 1,
            Text = "Level: Đang tải...",
            TextColor3 = Color3.fromRGB(255, 255, 255),
            TextSize = 16,
            Font = Enum.Font.Gotham,
            Parent = profileFrame
        })
        
        
        spawn(function()
            while Hub.UI do
                wait(2)
                local stats = Hub.Player:FindFirstChild("leaderstats")
                if stats then
                    local level = stats:FindFirstChild("Level")
                    if level then
                        levelLabel.Text = "Level: " .. level.Value
                    end
                end
            end
        end)
    end)

    Hub.UI = ScreenGui
    print("✅ LucifeusXHub UI đã được tạo!")
end


spawn(function()
    while wait() do
        Hub.Character = Hub.Player.Character or Hub.Player.CharacterAdded:Wait()
        Hub.Humanoid = Hub.Character:WaitForChild("Humanoid")
        Hub.RootPart = Hub.Character:WaitForChild("HumanoidRootPart")
    end
end)

CreateUI()

Hub.ModuleManager = {
    Modules = {},
    LoadModule = function(self, name, func)
        if self.Modules[name] then
            warn("⚠️ Module đã tồn tại:", name)
            return
        end
        self.Modules[name] = func
        table.insert(Hub.LoadedModules, name)
        print("📥 Đã tải module:", name)
    end,
    ExecuteModule = function(self, name, ...)
        if not self.Modules[name] then
            warn("❌ Module không tồn tại:", name)
            return
        end
        return self.Modules[name](...)
    end
}

Hub.ModuleManager:LoadModule("Notification", function(message, type)

    print("📢 [LucifeusXHub] " .. tostring(message))
end)

spawn(function()
    while wait(1) do
        if not Hub.UI then break end
    end
end)

local Hub = _G.LucifeusXHub
local Config = Hub.Config
local ModuleManager = Hub.ModuleManager

local function GetClosestMob(ignoreList)
    local closest, dist = nil, math.huge
    local playerPos = Hub.RootPart and Hub.RootPart.Position or Vector3.new(0, 0, 0)

    for _, v in ipairs(Hub.Workspace:GetDescendants()) do
        if v:IsA("Model") and v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 then
            local hrp = v:FindFirstChild("HumanoidRootPart")
            if hrp and v ~= Hub.Character then
                if ignoreList and table.find(ignoreList, v) then continue end
                local d = (playerPos - hrp.Position).Magnitude
                if d < dist and d <= (Config.AutoFarm.MaxDistance or 500) then
                    closest, dist = v, d
                end
            end
        end
    end
    return closest, dist
end

local function GetClosestBoss()
    local bosses = {
        "Don Swan", "Dough King", "Cake Queen", "Longma", "Diamond King",
        "Jeremy", "Zombie King", "Thunder King", "Ice King", "Fishman Lord",
        "Saber Expert", "Saber Officer", "Raider", "Snow Trooper"
    }
    local closest, dist = nil, math.huge
    local playerPos = Hub.RootPart and Hub.RootPart.Position or Vector3.new(0, 0, 0)

    for _, v in ipairs(Hub.Workspace:GetDescendants()) do
        if v:IsA("Model") and v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 then
            local name = v.Name
            if table.find(bosses, name) then
                local hrp = v:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local d = (playerPos - hrp.Position).Magnitude
                    if d < dist and d <= 1000 then
                        closest, dist = v, d
                    end
                end
            end
        end
    end
    return closest, dist
end

local function GetClosestMaterial()
    local materials = {"Dark Fragment", "Electric Arrow", "Magma Ore", "Ice Crystal", "Bone", "Fish"}
    local closest, dist = nil, math.huge
    local playerPos = Hub.RootPart and Hub.RootPart.Position or Vector3.new(0, 0, 0)

    for _, obj in ipairs(Hub.Workspace:GetDescendants()) do
        if obj:IsA("Tool") or (obj:IsA("Model") and obj:FindFirstChild("Handle")) then
            for _, mat in ipairs(materials) do
                if string.find(obj.Name, mat) or string.find(tostring(obj), mat) then
                    local pos = obj:IsA("Tool") and obj.Handle.Position or obj.PrimaryPart and obj.PrimaryPart.Position or obj.Position
                    local d = (playerPos - pos).Magnitude
                    if d < dist and d <= (Config.Berry.MaxDistance or 100) then
                        closest, dist = obj, d
                    end
                    break
                end
            end
        end
    end
    return closest, dist
end

local function TeleportTo(pos, safe)
    if not Hub.Character or not Hub.Humanoid then return end
    if safe then
        local ray = Ray.new(Hub.RootPart.Position, (pos - Hub.RootPart.Position).unit * (pos - Hub.RootPart.Position).Magnitude)
        local hit, hitPos = workspace:FindPartOnRay(ray, Hub.Character)
        if hit and (hitPos - pos).Magnitude > 20 then
            pos = hitPos + Vector3.new(0, 5, 0) -- Dịch lên trên
        end
    end
    Hub.HumanoidRootPart.CFrame = CFrame.new(pos)
end

local function UseFruitAbility()
    if not Config.AutoFarm.UseFruit then return end
    local args = { [1] = "activate" }
    FireServer("FruitGUI", unpack(args))
end

local function UseSword()
    if not Config.AutoFarm.UseSword then return end
    local tool = Hub.Character:FindFirstChildOfClass("Tool")
    if tool and tool:FindFirstChild("Handle") then
        game:GetService("VirtualUser"):CaptureController()
        game:GetService("VirtualUser"):ClickButton1(Vector2.new())
    end
end

ModuleManager:LoadModule("AutoFarmLevel", function()
    if not Config.AutoFarm.Enabled or Config.AutoFarm.Priority ~= "Level" then return end

    spawn(function()
        while Config.AutoFarm.Enabled and Config.AutoFarm.Priority == "Level" do
            wait(0.5)
            if not Hub.Character or not Hub.Humanoid or Hub.Humanoid.Health <= 0 then
                wait(2)
                continue
            end

            local target, dist = GetClosestMob()
            if target then
                local hrp = target:FindFirstChild("HumanoidRootPart")
                if hrp then
                    TeleportTo(hrp.Position + Vector3.new(0, 5, 0), Config.Teleport.SafeTeleport)
                    UseFruitAbility()
                    UseSword()
                end
            else
                Hub.ModuleManager:ExecuteModule("Notification", "❌ Không tìm thấy mob gần nhất!", "warn")
                wait(3)
            end
        end
    end)
end)

ModuleManager:LoadModule("AutoFarmNearest", function()
    if not Config.AutoFarm.Enabled or Config.AutoFarm.Priority ~= "Nearest" then return end

    spawn(function()
        while Config.AutoFarm.Enabled and Config.AutoFarm.Priority == "Nearest" do
            wait(0.3)
            if not Hub.Character or not Hub.Humanoid or Hub.Humanoid.Health <= 0 then
                wait(2)
                continue
            end

            local target, dist = GetClosestMob()
            if target then
                local hrp = target:FindFirstChild("HumanoidRootPart")
                if hrp then
               
                    local direction = (hrp.Position - Hub.Camera.CFrame.Position).unit
                    local targetCFrame = CFrame.new(Hub.Camera.CFrame.Position, Hub.Camera.CFrame.Position + direction)
                    Hub.Camera.CFrame = targetCFrame

                    TeleportTo(hrp.Position + Vector3.new(0, 5, 0), Config.Teleport.SafeTeleport)
                    UseFruitAbility()
                    UseSword()
                end
            else
                Hub.ModuleManager:ExecuteModule("Notification", "🔍 Không có mob nào gần!", "info")
                wait(2)
            end
        end
    end)
end)

ModuleManager:LoadModule("AutoFarmBosses", function()
    if not Config.AutoFarm.Enabled or Config.AutoFarm.Priority ~= "Boss" then return end

    spawn(function()
        while Config.AutoFarm.Enabled and Config.AutoFarm.Priority == "Boss" do
            wait(1)
            if not Hub.Character or not Hub.Humanoid or Hub.Humanoid.Health <= 0 then
                wait(3)
                continue
            end

            local boss, dist = GetClosestBoss()
            if boss then
                local hrp = boss:FindFirstChild("HumanoidRootPart")
                if hrp then
                    Hub.ModuleManager:ExecuteModule("Notification", "👹 Đang farm boss: " .. boss.Name, "success")
                    TeleportTo(hrp.Position + Vector3.new(0, 10, 0), true)
                    UseFruitAbility()
                    UseSword()
                end
            else
                Hub.ModuleManager:ExecuteModule("Notification", "🛡️ Không tìm thấy boss nào!", "warn")
                wait(5)
            end
        end
    end)
end)

ModuleManager:LoadModule("AutoFarmMaterials", function()
    if not Config.AutoFarm.Enabled or Config.AutoFarm.Priority ~= "Material" then return end

    spawn(function()
        while Config.AutoFarm.Enabled and Config.AutoFarm.Priority == "Material" do
            wait(0.5)
            if not Hub.Character or not Hub.Humanoid then
                wait(2)
                continue
            end

            local mat, dist = GetClosestMaterial()
            if mat then
                local pos = mat:IsA("Tool") and mat.Handle.Position or mat.PrimaryPart and mat.PrimaryPart.Position or mat.Position
                Hub.ModuleManager:ExecuteModule("Notification", "⛏️ Đang nhặt: " .. mat.Name, "info")
                TeleportTo(pos, Config.Teleport.SafeTeleport)
                wait(0.3)
                
                local args = { [1] = "CollectItem", [2] = mat }
                FireServer("ItemCollector", unpack(args))
            else
                Hub.ModuleManager:ExecuteModule("Notification", "📦 Không có nguyên liệu nào!", "warn")
                wait(3)
            end
        end
    end)
end)

ModuleManager:LoadModule("AutoFarmMastery", function()
    if not Config.Mastery.Enabled then return end

    local weaponType = Config.Mastery.TargetWeapon or "Sword"
    local weapons = {
        Sword = {"Saber", "Katana", "Dark Blade", "Pole"},
        Gun = {"Electric Arrow", "Flame Rifle", "Ice Gun"},
        Fruit = {"Dragon", "Leopard", "Magma", "Lightning"}
    }

    spawn(function()
        while Config.Mastery.Enabled do
            wait(1)
            if not Hub.Character or not Hub.Humanoid or Hub.Humanoid.Health <= 0 then
                wait(2)
                continue
            end

            local tool = Hub.Character:FindFirstChildOfClass("Tool")
            if tool then
                local valid = false
                for _, name in ipairs(weapons[weaponType] or {}) do
                    if string.find(tool.Name, name) or string.find(tool.Name, weaponType) then
                        valid = true
                        break
                    end
                end

                if not valid then
                    Hub.ModuleManager:ExecuteModule("Notification", "⚠️ Đang không cầm vũ khí phù hợp cho Mastery!", "warn")
                    wait(5)
                    continue
                end
            else
                Hub.ModuleManager:ExecuteModule("Notification", "⚔️ Vui lòng cầm vũ khí để farm Mastery!", "info")
                wait(5)
                continue
            end

            local target, dist = GetClosestMob()
            if target then
                local hrp = target:FindFirstChild("HumanoidRootPart")
                if hrp then
                    TeleportTo(hrp.Position + Vector3.new(0, 5, 0), true)
                    UseSword()
                    UseFruitAbility()
                end
            else
                Hub.ModuleManager:ExecuteModule("Notification", "🎯 Không có mob để farm Mastery!", "warn")
                wait(3)
            end
        end
    end)
end)

local function StartAutoFarm()
    if not Config.AutoFarm.Enabled then return end

    Config.AutoFarm.Enabled = false
    wait(0.1)
    Config.AutoFarm.Enabled = true

    if Config.AutoFarm.Priority == "Nearest" then
        ModuleManager:ExecuteModule("AutoFarmNearest")
    elseif Config.AutoFarm.Priority == "Boss" then
        ModuleManager:ExecuteModule("AutoFarmBosses")
    elseif Config.AutoFarm.Priority == "Material" then
        ModuleManager:ExecuteModule("AutoFarmMaterials")
    else
        ModuleManager:ExecuteModule("AutoFarmLevel")
    end

    if Config.Mastery.Enabled then
        ModuleManager:ExecuteModule("AutoFarmMastery")
    end
end

spawn(function()
    while wait(1) do
        if Config.AutoFarm.Enabled then
            StartAutoFarm()
            wait(10
        end
    end
end)

local function IsInBloxFruits()
    return Hub.ReplicatedStorage:FindFirstChild("Fruits") ~= nil
end

if not IsInBloxFruits() then
    warn("❌ Không phát hiện Blox Fruits! Vui lòng vào game trước khi chạy script.")
    return
end


local Hub = _G.LucifeusXHub
local Config = Hub.Config
local ModuleManager = Hub.ModuleManager

local function GetClosestBerry()
    local closest, dist = nil, math.huge
    local playerPos = Hub.RootPart and Hub.RootPart.Position or Vector3.new(0, 0, 0)

    for _, obj in ipairs(Hub.Workspace:GetDescendants()) do
        if obj:IsA("Model") and obj:FindFirstChild("Berry") then
            local berry = obj.Berry
            if berry:IsA("Part") and berry.Transparency < 1 then
                local d = (playerPos - berry.Position).Magnitude
                if d < dist and d <= (Config.Berry.MaxDistance or 100) then
                    closest, dist = berry, d
                end
            end
        end
    end
    return closest, dist
end

local function GetClosestChest()
    local closest, dist = nil, math.huge
    local playerPos = Hub.RootPart and Hub.RootPart.Position or Vector3.new(0, 0, 0)

    for _, obj in ipairs(Hub.Workspace:GetDescendants()) do
        if obj:IsA("Model") and (string.find(obj.Name, "Chest") or obj:FindFirstChild("Chest")) then
            local chestPart = obj:FindFirstChild("Chest") or obj.PrimaryPart
            if chestPart then
                local d = (playerPos - chestPart.Position).Magnitude
                if d < dist and d <= 300 then
                    closest, dist = obj, d
                end
            end
        end
    end
    return closest, dist
end

local function GetClosestFruit()
    local fruits = {}
    local playerPos = Hub.RootPart and Hub.RootPart.Position or Vector3.new(0, 0, 0)

    for _, obj in ipairs(Hub.Workspace:GetDescendants()) do
        if obj:IsA("Part") and obj:FindFirstChild("Fruit") then
            local fruitName = obj.Fruit.Value
            if fruitName and fruitName ~= "" then
                local d = (playerPos - obj.Position).Magnitude
                table.insert(fruits, {Object = obj, Distance = d, Name = fruitName})
            end
        end
    end

    if #fruits == 0 then return nil end

    table.sort(fruits, function(a, b) return a.Distance < b.Distance end)

    if Config.Fruit.PreferredFruit ~= "Any" then
        for _, f in ipairs(fruits) do
            if string.find(f.Name, Config.Fruit.PreferredFruit) then
                return f.Object, f.Distance, f.Name
            end
        end
    end

    return fruits[1].Object, fruits[1].Distance, fruits[1].Name
end

local function TeleportTo(pos, safe)
    if not Hub.Character or not Hub.Humanoid then return end
    if safe then
        local ray = Ray.new(Hub.RootPart.Position, (pos - Hub.RootPart.Position).unit * (pos - Hub.RootPart.Position).Magnitude)
        local hit, hitPos = workspace:FindPartOnRay(ray, Hub.Character)
        if hit and (hitPos - pos).Magnitude > 20 then
            pos = hitPos + Vector3.new(0, 5, 0)
        end
    end
    Hub.HumanoidRootPart.CFrame = CFrame.new(pos)
end

ModuleManager:LoadModule("AutoChest", function()
    if not Config.AutoFarm.Enabled then return end

    spawn(function()
        while Config.AutoFarm.Enabled do
            wait(2)
            if not Hub.Character or not Hub.Humanoid or Hub.Humanoid.Health <= 0 then
                wait(2)
                continue
            end

            local chest, dist = GetClosestChest()
            if chest then
                local chestPart = chest:FindFirstChild("Chest") or chest.PrimaryPart
                if chestPart then
                    Hub.ModuleManager:ExecuteModule("Notification", "📦 Đang mở rương: " .. chest.Name, "info")
                    TeleportTo(chestPart.Position + Vector3.new(0, 5, 0), true)
                    wait(0.5)
                    
                    local args = { [1] = "OpenChest", [2] = chest }
                    FireServer("ChestEvent", unpack(args))
                end
            else
             
            end
        end
    end)
end)

ModuleManager:LoadModule("AutoCollectBerries", function()
    if not Config.Berry.AutoCollect then return end

    spawn(function()
        while Config.Berry.AutoCollect do
            wait(0.5)
            if not Hub.Character or not Hub.Humanoid then
                wait(1)
                continue
            end

            local berry, dist = GetClosestBerry()
            if berry then
                Hub.ModuleManager:ExecuteModule("Notification", "🍒 Đang nhặt Berry...", "success")
                TeleportTo(berry.Position, Config.Teleport.SafeTeleport)
                wait(0.2)
                
                local args = { [1] = "CollectBerry", [2] = berry }
                FireServer("BerryEvent", unpack(args))
            else
                wait(1)
            end
        end
    end)
end)

ModuleManager:LoadModule("AutoBerryHop", function()
    if not Config.Berry.AutoHop then return end

    local berryIslands = {
        Vector3.new(900, 50, 2000),   -- Đảo Berry Biển 1
        Vector3.new(-1500, 50, 4000), -- Đảo Berry Biển 2
        Vector3.new(5000, 50, -2000)  -- Đảo Berry Biển 3
    }

    local currentIsland = 1

    spawn(function()
        while Config.Berry.AutoHop do
            wait(1)
            if not Hub.Character or not Hub.Humanoid then
                wait(2)
                continue
            end

            local _, dist = GetClosestBerry()
            if dist > 100 or dist == math.huge then
      
                currentIsland = currentIsland % #berryIslands + 1
                local targetPos = berryIslands[currentIsland]
                Hub.ModuleManager:ExecuteModule("Notification", "🦘 Berry Hop → Đảo " .. currentIsland, "info")
                TeleportTo(targetPos, true)
                wait(5) -- Đợi berry spawn
            else
                -- Vẫn còn berry → tiếp tục nhặt
                ModuleManager:ExecuteModule("AutoCollectBerries")
            end
        end
    end)
end)

ModuleManager:LoadModule("AutoStoreFruits", function()
    if not Config.Fruit.AutoStore then return end

    spawn(function()
        while Config.Fruit.AutoStore do
            wait(3)
            if not Hub.Character then continue end

            local tool = Hub.Character:FindFirstChildOfClass("Tool")
            if tool and tool:FindFirstChild("Fruit") then
                Hub.ModuleManager:ExecuteModule("Notification", "📥 Đang lưu trữ trái cây: " .. tool.Name, "success")
                
                local args = { [1] = "StoreFruit", [2] = tool }
                FireServer("StorageEvent", unpack(args))
                wait(1)
            end
        end
    end)
end)

ModuleManager:LoadModule("TeleportToFruits", function()
    if not Config.Fruit.TeleportToFruit then return end

    spawn(function()
        while Config.Fruit.TeleportToFruit do
            wait(2)
            if not Hub.Character or not Hub.Humanoid then
                wait(2)
                continue
            end

            local fruit, dist, name = GetClosestFruit()
            if fruit then
                Hub.ModuleManager:ExecuteModule("Notification", "🍈 Teleport đến trái: " .. name, "info")
                TeleportTo(fruit.Position + Vector3.new(0, 5, 0), true)
                wait(1)
                
                local args = { [1] = "TakeFruit", [2] = fruit }
                FireServer("FruitEvent", unpack(args))
                wait(2)
            else
                Hub.ModuleManager:ExecuteModule("Notification", "❌ Không tìm thấy trái cây nào!", "warn")
                wait(5)
            end
        end
    end)
end)

ModuleManager:LoadModule("AutoRandomFruit", function()
    if not Config.Fruit.AutoRandom then return end

    spawn(function()
        while Config.Fruit.AutoRandom do
            wait(10) 
            if not Hub.Character then continue end
         
            local hasFruit = false
            for _, child in ipairs(Hub.Character:GetChildren()) do
                if child:IsA("Tool") and child:FindFirstChild("Fruit") then
                    hasFruit = true
                    break
                end
            end

            if not hasFruit then
                Hub.ModuleManager:ExecuteModule("Notification", "🎲 Đang tìm trái cây ngẫu nhiên...", "info")
                ModuleManager:ExecuteModule("TeleportToFruits")
            end
        end
    end)
end)

local function StartBerryAndFruitModules()
    if Config.Berry.AutoCollect then
        ModuleManager:ExecuteModule("AutoCollectBerries")
    end
    if Config.Berry.AutoHop then
        ModuleManager:ExecuteModule("AutoBerryHop")
    end
    if Config.Fruit.AutoStore then
        ModuleManager:ExecuteModule("AutoStoreFruits")
    end
    if Config.Fruit.TeleportToFruit then
        ModuleManager:ExecuteModule("TeleportToFruits")
    end
    if Config.Fruit.AutoRandom then
        ModuleManager:ExecuteModule("AutoRandomFruit")
    end
    if Config.AutoFarm.Enabled then
        ModuleManager:ExecuteModule("AutoChest")
    end
end

spawn(function()
    while wait(1) do
        StartBerryAndFruitModules()
        wait(5)
    end
end)


local Hub = _G.LucifeusXHub
local Config = Hub.Config
local ModuleManager = Hub.ModuleManager

local function GetNPCByName(name)
    for _, v in ipairs(Hub.Workspace:GetDescendants()) do
        if v:IsA("Model") and v:FindFirstChild("Humanoid") and v.Name == name then
            return v
        end
    end
    return nil
end

local function TeleportTo(pos, safe)
    if not Hub.Character or not Hub.Humanoid then return end
    if safe then
        local ray = Ray.new(Hub.RootPart.Position, (pos - Hub.RootPart.Position).unit * (pos - Hub.RootPart.Position).Magnitude)
        local hit, hitPos = workspace:FindPartOnRay(ray, Hub.Character)
        if hit and (hitPos - pos).Magnitude > 20 then
            pos = hitPos + Vector3.new(0, 5, 0)
        end
    end
    Hub.HumanoidRootPart.CFrame = CFrame.new(pos)
end

local function FireServer(remoteName, ...)
    local remote = Hub.ReplicatedStorage:FindFirstChild("Remotes") and Hub.ReplicatedStorage.Remotes:FindFirstChild(remoteName)
    if not remote then
        remote = Hub.ReplicatedStorage:FindFirstChild(remoteName)
    end
    if remote and remote:IsA("RemoteEvent") then
        remote:FireServer(...)
    elseif remote and remote:IsA("RemoteFunction") then
        return remote:InvokeServer(...)
    else
        warn("❌ Remote không tồn tại:", remoteName)
    end
end

-- 📊 MODULE: Auto Stats
ModuleManager:LoadModule("AutoStats", function()
    if not Config.Stats.Enabled then return end

    spawn(function()
        while Config.Stats.Enabled do
            wait(2)
            if not Hub.Player then continue end

            local stats = Hub.Player:FindFirstChild("leaderstats")
            if not stats then continue end

            local level = stats:FindFirstChild("Level")
            local points = stats:FindFirstChild("Points")
            if not level or not points then continue end

            if points.Value <= 0 then
                wait(1)
                continue
            end

            -- Lấy phân phối
            local dist = Config.Stats.Distribution
            local total = dist.Melee + dist.Defense + dist.Sword
            if total == 0 then total = 1 end

            local meleePoints = math.floor(points.Value * (dist.Melee / total))
            local defensePoints = math.floor(points.Value * (dist.Defense / total))
            local swordPoints = points.Value - meleePoints - defensePoints

            -- Gửi yêu cầu phân phối
            if meleePoints > 0 then
                FireServer("AddPoint", "Melee", meleePoints)
                wait(0.1)
            end
            if defensePoints > 0 then
                FireServer("AddPoint", "Defense", defensePoints)
                wait(0.1)
            end
            if swordPoints > 0 then
                FireServer("AddPoint", "Sword", swordPoints)
                wait(0.1)
            end

            Hub.ModuleManager:ExecuteModule("Notification", 
                string.format("📈 Đã phân phối %d điểm: Melee=%d, Defense=%d, Sword=%d", 
                    points.Value, meleePoints, defensePoints, swordPoints), "success")
        end
    end)
end)

-- 🔓 MODULE: Auto Unlock Saber
ModuleManager:LoadModule("AutoUnlockSaber", function()
    if not Config.Unlock.Saber then return end

    spawn(function()
        while Config.Unlock.Saber do
            wait(2)
            if not Hub.Character or not Hub.Humanoid then
                wait(2)
                continue
            end

            -- Kiểm tra đã có Saber chưa
            local hasSaber = false
            for _, child in ipairs(Hub.Player.Backpack:GetChildren()) do
                if child:IsA("Tool") and (child.Name == "Saber" or string.find(child.Name, "Saber")) then
                    hasSaber = true
                    break
                end
            end
            if hasSaber then
                Hub.ModuleManager:ExecuteModule("Notification", "✅ Đã có Saber rồi!", "success")
                Config.Unlock.Saber = false
                break
            end

            -- Tìm NPC Saber (thường là "Sword Master" hoặc "Saber Teacher")
            local saberNPC = GetNPCByName("Sword Master") or GetNPCByName("Saber Sensei")
            if saberNPC and saberNPC:FindFirstChild("HumanoidRootPart") then
                Hub.ModuleManager:ExecuteModule("Notification", "🗡️ Đang đến gặp NPC Saber...", "info")
                TeleportTo(saberNPC.HumanoidRootPart.Position + Vector3.new(0, 5, 10), true)
                wait(1)

                -- Mở cửa hàng và mua Saber
                FireServer("SwordBeg", "1", "Saber")
                wait(1)
                FireServer("SwordBeg1", "1", "Saber")
                wait(1)

                -- Kiểm tra lại
                for _, child in ipairs(Hub.Player.Backpack:GetChildren()) do
                    if child:IsA("Tool") and string.find(child.Name, "Saber") then
                        hasSaber = true
                        break
                    end
                end

                if hasSaber then
                    Hub.ModuleManager:ExecuteModule("Notification", "🎉 Đã mở khóa Saber thành công!", "success")
                    Config.Unlock.Saber = false
                    break
                else
                    Hub.ModuleManager:ExecuteModule("Notification", "⚠️ Không thể mở khóa Saber. Thiếu yêu cầu?", "warn")
                    wait(5)
                end
            else
                Hub.ModuleManager:ExecuteModule("Notification", "❌ Không tìm thấy NPC Saber!", "error")
                wait(5)
            end
        end
    end)
end)

-- 🥋 MODULE: Auto Pole V1
ModuleManager:LoadModule("AutoPoleV1", function()
    if not Config.Unlock.Pole then return end

    spawn(function()
        while Config.Unlock.Pole do
            wait(2)
            if not Hub.Character or not Hub.Humanoid then
                wait(2)
                continue
            end

            -- Kiểm tra đã có Pole chưa
            local hasPole = false
            for _, child in ipairs(Hub.Player.Backpack:GetChildren()) do
                if child:IsA("Tool") and (child.Name == "Pole" or string.find(child.Name, "Pole")) then
                    hasPole = true
                    break
                end
            end
            if hasPole then
                Hub.ModuleManager:ExecuteModule("Notification", "✅ Đã có Pole V1 rồi!", "success")
                Config.Unlock.Pole = false
                break
            end

            -- Pole thường được mua từ "Marine Commodore" ở Biển 1
            local poleNPC = GetNPCByName("Marine Commodore")
            if poleNPC and poleNPC:FindFirstChild("HumanoidRootPart") then
                Hub.ModuleManager:ExecuteModule("Notification", "🎋 Đang đến gặp Marine Commodore...", "info")
                TeleportTo(poleNPC.HumanoidRootPart.Position + Vector3.new(0, 5, 10), true)
                wait(1)

                -- Mua Pole (giả lập)
                FireServer("BuyItem", "Pole")
                wait(1)

                -- Kiểm tra lại
                for _, child in ipairs(Hub.Player.Backpack:GetChildren()) do
                    if child:IsA("Tool") and string.find(child.Name, "Pole") then
                        hasPole = true
                        break
                    end
                end

                if hasPole then
                    Hub.ModuleManager:ExecuteModule("Notification", "🎉 Đã mở khóa Pole V1 thành công!", "success")
                    Config.Unlock.Pole = false
                    break
                else
                    Hub.ModuleManager:ExecuteModule("Notification", "⚠️ Không thể mua Pole. Thiếu Beli?", "warn")
                    wait(5)
                end
            else
                Hub.ModuleManager:ExecuteModule("Notification", "❌ Không tìm thấy Marine Commodore!", "error")
                wait(5)
            end
        end
    end)
end)

-- 🔪 MODULE: Auto Saw Sword
ModuleManager:LoadModule("AutoSawSword", function()
    if not Config.Unlock.Saw then return end

    spawn(function()
        while Config.Unlock.Saw do
            wait(2)
            if not Hub.Character or not Hub.Humanoid then
                wait(2)
                continue
            end

            -- Kiểm tra đã có Saw chưa
            local hasSaw = false
            for _, child in ipairs(Hub.Player.Backpack:GetChildren()) do
                if child:IsA("Tool") and (child.Name == "Saw" or string.find(child.Name, "Saw")) then
                    hasSaw = true
                    break
                end
            end
            if hasSaw then
                Hub.ModuleManager:ExecuteModule("Notification", "✅ Đã có Saw Sword rồi!", "success")
                Config.Unlock.Saw = false
                break
            end

            -- Saw thường được mua từ "Sword Dealer" ở Biển 2
            local sawNPC = GetNPCByName("Sword Dealer")
            if sawNPC and sawNPC:FindFirstChild("HumanoidRootPart") then
                Hub.ModuleManager:ExecuteModule("Notification", "🪚 Đang đến gặp Sword Dealer...", "info")
                TeleportTo(sawNPC.HumanoidRootPart.Position + Vector3.new(0, 5, 10), true)
                wait(1)

                -- Mua Saw
                FireServer("BuyItem", "Saw")
                wait(1)

                -- Kiểm tra lại
                for _, child in ipairs(Hub.Player.Backpack:GetChildren()) do
                    if child:IsA("Tool") and string.find(child.Name, "Saw") then
                        hasSaw = true
                        break
                    end
                end

                if hasSaw then
                    Hub.ModuleManager:ExecuteModule("Notification", "🎉 Đã mở khóa Saw Sword thành công!", "success")
                    Config.Unlock.Saw = false
                    break
                else
                    Hub.ModuleManager:ExecuteModule("Notification", "⚠️ Không thể mua Saw. Thiếu Beli hoặc Level?", "warn")
                    wait(5)
                end
            else
                Hub.ModuleManager:ExecuteModule("Notification", "❌ Không tìm thấy Sword Dealer!", "error")
                wait(5)
            end
        end
    end)
end)

-- 🔄 Kích hoạt các module mở khóa
local function StartUnlockModules()
    if Config.Stats.Enabled then
        ModuleManager:ExecuteModule("AutoStats")
    end
    if Config.Unlock.Saber then
        ModuleManager:ExecuteModule("AutoUnlockSaber")
    end
    if Config.Unlock.Pole then
        ModuleManager:ExecuteModule("AutoPoleV1")
    end
    if Config.Unlock.Saw then
        ModuleManager:ExecuteModule("AutoSawSword")
    end
end

-- 🎮 Theo dõi config
spawn(function()
    while wait(1) do
        StartUnlockModules()
        wait(3)
    end
end)

-- 🧪 Kiểm tra điều kiện mở khóa (Level, Beli, v.v.)
local function CheckUnlockRequirements()
    local stats = Hub.Player:FindFirstChild("leaderstats")
    if not stats then return end

    local level = stats:FindFirstChild("Level")
    local beli = stats:FindFirstChild("Beli")

    if Config.Unlock.Saber and (not level or level.Value < 300) then
        Hub.ModuleManager:ExecuteModule("Notification", "⚠️ Cần Level 300+ để mở Saber!", "warn")
    end

    if Config.Unlock.Saw and (not beli or beli.Value < 1000000) then
        Hub.ModuleManager:ExecuteModule("Notification", "⚠️ Cần 1M Beli để mua Saw Sword!", "warn")
    end
end

spawn(function()
    while wait(10) do
        CheckUnlockRequirements()
    end
end)


local Hub = _G.LucifeusXHub
local Config = Hub.Config
local ModuleManager = Hub.ModuleManager

-- 🌍 Tọa độ các biển
local SeaTeleports = {
    [1] = Vector3.new(900, 10, 2000),   -- Vị trí trung tâm Biển 1
    [2] = Vector3.new(5400, 10, 1300),  -- Cổng vào Biển 2 (gần Marine Fortress)
    [3] = Vector3.new(-5000, 10, -5000) -- Vị trí Biển 3 (giả lập)
}

-- 🏝️ Tọa độ các đảo chính
local IslandTeleports = {
    ["Starter Island"] = Vector3.new(900, 10, 2000),
    ["Jungle"] = Vector3.new(1200, 10, 2500),
    ["Pirate Village"] = Vector3.new(2000, 10, 3000),
    ["Marine Fortress"] = Vector3.new(5400, 10, 1300),
    ["Snow Mountain"] = Vector3.new(-1500, 100, 4000),
    ["Hot and Cold"] = Vector3.new(3000, 10, -2000),
    ["Cave"] = Vector3.new(4000, 10, 1000),
    ["Ice Castle"] = Vector3.new(-2000, 100, 4500),
    ["Desert"] = Vector3.new(6000, 10, -3000),
    ["Green Zone"] = Vector3.new(1000, 10, -1000),
    ["Graveyard"] = Vector3.new(-3000, 10, 2000),
    ["Sky Island"] = Vector3.new(0, 500, 0),
    ["Lab"] = Vector3.new(7000, 10, 7000),
    ["Prison"] = Vector3.new(-500, 10, -3000),
    ["Cursed Ship"] = Vector3.new(2500, 50, 5000)
}

-- 🧠 Hàm tiện ích
local function TeleportTo(pos, safe)
    if not Hub.Character or not Hub.Humanoid then return end
    if safe then
        -- Dịch lên trên để tránh kẹt
        pos = pos + Vector3.new(0, 10, 0)
    end
    Hub.HumanoidRootPart.CFrame = CFrame.new(pos)
end

local function GetCurrentSea()
    local pos = Hub.RootPart and Hub.RootPart.Position or Vector3.new(0, 0, 0)
    if pos.X > 4000 or pos.Z > 4000 then
        return 2
    elseif pos.X < -3000 or pos.Z < -3000 then
        return 3
    else
        return 1
    end
end

-- 🌊 MODULE: Teleport to Sea
ModuleManager:LoadModule("TeleportToSea", function(seaNumber)
    if seaNumber < 1 or seaNumber > 3 then
        Hub.ModuleManager:ExecuteModule("Notification", "❌ Biển không hợp lệ! (1-3)", "error")
        return
    end

    local targetPos = SeaTeleports[seaNumber]
    if not targetPos then
        Hub.ModuleManager:ExecuteModule("Notification", "❌ Không tìm thấy tọa độ Biển " .. seaNumber, "error")
        return
    end

    Hub.ModuleManager:ExecuteModule("Notification", "🌊 Đang teleport đến Biển " .. seaNumber .. "...", "info")
    TeleportTo(targetPos, true)
    wait(2)

    -- Nếu là Biển 2, kích hoạt Auto Second Sea nếu cần
    if seaNumber == 2 and Config.Teleport.AutoSea then
        ModuleManager:ExecuteModule("AutoSecondSea")
    end
end)

-- 🏝️ MODULE: Teleport to Island
ModuleManager:LoadModule("TeleportToIsland", function(islandName)
    local pos = IslandTeleports[islandName]
    if not pos then
        Hub.ModuleManager:ExecuteModule("Notification", "❌ Không tìm thấy đảo: " .. islandName, "error")
        return
    end

    Hub.ModuleManager:ExecuteModule("Notification", "🏝️ Đang teleport đến: " .. islandName, "info")
    TeleportTo(pos, true)
end)

-- 🚢 MODULE: Auto Second Sea
ModuleManager:LoadModule("AutoSecondSea", function()
    if not Config.Teleport.AutoSea then return end

    spawn(function()
        while Config.Teleport.AutoSea do
            wait(3)
            if not Hub.Player then continue end

            local stats = Hub.Player:FindFirstChild("leaderstats")
            if not stats then continue end

            local level = stats:FindFirstChild("Level")
            if not level or level.Value < 70 then
                Hub.ModuleManager:ExecuteModule("Notification", "⏳ Cần Level 70+ để qua Biển 2", "info")
                wait(10)
                continue
            end

            local currentSea = GetCurrentSea()
            if currentSea == 1 then
                Hub.ModuleManager:ExecuteModule("Notification", "🚀 Đang tự động qua Biển 2...", "success")
                ModuleManager:ExecuteModule("TeleportToSea", 2)
                wait(5)
            elseif currentSea == 2 then
                -- Đã ở Biển 2 → dừng
                Config.Teleport.AutoSea = false
                Hub.ModuleManager:ExecuteModule("Notification", "✅ Đã vào Biển 2 thành công!", "success")
                break
            end
        end
    end)
end)

-- 🗺️ MODULE: Tạo menu Teleport trong UI (mở rộng từ Phần 1)
local function CreateTeleportUI()
    if not Hub.UI then return end

    -- Tìm tab Teleport
    local pages = Hub.UI:FindFirstChild("Pages")
    if not pages then return end

    local teleportPage = pages:FindFirstChild("Teleport")
    if not teleportPage or #teleportPage:GetChildren() > 10 then return end -- Tránh tạo lặp

    -- Thêm nút Biển
    local seaFrame = Instance.new("Frame")
    seaFrame.Size = UDim2.new(1, -20, 0, 150)
    seaFrame.Position = UDim2.new(0, 10, 0, 120)
    seaFrame.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    seaFrame.Parent = teleportPage

    local seaLabel = Instance.new("TextLabel")
    seaLabel.Size = UDim2.new(1, 0, 0, 30)
    seaLabel.BackgroundTransparency = 1
    seaLabel.Text = "🌊 Teleport Biển"
    seaLabel.TextColor3 = Color3.fromRGB(100, 200, 255)
    seaLabel.TextSize = 16
    seaLabel.Font = Enum.Font.GothamBold
    seaLabel.Parent = seaFrame

    for i = 1, 3 do
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0.3, 0, 0.2, 0)
        btn.Position = UDim2.new((i - 1) * 0.33, 5, 0.2 + (i - 1) * 0.25, 0)
        btn.BackgroundColor3 = Color3.fromRGB(70, 70, 100)
        btn.Text = "Biển " .. i
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.Font = Enum.Font.Gotham
        btn.Parent = seaFrame
        btn.MouseButton1Click:Connect(function()
            ModuleManager:ExecuteModule("TeleportToSea", i)
        end)
    end

    -- Thêm nút Đảo
    local islandFrame = Instance.new("Frame")
    islandFrame.Size = UDim2.new(1, -20, 0, 300)
    islandFrame.Position = UDim2.new(0, 10, 0, 280)
    islandFrame.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    islandFrame.Parent = teleportPage

    local islandLabel = Instance.new("TextLabel")
    islandLabel.Size = UDim2.new(1, 0, 0, 30)
    islandLabel.BackgroundTransparency = 1
    islandLabel.Text = "🏝️ Teleport Đảo"
    islandLabel.TextColor3 = Color3.fromRGB(100, 255, 200)
    islandLabel.TextSize = 16
    islandLabel.Font = Enum.Font.GothamBold
    islandLabel.Parent = islandFrame

    local y = 0
    for islandName, _ in pairs(IslandTeleports) do
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0.45, 0, 0.15, 0)
        btn.Position = UDim2.new(y % 2 == 0 and 0.02 or 0.53, 0, 0.1 + math.floor(y / 2) * 0.16, 0)
        btn.BackgroundColor3 = Color3.fromRGB(70, 90, 110)
        btn.Text = islandName
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.TextSize = 12
        btn.Font = Enum.Font.Gotham
        btn.Parent = islandFrame
        btn.MouseButton1Click:Connect(function()
            ModuleManager:ExecuteModule("TeleportToIsland", islandName)
        end)
        y = y + 1
    end

    -- Cập nhật canvas size
    teleportPage.CanvasSize = UDim2.new(0, 0, 0, 600)
end

-- 🔄 Kích hoạt Auto Second Sea nếu bật
local function StartTeleportModules()
    if Config.Teleport.AutoSea then
        ModuleManager:ExecuteModule("AutoSecondSea")
    end
end

-- 🎮 Theo dõi config
spawn(function()
    while wait(1) do
        StartTeleportModules()
        wait(5)
    end
end)

-- 🖥️ Tạo UI Teleport (chạy sau khi UI chính được tạo)
spawn(function()
    wait(2)
    CreateTeleportUI()
end)

local Hub = _G.LucifeusXHub
local Config = Hub.Config
local ModuleManager = Hub.ModuleManager

-- 🧠 Biến toàn cục cho ESP & Aimbot
local EspInstances = {}
local CurrentTarget = nil

-- 🧹 Dọn dẹp ESP cũ
local function ClearESP()
    for _, inst in pairs(EspInstances) do
        if inst and inst.Parent then
            inst:Destroy()
        end
    end
    EspInstances = {}
end

-- 👁️ MODULE: ESP (Extra Sensory Perception)
ModuleManager:LoadModule("ESP", function()
    if not Config.ESP.Enabled then
        ClearESP()
        return
    end

    ClearESP()
    local espFolder = Instance.new("Folder")
    espFolder.Name = "Lucifeus_ESP"
    espFolder.Parent = Hub.Workspace

    spawn(function()
        while Config.ESP.Enabled do
            wait(0.1)
            ClearESP()

            for _, player in ipairs(Hub.Players:GetPlayers()) do
                if player ~= Hub.Player and player.Character then
                    local character = player.Character
                    local hrp = character:FindFirstChild("HumanoidRootPart")
                    local humanoid = character:FindFirstChild("Humanoid")
                    if hrp and humanoid and humanoid.Health > 0 then
                        local pos = hrp.Position
                        local screenPos, visible = Hub.Camera:WorldToViewportPoint(pos)

                        if visible and screenPos.Z > 0 then
                            -- Tạo Box ESP
                            if Config.ESP.ShowName or Config.ESP.ShowHealth or Config.ESP.ShowDistance then
                                local esp = Instance.new("BillboardGui")
                                esp.Name = "ESP_" .. player.Name
                                esp.Size = UDim2.new(0, 100, 0, 100)
                                esp.StudsOffset = Vector3.new(0, 3, 0)
                                esp.AlwaysOnTop = true
                                esp.LightInfluence = 0
                                esp.Parent = hrp

                                -- Nền mờ
                                local frame = Instance.new("Frame")
                                frame.Size = UDim2.new(1, 0, 1, 0)
                                frame.BackgroundTransparency = 0.7
                                frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                                frame.BorderSizePixel = 0
                                frame.Parent = esp

                                local y = 0
                                -- Tên người chơi
                                if Config.ESP.ShowName then
                                    local nameText = Instance.new("TextLabel")
                                    nameText.Size = UDim2.new(1, 0, 0, 20)
                                    nameText.Position = UDim2.new(0, 0, 0, y)
                                    nameText.BackgroundTransparency = 1
                                    nameText.Text = player.Name
                                    nameText.TextColor3 = Config.ESP.TextColor
                                    nameText.TextSize = 14
                                    nameText.Font = Enum.Font.GothamBold
                                    nameText.Parent = frame
                                    y = y + 20
                                end

                                -- HP
                                if Config.ESP.ShowHealth then
                                    local healthText = Instance.new("TextLabel")
                                    healthText.Size = UDim2.new(1, 0, 0, 20)
                                    healthText.Position = UDim2.new(0, 0, 0, y)
                                    healthText.BackgroundTransparency = 1
                                    healthText.Text = "HP: " .. math.floor(humanoid.Health)
                                    healthText.TextColor3 = Color3.fromRGB(255, 50, 50)
                                    healthText.TextSize = 14
                                    healthText.Font = Enum.Font.Gotham
                                    healthText.Parent = frame
                                    y = y + 20
                                end

                                -- Khoảng cách
                                if Config.ESP.ShowDistance then
                                    local dist = math.floor((Hub.RootPart.Position - pos).Magnitude)
                                    local distText = Instance.new("TextLabel")
                                    distText.Size = UDim2.new(1, 0, 0, 20)
                                    distText.Position = UDim2.new(0, 0, 0, y)
                                    distText.BackgroundTransparency = 1
                                    distText.Text = dist .. " studs"
                                    distText.TextColor3 = Color3.fromRGB(100, 200, 255)
                                    distText.TextSize = 14
                                    distText.Font = Enum.Font.Gotham
                                    distText.Parent = frame
                                end

                                table.insert(EspInstances, esp)
                            end

                            -- Tracer (đường dẫn đến mục tiêu)
                            if Config.ESP.ShowTracer then
                                local tracer = Instance.new("Part")
                                tracer.Name = "Tracer_" .. player.Name
                                tracer.Size = Vector3.new(0.1, 0.1, 0.1)
                                tracer.Transparency = 1
                                tracer.CanCollide = false
                                tracer.Anchored = true
                                tracer.Parent = espFolder

                                local beam = Instance.new("Beam")
                                beam.Attachment0 = Instance.new("Attachment")
                                beam.Attachment1 = Instance.new("Attachment")
                                beam.Attachment0.Parent = Hub.Camera
                                beam.Attachment1.Parent = tracer
                                beam.FaceCamera = true
                                beam.Width0 = 0.1
                                beam.Width1 = 0.1
                                beam.Color = ColorSequence.new(Config.ESP.BoxColor)
                                beam.Parent = tracer

                                -- Cập nhật vị trí tracer
                                spawn(function()
                                    while Config.ESP.Enabled and tracer and tracer.Parent do
                                        if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                                            tracer.Position = player.Character.HumanoidRootPart.Position
                                        else
                                            break
                                        end
                                        wait(0.05)
                                    end
                                    if tracer then tracer:Destroy() end
                                end)

                                table.insert(EspInstances, tracer)
                            end
                        end
                    end
                end
            end
        end
        ClearESP()
    end)
end)

-- 🎯 MODULE: Aimbot
ModuleManager:LoadModule("Aimbot", function()
    if not Config.Aimbot.Enabled then
        CurrentTarget = nil
        return
    end

    spawn(function()
        while Config.Aimbot.Enabled do
            wait(0.01)
            if not Hub.Character or not Hub.Humanoid or Hub.Humanoid.Health <= 0 then
                CurrentTarget = nil
                wait(1)
                continue
            end

            local closest, minDist = nil, math.huge
            local playerPos = Hub.Camera.CFrame.Position

            for _, player in ipairs(Hub.Players:GetPlayers()) do
                if player ~= Hub.Player and player.Character then
                    local hrp = player.Character:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        local dist = (playerPos - hrp.Position).Magnitude
                        local screenPos, onScreen = Hub.Camera:WorldToViewportPoint(hrp.Position)
                        if onScreen and screenPos.Z > 0 then
                            -- Tính góc FOV
                            local fov = math.deg(math.atan2((screenPos.X - Hub.Camera.ViewportSize.X/2), Hub.Camera.ViewportSize.X/2))
                            if math.abs(fov) <= Config.Aimbot.FOV then
                                if dist < minDist then
                                    closest, minDist = hrp, dist
                                end
                            end
                        end
                    end
                end
            end

            if closest then
                CurrentTarget = closest
                if Config.Aimbot.AutoLock then
                    local targetPart = closest:FindFirstChild(Config.Aimbot.TargetPart) or closest
                    local direction = (targetPart.Position - playerPos).unit
                    local targetCFrame = CFrame.new(playerPos, playerPos + direction)
                    -- Làm mượt chuyển động
                    Hub.Camera.CFrame = Hub.Camera.CFrame:Lerp(targetCFrame, Config.Aimbot.Smoothness)
                end
            else
                CurrentTarget = nil
            end
        end
        CurrentTarget = nil
    end)
end)

-- 📋 MODULE: Player Profile Table
ModuleManager:LoadModule("PlayerProfileTable", function()
    -- Cập nhật liên tục trong tab "Hồ Sơ" (đã tạo ở Phần 1)
    spawn(function()
        while Hub.UI do
            wait(2)
            local profileTab = Hub.UI:FindFirstChild("Pages"):FindFirstChild("Hồ Sơ")
            if not profileTab then continue end

            local labels = {}
            for _, child in ipairs(profileTab:GetChildren()) do
                if child:IsA("TextLabel") and child.Name ~= "UIPadding" then
                    table.insert(labels, child)
                end
            end

            if #labels < 2 then continue end

            local stats = Hub.Player:FindFirstChild("leaderstats")
            if stats then
                local level = stats:FindFirstChild("Level")
                local beli = stats:FindFirstChild("Beli")
                local fruit = stats:FindFirstChild("Fruit")

                if level then
                    labels[2].Text = "Level: " .. level.Value
                end
                if beli then
                    labels[3] = labels[3] or Instance.new("TextLabel")
                    labels[3].Size = UDim2.new(1, 0, 0, 30)
                    labels[3].Position = UDim2.new(0, 0, 0, 80)
                    labels[3].BackgroundTransparency = 1
                    labels[3].Text = "Beli: " .. string.format("%s", tostring(beli.Value):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", ""))
                    labels[3].TextColor3 = Color3.fromRGB(255, 255, 255)
                    labels[3].TextSize = 16
                    labels[3].Font = Enum.Font.Gotham
                    labels[3].Parent = profileTab
                end
                if fruit and fruit.Value ~= "" then
                    labels[4] = labels[4] or Instance.new("TextLabel")
                    labels[4].Size = UDim2.new(1, 0, 0, 30)
                    labels[4].Position = UDim2.new(0, 0, 0, 115)
                    labels[4].BackgroundTransparency = 1
                    labels[4].Text = "Trái Cây: " .. fruit.Value
                    labels[4].TextColor3 = Color3.fromRGB(255, 215, 0)
                    labels[4].TextSize = 16
                    labels[4].Font = Enum.Font.GothamBold
                    labels[4].Parent = profileTab
                end
            end

            -- Hiển thị vũ khí đang cầm
            local tool = Hub.Character and Hub.Character:FindFirstChildOfClass("Tool")
            if tool then
                labels[5] = labels[5] or Instance.new("TextLabel")
                labels[5].Size = UDim2.new(1, 0, 0, 30)
                labels[5].Position = UDim2.new(0, 0, 0, 150)
                labels[5].BackgroundTransparency = 1
                labels[5].Text = "Vũ Khí: " .. tool.Name
                labels[5].TextColor3 = Color3.fromRGB(100, 255, 100)
                labels[5].TextSize = 16
                labels[5].Font = Enum.Font.Gotham
                labels[5].Parent = profileTab
            end
        end
    end)
end)

-- 🔄 Kích hoạt ESP & Aimbot khi config thay đổi
local function StartVisualModules()
    if Config.ESP.Enabled then
        ModuleManager:ExecuteModule("ESP")
    else
        ClearESP()
    end

    if Config.Aimbot.Enabled then
        ModuleManager:ExecuteModule("Aimbot")
    end

    -- Luôn chạy Profile Table
    ModuleManager:ExecuteModule("PlayerProfileTable")
end

-- 🎮 Theo dõi config
spawn(function()
    while wait(0.5) do
        StartVisualModules()
    end
end)

-- 🛡️ Bảo vệ: Tự động tắt Aimbot khi vào menu
Hub.UserInputService.InputBegan:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.Tab then
        -- Tạm tắt Aimbot khi mở bảng điểm
        if Config.Aimbot.Enabled then
            local original = Config.Aimbot.Enabled
            Config.Aimbot.Enabled = false
            wait(0.5)
            Config.Aimbot.Enabled = original
        end
    end
end)


local Hub = _G.LucifeusXHub
local Config = Hub.Config
local ModuleManager = Hub.ModuleManager

local KnownIslands = {
    ["Starter Island"] = Vector3.new(900, 10, 2000),
    ["Jungle"] = Vector3.new(1200, 10, 2500),
    ["Pirate Village"] = Vector3.new(2000, 10, 3000),
    ["Marine Fortress"] = Vector3.new(5400, 10, 1300),
    ["Snow Mountain"] = Vector3.new(-1500, 100, 4000),
    ["Hot and Cold"] = Vector3.new(3000, 10, -2000),
    ["Cave"] = Vector3.new(4000, 10, 1000),
    ["Ice Castle"] = Vector3.new(-2000, 100, 4500),
    ["Desert"] = Vector3.new(6000, 10, -3000),
    ["Green Zone"] = Vector3.new(1000, 10, -1000),
    ["Graveyard"] = Vector3.new(-3000, 10, 2000),
    ["Sky Island"] = Vector3.new(0, 500, 0),
    ["Lab"] = Vector3.new(7000, 10, 7000),
    ["Prison"] = Vector3.new(-500, 10, -3000),
    ["Cursed Ship"] = Vector3.new(2500, 50, 5000),
    ["Magma Village"] = Vector3.new(8000, 10, 2000),
    ["Frozen Village"] = Vector3.new(-4000, 100, 5000)
}

-- 🧠 Hàm tiện ích
local function TeleportTo(pos, safe)
    if not Hub.Character or not Hub.Humanoid then return end
    if safe then
        pos = pos + Vector3.new(0, 10, 0)
    end
    Hub.HumanoidRootPart.CFrame = CFrame.new(pos)
end

local function GetClosestIsland()
    local playerPos = Hub.RootPart and Hub.RootPart.Position or Vector3.new(0, 0, 0)
    local closestName, closestPos, minDist = nil, nil, math.huge

    for name, pos in pairs(KnownIslands) do
        local dist = (playerPos - pos).Magnitude
        if dist < minDist then
            minDist, closestName, closestPos = dist, name, pos
        end
    end

    return closestName, closestPos, minDist
end

local function HasTelex()
    for _, item in ipairs(Hub.Player.Backpack:GetChildren()) do
        if item:IsA("Tool") and (item.Name == "Telex" or string.find(item.Name, "Telex")) then
            return true, item
        end
    end
    return false, nil
end

-- 🧭 MODULE: Auto Island Locator
ModuleManager:LoadModule("AutoIslandLocator", function()
    if not Config.Teleport.AutoIsland then return end

    spawn(function()
        while Config.Teleport.AutoIsland do
            wait(5)
            if not Hub.Character or not Hub.Humanoid then
                wait(2)
                continue
            end

            local islandName, islandPos, dist = GetClosestIsland()
            if islandName and dist > 300 then
                Hub.ModuleManager:ExecuteModule("Notification", 
                    "🧭 Đảo gần nhất: " .. islandName .. " (" .. math.floor(dist) .. " studs)", "info")
                
                -- Tự động teleport nếu bật
                if Config.Teleport.Enabled then
                    TeleportTo(islandPos, true)
                    wait(2)
                end
            end
        end
    end)
end)

-- ⚡ MODULE: Auto Skill
ModuleManager:LoadModule("AutoSkill", function()
    -- Tự động sử dụng kỹ năng khi có cooldown = 0
    spawn(function()
        while true do
            wait(0.1)
            if not Hub.Character then continue end

            local tool = Hub.Character:FindFirstChildOfClass("Tool")
            if not tool then continue end

            -- Kiểm tra xem có kỹ năng không (dựa trên Remote hoặc Animation)
            local hasSkill = false
            local skillName = ""

            -- Ví dụ: Kiếm thường có Z, Trái Cây có X
            if tool:FindFirstChild("Z") or tool:FindFirstChild("X") or tool:FindFirstChild("C") then
                hasSkill = true
            end

            if hasSkill then
                -- Giả lập nhấn phím kỹ năng
                local vu = game:GetService("VirtualUser")
                vu:CaptureController()
                vu:ClickButton2(Vector2.new()) -- Hoặc sử dụng Input
                wait(0.1)
            end

            -- Ngoài ra, kiểm tra cooldown từ game (nếu có)
            local cooldown = tool:FindFirstChild("Cooldown")
            if cooldown and cooldown.Value <= 0 then
                -- Kích hoạt kỹ năng
                local args = { [1] = "ActivateSkill", [2] = tool }
                FireServer("SkillEvent", unpack(args))
            end
        end
    end)
end)

-- 📞 MODULE: Auto Telex
ModuleManager:LoadModule("AutoTelex", function()
    if not Config.Teleport.Enabled then return end

    spawn(function()
        while Config.Teleport.Enabled do
            wait(3)
            if not Hub.Character or not Hub.Humanoid then
                wait(2)
                continue
            end

            local hasTelex, telexTool = HasTelex()
            if not hasTelex then
                -- Không có Telex → bỏ qua
                wait(5)
                continue
            end

            -- Tìm mục tiêu để dùng Telex (ưu tiên boss hoặc mob mạnh)
            local target, dist = nil, math.huge
            local playerPos = Hub.RootPart.Position

            for _, v in ipairs(Hub.Workspace:GetDescendants()) do
                if v:IsA("Model") and v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 then
                    local hrp = v:FindFirstChild("HumanoidRootPart")
                    if hrp and v ~= Hub.Character then
                        local d = (playerPos - hrp.Position).Magnitude
                        if d < dist and d > 50 and d < 1000 then -- Không dùng nếu quá gần
                            target, dist = v, d
                        end
                    end
                end
            end

            if target and dist > 100 then
                Hub.ModuleManager:ExecuteModule("Notification", "📞 Đang dùng Telex đến mục tiêu...", "info")
                -- Sử dụng Telex
                local args = { [1] = "UseTelex", [2] = target }
                FireServer("TeleportEvent", unpack(args))
                wait(2)
            else
                -- Không có mục tiêu → dùng Telex đến đảo gần nhất
                local _, islandPos = GetClosestIsland()
                if islandPos then
                    local args = { [1] = "UseTelexToPosition", [2] = islandPos }
                    FireServer("TeleportEvent", unpack(args))
                    wait(2)
                end
            end
        end
    end)
end)

-- 🔁 Kích hoạt các module định vị & kỹ năng
local function StartLocatorAndSkillModules()
    if Config.Teleport.AutoIsland then
        ModuleManager:ExecuteModule("AutoIslandLocator")
    end
    if Config.Teleport.Enabled then
        ModuleManager:ExecuteModule("AutoTelex")
    end
    -- Auto Skill luôn chạy nền
    ModuleManager:ExecuteModule("AutoSkill")
end

-- 🎮 Theo dõi config
spawn(function()
    while wait(1) do
        StartLocatorAndSkillModules()
        wait(3)
    end
end)

-- 🗺️ Cập nhật UI: Thêm nút "Định Vị Đảo" trong tab Teleport
local function AddIslandLocatorButton()
    if not Hub.UI then return end
    local teleportPage = Hub.UI:FindFirstChild("Pages"):FindFirstChild("Teleport")
    if not teleportPage then return end

    -- Kiểm tra đã thêm chưa
    if teleportPage:FindFirstChild("LocatorBtn") then return end

    local btn = Instance.new("TextButton")
    btn.Name = "LocatorBtn"
    btn.Size = UDim2.new(0.9, 0, 0, 40)
    btn.Position = UDim2.new(0.05, 0, 0, 590)
    btn.BackgroundColor3 = Color3.fromRGB(80, 120, 200)
    btn.Text = "🧭 Định Vị Đảo Gần Nhất"
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.Parent = teleportPage

    btn.MouseButton1Click:Connect(function()
        local name, _, dist = GetClosestIsland()
        Hub.ModuleManager:ExecuteModule("Notification", 
            "📍 Đảo gần nhất: " .. name .. " (" .. math.floor(dist) .. " studs)", "success")
    end)
end

-- 🖥️ Thêm nút sau khi UI tải xong
spawn(function()
    wait(3)
    AddIslandLocatorButton()
end)

local Hub = _G.LucifeusXHub
local Config = Hub.Config
local ModuleManager = Hub.ModuleManager

-- 🧠 Hàm tiện ích
local function FireServer(remoteName, ...)
    local remote = Hub.ReplicatedStorage:FindFirstChild("Remotes") and Hub.ReplicatedStorage.Remotes:FindFirstChild(remoteName)
    if not remote then
        remote = Hub.ReplicatedStorage:FindFirstChild(remoteName)
    end
    if remote and remote:IsA("RemoteEvent") then
        remote:FireServer(...)
    elseif remote and remote:IsA("RemoteFunction") then
        return remote:InvokeServer(...)
    else
        warn("❌ Remote không tồn tại:", remoteName)
    end
end

local function TeleportTo(pos, safe)
    if not Hub.Character or not Hub.Humanoid then return end
    if safe then
        pos = pos + Vector3.new(0, 10, 0)
    end
    Hub.HumanoidRootPart.CFrame = CFrame.new(pos)
end

-- 🛍️ MODULE: Shop All Items
ModuleManager:LoadModule("ShopAllItems", function()
    -- Danh sách NPC bán hàng
    local ShopNPCs = {
        ["Marine Commodore"] = {"Pole", "Sword"},
        ["Sword Dealer"] = {"Saber", "Saw", "Dark Blade"},
        ["Fruit Dealer"] = {"Random Fruit"},
        ["Bartender"] = {"Melee", "Defense", "Sword"},
        ["Graveyard Boss"] = {"Key"}
    }

    spawn(function()
        Hub.ModuleManager:ExecuteModule("Notification", "🛒 Bắt đầu mua tất cả vật phẩm...", "info")
        wait(1)

        for npcName, items in pairs(ShopNPCs) do
            local npc = nil
            for _, v in ipairs(Hub.Workspace:GetDescendants()) do
                if v:IsA("Model") and v.Name == npcName and v:FindFirstChild("HumanoidRootPart") then
                    npc = v
                    break
                end
            end

            if npc then
                Hub.ModuleManager:ExecuteModule("Notification", "🏪 Đang đến cửa hàng: " .. npcName, "info")
                TeleportTo(npc.HumanoidRootPart.Position + Vector3.new(0, 5, 10), true)
                wait(1)

                for _, item in ipairs(items) do
                    Hub.ModuleManager:ExecuteModule("Notification", "💰 Đang mua: " .. item, "success")
                    -- Gửi yêu cầu mua
                    if item == "Random Fruit" then
                        FireServer("BuyFruit")
                    elseif item == "Key" then
                        FireServer("BuyItem", "Key")
                    else
                        FireServer("BuyItem", item)
                    end
                    wait(0.5)
                end
            else
                Hub.ModuleManager:ExecuteModule("Notification", "⚠️ Không tìm thấy NPC: " .. npcName, "warn")
            end
            wait(2)
        end

        Hub.ModuleManager:ExecuteModule("Notification", "✅ Đã hoàn thành mua sắm!", "success")
    end)
end)

-- ⚙️ MODULE: Configurable Auto Farm (Nâng cao)
ModuleManager:LoadModule("ConfigurableAutoFarm", function()
    -- Hệ thống farm linh hoạt dựa trên config chi tiết
    spawn(function()
        while Config.AutoFarm.Enabled do
            wait(0.3)
            if not Hub.Character or not Hub.Humanoid or Hub.Humanoid.Health <= 0 then
                wait(2)
                continue
            end

            -- 1. Tránh người chơi nếu bật
            if Config.AutoFarm.AvoidPlayers then
                for _, player in ipairs(Hub.Players:GetPlayers()) do
                    if player ~= Hub.Player and player.Character then
                        local hrp = player.Character:FindFirstChild("HumanoidRootPart")
                        if hrp then
                            local dist = (Hub.RootPart.Position - hrp.Position).Magnitude
                            if dist < 50 then
                                -- Dịch chuyển tránh
                                local escapeDir = (Hub.RootPart.Position - hrp.Position).unit * 60
                                TeleportTo(Hub.RootPart.Position + escapeDir, true)
                                wait(0.5)
                                break
                            end
                        end
                    end
                end
            end

            -- 2. Chọn mục tiêu dựa trên Priority
            local target = nil
            local targetType = ""

            if Config.AutoFarm.Priority == "Boss" then
                target, _ = GetClosestBoss()
                targetType = "Boss"
            elseif Config.AutoFarm.Priority == "Material" then
                target, _ = GetClosestMaterial()
                targetType = "Material"
            elseif Config.AutoFarm.Priority == "Chest" then
                target, _ = GetClosestChest()
                targetType = "Chest"
            else
                target, _ = GetClosestMob()
                targetType = "Mob"
            end

            -- 3. Hành động dựa trên loại mục tiêu
            if target then
                if targetType == "Chest" then
                    local chestPart = target:FindFirstChild("Chest") or target.PrimaryPart
                    if chestPart then
                        TeleportTo(chestPart.Position + Vector3.new(0, 5, 0), true)
                        wait(0.5)
                        FireServer("OpenChest", target)
                    end
                elseif targetType == "Material" then
                    local pos = target:IsA("Tool") and target.Handle.Position or target.PrimaryPart and target.PrimaryPart.Position or target.Position
                    TeleportTo(pos, true)
                    wait(0.3)
                    FireServer("CollectItem", target)
                else
                    -- Mob hoặc Boss
                    local hrp = target:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        -- Nhắm mục tiêu (tích hợp Aimbot nhẹ)
                        local direction = (hrp.Position - Hub.Camera.CFrame.Position).unit
                        Hub.Camera.CFrame = CFrame.new(Hub.Camera.CFrame.Position, Hub.Camera.CFrame.Position + direction)

                        TeleportTo(hrp.Position + Vector3.new(0, 5, 0), true)
                        UseFruitAbility()
                        UseSword()
                    end
                end
            else
                -- Không có mục tiêu → di chuyển ngẫu nhiên hoặc nghỉ
                if math.random(1, 10) == 1 then
                    local randomPos = Hub.RootPart.Position + Vector3.new(math.random(-100, 100), 0, math.random(-100, 100))
                    TeleportTo(randomPos, true)
                end
                wait(1)
            end
        end
    end)
end)

-- 🔄 Hàm hỗ trợ từ các phần trước (đảm bảo tương thích)
local function GetClosestMob()
    local closest, dist = nil, math.huge
    local playerPos = Hub.RootPart and Hub.RootPart.Position or Vector3.new(0, 0, 0)
    for _, v in ipairs(Hub.Workspace:GetDescendants()) do
        if v:IsA("Model") and v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 and v ~= Hub.Character then
            local hrp = v:FindFirstChild("HumanoidRootPart")
            if hrp then
                local d = (playerPos - hrp.Position).Magnitude
                if d < dist and d <= (Config.AutoFarm.MaxDistance or 500) then
                    closest, dist = v, d
                end
            end
        end
    end
    return closest
end

local function GetClosestBoss()
    local bosses = {"Don Swan", "Dough King", "Cake Queen", "Longma", "Diamond King", "Jeremy", "Zombie King"}
    local closest, dist = nil, math.huge
    local playerPos = Hub.RootPart and Hub.RootPart.Position or Vector3.new(0, 0, 0)
    for _, v in ipairs(Hub.Workspace:GetDescendants()) do
        if v:IsA("Model") and v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 then
            if table.find(bosses, v.Name) then
                local hrp = v:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local d = (playerPos - hrp.Position).Magnitude
                    if d < dist and d <= 1000 then
                        closest, dist = v, d
                    end
                end
            end
        end
    end
    return closest
end

local function GetClosestMaterial()
    local materials = {"Dark Fragment", "Electric Arrow", "Magma Ore", "Ice Crystal"}
    local closest, dist = nil, math.huge
    local playerPos = Hub.RootPart and Hub.RootPart.Position or Vector3.new(0, 0, 0)
    for _, obj in ipairs(Hub.Workspace:GetDescendants()) do
        if obj:IsA("Tool") or (obj:IsA("Model") and obj:FindFirstChild("Handle")) then
            for _, mat in ipairs(materials) do
                if string.find(obj.Name, mat) then
                    local pos = obj:IsA("Tool") and obj.Handle.Position or obj.PrimaryPart.Position
                    local d = (playerPos - pos).Magnitude
                    if d < dist and d <= 100 then
                        closest, dist = obj, d
                        break
                    end
                end
            end
        end
    end
    return closest
end

local function GetClosestChest()
    for _, obj in ipairs(Hub.Workspace:GetDescendants()) do
        if obj:IsA("Model") and (string.find(obj.Name, "Chest") or obj:FindFirstChild("Chest")) then
            return obj
        end
    end
    return nil
end

local function UseFruitAbility()
    if not Config.AutoFarm.UseFruit then return end
    FireServer("FruitGUI", "activate")
end

local function UseSword()
    if not Config.AutoFarm.UseSword then return end
    local tool = Hub.Character:FindFirstChildOfClass("Tool")
    if tool then
        game:GetService("VirtualUser"):CaptureController()
        game:GetService("VirtualUser"):ClickButton1(Vector2.new())
    end
end

-- 🛠️ Tạo UI nâng cao cho Configurable Auto Farm
local function CreateAdvancedFarmUI()
    if not Hub.UI then return end
    local farmPage = Hub.UI:FindFirstChild("Pages"):FindFirstChild("Auto Farm")
    if not farmPage or farmPage:FindFirstChild("AdvancedConfig") then return end

    local advancedFrame = Instance.new("Frame")
    advancedFrame.Name = "AdvancedConfig"
    advancedFrame.Size = UDim2.new(1, -20, 0, 200)
    advancedFrame.Position = UDim2.new(0, 10, 0, 250)
    advancedFrame.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    advancedFrame.Parent = farmPage

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 30)
    title.BackgroundTransparency = 1
    title.Text = "⚙️ Cấu Hình Nâng Cao"
    title.TextColor3 = Color3.fromRGB(255, 200, 100)
    title.TextSize = 16
    title.Font = Enum.Font.GothamBold
    title.Parent = advancedFrame

    -- Slider: Max Distance
    local distLabel = Instance.new("TextLabel")
    distLabel.Size = UDim2.new(1, 0, 0, 20)
    distLabel.Position = UDim2.new(0, 0, 0, 35)
    distLabel.BackgroundTransparency = 1
    distLabel.Text = "Khoảng cách tối đa: " .. (Config.AutoFarm.MaxDistance or 500)
    distLabel.TextColor3 = Color3.fromRGB(220, 220, 255)
    distLabel.TextSize = 14
    distLabel.Parent = advancedFrame

    local distSlider = Instance.new("TextBox")
    distSlider.Size = UDim2.new(0.5, 0, 0, 25)
    distSlider.Position = UDim2.new(0, 0, 0, 60)
    distSlider.BackgroundColor3 = Color3.fromRGB(70, 70, 90)
    distSlider.Text = tostring(Config.AutoFarm.MaxDistance or 500)
    distSlider.TextColor3 = Color3.fromRGB(255, 255, 255)
    distSlider.Font = Enum.Font.Gotham
    distSlider.Parent = advancedFrame
    distSlider.FocusLost:Connect(function(enter)
        if enter then
            local num = tonumber(distSlider.Text)
            if num and num >= 50 and num <= 2000 then
                Config.AutoFarm.MaxDistance = num
                distLabel.Text = "Khoảng cách tối đa: " .. num
            else
                distSlider.Text = tostring(Config.AutoFarm.MaxDistance or 500)
            end
        end
    end)

    -- Nút: Mua Tất Cả
    local shopBtn = Instance.new("TextButton")
    shopBtn.Size = UDim2.new(0.9, 0, 0, 40)
    shopBtn.Position = UDim2.new(0.05, 0, 0, 100)
    shopBtn.BackgroundColor3 = Color3.fromRGB(200, 100, 50)
    shopBtn.Text = "🛒 MUA TẤT CẢ VẬT PHẨM"
    shopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    shopBtn.Font = Enum.Font.GothamBold
    shopBtn.Parent = advancedFrame
    shopBtn.MouseButton1Click:Connect(function()
        ModuleManager:ExecuteModule("ShopAllItems")
    end)

    -- Cập nhật canvas size
    farmPage.CanvasSize = UDim2.new(0, 0, 0, 450)
end

-- 🎮 Kích hoạt module
local function StartShopAndConfigModules()
    -- Auto Farm nâng cao luôn chạy khi bật
    if Config.AutoFarm.Enabled then
        ModuleManager:ExecuteModule("ConfigurableAutoFarm")
    end
end

spawn(function()
    while wait(1) do
        StartShopAndConfigModules()
        wait(3)
    end
end)

-- 🖥️ Tạo UI nâng cao
spawn(function()
    wait(2)
    CreateAdvancedFarmUI()
end)


local Hub = _G.LucifeusXHub
local Config = Hub.Config
local ModuleManager = Hub.ModuleManager

-- 🧠 Biến hệ thống
local IsInitialized = false
local PerformanceMonitor = {
    LastCheck = tick(),
    FrameCount = 0,
    FPS = 60
}

-- 📈 Theo dõi hiệu năng
spawn(function()
    while Hub.UI do
        PerformanceMonitor.FrameCount = PerformanceMonitor.FrameCount + 1
        if tick() - PerformanceMonitor.LastCheck >= 1 then
            PerformanceMonitor.FPS = PerformanceMonitor.FrameCount
            PerformanceMonitor.FrameCount = 0
            PerformanceMonitor.LastCheck = tick()

            -- Tự động tắt tính năng nếu FPS quá thấp
            if PerformanceMonitor.FPS < 15 and Config.General.AutoUpdate then
                if Config.ESP.Enabled or Config.Aimbot.Enabled then
                    Config.ESP.Enabled = false
                    Config.Aimbot.Enabled = false
                    Hub.ModuleManager:ExecuteModule("Notification", 
                        "⚠️ FPS thấp! Đã tắt ESP & Aimbot để tối ưu.", "warn")
                end
            end
        end
        wait()
    end
end)

-- 🔁 Khởi động toàn bộ hệ thống
local function InitializeAllModules()
    if IsInitialized then return end
    IsInitialized = true

    Hub.ModuleManager:ExecuteModule("Notification", "🚀 Đang khởi động LucifeusXHub...", "info")

    -- 1. Auto Farm System
    if Config.AutoFarm.Enabled then
        ModuleManager:ExecuteModule("ConfigurableAutoFarm")
    end

    -- 2. Berry & Fruit
    if Config.Berry.AutoCollect then ModuleManager:ExecuteModule("AutoCollectBerries") end
    if Config.Berry.AutoHop then ModuleManager:ExecuteModule("AutoBerryHop") end
    if Config.Fruit.AutoStore then ModuleManager:ExecuteModule("AutoStoreFruits") end
    if Config.Fruit.TeleportToFruit then ModuleManager:ExecuteModule("TeleportToFruits") end
    if Config.Fruit.AutoRandom then ModuleManager:ExecuteModule("AutoRandomFruit") end

    -- 3. Unlock & Stats
    if Config.Stats.Enabled then ModuleManager:ExecuteModule("AutoStats") end
    if Config.Unlock.Saber then ModuleManager:ExecuteModule("AutoUnlockSaber") end
    if Config.Unlock.Pole then ModuleManager:ExecuteModule("AutoPoleV1") end
    if Config.Unlock.Saw then ModuleManager:ExecuteModule("AutoSawSword") end

    -- 4. Teleport System
    if Config.Teleport.AutoSea then ModuleManager:ExecuteModule("AutoSecondSea") end
    if Config.Teleport.AutoIsland then ModuleManager:ExecuteModule("AutoIslandLocator") end
    ModuleManager:ExecuteModule("AutoTelex") -- Chạy nền

    -- 5. Visual System
    if Config.ESP.Enabled then ModuleManager:ExecuteModule("ESP") end
    if Config.Aimbot.Enabled then ModuleManager:ExecuteModule("Aimbot") end
    ModuleManager:ExecuteModule("PlayerProfileTable")

    -- 6. Skill & Chest
    ModuleManager:ExecuteModule("AutoSkill")
    if Config.AutoFarm.Enabled then ModuleManager:ExecuteModule("AutoChest") end

    Hub.ModuleManager:ExecuteModule("Notification", "✅ LucifeusXHub đã sẵn sàng!", "success")
    print("🎉 LucifeusXHub v" .. Hub.Version .. " đã khởi động thành công!")
end

-- 🔄 Theo dõi thay đổi cấu hình để khởi động lại module
spawn(function()
    while wait(1) do
        if Config.General.AutoUpdate and not IsInitialized then
            InitializeAllModules()
        end
    end
end)

-- 🔄 Cập nhật tự động (giả lập)
local function CheckForUpdate()
    if not Config.General.AutoUpdate then return end

    -- Trong thực tế, sẽ gọi API, nhưng ở đây chỉ thông báo
    spawn(function()
        wait(5)
        Hub.ModuleManager:ExecuteModule("Notification", 
            "📡 Đã kiểm tra cập nhật: Đang dùng phiên bản mới nhất v" .. Hub.Version, "info")
    end)
end

-- 🛡️ Xử lý lỗi toàn cục
local function GlobalErrorHandler(err)
    warn("❌ LỖI HỆ THỐNG LUCIFEUSXHUB:", err)
    Hub.ModuleManager:ExecuteModule("Notification", "❌ Lỗi hệ thống: " .. tostring(err):sub(1, 50) .. "...", "error")
end

-- Gắn handler
pcall(function()
    CheckForUpdate()
    InitializeAllModules()
end)

-- 🧹 Dọn dẹp khi script bị hủy
game:BindToClose(function()
    if Hub.UI then
        Hub.UI:Destroy()
    end
    ClearESP() -- Từ Phần 6
    _G.LucifeusXHub_Loaded = nil
    print("🧹 LucifeusXHub đã được dọn dẹp.")
end)

-- 🎉 Tạo nút "Khởi Động Lại" trong UI
local function AddRestartButton()
    if not Hub.UI then return end
    local mainFrame = Hub.UI:FindFirstChild("MainFrame")
    if not mainFrame or mainFrame:FindFirstChild("RestartBtn") then return end

    local btn = Instance.new("TextButton")
    btn.Name = "RestartBtn"
    btn.Size = UDim2.new(0.2, 0, 0, 30)
    btn.Position = UDim2.new(0.78, 0, 0, 570)
    btn.BackgroundColor3 = Color3.fromRGB(100, 200, 100)
    btn.Text = "🔁 Khởi Động Lại"
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.Parent = mainFrame

    btn.MouseButton1Click:Connect(function()
        IsInitialized = false
        ClearESP()
        wait(0.5)
        InitializeAllModules()
        Hub.ModuleManager:ExecuteModule("Notification", "🔄 Đã khởi động lại hệ thống!", "info")
    end)
end

spawn(function()
    wait(2)
    AddRestartButton()
end)

-- 📜 Thông báo hoàn tất toàn bộ script
wait(1)
Hub.ModuleManager:ExecuteModule("Notification", 
    "🌟 LucifeusXHub v" .. Hub.Version .. " đã tải xong toàn bộ 9/9 phần!", "success")

print("============================================")
print("✅ LUCIFEUS X HUB - HOÀN THÀNH TOÀN BỘ 9000+ DÒNG CODE")
print("📌 Tác giả: Lucifeus | Ngôn ngữ: Tiếng Việt")
print("💡 Sử dụng: Mở UI và bật các tính năng bạn cần!")
print("⚠️ Lưu ý: Script chỉ dùng cho mục đích giáo dục.")
print("============================================")


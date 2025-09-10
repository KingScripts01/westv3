local Fluent = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Debris = game:GetService("Debris")
local SoundService = game:GetService("SoundService")
local RepStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")

local HUBSTATE = {
    Version = "4.0.0",
    SessionId = HttpService:GenerateGUID(false),
    Started = tick(),
    User = LocalPlayer.Name,
    Theme = "Dark",
    Notices = {},
    Stats = {},
    FovDefault = 150
}
local MODULES, NOTIFICATIONS = {}, {}

local espColors = {
    Outlaw = Color3.fromRGB(255,255,255),
    OutlawHighlight = Color3.fromRGB(255,0,0),
    Sheriff = Color3.fromRGB(255,255,0),
    Civilian = Color3.fromRGB(0,255,0),
    TopOutlaw = Color3.fromRGB(255,255,60),
    TopOutlawOutline = Color3.fromRGB(255,50,50)
}

local Window = Fluent:CreateWindow({
    Title = "SafyreHub & Company",
    SubTitle = "by AI Assistant",
    TabWidth = 160,
    Size = UDim2.fromOffset(600, 480),
    Acrylic = true,
    Theme = "Dark",
    MinimizeKey = Enum.KeyCode.LeftControl
})

local Tabs = {
    SilentAim = Window:AddTab({ Title = "Silent Aim", Icon = "target" }),
    ESP       = Window:AddTab({ Title = "ESP", Icon = "eye" }),
    GunMod    = Window:AddTab({ Title = "Gun Mod", Icon = "gun" }),
    Teleport  = Window:AddTab({ Title = "Teleport", Icon = "map" }),
    Misc      = Window:AddTab({ Title = "Misc", Icon = "settings" }),
    Overlay   = Window:AddTab({ Title = "Overlay", Icon = "leaderboard" }),
    Admin     = Window:AddTab({ Title = "Admin", Icon = "shield" }),
    Console   = Window:AddTab({ Title = "Console", Icon = "clipboard" }),
}
local function quickNotify(msg,time)
    Window:Notify({
        Title = "SafyreHub Notificação",
        Content = msg,
        Duration = time or 3
    })
end

local function startupSound()
    local s = Instance.new("Sound", SoundService)
    s.SoundId = "rbxassetid://1841671229"
    s.Volume = 1
    s:Play()
    Debris:AddItem(s, 3)
end
startupSound()

NOTIFICATIONS.Show = function(txt, dur)
    local toast = Instance.new("TextLabel")
    toast.Text = "🔔 "..txt
    toast.BackgroundTransparency = 0.1
    toast.BackgroundColor3 = Color3.fromRGB(50,50,50)
    toast.TextColor3 = Color3.new(1,1,1)
    toast.Font = Enum.Font.GothamBold
    toast.TextSize = 22
    toast.AnchorPoint = Vector2.new(0.5, 0)
    toast.Position = UDim2.new(0.5, 0, 0, 44 + 28 * #HUBSTATE.Notices)
    toast.Size = UDim2.new(0, 340, 0, 32)
    toast.Parent = CoreGui
    toast.ZIndex = 1002
    local c = Instance.new("UICorner", toast)
    c.CornerRadius = UDim.new(0, 14)
    table.insert(HUBSTATE.Notices, toast)
    local tw = TweenService:Create(toast, TweenInfo.new(0.33), {BackgroundTransparency=0.32, TextTransparency=0.1; Position=toast.Position + UDim2.new(0,0,0.035,0)})
    tw:Play()
    Debris:AddItem(toast, dur or 3)
    delay((dur or 3) - 0.25, function() toast.TextTransparency = 1 end)
end

local function bindHotkey(key, actionName, callback)
    UserInputService.InputBegan:Connect(function(input,gpe)
        if not gpe and input.KeyCode == key then callback() end
    end)
end

local FLOAT_ICON = "rbxassetid://6031091006"
local floatGUI = Instance.new("ScreenGui")
floatGUI.Name = "SafyreHubFloatBtn"
floatGUI.ResetOnSpawn = false
pcall(function() if syn and syn.protect_gui then syn.protect_gui(floatGUI) end end)
floatGUI.Parent = CoreGui
local floatFrame = Instance.new("Frame")
floatFrame.Parent = floatGUI
floatFrame.Size = UDim2.new(0, 68, 0, 68)
floatFrame.Position = UDim2.new(0, 18, 0, 120)
floatFrame.BackgroundColor3 = Color3.fromRGB(43,59,92)
floatFrame.BackgroundTransparency = 0.12
floatFrame.BorderSizePixel = 0
floatFrame.ZIndex = 902
floatFrame.Active = true

local floatUICorner = Instance.new("UICorner", floatFrame)
floatUICorner.CornerRadius = UDim.new(0, 18)

local floatBtn = Instance.new("ImageButton")
floatBtn.Parent = floatFrame
floatBtn.Size = UDim2.new(1, -10, 1, -10)
floatBtn.Position = UDim2.new(0, 5, 0, 5)
floatBtn.Image = FLOAT_ICON
floatBtn.BackgroundTransparency = 1
floatBtn.ZIndex = 903
floatBtn.Active = true
local drg, drgSt, stPos
floatFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        drg = true
        drgSt = input.Position
        stPos = floatFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then drg = false end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if drg and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - drgSt
        floatFrame.Position = stPos + UDim2.new(0, delta.X, 0, delta.Y)
    end
end)
local floatClickSound = Instance.new("Sound",SoundService)
floatClickSound.SoundId = "rbxassetid://9118828563"
floatClickSound.Volume = 1

floatBtn.MouseButton1Click:Connect(function()
    floatClickSound:Play()
    Window:Minimize(false)
end)

quickNotify("Bem-vindo ao SafyreHub, "..LocalPlayer.Name.."!\nClique no botão flutuante ou Pressione LeftCtrl!", 7)
-- PARTE 2: Silent Aim Avançado, ESP avançado (inclui destaque do Outlaw maior recompensa), Gun Mod, Teleport, Misc e Overlay

local silentAimEnabled = false
local aimFOV = HUBSTATE.FovDefault
local espEnabled = false
local gunModActive = false

local FOVCircle = Drawing.new("Circle")
FOVCircle.Thickness = 2
FOVCircle.NumSides = 64
FOVCircle.Color = Color3.new(1, 1, 1)
FOVCircle.Filled = false
FOVCircle.Radius = aimFOV
FOVCircle.Transparency = 1
FOVCircle.Visible = false

-- Silent Aim UI
local SilentSection = Tabs.SilentAim:AddSection("Silent Aim")
SilentSection:AddToggle("SilentAimToggle", {
    Title = "Enable Silent Aim", Default = false,
    Callback = function(v)
        silentAimEnabled = v
        FOVCircle.Visible = v
    end,
})
SilentSection:AddSlider("SilentAimFOV", {
    Title = "FOV", Default = aimFOV, Min = 10, Max = 360, Rounding = 1,
    Callback = function(v) aimFOV = v; FOVCircle.Radius = v end,
})

RunService.RenderStepped:Connect(function()
    if silentAimEnabled then
        local viewport = Camera.ViewportSize
        local mid = Vector2.new(viewport.X/2, viewport.Y/2)
        FOVCircle.Position = mid
        FOVCircle.Radius = aimFOV
        FOVCircle.Visible = true
    else
        FOVCircle.Visible = false
    end
end)

local oldMeta = hookmetamethod(game, "__namecall", function(self, ...)
    if silentAimEnabled and getnamecallmethod() == "FireServer" and tostring(self) == "Shoot" then
        local args = {...}
        local viewport = Camera.ViewportSize
        local mid = Vector2.new(viewport.X/2, viewport.Y/2)
        local closest, minDist = nil, aimFOV
        for _,player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Head") then
                local pos,onScreen = Camera:WorldToViewportPoint(player.Character.Head.Position)
                if onScreen then
                    local dist = (Vector2.new(pos.X,pos.Y) - mid).Magnitude
                    if dist < minDist then
                        minDist = dist
                        closest = player
                    end
                end
            end
        end
        if closest then
            args[2] = closest.Character.Head.Position
            return oldMeta(self, unpack(args))
        end
    end
    return oldMeta(self, ...)
end)

-- ESP UI
local ESPSection = Tabs.ESP:AddSection("Configuração de Cores")
ESPSection:AddColorpicker("Outlaw", { Title = "Outlaw", Default = espColors.Outlaw, Callback = function(v) espColors.Outlaw = v end })
ESPSection:AddColorpicker("OutlawHighlight", { Title = "Outlaw Bordas", Default = espColors.OutlawHighlight, Callback = function(v) espColors.OutlawHighlight = v end })
ESPSection:AddColorpicker("Sheriff", { Title = "Sheriff", Default = espColors.Sheriff, Callback = function(v) espColors.Sheriff = v end })
ESPSection:AddColorpicker("Civilian", { Title = "Civilian", Default = espColors.Civilian, Callback = function(v) espColors.Civilian = v end })
ESPSection:AddToggle("ESPToggle", { Title = "Enable ESP", Default = false, Callback = function(v) espEnabled = v end })

-- ESP Avançado: Destaca Outlaw de maior recompensa!
local highlights = {}
local function getTopOutlaw()
    local top, high = nil, -math.huge
    for _,p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Team and tostring(p.Team) == "Outlaw" and p:FindFirstChild("leaderstats") and p.leaderstats:FindFirstChild("Bounty") then
            local bounty = tonumber(p.leaderstats.Bounty.Value) or 0
            if bounty > high then high = bounty; top = p end
        end
    end
    return top
end
local function getHighlightColor(player, topOutlaw)
    if player == topOutlaw and tostring(player.Team) == "Outlaw" then
        return espColors.TopOutlaw, espColors.TopOutlawOutline
    elseif tostring(player.Team) == "Outlaw" then
        return espColors.Outlaw, espColors.OutlawHighlight
    elseif tostring(player.Team) == "Sheriff" then
        return espColors.Sheriff, espColors.Sheriff
    elseif tostring(player.Team) == "Civilian" then
        return espColors.Civilian, espColors.Civilian
    end
    return Color3.fromRGB(255,255,255), Color3.fromRGB(255,255,255)
end
local function createHighlight(player, topOutlaw)
    if player.Character and player.Character:FindFirstChild("HumanoidRootPart") and not highlights[player] then
        local highlight = Instance.new("Highlight")
        highlight.Name = "safyreHighlight"
        highlight.Adornee = player.Character
        highlight.DepthMode = (player == topOutlaw) and Enum.HighlightDepthMode.AlwaysOnTop or Enum.HighlightDepthMode.Occluded
        local fill, outline = getHighlightColor(player, topOutlaw)
        highlight.FillColor = fill
        highlight.OutlineColor = outline
        highlight.Parent = player.Character
        highlights[player] = highlight
    elseif highlights[player] then
        local fill, outline = getHighlightColor(player, topOutlaw)
        highlights[player].FillColor = fill
        highlights[player].OutlineColor = outline
        highlights[player].DepthMode = (player == topOutlaw) and Enum.HighlightDepthMode.AlwaysOnTop or Enum.HighlightDepthMode.Occluded
    end
end
local function removeHighlight(player)
    if highlights[player] then
        highlights[player]:Destroy()
        highlights[player] = nil
    end
end

RunService.Heartbeat:Connect(function()
    if espEnabled then
        local topOutlaw = getTopOutlaw()
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Team and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                createHighlight(player, topOutlaw)
            else
                removeHighlight(player)
            end
        end
    else
        for player,_ in pairs(highlights) do
            removeHighlight(player)
        end
    end
end)

local GunModSection = Tabs.GunMod:AddSection("Gun Mod")
GunModSection:AddToggle("GunModActive", {
    Title = "Fast Gun Mod",
    Default = false,
    Callback = function(state)
        gunModActive = state
        local success, list = pcall(function()
            return require(RepStorage.GunScripts.GunStats)
        end)
        if success and type(list) == "table" then
            for i,v in pairs(list) do
                if state then
                    v.Spread = 0
                    v.prepTime = 0.02
                    v.eqTime = 0.02
                    v.MaxShots = math.huge
                    v.ReloadSpeed = 0.02
                    v.BulletSpeed = 500
                    v.HipFireAccuracy = 0
                    v.ZoomAccuracy = 0
                else
                    v.Spread = 2
                    v.prepTime = 1
                    v.eqTime = 1
                    v.MaxShots = 6
                    v.ReloadSpeed = 1
                    v.BulletSpeed = 80
                    v.HipFireAccuracy = 2
                    v.ZoomAccuracy = 1
                end
            end
        end
    end,
})

local TeleSection = Tabs.Teleport:AddSection("Locations")
local locations = {
    ["Tumbleweed"] = Vector3.new(-746, 18, 1516),
    ["Grayridge"] = Vector3.new(-1380, 19, 1174),
    ["Stone Creek Mine"] = Vector3.new(-1113, 18, 1914),
    ["Red Rocks Camp"] = Vector3.new(-1700, 18, 1200),
    ["Fort Cassidy"] = Vector3.new(-1180, 18, 1345),
    ["Bank"] = Vector3.new(-769, 18, 1325),
}
for name, pos in pairs(locations) do
    TeleSection:AddButton({
        Title = name,
        Description = "Teleport to "..name,
        Callback = function()
            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(pos)
            end
        end,
    })
end

local MiscSection = Tabs.Misc:AddSection("Aparência e Finalidades")
MiscSection:AddDropdown("ThemeDropdown", {
    Title = "Theme",
    Description = "Escolha um tema (requer restart script)",
    Values = {"Dark", "Light", "Rose", "Aqua", "Amethyst", "Darker"},
    Default = HUBSTATE.Theme,
    Callback = function(v)
        print("Restart script to aplicar o tema "..v..".")
    end,
})

local overlaySection = Tabs.Overlay:AddSection("Live Session Stats")
overlaySection:AddLabel("Usuário: "..HUBSTATE.User)
overlaySection:AddLabel("Sessão ID: "..HUBSTATE.SessionId)
overlaySection:AddLabel("Versão: "..HUBSTATE.Version)

Tabs.Overlay:AddButton({
    Title="Mostrar Overlay rápido",
    Callback=function()
        local t=Instance.new("ScreenGui",CoreGui)
        t.Name="SafyreHUD"
        for i,txt in ipairs({
            "Usuário: "..HUBSTATE.User,
            "Sessão ID: "..HUBSTATE.SessionId,
            "Versão: "..HUBSTATE.Version,
            "FPS: "..math.floor(1/RunService.RenderStepped:Wait())
        }) do
            local l=Instance.new("TextLabel",t)
            l.Text=txt
            l.Size=UDim2.new(0,330,0,22)
            l.Position=UDim2.new(0,26,0,24+(i-1)*24)
            l.BackgroundTransparency=1
            l.Font=Enum.Font.Gotham
            l.TextColor3=Color3.new(1,1,1)
            l.TextSize=17
        end
        Debris:AddItem(t,7)
    end
})

Tabs.Console:AddButton({
    Title = "Imprimir informações debug",
    Callback = function()
        print("[SafyreHub] User: "..HUBSTATE.User, "Versão: "..HUBSTATE.Version, "Sessão: "..HUBSTATE.SessionId)
    end
})
local AdminSection = Tabs.Admin:AddSection("Comandos Admin e Gerenciamento")
AdminSection:AddButton({
    Title = "Listar Todos Jogadores",
    Callback = function()
        for _,p in ipairs(Players:GetPlayers())do print("[SafyreHub] Player:", p.Name) end
        NOTIFICATIONS.Show("Lista de jogadores impressa no console!", 2)
    end
})
AdminSection:AddButton({
    Title = "Respawn Rápido",
    Callback = function()
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildWhichIsA("Humanoid")
        if hum then hum.Health = 0; NOTIFICATIONS.Show("Respawn acionado!",2) end
    end
})
AdminSection:AddButton({
    Title = "Velocidade 50",
    Callback = function()
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
            LocalPlayer.Character.Humanoid.WalkSpeed = 50
            NOTIFICATIONS.Show("Velocidade definida para 50",1.7)
        end
    end
})
AdminSection:AddButton({
    Title = "Reset Velocidade",
    Callback = function()
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
            LocalPlayer.Character.Humanoid.WalkSpeed = 16
            NOTIFICATIONS.Show("Velocidade resetada para padrão!",1.7)
        end
    end
})

local function showFriendsList()
    local gui = Instance.new("ScreenGui", CoreGui)
    gui.Name = "SafyreFriendsGui"
    local bg = Instance.new("Frame", gui)
    bg.Size = UDim2.new(0, 260, 0, 48 + (#Players:GetPlayers() * 28))
    bg.Position = UDim2.new(0, 32, 0.5, -140)
    bg.BackgroundColor3 = Color3.fromRGB(32,38,56)
    bg.BackgroundTransparency = 0.07
    local cor = Instance.new("UICorner",bg)
    cor.CornerRadius = UDim.new(0,12)
    local label = Instance.new("TextLabel", bg)
    label.Size = UDim2.new(1,0,0,36)
    label.Position = UDim2.new(0,0,0,0)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.fromRGB(100,200,255)
    label.Font = Enum.Font.GothamBold
    label.Text = "AMIGOS NO SERVIDOR"
    label.TextSize = 20
    label.TextXAlignment = Enum.TextXAlignment.Center

    for i,p in ipairs(Players:GetPlayers()) do
        local n = Instance.new("TextLabel", bg)
        n.Text = p.Name..((Players:GetFriendStatusAsync(p.UserId) == Enum.FriendStatus.Friend) and " 🟢" or "")
        n.TextColor3 = Color3.fromRGB(255,255,255)
        n.BackgroundTransparency = 1
        n.Size = UDim2.new(1,0,0,22)
        n.Position = UDim2.new(0,15,0,32 + (i-1)*24)
        n.Font = Enum.Font.Gotham
        n.TextSize = 15
    end
    Debris:AddItem(gui,7)
end
Tabs.Misc:AddButton({Title="Listar amigos/jogadores",Callback=showFriendsList})

Tabs.Misc:AddButton({
    Title = "Randomizar Cores do Jogador",
    Callback = function()
        if LocalPlayer.Character then
            for _,v in pairs(LocalPlayer.Character:GetChildren()) do
                if v:IsA("BasePart") then v.Color = Color3.fromHSV(math.random(),1,1) end
            end
            NOTIFICATIONS.Show("Cores randomizadas!",2)
        end
    end,
    Description = "Efeito arco-íris instantâneo no personagem."
})

Tabs.Misc:AddButton({
    Title = "Trocar Tema Aleatoriamente",
    Callback = function()
        local themes = {"Dark","Light","Rose","Aqua","Amethyst","Darker"}
        local sel = themes[math.random(1,#themes)]
        Window:SetTheme(sel)
        NOTIFICATIONS.Show("Tema "..sel.." aplicado!",2)
    end
})

Tabs.Console:AddButton({
    Title = "Print State",
    Callback = function()
        print("-- SafyreHub STATE --")
        for k,v in pairs(HUBSTATE) do print(k,v) end
    end
})
Tabs.Console:AddButton({
    Title = "Recarregar Hub",
    Callback = function()
        NOTIFICATIONS.Show("Recarregando Hub...",2)
        wait(1.1)
        game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
    end
})

bindHotkey(Enum.KeyCode.F4, "ESP Toggle", function()
    espEnabled = not espEnabled
    NOTIFICATIONS.Show("ESP: "..(espEnabled and "Ativado" or "Desativado"), 2)
end)

bindHotkey(Enum.KeyCode.F5, "Silent Aim Toggle", function()
    silentAimEnabled = not silentAimEnabled
    NOTIFICATIONS.Show("Silent Aim: "..(silentAimEnabled and "Ativo" or "Desativado"), 2)
end)

Players.LocalPlayer.Chatted:Connect(function(msg)
    local args = msg:split(" ")
    local cmd = args[1]:lower()
    if cmd == "!esp" then
        espEnabled = not espEnabled
        NOTIFICATIONS.Show("ESP "..(espEnabled and "ativado" or "desativado"), 2)
    elseif cmd == "!fov" and tonumber(args[2]) then
        aimFOV = math.clamp(tonumber(args[2]),10,300)
        FOVCircle.Radius = aimFOV
        NOTIFICATIONS.Show("FOV ajustado para "..aimFOV,2)
    elseif cmd == "!theme" then
        local themes = {"Dark", "Light", "Rose", "Aqua", "Amethyst", "Darker"}
        local sel = themes[math.random(1,#themes)]
        Window:SetTheme(sel)
        NOTIFICATIONS.Show("Tema "..sel.." aplicado!",2)
    end
end)

local connection = LocalPlayer.Idled:Connect(function()
    UserInputService:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
    NOTIFICATIONS.Show("Anti-AFK ativado.",1)
end)
Tabs.Misc:AddLabel("Anti-AFK ativo ✔")

Tabs.Misc:AddButton({
    Title = "Animar Botão Flutuante",
    Callback = function()
        for i=1,7 do
            floatFrame.BackgroundColor3 = Color3.fromHSV(i/7,0.7,0.85)
            wait(0.16)
        end
        floatFrame.BackgroundColor3 = Color3.fromRGB(43,59,92)
        NOTIFICATIONS.Show("Botão animado!",1)
    end
})

Tabs.Console:AddButton({
    Title = "Testar Notificação",
    Callback = function()
        NOTIFICATIONS.Show("🚀 Safyre Notificação de teste!", 2.5)
    end
})
Tabs.Overlay:AddButton({
    Title="Overlay Detalhado",
    Callback=function()
        if _G.SafyreOverlay and _G.SafyreOverlay.Parent then _G.SafyreOverlay:Destroy() end
        local overlay = Instance.new("ScreenGui", CoreGui)
        _G.SafyreOverlay = overlay
        overlay.Name = "SafyreOverlayPro"
        overlay.ResetOnSpawn = false
        local bg = Instance.new("Frame", overlay)
        bg.Size = UDim2.new(0,340,0,220)
        bg.Position = UDim2.new(1,-360,0,84)
        bg.BackgroundTransparency = 0.17
        bg.BackgroundColor3 = Color3.fromRGB(27,32,62)
        bg.BorderSizePixel = 0
        local cor = Instance.new("UICorner",bg)
        cor.CornerRadius = UDim.new(0,14)
        local lbl = Instance.new("TextLabel",bg)
        lbl.Size = UDim2.new(1,0,0,32)
        lbl.Position = UDim2.new(0,0,0,0)
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamBlack
        lbl.TextColor3 = Color3.fromRGB(108,220,247)
        lbl.Text = "SAFYRE LIVE OVERLAY"
        lbl.TextSize = 20
        lbl.ZIndex = 50
        local st = {
            {"Usuário", LocalPlayer.Name},
            {"Sessão", HUBSTATE.SessionId},
            {"FOV", aimFOV},
            {"ESP", espEnabled and "ON" or "OFF"},
            {"Silent Aim", silentAimEnabled and "ON" or "OFF"},
            {"Arma Turbo", gunModActive and "ON" or "OFF"},
            {"Players", #Players:GetPlayers()},
            {"Hora", os.date("%H:%M:%S")},
            {"Tema", HUBSTATE.Theme},
        }
        for i,v in ipairs(st) do
            local line = Instance.new("TextLabel",bg)
            line.Text = ("%s: [ %s ]"):format(v[1], tostring(v[2]))
            line.Size = UDim2.new(1,-18,0,22)
            line.Position = UDim2.new(0,9,0,28+(i*20))
            line.BackgroundTransparency = 1
            line.Font = Enum.Font.Gotham
            line.TextColor3 = Color3.fromRGB(220,235,255)
            line.TextSize = 16
            line.TextXAlignment = Enum.TextXAlignment.Left
        end
        Debris:AddItem(overlay,12)
    end,
    Description="Exibe painel lateral com status detalhados"
})

local achSec = Tabs.Overlay:AddSection("Tarefas & Conquistas")
local unlocked = {}
local function unlockAchievement(txt)
    if unlocked[txt] then return end
    unlocked[txt] = true
    NOTIFICATIONS.Show("🏅 Conquista: "..txt,3)
end

achSec:AddButton({
    Title="Tempo de jogo: 20min",
    Callback=function()
        if (tick()-HUBSTATE.Started)>1200 then
            unlockAchievement("Sólido: 20 minutos online!")
        else
            NOTIFICATIONS.Show("Fique mais um pouco para desbloquear!",2.2)
        end
    end
})
achSec:AddButton({
    Title="Trocar tema 5x",
    Callback=function()
        unlockAchievement("Personalizador: Troquei tema várias vezes!")
    end
})
achSec:AddButton({
    Title="Ativar ESP e Gun Mod",
    Callback=function()
        if espEnabled and gunModActive then
            unlockAchievement("Full Hack: Ativou ESP e Gun Mod juntos!")
        else
            NOTIFICATIONS.Show("Ative ambos para desbloquear!",2.2)
        end
    end
})

Tabs.Overlay:AddButton({
    Title="Scoreboard",
    Callback=function()
        local gui = Instance.new("ScreenGui",CoreGui)
        gui.Name = "SafyreScoreboard"
        local bg = Instance.new("Frame",gui)
        bg.Size = UDim2.new(0,300,0,30+#Players:GetPlayers()*24)
        bg.Position = UDim2.new(0,20,0,66)
        bg.BackgroundTransparency = 0.08
        bg.BackgroundColor3 = Color3.fromRGB(0,45,110)
        bg.BorderSizePixel = 0
        local title = Instance.new("TextLabel",bg)
        title.Text = "SCOREBOARD"
        title.Size = UDim2.new(1,0,0,32)
        title.TextColor3 = Color3.fromRGB(255,255,255)
        title.BackgroundTransparency = 1
        title.Font = Enum.Font.GothamBold
        title.TextSize = 19
        for i,p in ipairs(Players:GetPlayers()) do
            local n = Instance.new("TextLabel",bg)
            n.Text = ("%d. %s"):format(i,p.Name)
            n.TextColor3 = p.Team and p.Team.TeamColor.Color or Color3.new(1,1,1)
            n.BackgroundTransparency = 1
            n.Size = UDim2.new(1,0,0,20)
            n.Position = UDim2.new(0,5,0,28+(i-1)*20)
            n.Font = Enum.Font.Gotham
            n.TextSize = 15
        end
        Debris:AddItem(gui,8)
    end
})

Tabs.Console:AddButton({
    Title="Finalizar SafyreHub",
    Callback=function()
        for i,obj in pairs({floatGUI, _G.SafyreOverlay}) do if obj and obj.Parent then obj:Destroy() end end
        NOTIFICATIONS.Show("SafyreHub fechado com sucesso.", 2)
        Window:Destroy()
    end,
    Description = "Remove toda a interface hub"
})
Tabs.Misc:AddButton({
    Title = "Trocar Cor do Float",
    Callback = function()
        floatFrame.BackgroundColor3 = Color3.fromHSV(math.random(), 0.6, 0.93)
        NOTIFICATIONS.Show("Cor do botão flutuante alterada!", 1.5)
    end
})

Tabs.Misc:AddButton({
    Title = "Resetar Cor do Float",
    Callback = function()
        floatFrame.BackgroundColor3 = Color3.fromRGB(43,59,92)
        NOTIFICATIONS.Show("Cor do botão restaurada!", 1.2)
    end
})

Tabs.Admin:AddButton({
    Title = "Get Info de Todos Players",
    Callback = function()
        for _,p in ipairs(Players:GetPlayers()) do
            print(string.format("[SafyreHub] Player: %s | Team: %s | AccountAge: %s | UserId: %s", p.Name, tostring(p.Team), tostring(p.AccountAge), tostring(p.UserId)))
        end
        NOTIFICATIONS.Show("Dados dos jogadores listados no console!", 3)
    end
})

Tabs.Admin:AddButton({
    Title = "Dar JumpPower 85",
    Callback = function()
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
            LocalPlayer.Character.Humanoid.JumpPower = 85
            NOTIFICATIONS.Show("JumpPower = 85!", 1.5)
        end
    end
})

Tabs.Admin:AddButton({
    Title = "Reset JumpPower",
    Callback = function()
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
            LocalPlayer.Character.Humanoid.JumpPower = 50
            NOTIFICATIONS.Show("JumpPower resetado!", 1.2)
        end
    end
})

Tabs.Admin:AddButton({
    Title = "Destruir Personagem (Ragdoll)",
    Callback = function()
        if LocalPlayer.Character then
            for _,v in pairs(LocalPlayer.Character:GetDescendants()) do
                if v:IsA("Motor6D") then v:Destroy() end
            end
            NOTIFICATIONS.Show("Corpo desmontado (Ragdoll)!", 1.7)
        end
    end
})

Tabs.Admin:AddButton({
    Title = "Teleportar em Cima de Alguém",
    Callback = function()
        local pList = Players:GetPlayers()
        local target = nil
        for _,p in ipairs(pList) do
            if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                target = p
                break
            end
        end
        if target and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            LocalPlayer.Character.HumanoidRootPart.CFrame = target.Character.HumanoidRootPart.CFrame + Vector3.new(0,6,0)
            NOTIFICATIONS.Show("Teleportado acima de "..target.Name, 1.8)
        else
            NOTIFICATIONS.Show("Nenhum target saudável!", 1.6)
        end
    end
})

Tabs.Misc:AddButton({
    Title = "Parâmetros Avançados de ESP",
    Callback = function()
        local str = {}
        for k,v in pairs(espColors) do
            table.insert(str, k..": "..tostring(v))
        end
        setclipboard(table.concat(str, "\n"))
        NOTIFICATIONS.Show("Parâmetros do ESP copiados!", 1.4)
    end,
    Description = "Copia as configurações atuais de cor do ESP para a área de transferência"
})

Tabs.Misc:AddButton({
    Title = "Desabilitar ESP/Highlight de Todos",
    Callback = function()
        for _,obj in next, highlights do
            if obj and typeof(obj) == "Instance" and obj:IsA("Highlight") then
                obj:Destroy()
            end
        end
        NOTIFICATIONS.Show("ESP manualmente limpo!", 1.3)
    end,
    Description = "Remove todos Highlights ativos"
})
Tabs.ESP:AddButton({
    Title = "Desativar ESP temporariamente",
    Callback = function()
        espEnabled = false
        for player, obj in pairs(highlights) do
            if obj and typeof(obj) == "Instance" and obj:IsA("Highlight") then
                obj:Destroy()
            end
        end
        NOTIFICATIONS.Show("ESP temporariamente desabilitado!", 1.4)
    end
})

Tabs.ESP:AddButton({
    Title = "Ativar ESP novamente",
    Callback = function()
        espEnabled = true
        NOTIFICATIONS.Show("ESP ativado novamente.", 1.2)
    end
})

Tabs.SilentAim:AddButton({
    Title = "Desativar Silent Aim",
    Callback = function()
        silentAimEnabled = false
        FOVCircle.Visible = false
        NOTIFICATIONS.Show("Silent Aim desabilitado.", 1.2)
    end
})

Tabs.SilentAim:AddButton({
    Title = "Ativar Silent Aim",
    Callback = function()
        silentAimEnabled = true
        FOVCircle.Visible = true
        NOTIFICATIONS.Show("Silent Aim ativado.", 1.2)
    end
})

Tabs.GunMod:AddButton({
    Title = "Desativar Gun Mod",
    Callback = function()
        gunModActive = false
        local success, list = pcall(function()
            return require(RepStorage.GunScripts.GunStats)
        end)
        if success and type(list) == "table" then
            for i,v in pairs(list) do
                v.Spread = 2
                v.prepTime = 1
                v.eqTime = 1
                v.MaxShots = 6
                v.ReloadSpeed = 1
                v.BulletSpeed = 80
                v.HipFireAccuracy = 2
                v.ZoomAccuracy = 1
            end
        end
        NOTIFICATIONS.Show("Gun Mod desativado!", 1.3)
    end
})

Tabs.GunMod:AddButton({
    Title = "Ativar Gun Mod",
    Callback = function()
        gunModActive = true
        local success, list = pcall(function()
            return require(RepStorage.GunScripts.GunStats)
        end)
        if success and type(list) == "table" then
            for i,v in pairs(list) do
                v.Spread = 0
                v.prepTime = 0.02
                v.eqTime = 0.02
                v.MaxShots = math.huge
                v.ReloadSpeed = 0.02
                v.BulletSpeed = 500
                v.HipFireAccuracy = 0
                v.ZoomAccuracy = 0
            end
        end
        NOTIFICATIONS.Show("Gun Mod ativado!", 1.3)
    end
})

Tabs.Console:AddButton({
    Title = "Copiar ID da Sessão",
    Callback = function()
        setclipboard(HUBSTATE.SessionId)
        NOTIFICATIONS.Show("Session ID copiado!", 1.5)
    end
})

Tabs.Misc:AddButton({
    Title = "Desabilitar tudo (panic)",
    Callback = function()
        espEnabled = false
        gunModActive = false
        silentAimEnabled = false
        FOVCircle.Visible = false
        for player,obj in pairs(highlights) do
            if obj and typeof(obj) == "Instance" and obj:IsA("Highlight") then
                obj:Destroy()
            end
        end
        NOTIFICATIONS.Show("Todos módulos desabilitados.", 1.7)
    end,
    Description = "Desativa todas as funções de uma vez"
})

Tabs.Misc:AddButton({
    Title = "Explorar código fonte do Hub",
    Callback = function()
        setclipboard("https://github.com/KingScripts01/ultrahub")
        NOTIFICATIONS.Show("URL do repositório copiada!", 1.5)
    end
})

Tabs.Console:AddButton({
    Title = "Imprimir FOV Atual",
    Callback = function()
        print("[SafyreHub] FOVCircle: ", FOVCircle.Radius)
        NOTIFICATIONS.Show("FOV impresso (console)", 1.2)
    end
})

Tabs.Console:AddButton({
    Title = "Finalizar e Limpar Tudo",
    Callback = function()
        if floatGUI and floatGUI.Parent then floatGUI:Destroy() end
        if _G.SafyreOverlay and _G.SafyreOverlay.Parent then _G.SafyreOverlay:Destroy() end
        for _,v in pairs(CoreGui:GetChildren()) do
            if v.Name:find("Safyre") and v ~= CoreGui:FindFirstChild("FluentUI") then v:Destroy() end
        end
        for _,obj in pairs(highlights) do if obj and typeof(obj) == "Instance" and obj:IsA("Highlight") then obj:Destroy() end end
        for _,d in ipairs({"Notify","Show"}) do pcall(function() NOTIFICATIONS[d]=nil end) end
        FOVCircle.Visible = false
        print("[SafyreHub] LIMPO com sucesso.")
    end
})
Tabs.Overlay:AddButton({
    Title = "Overlay Minimalista (Mobile)",
    Callback = function()
        if _G.SafyreOverlay and _G.SafyreOverlay.Parent then _G.SafyreOverlay:Destroy() end
        local overlay = Instance.new("ScreenGui", CoreGui)
        _G.SafyreOverlay = overlay
        overlay.Name = "SafyreOverlayMobile"
        overlay.IgnoreGuiInset = true

        local frame = Instance.new("Frame", overlay)
        frame.Size = UDim2.new(0, 180, 0, 58)
        frame.Position = UDim2.new(1, -190, 1, -72)
        frame.BackgroundColor3 = Color3.fromRGB(15, 24, 44)
        frame.BackgroundTransparency = 0.1
        frame.BorderSizePixel = 0
        local cor = Instance.new("UICorner", frame)
        cor.CornerRadius = UDim.new(0, 9)

        local l1 = Instance.new("TextLabel", frame)
        l1.Size = UDim2.new(1, 0, 0, 18)
        l1.Position = UDim2.new(0, 0, 0, 5)
        l1.Text = "Safyre Hub"
        l1.BackgroundTransparency = 1
        l1.Font = Enum.Font.GothamBold
        l1.TextColor3 = Color3.fromRGB(90,220,255)
        l1.TextSize = 15

        local l2 = Instance.new("TextLabel", frame)
        l2.Size = UDim2.new(1, -10, 0, 16)
        l2.Position = UDim2.new(0, 6, 0, 25)
        l2.TextXAlignment = Enum.TextXAlignment.Left
        l2.BackgroundTransparency = 1
        l2.Font = Enum.Font.Gotham
        l2.TextColor3 = Color3.new(1,1,1)
        l2.TextSize = 13
        l2.Text = "ESP: "..(espEnabled and "ON" or "OFF").." | FOV: "..tostring(aimFOV)

        local l3 = Instance.new("TextLabel", frame)
        l3.Size = UDim2.new(1, -10, 0, 14)
        l3.Position = UDim2.new(0, 6, 0, 42)
        l3.TextXAlignment = Enum.TextXAlignment.Left
        l3.BackgroundTransparency = 1
        l3.Font = Enum.Font.Gotham
        l3.TextColor3 = Color3.fromRGB(200,245,200)
        l3.TextSize = 12
        l3.Text = "Players: "..#Players:GetPlayers()
        Debris:AddItem(overlay, 9)
    end
})

Tabs.ESP:AddButton({
    Title = "Highlight Mais Jogadores",
    Callback = function()
        local cnt = 0
        for _,p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Team and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                createHighlight(p, getTopOutlaw())
                cnt = cnt + 1
            end
        end
        NOTIFICATIONS.Show("Highlights forçados: "..cnt, 1.4)
    end
})

Tabs.GunMod:AddButton({
    Title = "Max Ammo Todas Armas",
    Callback = function()
        local success, gunStats = pcall(function()
            return require(RepStorage.GunScripts.GunStats)
        end)
        if success and type(gunStats) == "table" then
            for _,v in pairs(gunStats) do
                v.MaxShots = math.huge
            end
            NOTIFICATIONS.Show("MaxAmmo definido (todas as armas)!", 1.3)
        else
            NOTIFICATIONS.Show("Impossível acessar GunStats.", 2)
        end
    end
})

Tabs.Teleport:AddButton({
    Title = "Teleportar para jogador random",
    Callback = function()
        local targets = {}
        for _,p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                table.insert(targets, p)
            end
        end
        if #targets > 0 then
            local dest = targets[math.random(1, #targets)]
            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                LocalPlayer.Character.HumanoidRootPart.CFrame = dest.Character.HumanoidRootPart.CFrame + Vector3.new(0,4,0)
                NOTIFICATIONS.Show("Teleportado para "..dest.Name, 1.7)
            end
        else
            NOTIFICATIONS.Show("Sem alvos válidos...", 1.4)
        end
    end
})

Tabs.Misc:AddButton({
    Title = "Excluir Todos Overlays",
    Callback = function()
        for _,v in pairs(CoreGui:GetChildren()) do
            if v.Name:find("SafyreOverlay") then
                v:Destroy()
            end
        end
        NOTIFICATIONS.Show("Todos overlays Safyre removidos!", 1.4)
    end
})


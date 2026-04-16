-- [[ TH SYSTEM - PRIVATE PREMIUM ]] --
-- [[ SERVIÇOS DO ROBLOX ]] --
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local TS = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local StarterGui = game:GetService("StarterGui")
local Lighting = game:GetService("Lighting")

-- [[ CONFIGURAÇÕES GERAIS ]] --
local DATABASE_URL = "https://th-system-database-default-rtdb.firebaseio.com/"
local Player = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- CORES PADRÃO (VERDE TH SYSTEM)
local VERDE = Color3.fromRGB(0, 255, 100)
local BRANCO = Color3.fromRGB(255, 255, 255)
local VERMELHO = Color3.fromRGB(255, 0, 0)
local CINZA_ESCURO = Color3.fromRGB(15, 15, 15)

local KEY_SESSAO = ""

-- Limpeza de UI antiga
if CoreGui:FindFirstChild("TH_Skech_Final") then CoreGui.TH_Skech_Final:Destroy() end
if CoreGui:FindFirstChild("TH_Login_Premium") then CoreGui.TH_Login_Premium:Destroy() end

-- [[ VARIÁVEIS DO CHEAT ]] --
_G.Aimbot = false
_G.AimFOV = 100
_G.AimVisible = false
_G.AimLegit = false
_G.AimSmooth = 0.5

_G.ESP_Ativar = false
_G.ESP_Box = false
_G.ESP_Line = false
_G.ESP_Dist = false
_G.ESP_Name = false
_G.ESP_Vida = false
_G.ESP_Arma = false

_G.Fly = false
_G.FlySpeed = 10 
_G.Speed = 16
_G.JumpPower = 50
_G.Noclip = false

_G.HitboxSize = 2
_G.HitboxAtivado = false
_G.NoRecoil = false
_G.FullBright = false
_G.AntiAFK = false

-- [[ FUNÇÕES AUXILIARES ]] --
local function IsEnemy(Target)
    if not Target.Team or not Player.Team then return true end
    return Target.Team ~= Player.Team
end

-- [[ SISTEMA DE VIGIA ]] --
local function IniciarVigia()
    task.spawn(function()
        while task.wait(15) do
            if KEY_SESSAO ~= "" then
                local s, res = pcall(function() return game:HttpGet(DATABASE_URL .. "keys/" .. KEY_SESSAO .. ".json") end)
                if s and (res == "null" or res == nil) then
                    Player:Kick("\n[TH SYSTEM]\nSESSÃO ENCERRADA!")
                end
            end
        end
    end)
end

-- [[ FUNÇÃO DO MENU PRINCIPAL ]] --
local function AbrirMenuTH()
    local ScreenGui = Instance.new("ScreenGui", CoreGui)
    ScreenGui.Name = "TH_Skech_Final"
    ScreenGui.ResetOnSpawn = false

    local FOVCircle = Drawing.new("Circle")
    FOVCircle.Thickness = 1.5; FOVCircle.Color = VERDE; FOVCircle.Filled = false; FOVCircle.Transparency = 1

    -- Sistema ESP
    local function CreateESP(Target)
        local Box = Drawing.new("Square"); Box.Thickness = 1; Box.Filled = false
        local Line = Drawing.new("Line"); Line.Thickness = 1
        local Info = Drawing.new("Text"); Info.Size = 14; Info.Center = true; Info.Outline = true; Info.Color = BRANCO

        RunService.RenderStepped:Connect(function()
            if _G.ESP_Ativar and Target.Character and Target.Character:FindFirstChild("HumanoidRootPart") and Target.Character:FindFirstChild("Humanoid") and Target.Character.Humanoid.Health > 0 then
                local Root = Target.Character.HumanoidRootPart
                local Hum = Target.Character.Humanoid
                local Pos, OnScreen = Camera:WorldToViewportPoint(Root.Position)
                local CurrentColor = IsEnemy(Target) and VERMELHO or VERDE

                if OnScreen then
                    local SX, SY = 2000/Pos.Z, 3000/Pos.Z
                    Box.Visible = _G.ESP_Box; Box.Size = Vector2.new(SX, SY); Box.Position = Vector2.new(Pos.X - SX/2, Pos.Y - SY/2); Box.Color = CurrentColor
                    Line.Visible = _G.ESP_Line; Line.From = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y); Line.To = Vector2.new(Pos.X, Pos.Y + SY/2); Line.Color = CurrentColor
                    
                    local textStr = ""
                    if _G.ESP_Name then textStr = textStr .. Target.Name .. "\n" end
                    if _G.ESP_Vida then textStr = textStr .. "HP: " .. math.floor(Hum.Health) .. "\n" end
                    if _G.ESP_Dist then textStr = textStr .. math.floor((Root.Position - Player.Character.HumanoidRootPart.Position).Magnitude) .. "m\n" end
                    
                    Info.Visible = true; Info.Text = textStr; Info.Position = Vector2.new(Pos.X, Pos.Y - SY/2 - 20)
                else Box.Visible = false; Line.Visible = false; Info.Visible = false end
            else Box.Visible = false; Line.Visible = false; Info.Visible = false end
        end)
    end
    
    for _, p in pairs(Players:GetPlayers()) do if p ~= Player then CreateESP(p) end end
    Players.PlayerAdded:Connect(function(p) if p ~= Player then CreateESP(p) end end)

    local Main = Instance.new("Frame", ScreenGui); Main.Size = UDim2.new(0, 520, 0, 350); Main.Position = UDim2.new(0.5, -260, 0.5, -175); Main.BackgroundColor3 = CINZA_ESCURO; Instance.new("UICorner", Main)
    local Sidebar = Instance.new("Frame", Main); Sidebar.Size = UDim2.new(0, 140, 1, 0); Sidebar.BackgroundColor3 = Color3.fromRGB(10,10,10); Instance.new("UICorner", Sidebar)
    local Container = Instance.new("Frame", Main); Container.Size = UDim2.new(1, -150, 1, -20); Container.Position = UDim2.new(0, 150, 0, 10); Container.BackgroundTransparency = 1
    
    local Logo = Instance.new("TextLabel", Sidebar); Logo.Size = UDim2.new(1, 0, 0, 50); Logo.RichText = true
    Logo.Text = '<font color="rgb(255,255,255)">TH</font> <font color="rgb(0,255,100)">SYSTEM</font>\n<font color="rgb(255,255,255)">PREMIUM</font>'
    Logo.Font = "GothamBold"; Logo.TextSize = 14; Logo.BackgroundTransparency = 1

    local Pages, TabBtns, Count = {}, {}, 0

    local function AddTab(name)
        local P = Instance.new("ScrollingFrame", Container); P.Size = UDim2.new(1, 0, 1, 0); P.BackgroundTransparency = 1; P.Visible = false; P.ScrollBarThickness = 0; Instance.new("UIListLayout", P).Padding = UDim.new(0, 10)
        local B = Instance.new("TextButton", Sidebar); B.Size = UDim2.new(1, -10, 0, 35); B.Position = UDim2.new(0, 5, 0, 60 + (Count * 40)); B.BackgroundTransparency = 1; B.Text = "  "..name; B.Font = "GothamSemibold"; B.TextColor3 = Color3.fromRGB(130,130,130); B.TextSize = 12; B.TextXAlignment = "Left"
        B.MouseButton1Click:Connect(function()
            for _,v in pairs(Pages) do v.Visible = false end; for _,v in pairs(TabBtns) do TS:Create(v, TweenInfo.new(0.2), {TextColor3 = Color3.fromRGB(130,130,130)}):Play() end
            P.Visible = true; TS:Create(B, TweenInfo.new(0.2), {TextColor3 = VERDE}):Play()
        end)
        Pages[name] = P; TabBtns[name] = B; Count = Count + 1; return P
    end

    local function CreateGroup(parent, title)
        local G = Instance.new("Frame", parent); G.BackgroundColor3 = Color3.fromRGB(20,20,20); Instance.new("UICorner", G); Instance.new("UIStroke", G).Color = Color3.fromRGB(40,40,40)
        local T = Instance.new("TextLabel", G); T.Size = UDim2.new(1, -10, 0, 30); T.Position = UDim2.new(0, 10, 0, 0); T.Text = title; T.Font = "GothamBold"; T.TextColor3 = BRANCO; T.TextSize = 13; T.TextXAlignment = "Left"; T.BackgroundTransparency = 1
        local C = Instance.new("Frame", G); C.Position = UDim2.new(0, 10, 0, 35); C.BackgroundTransparency = 1; local L = Instance.new("UIListLayout", C); L.Padding = UDim.new(0, 5)
        L:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() C.Size = UDim2.new(1, -20, 0, L.AbsoluteContentSize.Y); G.Size = UDim2.new(1, -10, 0, L.AbsoluteContentSize.Y + 45) end)
        return C
    end

    local function AddToggle(parent, text, callback)
        local F = Instance.new("Frame", parent); F.Size = UDim2.new(1, 0, 0, 30); F.BackgroundTransparency = 1
        local L = Instance.new("TextLabel", F); L.Size = UDim2.new(1, -40, 1, 0); L.Text = text; L.TextColor3 = Color3.fromRGB(150,150,150); L.Font = "Gotham"; L.TextSize = 13; L.TextXAlignment = "Left"; L.BackgroundTransparency = 1
        local B = Instance.new("TextButton", F); B.Size = UDim2.new(0, 34, 0, 16); B.Position = UDim2.new(1, -35, 0.5, -8); B.BackgroundColor3 = Color3.fromRGB(45,45,45); B.Text = ""; Instance.new("UICorner", B).CornerRadius = UDim.new(1,0)
        local ball = Instance.new("Frame", B); ball.Size = UDim2.new(0, 12, 0, 12); ball.Position = UDim2.new(0, 2, 0.5, -6); ball.BackgroundColor3 = BRANCO; Instance.new("UICorner", ball).CornerRadius = UDim.new(1,0)
        local s = false; B.MouseButton1Click:Connect(function() s = not s; callback(s); TS:Create(B, TweenInfo.new(0.2), {BackgroundColor3 = s and VERDE or Color3.fromRGB(45,45,45)}):Play(); TS:Create(ball, TweenInfo.new(0.2), {Position = s and UDim2.new(1, -14, 0.5, -6) or UDim2.new(0, 2, 0.5, -6)}):Play() end)
    end

    local function AddSlider(parent, text, min, max, start, callback)
        local F = Instance.new("Frame", parent); F.Size = UDim2.new(1, 0, 0, 45); F.BackgroundTransparency = 1
        local L = Instance.new("TextLabel", F); L.Size = UDim2.new(1, 0, 0, 20); L.Text = text..": "..start; L.TextColor3 = Color3.fromRGB(130,130,130); L.Font = "Gotham"; L.TextSize = 12; L.TextXAlignment = "Left"; L.BackgroundTransparency = 1
        local Bar = Instance.new("Frame", F); Bar.Size = UDim2.new(1, 0, 0, 4); Bar.Position = UDim2.new(0, 0, 0, 30); Bar.BackgroundColor3 = Color3.fromRGB(40,40,40); Instance.new("UICorner", Bar)
        local Fill = Instance.new("Frame", Bar); Fill.Size = UDim2.new((start-min)/(max-min), 0, 1, 0); Fill.BackgroundColor3 = VERDE; Instance.new("UICorner", Fill)
        Bar.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            local move; move = UIS.InputChanged:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                local pos = math.clamp((input.Position.X - Bar.AbsolutePosition.X) / Bar.AbsoluteSize.X, 0, 1)
                Fill.Size = UDim2.new(pos, 0, 1, 0); local val = math.floor(min + (max - min) * pos); L.Text = text..": "..val; callback(val)
            end end)
            UIS.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then move:Disconnect() end end)
        end end)
    end

    local function AddButton(parent, text, callback)
        local B = Instance.new("TextButton", parent); B.Size = UDim2.new(1, 0, 0, 30); B.BackgroundColor3 = Color3.fromRGB(35,35,35); B.Text = text; B.TextColor3 = BRANCO; B.Font = "GothamBold"; B.TextSize = 12; Instance.new("UICorner", B)
        B.MouseButton1Click:Connect(callback)
    end

    -- TAB 1: AIM
    local T1 = AddTab("ABA AIM"); local G1 = CreateGroup(T1, "Combate")
    AddToggle(G1, "Ativar Aimbot", function(v) _G.Aimbot = v end)
    AddSlider(G1, "Aim FOV", 10, 800, 100, function(v) _G.AimFOV = v end)
    AddToggle(G1, "Aim Visible", function(v) _G.AimVisible = v end)
    AddToggle(G1, "Aim Bot Legit", function(v) _G.AimLegit = v end)
    AddSlider(G1, "Suavidade", 1, 10, 5, function(v) _G.AimSmooth = v/10 end)

    -- TAB 2: VISUAL
    local T2 = AddTab("ABA VISUAL"); local G2 = CreateGroup(T2, "Visual Settings")
    AddToggle(G2, "ATIVAR ESP", function(v) _G.ESP_Ativar = v end)
    AddToggle(G2, "ESP LINHA", function(v) _G.ESP_Line = v end)
    AddToggle(G2, "ESP CAIXA", function(v) _G.ESP_Box = v end)
    AddToggle(G2, "ESP DISTANCIA", function(v) _G.ESP_Dist = v end)
    AddToggle(G2, "ESP NAME", function(v) _G.ESP_Name = v end)
    AddToggle(G2, "ESP VIDA", function(v) _G.ESP_Vida = v end)

    -- TAB 3: EXTRA
    local T3 = AddTab("ABA EXTRA"); local G3 = CreateGroup(T3, "Movimento")
    AddSlider(G3, "FLY VELOCIDADE", 1, 200, 10, function(v) _G.FlySpeed = v end)
    AddToggle(G3, "ATIVAR FLY", function(v) _G.Fly = v end)
    AddSlider(G3, "SPEED PLAYER", 16, 300, 16, function(v) _G.Speed = v end)
    AddSlider(G3, "SUPER PULO", 50, 500, 50, function(v) _G.JumpPower = v end)
    AddToggle(G3, "ATRAVESSAR PAREDES", function(v) _G.Noclip = v end)

    -- TAB 4: OP SAFE
    local T4 = AddTab("ABA OP SAFE"); local G4 = CreateGroup(T4, "Vantagens Apelonas")
    AddToggle(G4, "HITBOX EXPANDER", function(v) _G.HitboxAtivado = v end)
    AddSlider(G4, "TAMANHO HITBOX", 1, 20, 2, function(v) _G.HitboxSize = v end)
    AddToggle(G4, "NO RECOIL (BETA)", function(v) _G.NoRecoil = v end)
    AddToggle(G4, "FULL BRIGHT", function(v) 
        _G.FullBright = v
        if not v then Lighting.Brightness = 1; Lighting.ClockTime = 12 end
    end)

    -- [[ NOVA TAB 5: ABA WORLD ]] --
    local T5 = AddTab("ABA WORLD"); local G5 = CreateGroup(T5, "Puxar Itens (Real)")
    
    AddButton(G5, "PUXAR TODAS AS ARMAS", function()
        for _, obj in pairs(workspace:GetDescendants()) do
            if obj:IsA("Tool") or (obj:IsA("Part") and obj.Name:lower():find("gun")) then
                local character = Player.Character
                if character then
                    obj.Parent = Player.Backpack
                    task.wait(0.1)
                end
            end
        end
        StarterGui:SetCore("SendNotification", {Title = "TH SYSTEM", Text = "Armas Puxadas!", Duration = 3})
    end)

    AddButton(G5, "PUXAR TODAS AS JOIAS", function()
        for _, obj in pairs(workspace:GetDescendants()) do
            if obj.Name:lower():find("jewel") or obj.Name:lower():find("gem") or obj.Name:lower():find("diamond") then
                if obj:IsA("BasePart") then
                    obj.CFrame = Player.Character.HumanoidRootPart.CFrame
                elseif obj:IsA("Model") and obj.PrimaryPart then
                    obj:SetPrimaryPartCFrame(Player.Character.HumanoidRootPart.CFrame)
                end
            end
        end
        StarterGui:SetCore("SendNotification", {Title = "TH SYSTEM", Text = "Joias Puxadas!", Duration = 3})
    end)

    AddButton(G5, "PUXAR VEÍCULOS (SEM MOTORISTA)", function()
        for _, v in pairs(workspace:GetDescendants()) do
            if v:IsA("VehicleSeat") and not v.Occupant then
                local vehicle = v.Parent
                if vehicle:IsA("Model") then
                    vehicle:SetPrimaryPartCFrame(Player.Character.HumanoidRootPart.CFrame + Vector3.new(0, 5, 0))
                else
                    v.CFrame = Player.Character.HumanoidRootPart.CFrame + Vector3.new(0, 5, 0)
                end
            end
        end
        StarterGui:SetCore("SendNotification", {Title = "TH SYSTEM", Text = "Veículos Puxados!", Duration = 3})
    end)

    -- TAB 6: SETTINGS
    local T6 = AddTab("ABA SETTINGS"); local G6 = CreateGroup(T6, "Sistema")
    AddToggle(G6, "ANTI-AFK", function(v) _G.AntiAFK = v end)
    AddToggle(G6, "ESCONDER MENU (KEY: L)", function(v) end)

    -- [ LOOP DE FUNÇÕES TÉCNICAS ] --
    RunService.RenderStepped:Connect(function()
        FOVCircle.Visible = _G.Aimbot; FOVCircle.Radius = _G.AimFOV; 
        FOVCircle.Position = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
        
        if Player.Character and Player.Character:FindFirstChild("Humanoid") and Player.Character:FindFirstChild("HumanoidRootPart") then
            local Hum = Player.Character.Humanoid
            local HRP = Player.Character.HumanoidRootPart

            Hum.WalkSpeed = _G.Speed
            Hum.JumpPower = _G.JumpPower
            Hum.UseJumpPower = true

            if _G.Fly then
                HRP.Velocity = Vector3.new(0, 1.5, 0)
                local moveDir = Hum.MoveDirection
                if moveDir.Magnitude > 0 then
                    HRP.CFrame = HRP.CFrame + (moveDir * (_G.FlySpeed / 8))
                end
                if UIS:IsKeyDown(Enum.KeyCode.Space) then HRP.CFrame *= CFrame.new(0, _G.FlySpeed/12, 0) end
                if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then HRP.CFrame *= CFrame.new(0, -_G.FlySpeed/12, 0) end
            end

            if _G.HitboxAtivado then
                for _, enemy in pairs(Players:GetPlayers()) do
                    if enemy ~= Player and enemy.Character and enemy.Character:FindFirstChild("Head") then
                        enemy.Character.Head.Size = Vector3.new(_G.HitboxSize, _G.HitboxSize, _G.HitboxSize)
                        enemy.Character.Head.Transparency = 0.5
                        enemy.Character.Head.CanCollide = false
                    end
                end
            end

            if _G.FullBright then
                Lighting.Brightness = 2; Lighting.ClockTime = 14; Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
            end

            if _G.Noclip then
                for _, p in pairs(Player.Character:GetDescendants()) do
                    if p:IsA("BasePart") then p.CanCollide = false end
                end
            end
        end

        if _G.Aimbot then
            local target, dist = nil, _G.AimFOV
            for _, v in pairs(Players:GetPlayers()) do
                if v ~= Player and v.Character and v.Character:FindFirstChild("Head") then
                    local p, screen = Camera:WorldToViewportPoint(v.Character.Head.Position)
                    if screen then
                        local m = (Vector2.new(p.X, p.Y) - Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)).Magnitude
                        if m < dist then
                            if _G.AimVisible then
                                if #Camera:GetPartsObscuringTarget({v.Character.Head.Position}, {Player.Character, v.Character}) == 0 then
                                    dist = m; target = v.Character.Head
                                end
                            else dist = m; target = v.Character.Head end
                        end
                    end
                end
            end
            if target then 
                local targetPos = CFrame.new(Camera.CFrame.Position, target.Position)
                Camera.CFrame = Camera.CFrame:Lerp(targetPos, _G.AimSmooth) 
            end
        end
    end)

    Player.Idled:Connect(function()
        if _G.AntiAFK then game:GetService("VirtualUser"):Button2Down(Vector2.new(0,0), Camera.CFrame); task.wait(1); game:GetService("VirtualUser"):Button2Up(Vector2.new(0,0), Camera.CFrame) end
    end)

    local Close = Instance.new("TextButton", Main); Close.Size = UDim2.new(0, 30, 0, 30); Close.Position = UDim2.new(1,-35, 0, 5); Close.Text = "−"; Close.TextColor3 = BRANCO; Close.BackgroundTransparency = 1; Close.TextSize = 25
    local Open = Instance.new("ImageButton", ScreenGui); Open.Size = UDim2.new(0, 45, 0, 45); Open.Position = UDim2.new(0.05, 0, 0.2, 0); Open.BackgroundColor3 = Color3.fromRGB(10,10,10); Open.Image = "rbxassetid://6031763426"; Open.ImageColor3 = VERDE; Open.Visible = false; Instance.new("UICorner", Open).CornerRadius = UDim.new(1,0); Instance.new("UIStroke", Open).Color = VERDE
    Close.MouseButton1Click:Connect(function() Main.Visible = false; Open.Visible = true end)
    Open.MouseButton1Click:Connect(function() Main.Visible = true; Open.Visible = false end)

    Pages["ABA AIM"].Visible = true; TS:Create(TabBtns["ABA AIM"], TweenInfo.new(0.2), {TextColor3 = VERDE}):Play()
end

-- [[ TELA DE LOGIN ]] --
local function IniciarLogin()
    local sg = Instance.new("ScreenGui", CoreGui); sg.Name = "TH_Login_Premium"; sg.IgnoreGuiInset = true
    local main = Instance.new("Frame", sg); main.Size = UDim2.new(1, 0, 1, 0); main.BackgroundColor3 = Color3.fromRGB(10,10,10)
    
    local container = Instance.new("Frame", main); container.Size = UDim2.new(0, 800, 0, 250); container.Position = UDim2.new(0.5, -400, 0.45, -125); container.BackgroundTransparency = 1
    local thLabel = Instance.new("TextLabel", container); thLabel.Size = UDim2.new(1, 0, 0, 80); thLabel.RichText = true; thLabel.Text = '<font color="rgb(255,255,255)">TH</font> <font color="rgb(0,255,100)">SYSTEM</font>'; thLabel.Font = "GothamBold"; thLabel.TextSize = 75; thLabel.BackgroundTransparency = 1
    local

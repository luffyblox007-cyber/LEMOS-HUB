-- LEMO'S HUB v1.0
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TS = game:GetService("TweenService")
local RS = game:GetService("RunService")
local LP, PG = Players.LocalPlayer, Players.LocalPlayer:WaitForChild("PlayerGui")

-- ============================================================
-- ANTI-DUPLICAÇÃO REAL
-- Se já existe uma instância rodando, NÃO faz nada.
-- Caso contrário, limpa tudo da execução anterior e marca ativo.
-- ============================================================
if _G.__LemosHubActive == true then
    return
end
_G.__LemosHubActive = true

-- Encerra conexões antigas, se existirem
if _G.__LemosHubConnections then
    for _, c in ipairs(_G.__LemosHubConnections) do
        pcall(function() c:Disconnect() end)
    end
end
_G.__LemosHubConnections = {}

-- Limpa GUIs antigas
for _, old in ipairs(PG:GetChildren()) do
    if old.Name == "LemosHub" or old.Name == "LemosHubSplash" or old.Name == "LemosHubFAB" or old.Name == "LemosHubToast" then
        pcall(function() old:Destroy() end)
    end
end

-- Helper para registrar conexões e permitir limpeza global
local function track(conn)
    table.insert(_G.__LemosHubConnections, conn)
    return conn
end

local W, H, SB, HD, ANIM = 590, 390, 140, 48, 0.28
local KEY = Enum.KeyCode.K
local SPLASH_TIME = 8
local FAB_SIZE = 40
local VERSION = "1.0"

local Themes = {
    Dark = {Bg=Color3.fromRGB(18,22,30),Hd=Color3.fromRGB(12,15,22),Sb=Color3.fromRGB(15,19,27),Ct=Color3.fromRGB(22,27,37),Cd=Color3.fromRGB(26,32,44),Bd=Color3.fromRGB(40,70,120),T1=Color3.fromRGB(235,240,250),T2=Color3.fromRGB(150,165,190),Ac=Color3.fromRGB(55,95,160),Dg=Color3.fromRGB(180,60,60),Of=Color3.fromRGB(50,60,78),On=Color3.fromRGB(55,95,160)},
    Light = {Bg=Color3.fromRGB(240,243,248),Hd=Color3.fromRGB(225,230,240),Sb=Color3.fromRGB(232,237,245),Ct=Color3.fromRGB(248,250,253),Cd=Color3.fromRGB(255,255,255),Bd=Color3.fromRGB(170,190,220),T1=Color3.fromRGB(25,35,55),T2=Color3.fromRGB(90,105,130),Ac=Color3.fromRGB(70,110,180),Dg=Color3.fromRGB(200,70,70),Of=Color3.fromRGB(190,200,215),On=Color3.fromRGB(70,110,180)}
}
local TN, T = "Dark", Themes.Dark

local S = {
    Open=true, Anim=false,
    Key=KEY, Capture=false,
    ESP=false, TC=false, FLY=false, INV=false,
    Spd=5, WSpd=1, WSpdOn=true,
    Drag=false, DIn=nil, DSp=nil, DOff=nil,
    HotFly=false, HotESP=false, HotInv=false, HotSpd=false,
    KeyFly=Enum.KeyCode.F, KeyESP=Enum.KeyCode.Q, KeyInv=Enum.KeyCode.I, KeySpd=Enum.KeyCode.V,
    CaptureSlot=nil,
}

local function mk(c,p,ch) local i=Instance.new(c); for k,v in pairs(p or {}) do i[k]=v end; for _,x in ipairs(ch or {}) do x.Parent=i end; return i end
local function cr(p,r) return mk("UICorner",{CornerRadius=UDim.new(0,r or 8),Parent=p}) end
local TH = {}
local function reg(i,k,p) table.insert(TH,{I=i,K=k,P=p or "BackgroundColor3"}) end
local function theme(n) TN=n; T=Themes[n] or Themes.Dark; for _,e in ipairs(TH) do local c=T[e.K]; if c then e.I[e.P]=c end end; LP:SetAttribute("LemosTheme", n) end

local function panel(parent, size, pos, bgKey, borderKey, radius)
    local f = mk("Frame", {
        Size = size, Position = pos,
        BackgroundColor3 = T[bgKey], BorderColor3 = T[borderKey],
        BorderSizePixel = 1, ClipsDescendants = true, Parent = parent,
    })
    cr(f, radius); reg(f, bgKey); reg(f, borderKey, "BorderColor3")
    return f
end

-- Persistência
local function loadKey(attrName, fallback)
    local v = LP:GetAttribute(attrName)
    if v then
        local ok, code = pcall(function() return Enum.KeyCode[v] end)
        if ok and code then return code end
    end
    return fallback
end

local a = LP:GetAttribute("LemosTheme"); if a and Themes[a] then TN = a end
S.Key    = loadKey("LemosKey", KEY)
S.KeyFly = loadKey("LemosKeyFly", Enum.KeyCode.F)
S.KeyESP = loadKey("LemosKeyESP", Enum.KeyCode.Q)
S.KeyInv = loadKey("LemosKeyInv", Enum.KeyCode.I)
S.KeySpd = loadKey("LemosKeySpd", Enum.KeyCode.V)

local c1 = LP:GetAttribute("LemosFlySpd"); if typeof(c1)=="number" then S.Spd=math.clamp(c1,1,10) end
local c2 = LP:GetAttribute("LemosWalkSpd"); if typeof(c2)=="number" then S.WSpd=math.clamp(c2,1,10) end
local c3 = LP:GetAttribute("LemosHotFly"); if typeof(c3)=="boolean" then S.HotFly=c3 end
local c4 = LP:GetAttribute("LemosHotESP"); if typeof(c4)=="boolean" then S.HotESP=c4 end
local c5 = LP:GetAttribute("LemosHotInv"); if typeof(c5)=="boolean" then S.HotInv=c5 end
local c6 = LP:GetAttribute("LemosHotSpd"); if typeof(c6)=="boolean" then S.HotSpd=c6 end

-- Toasts
local ToastGui = mk("ScreenGui",{Name="LemosHubToast",ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,IgnoreGuiInset=true,DisplayOrder=1003,Parent=PG})
local function toast(msg)
    local f = mk("Frame",{Size=UDim2.new(0,200,0,32),Position=UDim2.new(1,-220,1,-100),BackgroundColor3=Color3.fromRGB(26,32,44),BorderColor3=Color3.fromRGB(70,130,220),BorderSizePixel=1,BackgroundTransparency=1,ZIndex=2,Parent=ToastGui})
    cr(f,8)
    local txt = mk("TextLabel",{Size=UDim2.new(1,-8,1,0),BackgroundTransparency=1,Text=msg,Font=Enum.Font.GothamMedium,TextSize=12,TextColor3=Color3.fromRGB(235,240,250),TextTransparency=1,TextXAlignment=Enum.TextXAlignment.Center,ZIndex=3,Parent=f})
    TS:Create(f,TweenInfo.new(0.2),{BackgroundTransparency=0}):Play()
    TS:Create(txt,TweenInfo.new(0.2),{TextTransparency=0}):Play()
    task.delay(2,function()
        local t1=TS:Create(f,TweenInfo.new(0.3),{BackgroundTransparency=1}); t1:Play()
        TS:Create(txt,TweenInfo.new(0.3),{TextTransparency=1}):Play()
        t1.Completed:Connect(function() f:Destroy() end)
    end)
end

-- Splash
local SplashGui = mk("ScreenGui",{Name="LemosHubSplash",ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,IgnoreGuiInset=true,DisplayOrder=1001,Parent=PG})
local SplashPanel = panel(SplashGui,UDim2.new(0,340,0,220),UDim2.new(0.5,-170,0.5,-110),"Bg","Bd",12)
local SplashHeader = mk("Frame",{Size=UDim2.new(1,0,0,32),BackgroundColor3=T.Hd,BorderSizePixel=0,ZIndex=2,Parent=SplashPanel}); reg(SplashHeader,"Hd")
mk("TextLabel",{Size=UDim2.new(1,-20,0,32),Position=UDim2.new(0,12,0,0),BackgroundTransparency=1,Text="LEMO'S HUB",Font=Enum.Font.GothamBold,TextSize=13,TextColor3=Color3.fromRGB(235,240,250),TextXAlignment=Enum.TextXAlignment.Left,ZIndex=3,Parent=SplashHeader})
local ParticleLayer = mk("Frame",{Size=UDim2.new(1,0,1,-32),Position=UDim2.new(0,0,0,32),BackgroundTransparency=1,ClipsDescendants=true,ZIndex=2,Parent=SplashPanel})
local LogoWrap = mk("Frame",{Size=UDim2.new(0,56,0,56),Position=UDim2.new(0.5,-28,0,44),BackgroundTransparency=1,ZIndex=4,Parent=SplashPanel})
local LogoRing = mk("Frame",{Size=UDim2.new(1,22,1,22),Position=UDim2.new(0,-11,0,-11),BackgroundTransparency=1,BorderColor3=Color3.fromRGB(70,130,220),BorderSizePixel=1,ZIndex=3,Parent=LogoWrap}); cr(LogoRing,20)
local LogoGlow = mk("Frame",{Size=UDim2.new(1,14,1,14),Position=UDim2.new(0,-7,0,-7),BackgroundColor3=Color3.fromRGB(55,95,160),BackgroundTransparency=0.85,BorderSizePixel=0,ZIndex=3,Parent=LogoWrap}); cr(LogoGlow,16)
local LogoC = mk("Frame",{Size=UDim2.new(1,0,1,0),BackgroundColor3=Color3.fromRGB(26,32,44),BorderColor3=Color3.fromRGB(70,130,220),BorderSizePixel=1,ZIndex=5,Parent=LogoWrap}); cr(LogoC,12)
mk("TextLabel",{Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,Text="L",Font=Enum.Font.GothamBold,TextSize=32,TextColor3=Color3.fromRGB(140,190,255),ZIndex=6,Parent=LogoC})
mk("Frame",{Size=UDim2.new(1,-40,0,1),Position=UDim2.new(0,20,0,120),BackgroundColor3=Color3.fromRGB(40,70,120),BorderSizePixel=0,ZIndex=3,Parent=SplashPanel})
mk("TextLabel",{Size=UDim2.new(1,-20,0,16),Position=UDim2.new(0,10,0,128),BackgroundTransparency=1,Text="LEMO'S HUB",Font=Enum.Font.Gotham,TextSize=11,TextColor3=Color3.fromRGB(150,165,190),ZIndex=3,Parent=SplashPanel})
mk("TextLabel",{Size=UDim2.new(1,-20,0,14),Position=UDim2.new(0,10,0,148),BackgroundTransparency=1,Text="Carregando...",Font=Enum.Font.Gotham,TextSize=10,TextColor3=Color3.fromRGB(150,165,190),ZIndex=3,Parent=SplashPanel})
local BarBg = panel(SplashPanel,UDim2.new(1,-40,0,8),UDim2.new(0,20,0,172),"Bg","Bd",4); BarBg.BackgroundColor3=Color3.fromRGB(24,34,54); BarBg.ZIndex=4
local BarFill = mk("Frame",{Size=UDim2.new(0,0,1,0),BackgroundColor3=Color3.fromRGB(70,130,220),BorderSizePixel=0,ZIndex=5,Parent=BarBg}); cr(BarFill,4)
local BarPct = mk("TextLabel",{Size=UDim2.new(1,0,0,14),Position=UDim2.new(0,0,1,4),BackgroundTransparency=1,Text="0%",Font=Enum.Font.Gotham,TextSize=10,TextColor3=Color3.fromRGB(150,165,190),TextXAlignment=Enum.TextXAlignment.Right,ZIndex=5,Parent=BarBg})

local particles = {}
local function spawnParticle()
    local size=math.random(10,18)
    local p = mk("TextLabel",{Size=UDim2.new(0,size,0,size),Position=UDim2.new(math.random(5,95)/100,0,math.random(5,75)/100,0),BackgroundTransparency=1,Text="+",Font=Enum.Font.GothamBold,TextSize=math.random(12,22),TextColor3=Color3.fromRGB(70,130,220),TextTransparency=1,Rotation=math.random(-15,15),ZIndex=2,Parent=ParticleLayer})
    table.insert(particles,{obj=p,startT=tick(),dur=math.random(12,20)/10,peak=math.random(25,55)/100,rot=p.Rotation})
end
for i=1,10 do spawnParticle() end

track(RS.RenderStepped:Connect(function()
    if not SplashGui or not SplashGui.Parent then return end
    local now = tick()
    for i=#particles,1,-1 do
        local pt=particles[i]; local t=(now-pt.startT)/pt.dur
        if t>=1 then pt.obj:Destroy(); table.remove(particles,i); spawnParticle()
        else
            local fi=math.min(t*4,1); local fo=1-math.max((t-0.6)/0.4,0)
            pt.obj.TextTransparency=1-(math.min(fi,fo)*pt.peak)
            pt.obj.Rotation=pt.rot+math.sin(now*3+i)*8
        end
    end
end))

-- Hub principal
local Gui = mk("ScreenGui",{Name="LemosHub",ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,IgnoreGuiInset=true,DisplayOrder=999,Parent=PG})
local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920,1080)
local Main = panel(Gui,UDim2.new(0,W,0,H),UDim2.new(0,(vp.X-W)/2,0,(vp.Y-H)/2),"Bg","Bd",12); Main.Visible=false; Main.ZIndex=2
local winPos = Vector2.new((vp.X-W)/2,(vp.Y-H)/2)

local Header = mk("Frame",{Size=UDim2.new(1,0,0,HD),BackgroundColor3=T.Hd,BorderSizePixel=0,Active=true,ClipsDescendants=true,ZIndex=3,Parent=Main}); reg(Header,"Hd")
mk("TextLabel",{Size=UDim2.new(0,250,0,22),Position=UDim2.new(0,16,0,6),BackgroundTransparency=1,Text="LEMO'S HUB",Font=Enum.Font.GothamBold,TextSize=16,TextColor3=T.T1,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=4,Active=false,Parent=Header})
mk("TextLabel",{Size=UDim2.new(0,250,0,14),Position=UDim2.new(0,16,0,27),BackgroundTransparency=1,Text="Central de Ferramentas",Font=Enum.Font.Gotham,TextSize=11,TextColor3=T.T2,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=4,Active=false,Parent=Header})
local Close = mk("TextButton",{Size=UDim2.new(0,32,0,32),Position=UDim2.new(1,-40,0,8),BackgroundColor3=T.Cd,BorderSizePixel=0,Text="X",Font=Enum.Font.GothamBold,TextSize=16,TextColor3=T.Dg,AutoButtonColor=false,ZIndex=5,Parent=Header}); cr(Close,8)
Close.MouseEnter:Connect(function() TS:Create(Close,TweenInfo.new(.15),{BackgroundColor3=T.Dg,TextColor3=Color3.new(1,1,1)}):Play() end)
Close.MouseLeave:Connect(function() TS:Create(Close,TweenInfo.new(.15),{BackgroundColor3=T.Cd,TextColor3=T.Dg}):Play() end)

local Sidebar = mk("Frame",{Size=UDim2.new(0,SB,1,-HD),Position=UDim2.new(0,0,0,HD),BackgroundColor3=T.Sb,BorderSizePixel=0,ClipsDescendants=true,ZIndex=3,Parent=Main})
mk("UIListLayout",{SortOrder=Enum.SortOrder.LayoutOrder,Padding=UDim.new(0,8),Parent=Sidebar})
mk("UIPadding",{PaddingTop=UDim.new(0,12),PaddingLeft=UDim.new(0,10),PaddingRight=UDim.new(0,10),PaddingBottom=UDim.new(0,12),Parent=Sidebar})

local Content = mk("Frame",{Size=UDim2.new(1,-SB,1,-HD),Position=UDim2.new(0,SB,0,HD),BackgroundColor3=T.Ct,BorderSizePixel=0,ClipsDescendants=true,ZIndex=3,Parent=Main})

local Tabs, Cur = {}, nil
local function page(n)
    local p=mk("ScrollingFrame",{Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,BorderSizePixel=0,AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=4,ScrollBarImageColor3=T.Bd,Visible=false,ZIndex=4,Parent=Content})
    mk("UIListLayout",{SortOrder=Enum.SortOrder.LayoutOrder,Padding=UDim.new(0,10),Parent=p})
    mk("UIPadding",{PaddingTop=UDim.new(0,16),PaddingBottom=UDim.new(0,16),PaddingLeft=UDim.new(0,16),PaddingRight=UDim.new(0,16),Parent=p})
    return p
end
local function tab(n,l,o)
    local b=mk("TextButton",{Size=UDim2.new(1,0,0,36),BackgroundColor3=T.Sb,BorderSizePixel=0,Text=l,Font=Enum.Font.GothamMedium,TextSize=13,TextColor3=T.T2,AutoButtonColor=false,LayoutOrder=o,ZIndex=4,Parent=Sidebar}); cr(b,8); reg(b,"Sb"); reg(b,"T2","TextColor3")
    local p=page(n); Tabs[n]={Button=b,Page=p}
    b.MouseButton1Click:Connect(function()
        if Cur==n then return end
        if Cur then local o=Tabs[Cur]; o.Page.Visible=false; TS:Create(o.Button,TweenInfo.new(.15),{BackgroundColor3=T.Sb,TextColor3=T.T2}):Play() end
        Cur=n; local q=Tabs[n]; q.Page.Visible=true; TS:Create(q.Button,TweenInfo.new(.15),{BackgroundColor3=T.Ac,TextColor3=Color3.new(1,1,1)}):Play()
    end)
end
tab("Home","Início",1); tab("Opt","Opções",2); tab("Set","Config",3); tab("Help","Ajuda",4)

local function sec(p,t,o) local l=mk("TextLabel",{Size=UDim2.new(1,0,0,22),BackgroundTransparency=1,Text=t,Font=Enum.Font.GothamBold,TextSize=14,TextColor3=T.T1,TextXAlignment=Enum.TextXAlignment.Left,LayoutOrder=o,Parent=p}); reg(l,"T1","TextColor3"); return l end
local function par(p,t,o) local l=mk("TextLabel",{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,Text=t,Font=Enum.Font.Gotham,TextSize=12,TextColor3=T.T2,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,LayoutOrder=o,Parent=p}); reg(l,"T2","TextColor3"); return l end
local function card(p,t,o)
    local c=mk("Frame",{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundColor3=T.Cd,BorderColor3=T.Bd,BorderSizePixel=1,ClipsDescendants=true,LayoutOrder=o,Parent=p})
    cr(c,10); reg(c,"Cd"); reg(c,"Bd","BorderColor3")
    mk("UIListLayout",{SortOrder=Enum.SortOrder.LayoutOrder,Padding=UDim.new(0,8),Parent=c})
    mk("UIPadding",{PaddingTop=UDim.new(0,12),PaddingBottom=UDim.new(0,12),PaddingLeft=UDim.new(0,14),PaddingRight=UDim.new(0,14),Parent=c})
    local l=mk("TextLabel",{Size=UDim2.new(1,0,0,20),BackgroundTransparency=1,Text=t,Font=Enum.Font.GothamBold,TextSize=13,TextColor3=T.T1,TextXAlignment=Enum.TextXAlignment.Left,LayoutOrder=1,Parent=c}); reg(l,"T1","TextColor3"); return c
end
local function tgl(c,l,ini,o,cb)
    local r=mk("Frame",{Size=UDim2.new(1,0,0,24),BackgroundTransparency=1,LayoutOrder=o or 3,Parent=c})
    local lbl=mk("TextLabel",{Size=UDim2.new(1,-60,1,0),BackgroundTransparency=1,Text=l,Font=Enum.Font.Gotham,TextSize=12,TextColor3=T.T2,TextXAlignment=Enum.TextXAlignment.Left,Parent=r}); reg(lbl,"T2","TextColor3")
    local on=ini or false
    local b=mk("TextButton",{Size=UDim2.new(0,44,0,22),Position=UDim2.new(1,-44,.5,-11),BackgroundColor3=on and T.On or T.Of,BorderSizePixel=0,Text="",AutoButtonColor=false,Parent=r}); cr(b,11)
    local k=mk("Frame",{Size=UDim2.new(0,18,0,18),Position=on and UDim2.new(1,-20,.5,-9) or UDim2.new(0,2,.5,-9),BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,Parent=b}); cr(k,9)
    b.MouseButton1Click:Connect(function() on=not on; TS:Create(b,TweenInfo.new(.18),{BackgroundColor3=on and T.On or T.Of}):Play(); TS:Create(k,TweenInfo.new(.18),{Position=on and UDim2.new(1,-20,.5,-9) or UDim2.new(0,2,.5,-9)}):Play(); if cb then cb(on) end end)
end
local function brow(c,l,bt,o,cb)
    local r=mk("Frame",{Size=UDim2.new(1,0,0,30),BackgroundTransparency=1,LayoutOrder=o or 3,Parent=c})
    local lb=mk("TextLabel",{Size=UDim2.new(1,-150,1,0),BackgroundTransparency=1,Text=l,Font=Enum.Font.Gotham,TextSize=12,TextColor3=T.T2,TextXAlignment=Enum.TextXAlignment.Left,Parent=r}); reg(lb,"T2","TextColor3")
    local b=mk("TextButton",{Size=UDim2.new(0,130,0,28),Position=UDim2.new(1,-130,.5,-14),BackgroundColor3=T.Ac,BorderSizePixel=0,Text=bt,Font=Enum.Font.GothamMedium,TextSize=12,TextColor3=Color3.new(1,1,1),AutoButtonColor=false,Parent=r}); cr(b,8); reg(b,"Ac")
    b.MouseButton1Click:Connect(function() if cb then cb(b,lb) end end); return lb,b
end

-- Aba Início
do
    local p = Tabs.Home.Page
    sec(p,"Bem-vindo ao LEMO'S HUB",1)
    par(p,"O LEMO'S HUB funciona como uma ferramenta script capaz de ajudar os jogadores da forma em que for precisa para que todos possam ter uma gameplay da melhor forma possível! Utilizando este script, entre em uma diversificação imersiva e crie uma experiência única da forma que você quiser!",2)
    sec(p,"Funcionalidades",3)
    par(p,
        "✦ ESP — Destaque visual elegante em alvos autorizados, com Team Check opcional para diferenciar aliados e adversários.\n" ..
        "✦ FLY — Movimentação aérea fluida com controle de velocidade (1 a 10), ideal para exploração e testes.\n" ..
        "✦ VELOCIDADE — Ajuste progressivo da velocidade de caminhada (1 a 10), indo da velocidade padrão até o dobro.\n" ..
        "✦ INVISIBILIDADE — Deixa o personagem local 100% invisível aos próprios olhos. Permanece ativo até ser desativado manualmente.",
        4)
    sec(p,"Avisos",5)
    par(p,"O LEMO'S HUB está em constante atualização. Por hora, você se encontra na versão " .. VERSION .. ", a mais atualizada do momento e a com maior diversificação de opções e possibilidades.",6)
end

-- FLY
local fly = nil
local function startFly()
    local ch=LP.Character; if not ch then return end
    local hrp,hum=ch:FindFirstChild("HumanoidRootPart"),ch:FindFirstChildOfClass("Humanoid"); if not hrp or not hum then return end
    hum.PlatformStand=true
    local a=hrp:FindFirstChild("FA") or mk("Attachment",{Name="FA",Parent=hrp})
    fly={hrp=hrp,hum=hum,att=a,lv=mk("LinearVelocity",{Attachment0=a,MaxForce=math.huge,VectorVelocity=Vector3.zero,Parent=hrp}),ao=mk("AlignOrientation",{Attachment0=a,Mode=Enum.OrientationAlignmentMode.OneAttachment,MaxTorque=math.huge,CFrame=hrp.CFrame,Parent=hrp})}
end
local function stopFly() if not fly then return end; for _,k in ipairs({"lv","ao","att"}) do if fly[k] then fly[k]:Destroy() end end; if fly.hum then fly.hum.PlatformStand=false end; fly=nil end
track(RS.RenderStepped:Connect(function()
    if not S.FLY or not fly then return end
    local cam=workspace.CurrentCamera; if not cam then return end
    local mv=Vector3.zero
    if UIS:IsKeyDown(Enum.KeyCode.W) then mv+=cam.CFrame.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.S) then mv-=cam.CFrame.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.A) then mv-=cam.CFrame.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.D) then mv+=cam.CFrame.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.Space) then mv+=Vector3.yAxis end
    if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then mv-=Vector3.yAxis end
    if mv.Magnitude>0 then mv=mv.Unit*(S.Spd*16) end
    fly.lv.VectorVelocity=mv; fly.ao.CFrame=CFrame.new(fly.hrp.Position,fly.hrp.Position+cam.CFrame.LookVector)
end))

-- ESP
local hl={}
local function espU(pl)
    local ch=pl.Character; if not ch then return end
    local old=ch:FindFirstChild("HubESP"); if old then old:Destroy() end
    local c=Color3.fromRGB(220,60,60); if pl.Team and LP.Team and pl.Team==LP.Team then c=Color3.fromRGB(60,200,100) end
    hl[pl]=mk("Highlight",{Name="HubESP",Adornee=ch,FillColor=c,OutlineColor=Color3.new(1,1,1),FillTransparency=.5,OutlineTransparency=0,Parent=ch})
end
local function espC(pl) local ch=pl.Character; if ch then local h=ch:FindFirstChild("HubESP"); if h then h:Destroy() end end; hl[pl]=nil end
local function espShould(pl)
    if pl==LP then return false end
    if S.TC and pl.Team and LP.Team and pl.Team==LP.Team then return false end
    local ch=pl.Character; if not ch then return false end
    local h=ch:FindFirstChild("HumanoidRootPart"); local mh=LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    return h and mh and (h.Position-mh.Position).Magnitude<=500
end
local function espR()
    if not S.ESP then for pl in pairs(hl) do espC(pl) end; return end
    for _,pl in ipairs(Players:GetPlayers()) do
        if espShould(pl) then if not hl[pl] then espU(pl) end elseif hl[pl] then espC(pl) end
    end
end
task.spawn(function() while _G.__LemosHubActive do task.wait(.5); if S.ESP then espR() end end end)

-- INVISIBILIDADE
local function applyInvisibility()
    local ch = LP.Character
    if not ch then return end
    local target = S.INV and 1 or 0
    for _, d in ipairs(ch:GetDescendants()) do
        if d:IsA("BasePart") or d:IsA("Decal") then
            d.LocalTransparencyModifier = target
        end
    end
end
task.spawn(function() while _G.__LemosHubActive do task.wait(0.2); if S.INV then applyInvisibility() end end end)

-- VELOCIDADE
local function applyWalkSpeed()
    local ch = LP.Character
    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
    if hum then
        if S.WSpdOn then
            local factor = (S.WSpd - 1) / 9
            hum.WalkSpeed = 16 * (1 + factor)
        else
            hum.WalkSpeed = 16
        end
    end
end

-- ABA OPÇÕES
do
    local p=Tabs.Opt.Page
    local c1=card(p,"ESP — Alvos Autorizados",1)
    par(c1,"Highlight oficial + Team Check.",2)
    tgl(c1,"Ativar ESP",S.ESP,3,function(v) S.ESP=v; espR(); toast("ESP " .. (v and "ativado" or "desativado")) end)
    tgl(c1,"Team Check (ignorar aliados)",S.TC,4,function(v) S.TC=v; if S.ESP then espR() end end)

    local c2=card(p,"FLY — Movimentação Aérea",2)
    par(c2,"LinearVelocity. W/A/S/D move, Espaço sobe, LeftControl desce.",2)
    tgl(c2,"Ativar Fly",S.FLY,3,function(v) S.FLY=v; if v then startFly() else stopFly() end; toast("Fly " .. (v and "ativado" or "desativado")) end)
    local sr=mk("Frame",{Size=UDim2.new(1,0,0,26),BackgroundTransparency=1,LayoutOrder=4,Parent=c2})
    local sl=mk("TextLabel",{Size=UDim2.new(1,-80,1,0),BackgroundTransparency=1,Text="Velocidade (1–10): "..S.Spd,Font=Enum.Font.Gotham,TextSize=12,TextColor3=T.T2,TextXAlignment=Enum.TextXAlignment.Left,Parent=sr})
    local mb=mk("TextButton",{Size=UDim2.new(0,26,0,22),Position=UDim2.new(1,-58,.5,-11),BackgroundColor3=T.Ac,BorderSizePixel=0,Text="-",Font=Enum.Font.GothamBold,TextSize=14,TextColor3=Color3.new(1,1,1),AutoButtonColor=false,Parent=sr}); cr(mb,6)
    local pb=mk("TextButton",{Size=UDim2.new(0,26,0,22),Position=UDim2.new(1,-26,.5,-11),BackgroundColor3=T.Ac,BorderSizePixel=0,Text="+",Font=Enum.Font.GothamBold,TextSize=14,TextColor3=Color3.new(1,1,1),AutoButtonColor=false,Parent=sr}); cr(pb,6)
    mb.MouseButton1Click:Connect(function() if S.Spd>1 then S.Spd-=1; sl.Text="Velocidade (1–10): "..S.Spd; LP:SetAttribute("LemosFlySpd", S.Spd) end end)
    pb.MouseButton1Click:Connect(function() if S.Spd<10 then S.Spd+=1; sl.Text="Velocidade (1–10): "..S.Spd; LP:SetAttribute("LemosFlySpd", S.Spd) end end)

    local c3=card(p,"VELOCIDADE — Caminhada",3)
    par(c3,"Nível 1 = velocidade normal (16). Nível 10 = dobro (32). Aplica no personagem.",2)
    local sr2=mk("Frame",{Size=UDim2.new(1,0,0,26),BackgroundTransparency=1,LayoutOrder=3,Parent=c3})
    local sl2=mk("TextLabel",{Size=UDim2.new(1,-80,1,0),BackgroundTransparency=1,Text="Nível (1–10): "..S.WSpd,Font=Enum.Font.Gotham,TextSize=12,TextColor3=T.T2,TextXAlignment=Enum.TextXAlignment.Left,Parent=sr2})
    local mb2=mk("TextButton",{Size=UDim2.new(0,26,0,22),Position=UDim2.new(1,-58,.5,-11),BackgroundColor3=T.Ac,BorderSizePixel=0,Text="-",Font=Enum.Font.GothamBold,TextSize=14,TextColor3=Color3.new(1,1,1),AutoButtonColor=false,Parent=sr2}); cr(mb2,6)
    local pb2=mk("TextButton",{Size=UDim2.new(0,26,0,22),Position=UDim2.new(1,-26,.5,-11),BackgroundColor3=T.Ac,BorderSizePixel=0,Text="+",Font=Enum.Font.GothamBold,TextSize=14,TextColor3=Color3.new(1,1,1),AutoButtonColor=false,Parent=sr2}); cr(pb2,6)
    mb2.MouseButton1Click:Connect(function() if S.WSpd>1 then S.WSpd-=1; sl2.Text="Nível (1–10): "..S.WSpd; applyWalkSpeed(); LP:SetAttribute("LemosWalkSpd", S.WSpd) end end)
    pb2.MouseButton1Click:Connect(function() if S.WSpd<10 then S.WSpd+=1; sl2.Text="Nível (1–10): "..S.WSpd; applyWalkSpeed(); LP:SetAttribute("LemosWalkSpd", S.WSpd) end end)

    local c4=card(p,"INVISIBILIDADE",4)
    par(c4,"Deixa o personagem local 100% invisível aos próprios olhos. Permanece ativo até ser desativado manualmente.",2)
    tgl(c4,"Ativar Invisibilidade",S.INV,3,function(v) S.INV=v; applyInvisibility(); toast("Invisibilidade " .. (v and "ativada" or "desativada")) end)
end

-- ABA CONFIG
do
    local p=Tabs.Set.Page
    local c1=card(p,"Tema da Interface",1)
    brow(c1,"Tema atual: "..TN,"Alternar Tema",2,function(b,l) local n=(TN=="Dark") and "Light" or "Dark"; theme(n); l.Text="Tema atual: "..n; toast("Tema: "..n) end)

    local c2=card(p,"Tecla de Abertura",2)
    local kl,kb=brow(c2,"Tecla atual: "..S.Key.Name,"Configurar Tecla",2,function(b) S.Capture=true; S.CaptureSlot="open"; b.Text="Aguardando tecla..." end)
    Tabs.Set.KL,Tabs.Set.KB=kl,kb

    local c3=card(p,"Atalhos das Ferramentas",3)
    par(c3,"Escolha quais atalhos ficam ativos e configure a tecla de cada ferramenta.",2)

    tgl(c3,"Ativar atalho do Fly",S.HotFly,3,function(v) S.HotFly=v; LP:SetAttribute("LemosHotFly", v) end)
    local fkl,fkb = brow(c3,"Fly: "..S.KeyFly.Name,"Configurar",4,function(b,l) S.Capture=true; S.CaptureSlot="fly"; b.Text="Aguardando tecla..." end)
    Tabs.Set.KFL,Tabs.Set.KFB=fkl,fkb

    tgl(c3,"Ativar atalho do ESP",S.HotESP,5,function(v) S.HotESP=v; LP:SetAttribute("LemosHotESP", v) end)
    local ekl,ekb = brow(c3,"ESP: "..S.KeyESP.Name,"Configurar",6,function(b,l) S.Capture=true; S.CaptureSlot="esp"; b.Text="Aguardando tecla..." end)
    Tabs.Set.KEL,Tabs.Set.KEB=ekl,ekb

    tgl(c3,"Ativar atalho da Invisibilidade",S.HotInv,7,function(v) S.HotInv=v; LP:SetAttribute("LemosHotInv", v) end)
    local ikl,ikb = brow(c3,"Invisibilidade: "..S.KeyInv.Name,"Configurar",8,function(b,l) S.Capture=true; S.CaptureSlot="inv"; b.Text="Aguardando tecla..." end)
    Tabs.Set.KIL,Tabs.Set.KIB=ikl,ikb

    tgl(c3,"Ativar atalho da Velocidade",S.HotSpd,9,function(v) S.HotSpd=v; LP:SetAttribute("LemosHotSpd", v) end)
    local skl,skb = brow(c3,"Velocidade: "..S.KeySpd.Name,"Configurar",10,function(b,l) S.Capture=true; S.CaptureSlot="spd"; b.Text="Aguardando tecla..." end)
    Tabs.Set.KSL,Tabs.Set.KSB=skl,skb

    local c4=card(p,"Servidores",4); par(c4,"Área reservada para integrações oficiais futuras.",2)
    local c5=card(p,"AFK",5); par(c5,"Área informativa reservada.",2)

    local c6=card(p,"Resetar Configurações",6)
    par(c6,"Restaura tema Dark, teclas padrão, Fly 5, caminhada 1 e desliga ESP/Fly/INV.",2)
    local resetRow=mk("Frame",{Size=UDim2.new(1,0,0,30),BackgroundTransparency=1,LayoutOrder=3,Parent=c6})
    local resetBtn=mk("TextButton",{Size=UDim2.new(0,140,0,28),Position=UDim2.new(1,-140,.5,-14),BackgroundColor3=Color3.fromRGB(180,60,60),BorderSizePixel=0,Text="Resetar",Font=Enum.Font.GothamMedium,TextSize=12,TextColor3=Color3.new(1,1,1),AutoButtonColor=false,Parent=resetRow}); cr(resetBtn,8)
    resetBtn.MouseButton1Click:Connect(function()
        theme("Dark")
        S.Key=Enum.KeyCode.K; S.KeyFly=Enum.KeyCode.F; S.KeyESP=Enum.KeyCode.Q; S.KeyInv=Enum.KeyCode.I; S.KeySpd=Enum.KeyCode.V
        S.Spd=5; S.WSpd=1; S.WSpdOn=true
        S.ESP=false; S.FLY=false; S.INV=false; S.TC=false
        S.HotFly=false; S.HotESP=false; S.HotInv=false; S.HotSpd=false
        if S.FLY then stopFly() end
        espR(); applyWalkSpeed(); applyInvisibility()
        LP:SetAttribute("LemosTheme","Dark")
        LP:SetAttribute("LemosKey", S.Key.Name)
        LP:SetAttribute("LemosKeyFly", S.KeyFly.Name)
        LP:SetAttribute("LemosKeyESP", S.KeyESP.Name)
        LP:SetAttribute("LemosKeyInv", S.KeyInv.Name)
        LP:SetAttribute("LemosKeySpd", S.KeySpd.Name)
        LP:SetAttribute("LemosFlySpd", S.Spd)
        LP:SetAttribute("LemosWalkSpd", S.WSpd)
        LP:SetAttribute("LemosHotFly", false)
        LP:SetAttribute("LemosHotESP", false)
        LP:SetAttribute("LemosHotInv", false)
        LP:SetAttribute("LemosHotSpd", false)
        Tabs.Set.KL.Text="Tecla atual: "..S.Key.Name; Tabs.Set.KB.Text="Configurar Tecla"
        Tabs.Set.KFL.Text="Fly: "..S.KeyFly.Name; Tabs.Set.KFB.Text="Configurar"
        Tabs.Set.KEL.Text="ESP: "..S.KeyESP.Name; Tabs.Set.KEB.Text="Configurar"
        Tabs.Set.KIL.Text="Invisibilidade: "..S.KeyInv.Name; Tabs.Set.KIB.Text="Configurar"
        Tabs.Set.KSL.Text="Velocidade: "..S.KeySpd.Name; Tabs.Set.KSB.Text="Configurar"
        toast("Configurações resetadas")
    end)
end

-- ABA AJUDA
do
    local p=Tabs.Help.Page
    sec(p,"Sobre o LEMO'S HUB",1)
    par(p, VERSION .. " — Um script capaz de transformar totalmente a sua experiência e jogabilidade para algo ainda mais imersivo!",2)
    sec(p,"Funcionalidades",3)
    par(p,
        "✦ ESP: Sistema de destaque visual com Highlight oficial e Team Check, permitindo identificar alvos autorizados com clareza e diferenciar aliados de adversários.\n" ..
        "✦ FLY: Movimentação aérea fluida via LinearVelocity, com controle de velocidade de 1 a 10 e navegação livre pelo cenário.\n" ..
        "✦ VELOCIDADE: Ajuste progressivo da velocidade de caminhada em 10 níveis, indo da velocidade padrão até o dobro, para testes e exploração.\n" ..
        "✦ INVISIBILIDADE: Personagem local fica 100% invisível aos próprios olhos via LocalTransparencyModifier. Permanece ativo até ser desativado.\n" ..
        "✦ TEMA: Alternância instantânea entre Dark e Light, mantendo a identidade visual da hub em qualquer preferência.\n" ..
        "✦ TECLAS CONFIGURÁVEIS: Defina qualquer tecla para abrir a hub e para cada atalho de ferramenta (Fly, ESP, Invisibilidade e Velocidade).",
        4)
    sec(p,"Atalhos configuráveis",5)
    par(p,
        "✦ Fly: " .. S.KeyFly.Name .. "\n" ..
        "✦ ESP: " .. S.KeyESP.Name .. "\n" ..
        "✦ Invisibilidade: " .. S.KeyInv.Name .. "\n" ..
        "✦ Velocidade: " .. S.KeySpd.Name .. "\n" ..
        "Cada atalho pode ser ativado/desativado e ter sua tecla alterada na aba Config.",
        6)
    sec(p,"Aviso de uso",7)
    par(p,"Atualmente, o script está em fase de testes e não é totalmente confirmado utilizá-lo da forma que quiser, mas também não há evidências de que irá acontecer algo com sua conta ou com a sua gameplay caso utilize o LEMO'S HUB recorrentemente. A recomendação é utilizá-lo periodicamente, ou seja, de tempos em tempos.",8)
end

-- FAB
local FabGui = mk("ScreenGui",{Name="LemosHubFAB",ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,IgnoreGuiInset=true,DisplayOrder=1002,Parent=PG})
local Fab = panel(FabGui,UDim2.new(0,FAB_SIZE,0,FAB_SIZE),UDim2.new(0.5,-FAB_SIZE/2,1,-FAB_SIZE-24),"Bg","Ac",10); Fab.Visible=false; Fab.Active=true; Fab.ZIndex=2
mk("TextLabel",{Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,Text="L",Font=Enum.Font.GothamBold,TextSize=22,TextColor3=Color3.fromRGB(140,190,255),ZIndex=3,Parent=Fab})

local function defaultFabPos()
    local v=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920,1080)
    return Vector2.new((v.X-FAB_SIZE)/2, v.Y-FAB_SIZE-24)
end
local fabCurrentPos=defaultFabPos(); local fabTargetPos=fabCurrentPos
local fabDragging=false; local fabDragStart=nil; local fabStartPos=nil; local fabMoved=false

local function fabClamp(x,y)
    local v=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920,1080)
    return math.clamp(x,0,v.X-FAB_SIZE), math.clamp(y,0,v.Y-FAB_SIZE)
end

track(RS.RenderStepped:Connect(function(dt)
    if not Fab.Visible then return end
    if not fabDragging then
        fabCurrentPos=fabCurrentPos:Lerp(fabTargetPos,math.clamp(dt*14,0,1))
        Fab.Position=UDim2.new(0,fabCurrentPos.X,0,fabCurrentPos.Y)
    end
end))

Fab.InputBegan:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
        fabDragging=true; fabMoved=false
        fabDragStart=Vector2.new(i.Position.X,i.Position.Y)
        fabStartPos=Vector2.new(fabCurrentPos.X,fabCurrentPos.Y)
    end
end)
Fab.InputChanged:Connect(function(i)
    if not fabDragging then return end
    if i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch then
        local cur=Vector2.new(i.Position.X,i.Position.Y); local delta=cur-fabDragStart
        if delta.Magnitude>4 then fabMoved=true end
        local nx,ny=fabClamp(fabStartPos.X+delta.X,fabStartPos.Y+delta.Y)
        fabCurrentPos=Vector2.new(nx,ny); fabTargetPos=fabCurrentPos
        Fab.Position=UDim2.new(0,nx,0,ny)
    end
end)
track(UIS.InputEnded:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
        if fabDragging then fabDragging=false; if not fabMoved then openHub() end end
    end
end))

-- ABRIR / FECHAR (locais)
local function openHub()
    if S.Open or S.Anim then return end
    S.Anim=true; Main.Visible=true; Fab.Visible=false
    Main.Position=UDim2.new(0,winPos.X,0,winPos.Y+H/2)
    Main.Size=UDim2.new(0,W,0,0)
    TS:Create(Main,TweenInfo.new(ANIM,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{Size=UDim2.new(0,W,0,H),Position=UDim2.new(0,winPos.X,0,winPos.Y)}):Play()
    task.delay(ANIM,function() S.Open=true; S.Anim=false end)
end

local function closeHub()
    if not S.Open or S.Anim then return end
    S.Anim=true
    winPos=Vector2.new(Main.Position.X.Offset,Main.Position.Y.Offset)
    TS:Create(Main,TweenInfo.new(ANIM,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{Size=UDim2.new(0,W,0,0),Position=UDim2.new(0,winPos.X,0,winPos.Y+H/2)}):Play()
    task.delay(ANIM,function()
        Main.Visible=false; S.Open=false; S.Anim=false
        local tx,ty=fabClamp(winPos.X,winPos.Y)
        fabCurrentPos=Vector2.new(tx,ty); fabTargetPos=fabCurrentPos
        Fab.Position=UDim2.new(0,tx,0,ty); Fab.Visible=true
    end)
end
Close.MouseButton1Click:Connect(closeHub)

-- DRAG
local function beginDrag(i)
    if S.Anim then return end
    S.Drag=true; S.DIn=i.UserInputType
    S.DSp=Vector2.new(i.Position.X,i.Position.Y)
    S.DOff=Vector2.new(Main.Position.X.Offset,Main.Position.Y.Offset)
end
local function updateDrag(i)
    if not S.Drag then return end
    if S.DIn==Enum.UserInputType.MouseButton1 and i.UserInputType~=Enum.UserInputType.MouseMovement then return end
    if S.DIn==Enum.UserInputType.Touch and i.UserInputType~=Enum.UserInputType.Touch then return end
    local d=Vector2.new(i.Position.X,i.Position.Y)-S.DSp
    local nx=S.DOff.X+d.X; local ny=S.DOff.Y+d.Y
    winPos=Vector2.new(nx,ny); Main.Position=UDim2.new(0,nx,0,ny)
end
local function endDrag() S.Drag=false; S.DIn=nil end
Header.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then beginDrag(i) end end)
Header.InputChanged:Connect(updateDrag)
track(UIS.InputChanged:Connect(updateDrag))
track(UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then endDrag() end end))

-- TECLAS
track(UIS.InputBegan:Connect(function(i,gp)
    if S.Capture then
        if i.UserInputType==Enum.UserInputType.Keyboard then
            local slot = S.CaptureSlot
            S.Capture=false; S.CaptureSlot=nil
            if slot=="open" then
                S.Key=i.KeyCode; LP:SetAttribute("LemosKey",S.Key.Name)
                if Tabs.Set.KL then Tabs.Set.KL.Text="Tecla atual: "..S.Key.Name end
                if Tabs.Set.KB then Tabs.Set.KB.Text="Configurar Tecla" end
            elseif slot=="fly" then
                S.KeyFly=i.KeyCode; LP:SetAttribute("LemosKeyFly",S.KeyFly.Name)
                if Tabs.Set.KFL then Tabs.Set.KFL.Text="Fly: "..S.KeyFly.Name end
                if Tabs.Set.KFB then Tabs.Set.KFB.Text="Configurar" end
            elseif slot=="esp" then
                S.KeyESP=i.KeyCode; LP:SetAttribute("LemosKeyESP",S.KeyESP.Name)
                if Tabs.Set.KEL then Tabs.Set.KEL.Text="ESP: "..S.KeyESP.Name end
                if Tabs.Set.KEB then Tabs.Set.KEB.Text="Configurar" end
            elseif slot=="inv" then
                S.KeyInv=i.KeyCode; LP:SetAttribute("LemosKeyInv",S.KeyInv.Name)
                if Tabs.Set.KIL then Tabs.Set.KIL.Text="Invisibilidade: "..S.KeyInv.Name end
                if Tabs.Set.KIB then Tabs.Set.KIB.Text="Configurar" end
            elseif slot=="spd" then
                S.KeySpd=i.KeyCode; LP:SetAttribute("LemosKeySpd",S.KeySpd.Name)
                if Tabs.Set.KSL then Tabs.Set.KSL.Text="Velocidade: "..S.KeySpd.Name end
                if Tabs.Set.KSB then Tabs.Set.KSB.Text="Configurar" end
            end
            toast("Tecla definida: "..i.KeyCode.Name)
        end
        return
    end
    if gp then return end

    if i.KeyCode == S.KeyFly and S.HotFly then
        S.FLY = not S.FLY
        if S.FLY then startFly() else stopFly() end
        toast("Fly " .. (S.FLY and "ativado" or "desativado"))
        return
    elseif i.KeyCode == S.KeyESP and S.HotESP then
        S.ESP = not S.ESP
        espR()
        toast("ESP " .. (S.ESP and "ativado" or "desativado"))
        return
    elseif i.KeyCode == S.KeyInv and S.HotInv then
        S.INV = not S.INV
        applyInvisibility()
        toast("Invisibilidade " .. (S.INV and "ativada" or "desativada"))
        return
    elseif i.KeyCode == S.KeySpd and S.HotSpd then
        S.WSpdOn = not S.WSpdOn
        applyWalkSpeed()
        toast("Velocidade " .. (S.WSpdOn and "ativada" or "desativada"))
        return
    end

    if i.KeyCode==S.Key then
        if S.Open then closeHub() else openHub() end
    end
end))

-- INIT
theme(TN); Cur="Home"; Tabs.Home.Page.Visible=true; Tabs.Home.Button.BackgroundColor3=T.Ac; Tabs.Home.Button.TextColor3=Color3.new(1,1,1)
Main.Visible=false; S.Open=false; Fab.Visible=false
track(LP.CharacterAdded:Connect(function()
    stopFly(); if S.FLY then task.wait(.5); startFly() end
    applyWalkSpeed()
    if S.INV then task.wait(.1); applyInvisibility() end
end))
applyWalkSpeed()
if S.INV then task.wait(.1); applyInvisibility() end

-- SPLASH 8s
local startT=tick(); local finished=false
track(RS.RenderStepped:Connect(function()
    if finished then return end
    local t=(tick()-startT)/SPLASH_TIME; if t>1 then t=1 end
    BarFill.Size=UDim2.new(t,0,1,0); BarPct.Text=math.floor(t*100).."%"
    local p=0.5+0.5*math.sin(tick()*4); LogoGlow.BackgroundTransparency=0.65+0.2*p
    local pulse=0.5+0.5*math.sin(tick()*3); LogoRing.BackgroundTransparency=0.2+0.6*pulse
    if t>=1 then
        finished=true
        local fade=TS:Create(SplashPanel,TweenInfo.new(0.5,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{BackgroundTransparency=1}); fade:Play()
        for _,d in ipairs(SplashPanel:GetDescendants()) do
            if d:IsA("TextLabel") then TS:Create(d,TweenInfo.new(0.5),{TextTransparency=1}):Play()
            elseif d:IsA("Frame") then TS:Create(d,TweenInfo.new(0.5),{BackgroundTransparency=1}):Play() end
        end
        task.wait(0.55); SplashGui:Destroy(); openHub()
    end
end))

print("[LEMO'S HUB] v1.0 carregada")

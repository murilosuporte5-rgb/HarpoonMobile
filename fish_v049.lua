-- HarpoonMobile v0.49 | Central reel baseline and opt-in normal-control fishing
-- Baseline: fish_v017.lua. Existing input path; no new runtime bypass.
-- Use only in an authorized runtime. Studio/client compatibility not implied.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local GuiService=game:GetService("GuiService")
if game.GameId~=10764240948 then
    warn("HM v0.49: universo diferente do esperado")
    return
end
local player=Players.LocalPlayer
if not player then return end
local pg=player:WaitForChild("PlayerGui")
for _,name in ipairs({"HarpoonMobileV2","HarpoonMobileV019","HarpoonMobileV020","HarpoonMobileV021","HarpoonMobileV022","HarpoonMobileV023","HarpoonMobileV024","HarpoonMobileV025","HarpoonMobileV026","HarpoonMobileV027","HarpoonMobileV028","HarpoonMobileV029","HarpoonMobileV030","HarpoonMobileV031","HarpoonMobileV032","HarpoonMobileV033","HarpoonMobileV034","HarpoonMobileV035","HarpoonMobileV036","HarpoonMobileV037","HarpoonMobileV038","HarpoonMobileV039","HarpoonMobileV040","HarpoonMobileV041","HarpoonMobileV042","HarpoonMobileV043","HarpoonMobileV044","HarpoonMobileV045","HarpoonMobileV046","HarpoonMobileV047","HarpoonMobileV048","HarpoonMobileV049"}) do
    local old=pg:FindFirstChild(name)
    if old then
        local stop=old:FindFirstChild("Stop")
        if stop and stop:IsA("BindableEvent") then stop:Fire() else old:Destroy() end
    end
end
local alive,enabled,busy=false,false,false
local aimBinding="HarpoonMobileAimV036"
local exclusiveReel=false
local inputOwner=nil
local reelLockSince=-math.huge
local releaseActive=nil
local vim
pcall(function() vim=game:GetService("VirtualInputManager") end)
local function make(class,parent,props)
    local o=Instance.new(class)
    for k,v in pairs(props) do o[k]=v end
    o.Parent=parent
    return o
end
local gui=make("ScreenGui",pg,{Name="HarpoonMobileV049",ResetOnSpawn=false,DisplayOrder=10000,AutoLocalize=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
local stop=make("BindableEvent",gui,{Name="Stop"})
local palette={
    bg=Color3.fromRGB(8,15,25),surface=Color3.fromRGB(28,43,58),
    line=Color3.fromRGB(45,70,85),text=Color3.fromRGB(234,242,248),
    muted=Color3.fromRGB(141,167,181),accent=Color3.fromRGB(45,212,191),
    active=Color3.fromRGB(12,95,83),danger=Color3.fromRGB(88,45,50)
}
local panel=make("Frame",gui,{AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-8,0,8),Size=UDim2.fromOffset(242,264),BackgroundColor3=palette.bg,Visible=false})
make("UICorner",panel,{CornerRadius=UDim.new(0,12)})
make("UIStroke",panel,{Color=palette.line,Thickness=1})
local floating=make("TextButton",gui,{Name="Floating",Position=UDim2.new(1,-66,0.35,0),Size=UDim2.fromOffset(56,56),BackgroundColor3=Color3.fromRGB(17,29,43),TextColor3=palette.accent,Text="HM",TextSize=18,Font=Enum.Font.GothamBold,AutoLocalize=false,TextYAlignment=Enum.TextYAlignment.Top})
make("UICorner",floating,{CornerRadius=UDim.new(0,12)})
make("UIStroke",floating,{Color=palette.accent,Thickness=1})
make("UIPadding",floating,{PaddingTop=UDim.new(0,9)})
make("TextLabel",floating,{Name="Brand",Position=UDim2.fromOffset(0,24),Size=UDim2.new(1,0,0,15),BackgroundTransparency=1,Text="ZYON",TextColor3=palette.muted,TextSize=10,Font=Enum.Font.GothamBold,Active=false})
local function text(class,y,h,value)
    return make(class,panel,{Position=UDim2.fromOffset(6,y),Size=UDim2.new(1,-12,0,h),BackgroundColor3=palette.surface,BorderSizePixel=0,TextColor3=palette.text,TextSize=13,Font=Enum.Font.Gotham,AutoLocalize=false,TextWrapped=true,Text=value})
end
local header=text("TextLabel",6,24,"HARPOON MOBILE   /   0.49")
header.BackgroundTransparency=1
header.Font=Enum.Font.GothamBold
header.TextColor3=palette.accent
local toggle=text("TextButton",36,32,"Minigame: OFF")
make("UICorner",toggle,{CornerRadius=UDim.new(0,6)})
local modeButton=text("TextButton",73,27,"Modo: Central")
make("UICorner",modeButton,{CornerRadius=UDim.new(0,6)})
local depthLabel=text("TextLabel",104,20,"Prof.: ? | Lim.: ?")
depthLabel.BackgroundTransparency=1
depthLabel.TextColor3=palette.muted
local status=text("TextLabel",126,32,"Pesca manual")
status.BackgroundTransparency=1
local farmLive=text("TextLabel",161,39,"Pesca: manual")
farmLive.BackgroundTransparency=1
farmLive.TextColor3=palette.muted
farmLive.TextSize=11
local auditButton=text("TextButton",203,28,"CONTROLES  /  FILTROS")
make("UICorner",auditButton,{CornerRadius=UDim.new(0,5)})
local close=text("TextButton",235,23,"Encerrar sessao")
close.BackgroundColor3=palette.danger
make("UICorner",close,{CornerRadius=UDim.new(0,5)})
local auditPanel=make("Frame",gui,{Name="Audit",AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromScale(0.84,0.84),BackgroundColor3=palette.bg,Visible=false,ZIndex=10})
make("UISizeConstraint",auditPanel,{MaxSize=Vector2.new(420,540)})
make("UICorner",auditPanel,{CornerRadius=UDim.new(0,14)})
make("UIStroke",auditPanel,{Color=palette.line,Thickness=1})
local auditScroll=make("ScrollingFrame",auditPanel,{Position=UDim2.fromOffset(8,8),Size=UDim2.new(1,-16,1,-16),CanvasSize=UDim2.fromOffset(0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=4,BackgroundTransparency=1,BorderSizePixel=0,ZIndex=11})
make("UIListLayout",auditScroll,{Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder})
local auditOrder=0
local function auditControl(class,value,height)
    auditOrder=auditOrder+1
    local o=make(class,auditScroll,{Name="Audit"..auditOrder,LayoutOrder=auditOrder,Size=UDim2.new(1,-6,0,height),BackgroundColor3=palette.surface,TextColor3=palette.text,TextSize=13,BorderSizePixel=0,Font=Enum.Font.Gotham,TextWrapped=true,Text=value,ZIndex=12,AutoLocalize=false})
    make("UICorner",o,{CornerRadius=UDim.new(0,5)})
    return o
end
local auditHeading=auditControl("TextLabel","HARPOON  /  CONTROLES",32)
auditHeading.TextColor3=palette.accent
auditHeading.Font=Enum.Font.GothamBold
auditHeading.BackgroundTransparency=1
local exclusiveButton=auditControl("TextButton","Central: prioridade automatica",32)
local farmToggle=auditControl("TextButton","Auto pesca: OFF",30)
local aimToggle=auditControl("TextButton","Auto mira: OFF",30)
local cycleToggle=auditControl("TextButton","Auto mergulho/retorno: OFF",30)
local moveToggle=auditControl("TextButton","Movimento: Manual",30)
local sortToggle=auditControl("TextButton","Prioridade: Mais profundo (Y)",30)
local function field(hint)
    local o=auditControl("TextBox","",32)
    o.PlaceholderText=hint
    o.ClearTextOnFocus=false
    return o
end
local filtersHeading=auditControl("TextLabel","01  /  FILTROS DE ALVO",24)
filtersHeading.TextColor3=palette.accent
filtersHeading.BackgroundTransparency=1
local speciesBox=field("Especie (opcional)")
local rarityBox=field("Raridade: comum, raro, mitico...")
local minBox=field("Peso bruto minimo (ex. 10K)")
local maxBox=field("Peso bruto maximo")
local incomeBox=field("Renda / s minima (campo confirmado)")
local applyFilters=auditControl("TextButton","APLICAR FILTROS",34)
local clearFilters=auditControl("TextButton","LIMPAR FILTROS / TESTE DE PESO",30)
applyFilters.BackgroundColor3=palette.active
local catalogHeading=auditControl("TextLabel","02  /  CATALOGO OPCIONAL",24)
catalogHeading.TextColor3=palette.accent
catalogHeading.BackgroundTransparency=1
local communityToggle=auditControl("TextButton","Catalogo comunitario: OFF",30)
local catalogSpecies=field("Catalogo: nome exato do modelo")
local catalogRarity=field("Raridade observada no indice")
local saveCatalog=auditControl("TextButton","Registrar raridade observada",30)
local catalogStatus=auditControl("TextLabel","Catalogo local da sessao. Nao e garantia de raridade futura.",42)
local diagHeading=auditControl("TextLabel","03  /  DIAGNOSTICO",24)
diagHeading.TextColor3=palette.accent
diagHeading.BackgroundTransparency=1
local auditStatus=auditControl("TextLabel","Filtros vazios = todos. Dados desconhecidos nao satisfazem filtros.",48)
local farmInfo=auditControl("TextLabel","Aguardando observacoes",130)
local closeAudit=auditControl("TextButton","VOLTAR AO JOGO",36)
closeAudit.BackgroundColor3=palette.active
local function paint(b,on) b.BackgroundColor3=on and palette.active or palette.surface end
local function closeSettings()
    auditPanel.Visible=false
    panel.Visible=false
end
local drag=nil
local function showPanel()
    if auditPanel.Visible or panel.Visible then auditPanel.Visible=false; panel.Visible=false; return end
    if releaseActive then releaseActive() end
    auditPanel.Visible=true
end
local connections={}
local attributeConnections={}
local function connect(sig,fn)
    local c=sig:Connect(fn)
    connections[#connections+1]=c
end
local function cleanup(destroy)
    if not alive then return end
    alive=false
    enabled=false
    pcall(function() RunService:UnbindFromRenderStep(aimBinding) end)
    if releaseActive then releaseActive() end
    for _,c in ipairs(connections) do c:Disconnect() end
    table.clear(connections)
    for _,c in pairs(attributeConnections) do c:Disconnect() end
    table.clear(attributeConnections)
    if destroy then gui:Destroy() end
end
alive=true
connect(stop.Event,function() cleanup(true) end)
connect(gui.Destroying,function() cleanup(false) end)
connect(close.Activated,function() cleanup(true) end)
connect(auditButton.Activated,function()
    if releaseActive then releaseActive() end
    auditPanel.Visible=true
    panel.Visible=false
end)
connect(closeAudit.Activated,closeSettings)
connect(exclusiveButton.Activated,function()
    exclusiveReel=not exclusiveReel
    exclusiveButton.Text=exclusiveReel and "Central: exclusivo" or "Central: prioridade automatica"
    paint(exclusiveButton,exclusiveReel)
end)
connect(floating.InputBegan,function(input)
    if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then
        drag={input=input,start=Vector2.new(input.Position.X,input.Position.Y),base=floating.AbsolutePosition,moved=false}
    end
end)
connect(UIS.InputChanged,function(input)
    if not drag then return end
    if input~=drag.input and not (drag.input.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseMovement) then return end
    local delta=Vector2.new(input.Position.X,input.Position.Y)-drag.start
    if delta.Magnitude>6 then drag.moved=true end
    if drag.moved then
        local cam=workspace.CurrentCamera
        if not cam then return end
        local z=floating.AbsoluteSize
        local p=drag.base+delta
        local bounds=gui.AbsoluteSize
        if bounds.X<=0 or bounds.Y<=0 then bounds=cam.ViewportSize end
        floating.Position=UDim2.fromOffset(math.clamp(p.X,0,math.max(0,bounds.X-z.X)),math.clamp(p.Y,0,math.max(0,bounds.Y-z.Y)))
    end
end)
connect(UIS.InputEnded,function(input)
    if drag and input==drag.input then
        local moved=drag.moved
        drag=nil
        if not moved then showPanel() end
    end
end)
local cache=nil
local lastScan=-math.huge
local lastTap=-math.huge
local touchId=1000
local latched=false
local roundArc=nil
local candidateArc=nil
local roundChanges=0
local attempts=0
local sentCount=0
local inputError=nil
local blockedReason=nil
local lastObservedInput=UIS:GetLastInputType().Name
local modes={
    {name="Normal",cooldown=0.16,hold=0.045},
    {name="Rapido",cooldown=0.08,hold=0.025},
    {name="Central",cooldown=0.16,hold=0.045},
    {name="Adaptativo",cooldown=0.12,hold=0.035}
}
local modeIndex=3
local stats={}
for i=1,#modes do stats[i]={began=0,ended=0} end
local motion=nil
local function resetMotion()
    motion=nil
end
local function setStatus(t)
    if alive and status.Text~=t then status.Text=t end
end
connect(modeButton.Activated,function()
    if busy then setStatus("Aguarde o fim do toque"); return end
    modeIndex=modeIndex%#modes+1
    modeButton.Text="Modo: "..modes[modeIndex].name
    cache=nil
    latched=false
    roundArc=nil
    candidateArc=nil
    lastScan=-math.huge
    blockedReason=nil
    resetMotion()
    local st=stats[modeIndex]
    setStatus("Toques: "..st.ended.."/"..st.began)
end)
connect(toggle.Activated,function()
    enabled=not enabled
    if enabled and exclusiveReel and inputOwner=="farm" and releaseActive then releaseActive() end
    inputError=nil
    blockedReason=nil
    cache=nil
    latched=false
    roundArc=nil
    candidateArc=nil
    resetMotion()
    lastScan=-math.huge
    toggle.Text=enabled and "Minigame: ON" or "Minigame: OFF"
    paint(toggle,enabled)
    floating.TextColor3=enabled and Color3.fromRGB(111,235,180) or Color3.fromRGB(212,232,255)
    if not enabled then setStatus("Pesca manual") end
end)
local function visible(o)
    if not o or not o.Parent or o:IsDescendantOf(gui) then return false end
    local cam=workspace.CurrentCamera
    if not cam then return false end
    local p,z=o.AbsolutePosition,o.AbsoluteSize
    local left,top=math.max(0,p.X),math.max(0,p.Y)
    local right,bottom=math.min(cam.ViewportSize.X,p.X+z.X),math.min(cam.ViewportSize.Y,p.Y+z.Y)
    local a=o
    while a and a~=pg do
        if a:IsA("GuiObject") and not a.Visible then return false end
        if a:IsA("LayerCollector") and not a.Enabled then return false end
        if a~=o and a:IsA("GuiObject") and a.ClipsDescendants then
            local ap,az=a.AbsolutePosition,a.AbsoluteSize
            left,top=math.max(left,ap.X),math.max(top,ap.Y)
            right,bottom=math.min(right,ap.X+az.X),math.min(bottom,ap.Y+az.Y)
        end
        a=a.Parent
    end
    return a==pg and right>left and bottom>top
end
connect(UIS.LastInputTypeChanged,function(kind)
    lastObservedInput=kind.Name
end)
local function rendered(o)
    local ok,v=pcall(function() return o.ContentText end)
    return string.upper((ok and type(v)=="string" and v~="" and v or o.Text):gsub("<[^>]*>",""):gsub("^%s+",""):gsub("%s+$",""))
end
local function paused()
    return auditPanel.Visible or GuiService.MenuIsOpen or UIS:GetFocusedTextBox()~=nil
end
local function shortArc(a,b)
    local span=(b-a)%360
    if span<=180 then return a%360,span end
    return b%360,360-span
end
local function angularDistance(a,b)
    return math.abs((a-b+180)%360-180)
end
local function arcChanged(x,a,span)
    return x and (angularDistance(x.a,a)>3 or math.abs(x.span-span)>3)
end
-- Distinct experimental timing strategies. None bypasses game validation.
local function signedDelta(a,b)
    return (a-b+180)%360-180
end
local function sampleMotion(c,now)
    local angle=c.needle.AbsoluteRotation%360
    if motion and motion.needle==c.needle then
        local dt=now-motion.t
        if dt>0 and dt<=0.1 then
            local v=signedDelta(angle,motion.angle)/dt
            if math.abs(v)<=1800 then
                local consistent=motion.velocity==nil or math.abs(v-motion.velocity)<=math.max(80,math.abs(motion.velocity)*0.5)
                motion={needle=c.needle,t=now,angle=angle,velocity=consistent and (motion.velocity and (0.6*motion.velocity+0.4*v) or v) or nil}
                return
            end
        end
    end
    motion={needle=c.needle,t=now,angle=angle}
end
local function timingDecision(index,span,offset,velocity,hold)
    local margin=math.min(4,span*0.15)
    if index==2 then
        margin=math.min(1,span*0.05)
    elseif index==3 then
        return offset>=span*0.35 and offset<=span*0.65
    elseif index==4 and velocity then
        -- Prefer a point that remains inside during both input phases.
        local endOffset=offset+velocity*hold
        local endMargin=math.min(2,span*0.10)
        return offset>=endMargin and offset<=span-endMargin
            and endOffset>=endMargin and endOffset<=span-endMargin
    end
    return offset>=margin and offset<=span-margin
end
local function window(c)
    local a,span=shortArc(c.a.AbsoluteRotation,c.b.AbsoluteRotation)
    if span<2 or span>178 then return nil end
    local offset=(c.needle.AbsoluteRotation-a)%360
    local velocity=motion and motion.needle==c.needle and motion.velocity or nil
    return a,span,offset,timingDecision(modeIndex,span,offset,velocity,modes[modeIndex].hold)
end
local function reelParts(label)
    local p=label
    for _=1,5 do
        if not p or p==pg then break end
        local needle=p:FindFirstChild("NeedleRotator",true)
        local cap1=p:FindFirstChild("CapO1",true)
        local cap2=p:FindFirstChild("CapO2",true)
        if needle and cap1 and cap2 and needle:IsA("GuiObject") and cap1:IsA("GuiObject") and cap2:IsA("GuiObject") then
            if visible(needle) and visible(cap1) and visible(cap2) then
                return needle,cap1,cap2
            end
        end
        p=p.Parent
    end
    return nil
end

local function scan()
    local found=nil
    for _,o in ipairs(pg:GetDescendants()) do
        if o.Name=="Key" and (o:IsA("TextLabel") or o:IsA("TextButton")) and visible(o) then
            local t=rendered(o)
            if t=="CLICK" or t=="TAP" or t=="CLIQUE" or t=="TOQUE" then
                local n,a,b=reelParts(o)
                if n then
                    if found and found.needle~=n then return nil end -- ambiguous visible instances
                    found={label=o,needle=n,a=a,b=b}
                end
            end
        end
    end
    return found
end
local function valid(c)
    if not c or not visible(c.label) or not visible(c.needle) or not visible(c.a) or not visible(c.b) then return false end
    local t=rendered(c.label)
    return t=="CLICK" or t=="TAP" or t=="CLIQUE" or t=="TOQUE"
end
local function centralActive()
    return valid(cache) or scan()~=nil
end
local function depthScan()
    local current,maximum={},{}
    for _,o in ipairs(pg:GetDescendants()) do
        if (o:IsA("TextLabel") or o:IsA("TextButton")) and visible(o) then
            local t=rendered(o)
            local n=t:match("^DEPTH%s*:%s*([%d.,]+)%s*M$") or t:match("^PROFUNDIDADE%s*:%s*([%d.,]+)%s*M$")
            local m=t:match("^MAX DEPTH%s*:%s*([%d.,]+)%s*M$") or t:match("^PROFUNDIDADE MAXIMA%s*:%s*([%d.,]+)%s*M$")
            if n then current[n]=true end
            if m then maximum[m]=true end
        end
    end
    local function one(values)
        local first=next(values)
        if first and next(values,first)==nil then return first.." m" end
        return "?"
    end
    depthLabel.Text="Prof.: "..one(current).." | Lim.: "..one(maximum)
end
-- Observed model fields, not server-authoritative values.
local farmOn,aimOn,cycleOn=false,false,false
local movement=1
local moveNames={"Manual","Subir","Descer","Auto: fundo primeiro"}
local sortIndex=4
local sortNames={"Centro","Maior peso","Maior renda (campo)","Mais profundo (Y)"}
local filters={}
connect(clearFilters.Activated,function()
    filters={}
    speciesBox.Text=""; rarityBox.Text=""; minBox.Text=""; maxBox.Text=""; incomeBox.Text=""
    sortIndex=2
    sortToggle.Text="Prioridade: "..sortNames[sortIndex]
    auditStatus.Text="Filtros limpos. Prioridade: maior peso bruto."
end)
local trim=function(v) return v:match("^%s*(.-)%s*$") end
local function normalize(v)
    local t=tostring(v or ""):gsub("<[^>]*>","")
    for a,b in pairs({["Á"]="a",["á"]="a",["Ã"]="a",["ã"]="a",["Â"]="a",["â"]="a",["É"]="e",["é"]="e",["Ê"]="e",["ê"]="e",["Í"]="i",["í"]="i",["Ó"]="o",["ó"]="o",["Ô"]="o",["ô"]="o",["Ú"]="u",["ú"]="u",["Ç"]="c",["ç"]="c"}) do
        t=t:gsub(a,b)
    end
    return string.lower(trim(t))
end
local function speciesKey(v)
    return (normalize(v):gsub("[%s_%-]",""))
end
local rarityAliases={
    common="common",comum="common",
    uncommon="uncommon",incomum="uncommon",
    rare="rare",raro="rare",rara="rare",
    epic="epic",epico="epic",epica="epic",
    legendary="legendary",lendario="legendary",lendaria="legendary",
    mythic="mythic",mythical="mythic",mitico="mythic",mitica="mythic",
    exotic="exotic",exotico="exotic",exotica="exotic",
    secret="secret",secreto="secret",secreta="secret"
}
local function rarityValue(v)
    return rarityAliases[normalize(v)]
end
local replicatedRarityByName={}
local function refreshReplicatedRarities()
    table.clear(replicatedRarityByName)
    local root=game:GetService("ReplicatedStorage"):FindFirstChild("FishRollModels")
    if not root then return end
    for _,model in ipairs(root:GetChildren()) do
        if model:IsA("Model") then
            local value=rarityValue(model:GetAttribute("Rarity"))
            if value then
                local key=speciesKey(model.Name)
                if replicatedRarityByName[key] and replicatedRarityByName[key]~=value then
                    replicatedRarityByName[key]="conflict"
                else
                    replicatedRarityByName[key]=value
                end
            end
        end
    end
end
refreshReplicatedRarities()
local fishRollModels=game:GetService("ReplicatedStorage"):FindFirstChild("FishRollModels")
if fishRollModels then
    connect(fishRollModels.ChildAdded,function() refreshReplicatedRarities() end)
    connect(fishRollModels.ChildRemoved,function() refreshReplicatedRarities() end)
    for _,model in ipairs(fishRollModels:GetChildren()) do
        if model:IsA("Model") then connect(model.AttributeChanged,refreshReplicatedRarities) end
    end
end
-- Public catch examples, not authoritative species definitions.
-- https://allthings.how/harpoon-a-fish-roblox-full-guide-how-the-dive-feed-and-sink-loop-works/
local communityRarity={swordfish="uncommon",lionfish="uncommon",mosasaurus="legendary",demonpliosaur="exotic",riftmawmanatee="legendary"}
local manualRarity={}
local communityOn=false
connect(communityToggle.Activated,function()
    communityOn=not communityOn
    communityToggle.Text="Catalogo comunitario: "..(communityOn and "ON (estimativa)" or "OFF")
    paint(communityToggle,communityOn)
end)
connect(saveCatalog.Activated,function()
    local key=speciesKey(catalogSpecies.Text)
    local rarity=rarityValue(catalogRarity.Text)
    if key=="" or not rarity then
        catalogStatus.Text="Informe nome exato e uma raridade reconhecida."
        return
    end
    if manualRarity[key] and manualRarity[key]~=rarity then
        manualRarity[key]="conflict"
        catalogStatus.Text="Observacoes conflitantes: "..key..". Sem classificacao."
        return
    end
    manualRarity[key]=rarity
    catalogStatus.Text="Observacao registrada: "..key.." / "..rarity
end)
local function numberInput(raw)
    local t=string.upper(trim(raw))
    if t=="" then return nil,true end
    local digits,suffix=t:match("^(%d+[.,]?%d*)%s*([KMBT]?)$")
    if not digits or (suffix=="" and digits:match("[.,]%d%d%d$")) then return nil,false end
    local n=tonumber((digits:gsub(",",".")))
    if n then n=n*({[""]=1,K=1e3,M=1e6,B=1e9,T=1e12})[suffix] end
    return n,n~=nil and n>=0 and n<math.huge and n==n
end
connect(applyFilters.Activated,function()
    local lo,ok1=numberInput(minBox.Text)
    local hi,ok2=numberInput(maxBox.Text)
    local inc,ok3=numberInput(incomeBox.Text)
    if not ok1 or not ok2 or not ok3 or (lo and hi and lo>hi) then
        auditStatus.Text="Limites invalidos. Use 10000, 10K ou 1.5M."
        return
    end
    local rawRarity=normalize(rarityBox.Text)
    local wanted=nil
    if rawRarity~="" and rawRarity~="todos" and rawRarity~="todas" and rawRarity~="all" then
        wanted=rarityValue(rawRarity)
        if not wanted then auditStatus.Text="Raridade invalida: comum, incomum, raro, epico, lendario, mitico, exotico, secreto."; return end
    end
    filters={species=speciesKey(speciesBox.Text),rarity=wanted,lo=lo,hi=hi,income=inc}
    auditStatus.Text="Filtros aplicados. Peso em unidade bruta do modelo."
end)
connect(farmToggle.Activated,function()
    farmOn=not farmOn
    if farmOn and movement==1 then movement=4; moveToggle.Text="Movimento: "..moveNames[movement] end
    farmToggle.Text="Auto pesca: "..(farmOn and "ON" or "OFF")
    paint(farmToggle,farmOn)
end)
connect(aimToggle.Activated,function()
    aimOn=not aimOn
    aimToggle.Text="Auto mira: "..(aimOn and "ON" or "OFF")
    paint(aimToggle,aimOn)
end)
connect(cycleToggle.Activated,function()
    cycleOn=not cycleOn
    cycleToggle.Text="Auto mergulho/retorno: "..(cycleOn and "ON" or "OFF")
    paint(cycleToggle,cycleOn)
end)
connect(moveToggle.Activated,function()
    movement=movement%#moveNames+1
    moveToggle.Text="Movimento: "..moveNames[movement]
end)
connect(sortToggle.Activated,function()
    sortIndex=sortIndex%#sortNames+1
    sortToggle.Text="Prioridade: "..sortNames[sortIndex]
end)
local fieldNames={
    weight={weight=true,weightkg=true,peso=true,fishweight=true,mass=true},
    rarity={rarity=true,tier=true,raridade=true,fishrarity=true},
    income={incomepersecond=true,moneypersecond=true,cashpersecond=true,earningspersecond=true,revenuepersecond=true}
}
local function observedField(obj,keys)
    local nodes={obj}
    for _,name in ipairs({"Stats","Data","Configuration"}) do
        local n=obj:FindFirstChild(name)
        if n then nodes[#nodes+1]=n end
    end
    for _,node in ipairs(nodes) do
        for k,v in pairs(node:GetAttributes()) do
            if keys[speciesKey(k)] and (type(v)=="string" or type(v)=="number") then return v,k end
        end
        for _,c in ipairs(node:GetChildren()) do
            if keys[speciesKey(c.Name)] and (c:IsA("NumberValue") or c:IsA("IntValue") or c:IsA("StringValue")) then return c.Value,c.Name end
        end
    end
end
local function finiteNumber(v)
    local n=type(v)=="number" and v or (type(v)=="string" and tonumber(v) or nil)
    if n and n>=0 and n<math.huge and n==n then return n end
end
local function labelVisibleInModel(o,obj)
    local p=o
    while p and p~=obj do
        if p:IsA("GuiObject") and not p.Visible then return false end
        if p:IsA("LayerCollector") and not p.Enabled then return false end
        if p:IsA("Model") then return false end -- never use nested model labels
        p=p.Parent
    end
    return p==obj
end
local function associatedRarity(obj)
    local raw=observedField(obj,fieldNames.rarity)
    local direct=rarityValue(raw)
    if direct then return direct,"attribute" end
    -- Only an exact rarity label on a BillboardGui belonging to this model.
    local found=nil
    for _,o in ipairs(obj:GetDescendants()) do
        if o:IsA("TextLabel") and labelVisibleInModel(o,obj) then
            local guiOwner=o:FindFirstAncestorWhichIsA("BillboardGui")
            if guiOwner and guiOwner:IsDescendantOf(obj) then
                local adornee=guiOwner.Adornee
                if not adornee or adornee==obj or adornee:IsDescendantOf(obj) then
                    local rawText=normalize(o.Text):gsub("^rarity%s*:%s*",""):gsub("^raridade%s*:%s*","")
                    local value=rarityValue(rawText)
                    if value then
                        if found and found~=value then return nil,"conflict" end
                        found=value
                    end
                end
            end
        end
    end
    if found then return found,"billboard" end
    local key=speciesKey(obj.Name)
    local replicated=replicatedRarityByName[key]
    if replicated=="conflict" then return nil,"conflict" end
    if replicated then return replicated,"replicated catalog" end
    if manualRarity[key]=="conflict" then return nil,"conflict" end
    if manualRarity[key] then return manualRarity[key],"manual observation" end
    if communityOn and communityRarity[key] then return communityRarity[key],"community estimate" end
    return nil,"unknown"
end
-- A rate label must belong to this model and explicitly say income per second.
-- Never associate global aquarium totals or unrelated interface cards.
local function associatedIncome(obj)
    local direct=finiteNumber(observedField(obj,fieldNames.income))
    if direct~=nil then return direct,"attribute" end
    local found=nil
    for _,o in ipairs(obj:GetDescendants()) do
        if o:IsA("TextLabel") and labelVisibleInModel(o,obj) then
            local owner=o:FindFirstAncestorWhichIsA("BillboardGui")
            if owner and owner:IsDescendantOf(obj) and (not owner.Adornee or owner.Adornee==obj or owner.Adornee:IsDescendantOf(obj)) then
                local t=normalize(o.Text)
                local body=t:match("^income%s*:%s*(.-)%s*/%s*sec$") or t:match("^income%s*:%s*(.-)%s*/%s*s$")
                    or t:match("^renda%s*:%s*(.-)%s*/%s*s$") or t:match("^renda%s*:%s*(.-)%s*/%s*seg$")
                if body then
                    local clean=body:gsub("^%s*%$%s*","")
                    local n,ok=numberInput(clean)
                    if ok and n~=nil then
                        if found~=nil and found~=n then return nil,"conflict" end
                        found=n
                    end
                end
            end
        end
    end
    if found~=nil then return found,"billboard" end
    return nil,"unknown"
end
local fishNames={"fish","shark","kraken","megalodon","crocodon","nightcrawler","hexjaw","shrimp","hydra","ray","peixe","tubarao","seahorse","serpent","whale","darter","bass","minnow","angler","maw","orca","jelly","hammerhead","mosasaur","pliosaur","manatee","sturgeon","eel","carp","trout","salmon","tuna","marlin","swordfish"}
local models={}
local function hasFishWeight(o)
    local value=observedField(o,fieldNames.weight)
    return finiteNumber(value)~=nil
end
local function modelAdd(o)
    if not o:IsA("Model") or o.Name=="FishRoll" or Players:GetPlayerFromCharacter(o) then return end
    local fishRoot=workspace:FindFirstChild("Fish")
    if fishRoot then
        if o.Parent==fishRoot and hasFishWeight(o) then models[o]=true end
        return
    end
    local name=string.lower(o.Name)
    for _,term in ipairs(fishNames) do
        if name:find(term,1,true) and hasFishWeight(o) then models[o]=true; return end
    end
    if hasFishWeight(o) and (o:GetAttribute("Contestable")==true or o:GetAttribute("NetId")~=nil) then models[o]=true end
end
connect(workspace.DescendantAdded,modelAdd)
local function watchFishModel(o)
    if not alive or not o:IsA("Model") or attributeConnections[o] then return end
    attributeConnections[o]=o.AttributeChanged:Connect(function()
        if not alive then return end
        if not o:IsDescendantOf(workspace) then models[o]=nil; return end
        if hasFishWeight(o) and (o.Parent==workspace:FindFirstChild("Fish") or o:GetAttribute("Contestable")==true or o:GetAttribute("NetId")~=nil) then
            models[o]=true
        end
    end)
end
for _,o in ipairs(workspace:GetDescendants()) do watchFishModel(o) end
connect(workspace.DescendantAdded,watchFishModel)
connect(workspace.DescendantRemoving,function(o) models[o]=nil end)
connect(workspace.DescendantRemoving,function(o)
    if o:IsA("Model") then
        local c=attributeConnections[o]
        if c then c:Disconnect(); attributeConnections[o]=nil end
    end
end)
task.spawn(function()
    for _,o in ipairs(workspace:GetDescendants()) do
        if not alive then return end
        modelAdd(o)
    end
end)
local function taggedPenFish(o)
    return o:GetAttribute("PenOwner")~=nil or o:GetAttribute("BagId")~=nil
end
local function chooseFish(blockedUp,blockedDown,preferred)
    local cam=workspace.CurrentCamera
    if not cam then return nil,0,0,0,0,0,{attribute=0,billboard=0,["manual observation"]=0,["community estimate"]=0} end
    local best,score
    local visibleMatches=0
    local recognized,knownRarity,knownIncome,matched=0,0,0,0
    local raritySources={attribute=0,billboard=0,["replicated catalog"]=0,["manual observation"]=0,["community estimate"]=0}
    for o in pairs(models) do
        if o:IsDescendantOf(workspace) and not taggedPenFish(o) and (o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart",true)) then
            local w=finiteNumber(observedField(o,fieldNames.weight))
            -- Weight evidence is required to reduce false model matches.
            if w~=nil then
                recognized=recognized+1
                local rarity,raritySource=associatedRarity(o)
                local income,incomeSource=associatedIncome(o)
                if rarity then knownRarity=knownRarity+1; raritySources[raritySource]=raritySources[raritySource]+1 end
                if income~=nil then knownIncome=knownIncome+1 end
                local name=speciesKey(o.Name)
                local f=filters
                if (not f.species or f.species=="" or name:find(f.species,1,true))
                    and (not f.rarity or f.rarity=="" or rarity==f.rarity)
                    and (not f.lo or w>=f.lo) and (not f.hi or w<=f.hi)
                    and (not f.income or (income~=nil and income>=f.income))
                    and (sortIndex~=3 or income~=nil) then
                    local cf=o:GetBoundingBox()
                    local p,on=cam:WorldToViewportPoint(cf.Position)
                    local inView=on and p.Z>0
                    matched=matched+1
                    if inView then visibleMatches=visibleMatches+1 end
                    -- Y is a world-space estimate, not the game's displayed depth.
                    -- Keep off-screen candidates only for the automatic vertical search.
                    local dy=cf.Position.Y-cam.CFrame.Position.Y
                    local navAllowed=movement==4 and p.Z>0 and p.X>=0 and p.X<=cam.ViewportSize.X and math.abs(dy)>5
                        and not (dy<0 and blockedDown) and not (dy>0 and blockedUp)
                    if inView or navAllowed then
                        local d=(cf.Position-cam.CFrame.Position).Magnitude
                        local rank
                        if sortIndex==2 then rank=-w
                        elseif sortIndex==3 then rank=-income
                        elseif sortIndex==4 then rank=cf.Position.Y
                        else rank=inView and (Vector2.new(p.X,p.Y)-cam.ViewportSize/2).Magnitude or d+10000 end
                        -- Prefer descending over ascending within the selected priority.
                        local direction=dy>5 and 1 or 0
                        local better=not best
                        if best then
                            if inView~=best.inView then better=inView
                            elseif inView and (o==preferred)~=(best.object==preferred) then better=o==preferred
                            elseif movement==4 and direction~=best.direction then better=direction<best.direction
                            elseif rank~=score then better=rank<score
                            else better=d<best.distance end
                        end
                        if better then
                            best={object=o,name=o.Name,weight=w,rarity=rarity,raritySource=raritySource,income=income,incomeSource=incomeSource,inView=inView,dy=dy,direction=direction,distance=d}
                            score=rank
                        end
                    end
                end
            end
        end
    end
    return best,recognized,knownRarity,knownIncome,matched,visibleMatches,raritySources
end
local function scanControls()
    local c={full=false,underwater=false}
    local cam=workspace.CurrentCamera
    -- These two exact visible paths were observed in the supplied v0.31 report.
    local diveGui=pg:FindFirstChild("DiveGui")
    if diveGui then
        local dive=diveGui:FindFirstChild("Dive",true)
        local leave=diveGui:FindFirstChild("Leave",true)
        if dive and dive:IsA("GuiButton") and visible(dive) then c.surface=true; c.dive=dive end
        if leave and leave:IsA("GuiButton") and visible(leave) then c.returnSeen=true; c.back=leave; c.knownLeave=true end
        for _,node in ipairs(diveGui:GetDescendants()) do
            if node:IsA("GuiButton") and visible(node) then
                local key=speciesKey(node.Name)
                if not c.up and (key=="up" or key=="ascend" or key=="upbutton" or key=="moveup") then
                    c.upSeen=true; c.up=node
                elseif not c.down and (key=="down" or key=="descend" or key=="downbutton" or key=="movedown") then
                    c.downSeen=true; c.down=node
                end
            end
        end
    end
    for _,o in ipairs(pg:GetDescendants()) do
        if (o:IsA("TextLabel") or o:IsA("TextButton")) and visible(o) then
            local t=string.upper(normalize(rendered(o))):gsub("%s+"," ")
            local b=o:IsA("GuiButton") and o or o:FindFirstAncestorWhichIsA("GuiButton") or o
            if t=="MERGULHAR" or t=="DIVE" or t=="DIVE IN" then c.surface=true; c.dive=c.dive or b
            elseif t=="VOLTAR" or t=="RETURN" or t=="RETORNAR" then c.returnSeen=true; c.back=c.back or b
            elseif t=="SUBIR" or t=="ASCEND" then c.upSeen=true; c.up=b
            elseif t=="DESCER" or t=="DESCEND" then c.downSeen=true; c.down=b
            elseif t:find("BOLSA CHEIA",1,true) or t:find("BAG FULL",1,true) then c.full=true
            elseif t:find("SPACE TO RETURN",1,true) or t:find("PARA VOLTAR",1,true) then c.returnSeen=true end
        end
    end
    c.cameraScriptable=cam~=nil and cam.CameraType==Enum.CameraType.Scriptable
    c.underwater=not c.surface and cam~=nil and (c.knownLeave or c.full or (c.upSeen and c.downSeen) or (c.returnSeen and c.cameraScriptable))
    return c
end
local function pointFor(o)
    local p=o.AbsolutePosition+o.AbsoluteSize/2
    local root=o:FindFirstAncestorWhichIsA("ScreenGui")
    if root and not root.IgnoreGuiInset then p=p+GuiService:GetGuiInset() end
    return p
end
local function covered(p)
    local a,z=panel.AbsolutePosition,panel.AbsoluteSize
    local function inside(v) return p.X>=v.X and p.X<=v.X+z.X and p.Y>=v.Y and p.Y<=v.Y+z.Y end
    if panel.Visible and (inside(a) or inside(a+GuiService:GetGuiInset())) then return true end
    local fp,fz=floating.AbsolutePosition,floating.AbsoluteSize
    return p.X>=fp.X and p.X<=fp.X+fz.X and p.Y>=fp.Y and p.Y<=fp.Y+fz.Y
end
-- Separate fishing/movement dispatch. Does not change the reel timing code.
local function normalTap(p,hold)
    if enabled and exclusiveReel and centralActive() then return false,"Central exclusivo ativo" end
    if valid(cache) or scan()~=nil then return false,"Minigame tem prioridade" end
    if not alive or paused() or busy or not vim or covered(p) then return false,"Entrada ocupada ou coberta" end
    local cam=workspace.CurrentCamera
    if not cam or p.X<8 or p.Y<8 or p.X>cam.ViewportSize.X-8 or p.Y>cam.ViewportSize.Y-8 then return false,"Fora da tela" end
    busy=true
    inputOwner="farm"
    touchId=touchId+1
    local id,x,y=touchId,math.floor(p.X),math.floor(p.Y)
    local mobile=UIS.TouchEnabled
    local function input(down)
        if mobile then
            vim:SendTouchEvent(id,down and Enum.UserInputState.Begin.Value or Enum.UserInputState.End.Value,x,y)
        else
            vim:SendMouseButtonEvent(x,y,0,down,game,0)
        end
    end
    local ok,err=pcall(input,true)
    if not ok then busy=false; inputOwner=nil; return false,tostring(err) end
    local done=false
    local function release()
        if done then return end
        done=true
        local released=pcall(input,false)
        if not released then released=pcall(input,false) end
        busy=false
        inputOwner=nil
        releaseActive=nil
        if not released then
            farmOn=false; cycleOn=false; movement=1; aimOn=false
            if alive then
                farmToggle.Text="Auto pesca: OFF"; aimToggle.Text="Auto mira: OFF"
                cycleToggle.Text="Auto mergulho/retorno: OFF"; moveToggle.Text="Movimento: Manual"
            end
        end
    end
    releaseActive=release
    task.delay(hold or 0.045,release)
    return true,"Entrada enviada; captura nao confirmada"
end
local function dispatch(c)
    if busy or not alive or not enabled or paused() or not valid(c) or not vim then
        return false,"Entrada indisponivel"
    end
    local p=pointFor(c.label)
    local cam=workspace.CurrentCamera
    if not cam then return false,"Camera indisponivel" end
    if covered(p) then return false,"Mova o menu HM" end
    if p.X<8 or p.Y<60 or p.X>cam.ViewportSize.X-8 or p.Y>cam.ViewportSize.Y-8 then return false,"Alvo fora da area" end
    busy=true
    local x,y=math.floor(p.X),math.floor(p.Y)
    local mobile=UIS.TouchEnabled
    touchId=touchId+1
    local id=touchId
    local function input(down)
        if mobile then
            -- Internal API availability depends on the current runtime.
            -- Never substitute a mouse event on a touch-capable device.
            vim:SendTouchEvent(id,down and Enum.UserInputState.Begin.Value or Enum.UserInputState.End.Value,x,y)
        else
            vim:SendMouseButtonEvent(x,y,0,down,game,0)
        end
    end
    local function fail(err)
        enabled=false
        if alive then
            toggle.Text="Minigame: OFF"
            inputError=tostring(err)
            floating.TextColor3=Color3.fromRGB(255,140,140)
            setStatus((mobile and "Toque: " or "Entrada: ")..inputError:sub(1,85))
            warn("HM v0.49 input: "..inputError)
        end
    end
    -- Revalidate the window at the dispatch boundary.
    if not alive or not enabled or paused() or not valid(c) then
        busy=false
        return false,"Rodada alterada"
    end
    local _,_,_,inside=window(c)
    if not inside then
        busy=false
        return false,"Janela alterada"
    end
    local ok,err=pcall(input,true)
    if not ok then
        busy=false
        fail(err)
        return false,"Entrada falhou"
    end
    attempts=attempts+1
    local st=stats[modeIndex]
    local hold=modes[modeIndex].hold
    st.began=st.began+1
    local released=false
    local function release()
        if released then return end
        released=true
        local success,why=pcall(input,false)
        if not success then success,why=pcall(input,false) end
        if success then sentCount=sentCount+1; st.ended=st.ended+1 else fail(why) end
        busy=false
        releaseActive=nil
    end
    releaseActive=release
    task.delay(hold,release)
    return true
end
-- Cache the visible minigame parts. Preserve the baseline short-arc timing.
connect(RunService.RenderStepped,function()
    if not alive then return end
    local now=os.clock()
    if not enabled or paused() then cache=nil; latched=false; roundArc=nil; candidateArc=nil; resetMotion(); return end
    if not vim then setStatus("Runtime sem entrada virtual"); return end
    local ok=pcall(function()
        if not valid(cache) then
            cache=nil
            latched=false
            roundArc=nil
            candidateArc=nil
            resetMotion()
            if now-lastScan>=0.12 then lastScan=now; cache=scan() end
        end
        if not cache then setStatus("Aguardando minigame"); return end
        reelLockSince=now
        if inputOwner=="farm" and releaseActive then releaseActive() end
        sampleMotion(cache,now)
        local a,span,offset,inside=window(cache)
        if not a then setStatus("Arco ambiguo"); return end
        if not roundArc then
            roundArc={a=a,span=span}
        elseif arcChanged(roundArc,a,span) then
            if candidateArc and not arcChanged(candidateArc,a,span) then
                roundArc={a=a,span=span}
                candidateArc=nil
                latched=false
                roundChanges=roundChanges+1
                resetMotion()
                local _,_,_,fresh=window(cache)
                inside=fresh
            else
                candidateArc={a=a,span=span}
                return -- require two consistent samples
            end
        else
            candidateArc=nil
        end
        if offset>span then latched=false end
        if not latched and not busy and now-lastTap>=modes[modeIndex].cooldown and inside then
            local accepted,reason=dispatch(cache)
            if accepted then
                latched=true
                lastTap=now
                blockedReason=nil
            else
                blockedReason=reason
            end
        end
        if not inputError then
            local st=stats[modeIndex]
            setStatus(blockedReason or ("Toques: "..st.ended.."/"..st.began.." | Arcos: "..roundChanges))
        end
    end)
    if not ok then
        enabled=false
        cache=nil
        toggle.Text="Minigame: OFF"
        floating.TextColor3=Color3.fromRGB(255,140,140)
        setStatus("Erro de interface; pausado")
    end
end)
-- Depth is noncritical display work. Only refresh while the panel is open.
task.spawn(function()
    while alive and gui.Parent do
        if panel.Visible then
            local ok=pcall(depthScan)
            if not ok then depthLabel.Text="Prof.: ? | Lim.: ?" end
        end
        task.wait(1)
    end
end)
-- Farm loop isolated from the Central reel path.
local fullLatch=false
local lastAction=-math.huge
local lastMovement=-math.huge
local targetModel=nil
local shots=0
local divePending=nil
local diveStats={attempts=0,transitions=0,timeouts=0,blocked=0}
local shotPending=nil
local shotTransitions=0
local shotTimeouts=0
local consecutiveTimeouts=0
local retryAfter=0
local aimErrorDegrees=nil
local aimRequested=0
local aimObserved=0
local selectionStats={scans=0,lastMs=0,maxMs=0,expiredDuringScan=0}
local aimState={target=nil,expires=0,preError=nil,postError=nil,lastFrame=0,frames=0,lastError=nil}
local farmMessage="Pesca manual"
local stateName="aguardando HUD"
local lastUiRefresh=-math.huge
local function setFarmMessage(msg)
    farmMessage=msg
    if alive then farmLive.Text="Pesca: "..stateName.."\n"..msg end
end
-- Apply camera tracking after the default camera step. Do not change camera type.
-- Frame-local alignment is distinct from game/harpoon acceptance.
local function dropAim()
    aimState.target=nil
    aimState.expires=0
    aimState.lastFrame=0
end
local function angleError(cam,dir)
    return math.deg(math.acos(math.clamp(cam.CFrame.LookVector:Dot(dir.Unit),-1,1)))
end
local bound,bindError=pcall(function()
    RunService:BindToRenderStep(aimBinding,Enum.RenderPriority.Camera.Value+1,function()
        if not alive or not aimOn or not aimState.target or os.clock()>aimState.expires or busy
            or paused() or valid(cache)
            or os.clock()-reelLockSince<0.25 or shotPending or fullLatch then return end
        local ok,err=pcall(function()
            local cam=workspace.CurrentCamera
            local obj=aimState.target
            if not cam or not obj:IsDescendantOf(workspace) or taggedPenFish(obj) then dropAim(); return end
            local cf=obj:GetBoundingBox()
            local dir=cf.Position-cam.CFrame.Position
            if dir.Magnitude<0.5 then return end
            aimState.preError=angleError(cam,dir)
            if aimState.preError>3 then
                cam.CFrame=CFrame.lookAt(cam.CFrame.Position,cf.Position)
                aimRequested=aimRequested+1
            end
            aimState.postError=angleError(cam,dir)
            aimState.lastFrame=os.clock()
            aimState.frames=aimState.frames+1
        end)
        if not ok then aimState.lastError=tostring(err); dropAim() end
    end)
end)
if not bound then aimState.lastError=tostring(bindError) end
local verticalProbe=nil
local stalled={up=0,down=0}
local blockedUntil={up=0,down=0}
local function resetVertical()
    verticalProbe=nil
    stalled.up=0; stalled.down=0
    blockedUntil.up=0; blockedUntil.down=0
end
local function observeVertical(now)
    if not verticalProbe or now-verticalProbe.time<0.8 then return end
    local probe=verticalProbe
    verticalProbe=nil
    local cam=workspace.CurrentCamera
    if not cam then return end
    local dy=cam.CFrame.Position.Y-probe.y
    local direction=probe.direction
    local progressed=direction=="down" and dy< -0.1 or direction=="up" and dy>0.1
    if progressed then
        stalled[direction]=0
    else
        stalled[direction]=stalled[direction]+1
        if stalled[direction]>=3 then
            blockedUntil[direction]=now+4
            stalled[direction]=0
        end
    end
end
local function moveNormally(c,direction,now)
    if verticalProbe or now-lastMovement<0.8 then return false,"Aguardando movimento" end
    if now<blockedUntil[direction] then return false,"Sem deslocamento observado; pausa" end
    local b
    if direction=="up" then b=c.up else b=c.down end
    if not b or not visible(b) then
        blockedUntil[direction]=now+2
        return false,"Controle de movimento nao disponivel"
    end
    local cam=workspace.CurrentCamera
    if not cam then return false,"Camera indisponivel" end
    lastMovement=now
    local y=cam.CFrame.Position.Y
    local sent,msg=normalTap(pointFor(b),0.25)
    if sent then verticalProbe={direction=direction,y=y,time=now} end
    return sent,msg
end
task.spawn(function()
    while alive and gui.Parent do
        if (farmOn or aimOn or cycleOn or movement==2 or movement==3 or auditPanel.Visible) and not busy then
            local ok,err=pcall(function()
                local now=os.clock()
                local c=scanControls()
                if divePending then
                    if c.underwater then
                        diveStats.transitions=diveStats.transitions+1
                        divePending=nil
                    elseif now-divePending>=6 then
                        diveStats.timeouts=diveStats.timeouts+1
                        divePending=nil
                    end
                end
                stateName=c.surface and "superficie" or c.full and "bolsa cheia" or c.underwater and "submerso" or "estado desconhecido"
                if c.surface then fullLatch=false; resetVertical(); shotPending=nil; consecutiveTimeouts=0; dropAim() end
                if c.full then fullLatch=true; dropAim() end
                local reelVisible=valid(cache) or scan()~=nil
                if enabled and exclusiveReel and reelVisible then
                    if inputOwner=="farm" and releaseActive then releaseActive() end
                    verticalProbe=nil
                    dropAim()
                    setFarmMessage("Central exclusivo: outros modulos suspensos")
                    return
                end
                if reelVisible then
                    dropAim()
                    reelLockSince=now
                    if shotPending then shotTransitions=shotTransitions+1; shotPending=nil; consecutiveTimeouts=0 end
                    if inputOwner=="farm" and releaseActive then releaseActive() end
                    verticalProbe=nil; setFarmMessage("Minigame ativo; prioridade Central"); return
                end
                if now-reelLockSince<0.25 then return end
                if shotPending and now-shotPending>=2 then
                    shotPending=nil; shotTimeouts=shotTimeouts+1; consecutiveTimeouts=consecutiveTimeouts+1
                    if consecutiveTimeouts>=3 then retryAfter=now+5; consecutiveTimeouts=0 end
                end
                -- Process the observed dive button before expensive fish enumeration.
                if not paused() and cycleOn and c.surface and not c.underwater then
                    if divePending then setFarmMessage("Aguardando transicao de mergulho"); return end
                    if now-lastAction>=3 then
                        lastAction=now
                        if c.dive and visible(c.dive) then
                            local sent,msg=normalTap(pointFor(c.dive),0.045)
                            if sent then
                                diveStats.attempts=diveStats.attempts+1
                                divePending=now
                                setFarmMessage("Mergulho solicitado; aguardando HUD")
                            else
                                diveStats.blocked=diveStats.blocked+1
                                setFarmMessage("Mergulho: "..tostring(msg))
                            end
                        else
                            diveStats.blocked=diveStats.blocked+1
                            setFarmMessage("Botao de mergulho indisponivel")
                        end
                    end
                    return
                end
                observeVertical(now)
                local preferred=now<aimState.expires and aimState.target or nil
                local selectionStart=os.clock()
                local target,n,r,i,m,v,sources=chooseFish(now<blockedUntil.up,now<blockedUntil.down,preferred)
                now=os.clock()
                selectionStats.scans=selectionStats.scans+1
                selectionStats.lastMs=(now-selectionStart)*1000
                selectionStats.maxMs=math.max(selectionStats.maxMs,selectionStats.lastMs)
                if preferred and now>=aimState.expires then
                    selectionStats.expiredDuringScan=selectionStats.expiredDuringScan+1
                end
                targetModel=target
                if auditPanel.Visible then
                    farmInfo.Text=string.format("Modelos %d | Raridade %d | Renda %d\nRaridade: direta %d | manual %d | estimada %d\nCompativeis %d | Tela %d | Toques %d\nAlvo: %s\n%s",n,r,i,sources.attribute+sources.billboard,sources["manual observation"],sources["community estimate"],m,v,shots,target and (target.name.." / "..target.raritySource.." / renda: "..target.incomeSource) or "-",farmMessage)
                    return
                end
                if paused() or reelVisible then verticalProbe=nil; return end
                if cycleOn and c.full and now-lastAction>=3 then
                    local b=fullLatch and c.underwater and c.back
                    if b and visible(b) then
                        lastAction=now
                        local sent,msg=normalTap(pointFor(b),0.045)
                        farmMessage=msg
                        return
                    end
                end
                if not c.underwater or fullLatch then
                    dropAim()
                    setFarmMessage(fullLatch and "Bolsa cheia; aguardando retorno" or c.surface and "Na superficie; mergulhe" or "Sem evidencia de mergulho")
                    return
                end
                if shotPending then setFarmMessage("Aguardando resposta visual do disparo"); return end
                if movement==2 or movement==3 then
                    dropAim()
                    local sent,msg=moveNormally(c,movement==2 and "up" or "down",now)
                    farmMessage=msg
                    if sent then return end
                elseif movement==4 and farmOn then
                    local needsRarity=filters.rarity and filters.rarity~=""
                    local needsIncome=filters.income~=nil or sortIndex==3
                    if not target and ((needsRarity and r==0) or (needsIncome and i==0)) then
                        local missing=needsRarity and r==0 and needsIncome and i==0 and "raridade e renda"
                            or needsRarity and r==0 and "raridade"
                            or "renda"
                        setFarmMessage("Sem dados observados de "..missing.." para aplicar o filtro")
                        return
                    end
                    local dir
                    if target then
                        if target.inView then dir=nil
                        elseif target.dy < -5 then dir="down"
                        elseif target.dy > 5 then dir="up" end
                    else
                        -- No verified match: descend first, retry upward only when descent stalls.
                        dir=now<blockedUntil.down and "up" or "down"
                    end
                    if dir then
                        dropAim()
                        local sent,msg=moveNormally(c,dir,now)
                        farmMessage=(dir=="down" and "Descendo: " or "Subindo: ")..msg
                        -- Do not fire while repositioning toward a different level.
                        if sent or msg=="Aguardando movimento" or not target or not target.inView then return end
                    else
                        resetVertical()
                    end
                else
                    resetVertical()
                end
                if not target or not target.object:IsDescendantOf(workspace) then
                    dropAim()
                    setFarmMessage(n==0 and "Nenhum modelo com peso identificado" or m==0 and "Nenhum peixe passou nos filtros" or "Alvo indisponivel na tela")
                    return
                end
                local cam=workspace.CurrentCamera
                if not cam then return end
                local cf=target.object:GetBoundingBox()
                local dir=cf.Position-cam.CFrame.Position
                if dir.Magnitude<0.5 then return end
                if aimOn then
                    if not bound then setFarmMessage("Mira indisponivel: "..tostring(aimState.lastError)); return end
                    if aimState.target~=target.object then
                        aimState.target=target.object; aimState.lastFrame=0
                    end
                    local aimNow=os.clock()
                    aimState.expires=aimNow+1.2
                    aimErrorDegrees=angleError(cam,dir)
                    local renderError=aimState.postError
                    local aimFresh=aimState.lastFrame>0 and aimNow-aimState.lastFrame<=0.25
                    if not aimFresh or not renderError or renderError>3 then
                        setFarmMessage(string.format("Aguardando mira: leitura %.1f graus / frame %s",aimErrorDegrees,renderError and string.format("%.1f",renderError) or "pendente"))
                        return
                    end
                    aimObserved=aimObserved+1
                    setFarmMessage(string.format("Alinhamento observado: %.1f graus",renderError))
                else
                    dropAim()
                end
                if farmOn and now<retryAfter then setFarmMessage("Sem resposta visual; pausa de disparos"); return end
                if farmOn and now-lastAction>=0.65 then
                    local p,on=cam:WorldToViewportPoint(cf.Position)
                    if on and p.Z>0 then
                        lastAction=now
                        local sent,msg=normalTap(Vector2.new(p.X,p.Y),0.045)
                        farmMessage=msg
                        if sent then shots=shots+1; shotPending=now; dropAim() end
                    end
                end
            end)
            if not ok then
                dropAim()
                setFarmMessage("Falha temporaria: "..tostring(err):sub(1,100))
                warn("HM farm: "..tostring(err))
            end
        end
        if alive then
            if not (farmOn or aimOn or cycleOn or movement==2 or movement==3) then
                farmLive.Text="Pesca manual / controles desativados"
            else
                farmLive.Text="Pesca: "..stateName.."\n"..farmMessage
            end
            paint(farmToggle,farmOn); paint(aimToggle,aimOn); paint(cycleToggle,cycleOn); paint(toggle,enabled)
        end
        task.wait(0.25)
    end
end)
-- Independent, read-only diagnostic collector. No new input or server requests.
local function initializeDiagnostics()
    local HS=game:GetService("HttpService")
    local heading=auditControl("TextLabel","04  /  COLETA AUTOMATICA",26)
    heading.TextColor3=palette.accent
    heading.BackgroundTransparency=1
    local collectButton=auditControl("TextButton","Coleta automatica: OFF (modo leve)",32)
    paint(collectButton,false)
    local snapshotButton=auditControl("TextButton","ATUALIZAR DADOS",32)
    local exportButton=auditControl("TextButton","EXPORTAR JSON COMPLETO",36)
    exportButton.BackgroundColor3=palette.active
    local saveButton=auditControl("TextButton","SALVAR ARQUIVO JSON COMPLETO",36)
    saveButton.BackgroundColor3=palette.active
    local compactButton=auditControl("TextButton","COPIAR RESUMO CURTO",36)
    compactButton.BackgroundColor3=palette.active
    local summary=auditControl("TextLabel","Modo leve: use ATUALIZAR DADOS para coletar.",105)
    local prevButton=auditControl("TextButton","Pagina anterior",28)
    local nextButton=auditControl("TextButton","Proxima pagina",28)
    local pageLabel=auditControl("TextLabel","Relatorio ainda nao gerado",24)
    pageLabel.BackgroundTransparency=1
    local output=auditControl("TextBox","",180)
    output.ClearTextOnFocus=false
    output.MultiLine=true
    output.TextEditable=false
    output.TextXAlignment=Enum.TextXAlignment.Left
    output.TextYAlignment=Enum.TextYAlignment.Top
    output.TextSize=11
    local catalogTitle=auditControl("TextLabel","05  /  FONTES DE CATALOGO",28)
    catalogTitle.TextColor3=palette.accent
    catalogTitle.BackgroundTransparency=1
    local catalogScan=auditControl("TextButton","BUSCAR CATALOGO COMPARTILHADO",36)
    catalogScan.BackgroundColor3=palette.active
    local catalogCopy=auditControl("TextButton","COPIAR / SALVAR CATALOGO",36)
    local catalogInfo=auditControl("TextLabel","Pesquisa manual. Abra o indice do jogo antes de coletar.",92)
    closeAudit.LayoutOrder=auditOrder+1
    local automatic=false
    local requested=false
    local collecting=false
    local latest=nil
    local history={}
    local previous=setmetatable({},{__mode="k"})
    local copyFunction=type(setclipboard)=="function" and setclipboard or (type(toclipboard)=="function" and toclipboard or nil)
    local clipboardReader=type(getclipboard)=="function" and getclipboard or nil
    local fileWriter=type(writefile)=="function" and writefile or nil
    local fileReader=type(readfile)=="function" and readfile or nil
    local exportSequence=0
    local function copyExact(json)
        if not copyFunction then return "Clipboard indisponivel" end
        local ok,err=pcall(copyFunction,json)
        if not ok then return "Clipboard falhou: "..tostring(err) end
        if not clipboardReader then return "Clipboard solicitado; integridade nao verificavel ("..#json.." bytes)" end
        local got,content=pcall(clipboardReader)
        if not got or type(content)~="string" then return "Clipboard solicitado; leitura de retorno indisponivel" end
        if content==json then return "Clipboard verificado: "..#json.." bytes" end
        return "Clipboard diferente do original: "..#content.." / "..#json.." bytes"
    end
    local function saveExact(json)
        if not fileWriter then return "Arquivo local indisponivel neste runtime" end
        exportSequence=exportSequence+1
        local filename=string.format("HarpoonMobile_v049_%d_%d.json",os.time(),exportSequence)
        local ok,err=pcall(fileWriter,filename,json)
        if not ok then return "Falha ao salvar: "..tostring(err) end
        if not fileReader then return "Gravacao solicitada: "..filename.." (sem leitura de retorno)" end
        local got,content=pcall(fileReader,filename)
        if not got or type(content)~="string" then return "Gravacao solicitada: "..filename.." (leitura indisponivel)" end
        if content~=json then return "Arquivo diferente do original: "..#content.." / "..#json.." bytes" end
        return "Arquivo verificado: "..filename.." ("..#json.." bytes)"
    end
    local pages={}
    local page=1
    local sampleCount=0
    local lastError=nil
    local catalogResult=nil
    local catalogRunning=false
    local lightMode=true
    local unifiedBusy=false
    local unifiedResult=nil
    local eventSnapshot=nil
    local fps=0
    local function vector(v)
        return {x=v.X,y=v.Y,z=v.Z}
    end
    local function scalar(v)
        if type(v)=="number" and v==v and math.abs(v)<math.huge then return v end
        if type(v)=="string" then return v end
        if type(v)=="boolean" then return v end
        if typeof(v)=="Vector3" then return vector(v) end
        if typeof(v)=="Color3" then return {r=v.R,g=v.G,b=v.B} end
        if typeof(v)=="Vector2" then return {x=v.X,y=v.Y} end
        if typeof(v)=="Instance" then return v:GetFullName() end
        return tostring(v)
    end
    -- Catalog inventory: only normal replicated instances and displayed index data.
    -- ModuleScripts are listed by name/class; never executed or inspected for source.
    local domainTerms={"fish","species","rarity","raridade","peixe","especie","bestiary","bestiario","catalog","index","indice","spawn","distribution","distribuicao","biome","zone","depth","profund","economy","income","earnings","mutation","mutacao","growth","weight","rate"}
    local dataTerms={"rarity","raridade","tier","rate","income","renda","moneypersecond","cashpersecond","baseincome","baserate","weight","peso","spawnchance","chance","probability","probabilidade","distribution","distribuicao","depth","profund","zone","biome","region","regiao","mutation","mutacao","multiplier","multiplicador","growth","stage","species","especie","fishname","baseprice"}
    local function matchesTerm(value,terms)
        local n=speciesKey(tostring(value))
        for _,term in ipairs(terms) do
            if n:find(term,1,true) then return true end
        end
        return false
    end
    local function publicData(value)
        if type(value)=="number" and value==value and math.abs(value)<math.huge then return value end
        if type(value)=="boolean" then return value end
        if type(value)=="string" and #value<=256 then return value end
        if typeof(value)=="Vector2" then return {x=value.X,y=value.Y} end
        if typeof(value)=="Vector3" then return {x=value.X,y=value.Y,z=value.Z} end
    end
    local function catalogInventory()
        if not alive or busy or valid(cache) or scan()~=nil then return nil,"Minigame ativo; pesquisa adiada" end
        local result={scope="replicated_instance_metadata_and_visible_index",modules={},fields={},indexLabels={},
            counters={visited=0,fields=0,modules=0,indexLabels=0,omitted=0},notes={
                "Module contents not executed or read.",
                "A name match is a candidate, not evidence of an actual distribution formula.",
                "No server-only data. No automatic association of economy labels to wild fish."}}
        local RS=game:GetService("ReplicatedStorage")
        local list=RS:GetDescendants()
        for i,node in ipairs(list) do
            if i%128==0 then
                task.wait()
                if not alive or busy or valid(cache) or scan()~=nil then return nil,"Pesquisa interrompida; tente fora do minigame" end
            end
            if node:IsDescendantOf(RS) then
                result.counters.visited=result.counters.visited+1
                local path=node:GetFullName()
                local domain=matchesTerm(path,domainTerms)
                if node:IsA("ModuleScript") and domain then
                    result.counters.modules=result.counters.modules+1
                    if #result.modules<500 then result.modules[#result.modules+1]={path=path,class=node.ClassName}
                    else result.counters.omitted=result.counters.omitted+1 end
                end
                if domain then
                    for k,v in pairs(node:GetAttributes()) do
                        if matchesTerm(k,dataTerms) then
                            local val=publicData(v)
                            if val~=nil then
                                result.counters.fields=result.counters.fields+1
                                if #result.fields<3000 then result.fields[#result.fields+1]={path=path,key=k,value=val,valueType=typeof(v),source="replicated_attribute"}
                                else result.counters.omitted=result.counters.omitted+1 end
                            end
                        end
                    end
                    if node:IsA("ValueBase") and matchesTerm(node.Name,dataTerms) then
                        local ok,v=pcall(function() return node.Value end)
                        if ok then
                            local val=publicData(v)
                            if val~=nil then
                                result.counters.fields=result.counters.fields+1
                                if #result.fields<3000 then result.fields[#result.fields+1]={path=path,key=node.Name,value=val,valueType=typeof(v),source="replicated_value"}
                                else result.counters.omitted=result.counters.omitted+1 end
                            end
                        end
                    end
                end
            end
        end
        local indexTerms={"index","indice","catalog","bestiary","bestiario","collection","colecao"}
        for _,node in ipairs(pg:GetDescendants()) do
            if (node:IsA("TextLabel") or node:IsA("TextButton")) and visible(node) then
                local path=node:GetFullName()
                if matchesTerm(path,indexTerms) then
                    local value=node.Text
                    if #value<=256 and value~="" then
                        result.counters.indexLabels=result.counters.indexLabels+1
                        if #result.indexLabels<1500 then
                            result.indexLabels[#result.indexLabels+1]={path=path,parent=node.Parent and node.Parent:GetFullName(),text=value,source="visible_index"}
                        else result.counters.omitted=result.counters.omitted+1 end
                    end
                end
            end
        end
        result.finished=os.clock()
        return result
    end
    connect(catalogScan.Activated,function()
        if catalogRunning or collecting or unifiedBusy then catalogInfo.Text="Outra coleta em andamento."; return end
        catalogRunning=true
        catalogInfo.Text="Localizando fontes compartilhadas..."
        task.spawn(function()
            local ok,result,why=pcall(catalogInventory)
            catalogRunning=false
            if not alive then return end
            if not ok or not result then catalogInfo.Text="Pesquisa: "..tostring(ok and why or result); return end
            catalogResult=result
            local n=result.counters
            catalogInfo.Text=string.format("Objetos %d | Modulos candidatos %d\nCampos %d | Rotulos do indice %d\nOmitidos por limite %d",n.visited,n.modules,n.fields,n.indexLabels,n.omitted)
        end)
    end)
    connect(catalogCopy.Activated,function()
        if not catalogResult then catalogInfo.Text="Execute BUSCAR CATALOGO primeiro."; return end
        local ok,json=pcall(function() return HS:JSONEncode({version="0.49",schema="catalog1",catalog=catalogResult}) end)
        if not ok then catalogInfo.Text="Erro JSON: "..tostring(json); return end
        catalogInfo.Text=saveExact(json).."\n"..copyExact(json)
    end)
    local function addFields(node,rows)
        for k,v in pairs(node:GetAttributes()) do
            local value=scalar(v)
            if value~=nil then rows[#rows+1]={path=node:GetFullName(),kind="attribute",key=k,value=value,valueType=typeof(v)} end
        end
        for _,c in ipairs(node:GetChildren()) do
            if c:IsA("ValueBase") then
                local ok,raw=pcall(function() return c.Value end)
                if ok and raw~=nil then
                    local value=scalar(raw)
                    rows[#rows+1]={path=c:GetFullName(),kind="value",key=c.Name,value=value,valueType=typeof(raw)}
                end
            end
        end
    end
    local function fishRecord(o,cam,now)
        if not o:IsDescendantOf(workspace) then return nil end
        local w,wKey=observedField(o,fieldNames.weight)
        local weight=finiteNumber(w)
        if weight==nil then return nil end
        if not (o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart",true)) then return nil end
        local cf,sz=o:GetBoundingBox()
        local pos=cf.Position
        local point,on=cam:WorldToViewportPoint(pos)
        local rr,rs=associatedRarity(o)
        local inc,isrc=associatedIncome(o)
        local rateRaw=finiteNumber(o:GetAttribute("Rate"))
        local fields={}
        addFields(o,fields)
        -- Enumerate all descendants within this fish model, not unrelated player data.
        for index,node in ipairs(o:GetDescendants()) do
            if not alive then return nil end
            if index%64==0 then
                task.wait()
                if busy or valid(cache) or os.clock()-reelLockSince<0.25 then return nil,"interrupted" end
            end
            addFields(node,fields)
        end
        local old=previous[o]
        local velocity=nil
        if old and now>old.time then velocity=vector((pos-old.pos)/(now-old.time)) end
        previous[o]={time=now,pos=pos}
        return {species=o.Name,path=o:GetFullName(),weightRaw=weight,weightKey=wKey,
            weightUnit="unverified",size=scalar(o:GetAttribute("Size")),bounds=vector(sz),
            position=vector(pos),cameraDistance=(pos-cam.CFrame.Position).Magnitude,
            relativeY=pos.Y-cam.CFrame.Position.Y,projected=vector(point),onScreen=on and point.Z>0,
            velocityEstimate=velocity,rarity=rr,raritySource=rs,incomePerSecond=inc,
            incomeSource=isrc,rateRaw=rateRaw,rateUnit="unverified",penTagged=taggedPenFish(o),stage=scalar(o:GetAttribute("Stage")),fields=fields}
    end
    local function hudEvidence()
        local rows={}
        for _,o in ipairs(pg:GetDescendants()) do
            if (o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox")) and visible(o) then
                local t=normalize(o.Text)
                local key=speciesKey(o.Name)
                local relevant=t:find("bolsa",1,true) or t:find("bag",1,true) or t:find("profund",1,true)
                    or t:find("depth",1,true) or t:find("voltar",1,true) or t:find("return",1,true)
                    or t:find("mergulhar",1,true) or t:find("dive",1,true) or t=="subir" or t=="descer"
                    or t=="ascend" or t=="descend" or t:find("captur",1,true) or t:find("caught",1,true)
                    or t:find("renda",1,true) or t:find("income",1,true) or t:find("/s",1,true)
                    or t:find("/sec",1,true) or t:find(" kg",1,true) or rarityValue(t)~=nil
                    or key=="rate" or key=="amount" or key=="rarity" or key=="weight"
                    or key=="depth" or key=="fishname"
                if relevant or #rows<2500 then
                    rows[#rows+1]={path=o:GetFullName(),parent=o.Parent and o.Parent:GetFullName(),
                        name=o.Name,class=o.ClassName,text=o.Text,
                        x=o.AbsolutePosition.X,y=o.AbsolutePosition.Y,w=o.AbsoluteSize.X,h=o.AbsoluteSize.Y,
                        visible=visible(o),active=not o:IsA("GuiButton") or o.Active,enabled=not o:IsA("GuiButton") or o.Interactable}
                end
            end
        end
        return rows
    end
    local function broadReplicatedSnapshot()
        local RS=game:GetService("ReplicatedStorage")
        local result={scope="client_replicated_instances_only",serverOnlyData="unavailable_to_client",roots={},instances={},remoteNames={},counters={visited=0,attributes=0,values=0,modules=0,remotes=0,omitted=0},limits={instances=12000,fields=24000,stringBytes=512}}
        local roots={RS,workspace,pg}
        local seen={}
        for _,root in ipairs(roots) do
            local rootName=root==RS and "ReplicatedStorage" or root==workspace and "Workspace" or "PlayerGui"
            local list=root:GetDescendants()
            result.roots[#result.roots+1]={name=rootName,descendants=#list}
            local count=0
            for index,node in ipairs(list) do
                if index%200==0 then
                    task.wait()
                    if not alive or busy or valid(cache) or scan()~=nil then return nil,"Leitura interrompida pelo minigame" end
                end
                if not seen[node] then
                    seen[node]=true
                    result.counters.visited=result.counters.visited+1
                    count=count+1
                    if #result.instances<result.limits.instances then
                        local row={root=rootName,path=node:GetFullName(),name=node.Name,class=node.ClassName,attributes={},values={}}
                        for key,value in pairs(node:GetAttributes()) do
                            local scalarValue=publicData(value)
                            if type(scalarValue)=="string" and #scalarValue>result.limits.stringBytes then scalarValue=scalarValue:sub(1,result.limits.stringBytes) end
                            if scalarValue~=nil then
                                if result.counters.attributes+result.counters.values<result.limits.fields then
                                    row.attributes[key]={value=scalarValue,type=typeof(value)}
                                    result.counters.attributes=result.counters.attributes+1
                                else result.counters.omitted=result.counters.omitted+1 end
                            end
                        end
                        if node:IsA("ValueBase") then
                            local ok,value=pcall(function() return node.Value end)
                            if ok then
                                local scalarValue=publicData(value)
                                if type(scalarValue)=="string" and #scalarValue>result.limits.stringBytes then scalarValue=scalarValue:sub(1,result.limits.stringBytes) end
                                if scalarValue~=nil and result.counters.attributes+result.counters.values<result.limits.fields then
                                    row.value={value=scalarValue,type=typeof(value)}
                                    result.counters.values=result.counters.values+1
                                end
                            end
                        end
                        if node:IsA("ModuleScript") then result.counters.modules=result.counters.modules+1 end
                        if node:IsA("RemoteEvent") or node:IsA("RemoteFunction") or node:IsA("UnreliableRemoteEvent") or node:IsA("BindableEvent") or node:IsA("BindableFunction") then
                            result.counters.remotes=result.counters.remotes+1
                            if #result.remoteNames<1000 then result.remoteNames[#result.remoteNames+1]={path=row.path,class=node.ClassName} end
                        end
                        result.instances[#result.instances+1]=row
                    else
                        result.counters.omitted=result.counters.omitted+1
                    end
                end
                if count>=result.limits.instances then break end
            end
        end
        result.finished=os.clock()
        return result
    end
    local function controlInfo(o)
        if not o then return nil end
        return {path=o:GetFullName(),class=o.ClassName,x=o.AbsolutePosition.X,y=o.AbsolutePosition.Y,
            w=o.AbsoluteSize.X,h=o.AbsoluteSize.Y}
    end
    local function collect()
        local cam=workspace.CurrentCamera
        if not cam then return nil,"Camera indisponivel" end
        if enabled and exclusiveReel and centralActive() then return nil,"Minigame Central ativo; coleta adiada" end
        if busy or valid(cache) or scan()~=nil or os.clock()-reelLockSince<0.25 then return nil,"Minigame ativo; coleta adiada" end
        local now=os.clock()
        local c=scanControls()
        local hud=hudEvidence()
        -- Normal observations never require a full hierarchy dump.
        local replicated=nil
        if not lightMode and requested then
            local replicatedError
            replicated,replicatedError=broadReplicatedSnapshot()
            if not replicated then return nil,replicatedError end
        end
        local rows={}
        local coverage={weight=0,rarity=0,income=0,visible=0,rarityDirect=0,penTagged=0,untagged=0,penRate=0,untaggedRate=0,untaggedRarity=0}
        local list={}
        for o in pairs(models) do list[#list+1]=o end
        for index,o in ipairs(list) do
            if not alive then return nil,"Sessao encerrada" end
            if index%16==0 then
                task.wait()
                if enabled and exclusiveReel and centralActive() then return nil,"Minigame Central ativo; coleta adiada" end
                if busy or valid(cache) or scan()~=nil then return nil,"Minigame ativo; coleta adiada" end
            end
            local ok,row,why=pcall(fishRecord,o,cam,os.clock())
            if ok and why=="interrupted" then return nil,"Coleta interrompida pelo minigame" end
            if ok and row then
                rows[#rows+1]=row
                coverage.weight=coverage.weight+1
                if row.penTagged then
                    coverage.penTagged=coverage.penTagged+1
                    if row.rateRaw~=nil then coverage.penRate=coverage.penRate+1 end
                else
                    coverage.untagged=coverage.untagged+1
                    if row.rateRaw~=nil then coverage.untaggedRate=coverage.untaggedRate+1 end
                    if row.rarity then coverage.untaggedRarity=coverage.untaggedRarity+1 end
                end
                if row.rarity then coverage.rarity=coverage.rarity+1 end
                if row.raritySource=="attribute" or row.raritySource=="billboard" then coverage.rarityDirect=coverage.rarityDirect+1 end
                if row.incomePerSecond~=nil then coverage.income=coverage.income+1 end
                if row.onScreen then coverage.visible=coverage.visible+1 end
            end
        end
        if not alive or workspace.CurrentCamera~=cam then return nil,"Camera mudou durante leitura" end
        local target=targetModel
        return {started=now,finished=os.clock(),placeId=game.PlaceId,gameId=game.GameId,
            state=c.surface and "superficie" or c.full and "bolsa cheia" or c.underwater and "submerso" or "estado desconhecido",controlEvidence={surface=c.surface==true,underwater=c.underwater==true,
                full=c.full==true,returnSeen=c.returnSeen==true,upSeen=c.upSeen==true,downSeen=c.downSeen==true,
                dive=controlInfo(c.dive),back=controlInfo(c.back),up=controlInfo(c.up),down=controlInfo(c.down)},
            camera={type=cam.CameraType.Name,position=vector(cam.CFrame.Position),look=vector(cam.CFrame.LookVector),
                viewport={x=cam.ViewportSize.X,y=cam.ViewportSize.Y}},
            input={touch=UIS.TouchEnabled,last=lastObservedInput,virtualAvailable=vim~=nil},
            options={farm=farmOn,aim=aimOn,cycle=cycleOn,movement=moveNames[movement],sort=sortNames[sortIndex]},
            filter=filters,selected=target and target.name or nil,reason=farmMessage,
            sentShots=shots,reelInputs=sentCount,coverage=coverage,fish=rows,hud=hud,replicated=replicated,
            depthDisplay=depthLabel.Text,serverCaptureVerified=false}
    end
    local function showPage()
        pageLabel.Text=string.format("JSON | pagina %d/%d",page,#pages)
        output.Text=pages[page] or ""
    end
    connect(collectButton.Activated,function()
        automatic=not automatic
        collectButton.Text="Coleta automatica: "..(automatic and "ON (intervalo 15s)" or "OFF (modo leve)")
        paint(collectButton,automatic)
    end)
    connect(snapshotButton.Activated,function() requested=true; summary.Text="Leitura solicitada..." end)
    connect(prevButton.Activated,function() if page>1 then page=page-1; showPage() end end)
    connect(nextButton.Activated,function() if page<#pages then page=page+1; showPage() end end)
    connect(compactButton.Activated,function()
        local recent={}
        for i=math.max(1,#history-5),#history do recent[#recent+1]=history[i] end
        local brief=nil
        if latest then
            brief={state=latest.state,reason=latest.reason,coverage=latest.coverage,
                options=latest.options,filter=latest.filter,selected=latest.selected,
                controls=latest.controlEvidence,depth=latest.depthDisplay,cameraType=latest.camera.type}
        end
        local ok,json=pcall(function()
            return HS:JSONEncode({version="0.49",schema="compact1",sampleCount=sampleCount,
                central={enabled=enabled,exclusive=exclusiveReel,mode=modes[modeIndex].name,
                    begun=stats[modeIndex].began,ended=stats[modeIndex].ended,
                    blockedReason=blockedReason,inputError=inputError,roundChanges=roundChanges},
                farm={selection=selectionStats,dive=diveStats,shots=shots,shotTransitions=shotTransitions,shotTimeouts=shotTimeouts,aimRequested=aimRequested,aimObserved=aimObserved,aimErrorDegrees=aimErrorDegrees,aimFrames=aimState.frames,aimBefore=aimState.preError,aimAfter=aimState.postError,aimBindingError=aimState.lastError,reason=farmMessage,state=stateName,inputOwner=inputOwner,
                    enabled=farmOn,aim=aimOn,cycle=cycleOn,movement=moveNames[movement]},
                lastError=lastError,latest=brief,history=recent,events=eventSnapshot and {count=#eventSnapshot.labels,capturedAt=eventSnapshot.capturedAt},performance={fpsEstimate=fps,lightMode=lightMode},serverCaptureVerified=false})
        end)
        if not ok then summary.Text="Erro no resumo: "..tostring(json); return end
        pages={json}; page=1; showPage()
        summary.Text=copyExact(json)
    end)
    local function exportFull(saveOnly)
        if not latest and not catalogResult and not eventSnapshot and not unifiedResult then summary.Text="Aguardando uma leitura completa."; return end
        local ok,json=pcall(function()
            return HS:JSONEncode({version="0.49",schema=1,source="client_observation",
                note="Client-replicated instance metadata only. Server-only data is unavailable. HUD rows are not joined to individual fish.",
                runtime={selection=selectionStats,aimFrames=aimState.frames,aimBefore=aimState.preError,aimAfter=aimState.postError,aimError=aimErrorDegrees,aimBindingError=aimState.lastError,aimRequested=aimRequested,aimObserved=aimObserved,shots=shots,shotTransitions=shotTransitions,shotTimeouts=shotTimeouts,reelEnabled=enabled,reelMode=modes[modeIndex].name,reelBegun=stats[modeIndex].began,reelEnded=stats[modeIndex].ended},
                sampleCount=sampleCount,lastError=lastError,latest=latest,history=history,dive=diveStats,catalog=catalogResult,events=eventSnapshot,unifiedCatalog=unifiedResult,performance={fpsEstimate=fps,lightMode=lightMode}})
        end)
        if not ok then summary.Text="Erro ao gerar JSON: "..tostring(json); return end
        local fileStatus=saveExact(json)
        local clipStatus=saveOnly and "Copia nao solicitada" or copyExact(json)
        summary.Text=fileStatus.."\n"..clipStatus
        pages={}; page=1
        local first=1
        while first<=#json do
            local last=math.min(#json,first+7999)
            while last<#json and json:byte(last+1)>=128 and json:byte(last+1)<192 do last=last-1 end
            pages[#pages+1]=json:sub(first,last)
            first=last+1
        end
        showPage()
        -- Pagination is only a preview; export uses the complete original string.
    end
    connect(exportButton.Activated,function() exportFull(false) end)
    connect(saveButton.Activated,function() exportFull(true) end)
    -- Mobile UI and observations only: no server requests or hidden event automation.
    do
        local quick=auditControl("TextButton","CENTRAL / HUD RAPIDO",36)
        quick.BackgroundColor3=palette.active
        connect(quick.Activated,function()
            auditPanel.Visible=false
            panel.Visible=true
        end)
        local eventTitle=auditControl("TextLabel","EVENTOS | INFORMACOES VISIVEIS",30)
        eventTitle.BackgroundTransparency=1
        eventTitle.TextColor3=palette.accent
        local eventScan=auditControl("TextButton","LER EVENTOS VISIVEIS",36)
        local eventInfo=auditControl("TextLabel","Abra a interface de evento do jogo e leia os dados. Nenhum evento confirmado.",116)
        local eventCopy=auditControl("TextButton","EXPORTAR EVENTOS JSON",36)
        local eventBusy=false
        local function eventRelated(v)
            local key=speciesKey(v)
            for _,term in ipairs({"event","evento","festival","season","temporada","countdown","timelimit","timeleft","remaining","temporestante"}) do
                if key:find(term,1,true) then return true end
            end
            return false
        end
        connect(eventScan.Activated,function()
            if eventBusy or collecting or catalogRunning or unifiedBusy or centralActive() then eventInfo.Text="Outra leitura ou minigame ativo."; return end
            eventBusy=true
            eventInfo.Text="Leitura de interface em andamento..."
            task.spawn(function()
                local ok,data=pcall(function()
                    local rows={}
                    local omitted=0
                    local visited=0
                    for i,o in ipairs(pg:GetDescendants()) do
                        if i%96==0 then
                            task.wait()
                            if not alive or centralActive() then error("Leitura interrompida") end
                        end
                        visited=visited+1
                        if (o:IsA("TextLabel") or o:IsA("TextButton")) and visible(o) then
                            local raw=o.ContentText
                            if raw=="" then raw=o.Text end
                            if raw~="" and #raw<=512 and (eventRelated(o:GetFullName()) or eventRelated(raw)) then
                                if #rows<300 then rows[#rows+1]={path=o:GetFullName(),text=raw}
                                else omitted=omitted+1 end
                            end
                        end
                    end
                    return {capturedAt=os.time(),source="visible_gui_candidates",labels=rows,visited=visited,omitted=omitted,confirmedActive=false}
                end)
                eventBusy=false
                if not alive then return end
                if not ok then eventInfo.Text="Erro: "..tostring(data); return end
                eventSnapshot=data
                local sample={}
                for i=1,math.min(4,#data.labels) do sample[#sample+1]=data.labels[i].text end
                eventInfo.Text=string.format("Rotulos candidatos: %d | Omitidos: %d\n%s",#data.labels,data.omitted,table.concat(sample," | "))
                if #data.labels==0 then eventInfo.Text="Nenhum rotulo visivel identificado. Isso nao prova ausencia de evento." end
            end)
        end)
        connect(eventCopy.Activated,function()
            if not eventSnapshot then eventInfo.Text="Leia os eventos primeiro."; return end
            local ok,json=pcall(function() return HS:JSONEncode({version="0.49",schema="events1",events=eventSnapshot}) end)
            if not ok then eventInfo.Text="Erro JSON: "..tostring(json); return end
            eventInfo.Text=saveExact(json).."\n"..copyExact(json)
        end)
        local experiments=auditControl("TextLabel","ALIMENTACAO / GERACAO / CRESCIMENTO",32)
        experiments.TextColor3=palette.accent
        experiments.BackgroundTransparency=1
        local experimentInfo=auditControl("TextLabel","Interface de teste do servidor nao fornecida. Velocidade, spawn e crescimento reais: indisponiveis. Nenhuma alteracao local sera apresentada como resultado real.",116)
        local perfButton=auditControl("TextButton","Modo leve: ON",36)
        paint(perfButton,true)
        local perfInfo=auditControl("TextLabel","Modo leve: sem inventario global no relatorio comum. Graficos: ajuste manual no menu Roblox.",62)
        connect(perfButton.Activated,function()
            lightMode=not lightMode
            if lightMode then
                automatic=false
                collectButton.Text="Coleta automatica: OFF (modo leve)"
                paint(collectButton,false)
            end
            perfButton.Text="Modo leve: "..(lightMode and "ON" or "OFF (inventario manual amplo)")
            paint(perfButton,lightMode)
        end)

        -- Read-only public catalog observer. No input synthesis, module execution or server requests.
        local function setupUnified()
            local button=auditControl("TextButton","COLETA 33 ETAPAS: OFF",42)
            paint(button,false)
            local running=false
            local generation=0
            local completed=0
            local report=auditControl("TextLabel","Abra o indice ou a tela de economia. A coleta combina dados publicos, sem alterar filtros automaticamente.",110)
            local imported=auditControl("TextBox","",68)
            imported.PlaceholderText="Opcional: JSON publico de especies"
            imported.ClearTextOnFocus=false
            imported.MultiLine=true
            local again=auditControl("TextButton","COPIAR JSON COMPLETO",36)
            local saveAll=auditControl("TextButton","SALVAR JSON COMPLETO",36)
            local preview=auditControl("TextButton","MOSTRAR JSON EM PAGINAS",36)
            local previousPage=auditControl("TextButton","Pagina anterior do catalogo",28)
            local followingPage=auditControl("TextButton","Proxima pagina do catalogo",28)
            local pageInfo=auditControl("TextLabel","Sem relatorio",24)
            local pageText=auditControl("TextBox","",160)
            pageText.MultiLine=true
            pageText.ClearTextOnFocus=false
            pageText.TextEditable=false
            pageText.TextSize=11
            pageText.TextXAlignment=Enum.TextXAlignment.Left
            pageText.TextYAlignment=Enum.TextYAlignment.Top
            local reportPages={}
            local reportPage=1
            local cacheLimit=8000000
            local cacheName="HM_public_catalog_v2.json"
            local legacyCache="HM_public_catalog_v1.json"
            local interrupted=nil
            local lastOutcome="idle"
            local copyDiag=auditControl("TextButton","COPIAR DIAGNOSTICO",36)
            local validateButton=auditControl("TextButton","VALIDAR INTEGRIDADE",36)
            local copyPage=auditControl("TextButton","COPIAR PAGINA ATUAL",32)
            local interval=30
            local selfTest=auditControl("TextButton","TESTAR INTEGRIDADE DOS DADOS",36)
            local function anonymizePath(path)
                if type(path)~="string" then return "" end
                return (path:gsub("^Players%.[^%.]+%.PlayerGui%.","PlayerGui."))
            end
            local function incomeParts(text)
                local t=normalize(text)
                local base=t:match("^base%s+income%s*:%s*(.+)$") or t:match("^renda%s+base%s*:%s*(.+)$")
                local body=base or t:gsub("^income%s*:%s*",""):gsub("^renda%s*:%s*","")
                local n=body:match("^%$?%s*(.-)%s*/%s*s$") or body:match("^%$?%s*(.-)%s*/%s*sec$") or body:match("^%$?%s*(.-)%s*/%s*seg$") or body:match("^%$?%s*(.-)%s+per%s+second$") or body:match("^%$?%s*(.-)%s+por%s+segundo$")
                if not n or not n:match("^%d[%d.,]*%s*[kmbt]?$") then return nil end
                local amount,ok=numberInput(n)
                if ok and amount~=nil then return base and "baseIncomePerSecond" or "incomePerSecond",amount end
                return "incomeText",text
            end
            local function safeLabel(text)
                if type(text)~="string" or #text==0 or #text>256 then return false end
                if text:find("@",1,true) or text:find("://",1,true) then return false end
                local t=normalize(text)
                -- Keep only narrowly defined gameplay terms, not arbitrary messages or names.
                if rarityValue(t:gsub("^rarity%s*:%s*",""):gsub("^raridade%s*:%s*","")) then return true end
                if incomeParts(text) or t:match("^%d+[.,%d]*%s*kg$") then return true end
                if t=="equipar melhores" or t=="equip best" or t=="renda base" or t=="base income" or t=="peso" or t=="weight" or t=="raridade" or t=="rarity" then return true end
                if t:match("^%d+[.,%d]*%s*m$") or t:match("^%d+[.,%d]*%%$") then return true end
                return false
            end
            local function collectUnified(token)
                local result={version="0.49",schema="public_catalog1",methods=33,capturedAt=os.time(),phases={},evidence={},cards={},events={},changes={},coverage={},omitted=0,rawLabels={},rawHistory={},publicSources={},screens={},unassociated={},observations={},statistics={},performance={},errors={},privacy={excludedLabels=0,policy="strict_gameplay_values_only",accountPathRedacted=true},
                    notes={"Public catalog and visible UI observations only.",
                        "Card association is a candidate; specimen identity is not verified.",
                        "Raw rate is not income per second. Estimates are not verified values.",
                        "No automatic gameplay filter changes.", "Screen classifications are views of a shared snapshot, not independent extraction mechanisms.", "External sources require supplied public JSON; no web fetching or OCR is performed.", "Raw records are bounded; omitted counts mark partial reports."}}
                interrupted=result
                local known,seen,labels,buckets={},{},{},{}
                local startedAt=os.clock()
                local prior=unifiedResult
                local fields={rarity="rarity",incomepersecond="incomePerSecond",baseincomepersecond="baseIncomePerSecond",
                    rateraw="rateRaw",rate="rateRaw",baserate="baseRateRaw",baserateraw="baseRateRaw",
                    weightraw="weightRaw",weight="weightRaw",weighttext="weightText",size="size",mutation="mutation",
                    region="region",stage="stage",growth="growth",depthraw="depthRaw",depthtext="depthText",depth="depthRaw",
                    incometext="incomeText",spawnchance="spawnChanceRaw",spawnchanceraw="spawnChanceRaw"}
                local sources={public_import=true,community_estimate=true,manual_observation=true,
                    replicated_catalog=true,visible_card_candidate=true}
                local function checkpoint()
                    if not running or token~=generation then error("Coleta cancelada") end
                    if not alive or busy or valid(cache) or os.clock()-reelLockSince<0.25 then error("Coleta interrompida") end
                end
                local budgetStart=os.clock()
                local function yieldBudget()
                    if os.clock()-budgetStart>=0.004 then
                        task.wait()
                        budgetStart=os.clock()
                        checkpoint()
                    end
                end
                local function phase(n,name,fn)
                    checkpoint()
                    report.Text=string.format("%d/33 | %s",n,name)
                    yieldBudget()
                    local t=os.clock()
                    local ok,detail,status=pcall(fn)
                    checkpoint()
                    local state=status or ((type(detail)=="string" and (detail:match("^0%s") or detail:match("^Sem ") or detail:find("vazia",1,true) or detail:find("ausente",1,true))) and "no_data" or "completed")
                    if not ok then state="error"; result.errors[#result.errors+1]={step=n,error=tostring(detail)} end
                    result.phases[#result.phases+1]={step=n,name=name,ok=ok,status=state,detail=tostring(detail),ms=math.floor((os.clock()-t)*1000)}
                end
                local function nameKey(name)
                    if type(name)~="string" or #name>100 then return nil end
                    local k=speciesKey(name)
                    if k=="" then return nil end
                    if not known[k] then known[k]=name end
                    return k
                end
                local function add(name,field,value,source,path,stamp)
                    local k=nameKey(name)
                    field=type(field)=="string" and fields[speciesKey(field)]
                    if not k or not field or not sources[source] then return false end
                    if type(value)=="number" then
                        if value~=value or math.abs(value)==math.huge then return false end
                    elseif type(value)~="string" or #value>256 or value=="" then return false end
                    if field=="rarity" then value=rarityValue(value); if not value then return false end end
                    if field=="incomePerSecond" or field=="baseIncomePerSecond" then
                        value=finiteNumber(value); if value==nil then return false end
                    end
                    path=anonymizePath(path):sub(1,512)
                    local key=table.concat({k,field,tostring(value),source,path},"\31")
                    if seen[key] then return false end
                    if #result.evidence>=4500 then result.omitted=result.omitted+1; return false end
                    seen[key]=true
                    result.evidence[#result.evidence+1]={species=name,field=field,value=value,source=source,path=path,observedAt=type(stamp)=="number" and stamp or result.capturedAt}
                    return true
                end
                phase(1,"Banco local",function()
                    if not prior and fileReader then
                        for _,filename in ipairs({cacheName,legacyCache}) do
                            local ok,raw=pcall(fileReader,filename)
                            if ok and type(raw)=="string" then
                                if #raw>cacheLimit then
                                    result.errors[#result.errors+1]={step=1,error="Cache exceeds configured byte limit"}
                                else
                                    local validJson,data=pcall(function() return HS:JSONDecode(raw) end)
                                    if validJson and type(data)=="table" and data.schema=="public_catalog1" and type(data.evidence)=="table" then prior=data; break
                                    else result.errors[#result.errors+1]={step=1,error="Cache JSON invalid"} end
                                end
                            end
                        end
                    end
                    if prior and type(prior.evidence)=="table" then
                        for i,e in ipairs(prior.evidence) do
                            if i>4500 then break end
                            yieldBudget()
                            if type(e)=="table" then nameKey(e.species) end
                        end
                        return #prior.evidence.." evidencias anteriores reservadas para fusao"
                    end
                    return "Sem evidencias anteriores"
                end)
                phase(2,"Importacao publica",function()
                    if imported.Text=="" then return "Importacao opcional vazia" end
                    if #imported.Text>1000000 then result.omitted=result.omitted+1; return "Limite de 1 MB","no_data" end
                    local data=HS:JSONDecode(imported.Text)
                    if type(data)~="table" then error("JSON deve conter lista") end
                    local rows=data.species or data
                    if type(rows)~="table" then error("Lista invalida") end
                    local count=0
                    for i,row in ipairs(rows) do
                        if i>3000 then result.omitted=result.omitted+1; break end
                        if i%100==0 then task.wait(); checkpoint() end
                        if type(row)=="table" then
                            local importedCount=0
                            for k,v in pairs(row) do
                                if add(row.species or row.name,k,v,"public_import",row.sourceUrl) then count=count+1; importedCount=importedCount+1 end
                            end
                            if importedCount>0 then
                                local kind=type(row.sourceKind)=="string" and normalize(row.sourceKind) or "unspecified"
                                if kind~="wiki" and kind~="guide" and kind~="video" and kind~="ocr" then kind="unspecified" end
                                result.publicSources[#result.publicSources+1]={kind=kind,url=type(row.sourceUrl)=="string" and row.sourceUrl:sub(1,512) or "",species=row.species or row.name,fields=importedCount,verified=false}
                            end
                        end
                    end
                    return count.." campos importados nao verificados"
                end)
                phase(3,"Referencias",function()
                    local count=0
                    for k,v in pairs(communityRarity) do if add(k,"rarity",v,"community_estimate","referencia anterior") then count=count+1 end end
                    for k,v in pairs(manualRarity) do if add(k,"rarity",v,"manual_observation","sessao") then count=count+1 end end
                    return count.." referencias"
                end)
                phase(4,"Catalogo compartilhado",function()
                    local root=game:GetService("ReplicatedStorage"):FindFirstChild("FishRollModels")
                    if not root then return "FishRollModels ausente" end
                    local count=0
                    for i,o in ipairs(root:GetChildren()) do
                        if i>2000 then result.omitted=result.omitted+1; break end
                        if i%100==0 then task.wait(); checkpoint() end
                        if o:IsA("Model") then
                            nameKey(o.Name)
                            for k,v in pairs(o:GetAttributes()) do
                                if add(o.Name,k,v,"replicated_catalog",o:GetFullName()) then count=count+1 end
                            end
                        end
                    end
                    return count.." atributos"
                end)
                phase(5,"Interface visivel",function()
                    local started=os.clock()
                    local visited,pruned=0,0
                    local stack=pg:GetChildren()
                    local function excluded(o)
                        local k=speciesKey(o.Name)
                        return o==gui or k=="chat" or k=="chatgui" or k=="textchat" or k=="textchatservice" or k=="bubblechat" or k=="playerlist" or k=="leaderboardplayers" or k=="whisper"
                    end
                    while #stack>0 do
                        local o=table.remove(stack)
                        visited=visited+1
                        yieldBudget()
                        if visited>30000 then result.omitted=result.omitted+#stack+1; break end
                        if excluded(o) or (o:IsA("LayerCollector") and not o.Enabled) or (o:IsA("GuiObject") and not o.Visible) then
                            pruned=pruned+1
                        else
                            if (o:IsA("TextLabel") or o:IsA("TextButton")) and visible(o) and o.TextTransparency<1 then
                                local raw=o.ContentText
                                if raw=="" then raw=o.Text end
                                if type(raw)=="string" and raw~="" then
                                    local k=speciesKey(raw)
                                    if not safeLabel(raw) and not known[k] then
                                        result.privacy.excludedLabels=result.privacy.excludedLabels+1
                                    elseif #raw>256 then result.omitted=result.omitted+1
                                    elseif #labels>=2000 then result.omitted=result.omitted+1
                                    else
                                        local row={o=o,text=raw,path=anonymizePath(o:GetFullName()),name=speciesKey(o.Name)}
                                        row.normalPath=speciesKey(row.path)
                                        row.normalText=k
                                        row.observedAt=DateTime.now().UnixTimestampMillis
                                        labels[#labels+1]=row
                                        result.rawLabels[#result.rawLabels+1]={path=row.path,text=raw,name=o.Name,observedAt=math.floor(row.observedAt/1000),observedAtMs=row.observedAt,sequence=#labels}
                                        -- Unknown label text is never promoted to a species name.

                                        local p=o.Parent
                                        for _=1,3 do
                                            if not p or not p:IsA("GuiObject") then break end
                                            local list=buckets[p] or {}; buckets[p]=list
                                            if #list<61 then list[#list+1]=row end
                                            p=p.Parent
                                        end
                                    end
                                end
                            end
                            for _,child in ipairs(o:GetChildren()) do stack[#stack+1]=child end
                        end
                    end
                    result.performance={guiVisited=visited,guiPruned=pruned,guiLabels=#labels,guiScanMs=math.floor((os.clock()-started)*1000),fpsEstimate=fps}
                    return #labels.." rotulos preservados"
                end)
                local function parse(row)
                    local raw=normalize(row.text)
                    local r=rarityValue(raw:gsub("^rarity%s*:%s*",""):gsub("^raridade%s*:%s*",""))
                    if r then return "rarity",r end
                    local field,value=incomeParts(row.text)
                    if field then return field,value end
                    if raw:match("^%d+[.,]?%d*%s*kg$") or row.name=="weight" then return "weightText",row.text end
                    if row.name=="mutation" or row.name=="region" or row.name=="stage" or row.name=="growth" then return row.name,row.text end
                    if row.name=="depth" then return "depthText",row.text end
                end
                phase(6,"Associacao de cartoes",function()
                    local candidates={}
                    for p,rows in pairs(buckets) do
                        yieldBudget()
                        if #rows>=2 and #rows<=60 and matchesTerm(p:GetFullName(),{"index","indice","catalog","collection","fish","peixe","aquarium","aquario","pen","bag","economy"}) then
                            local k=nil
                            local conflict=false
                            for _,row in ipairs(rows) do
                                local q=speciesKey(row.text)
                                if known[q] then
                                    if k and k~=q then conflict=true; break end
                                    k=q
                                end
                            end
                            if k and not conflict then candidates[#candidates+1]={p=p,rows=rows,k=k} end
                        end
                    end
                    table.sort(candidates,function(a,b) return #a.rows<#b.rows end)
                    local used={}
                    for i,c in ipairs(candidates) do
                        if i%100==0 then task.wait(); checkpoint() end
                        if #result.cards>=300 then result.omitted=result.omitted+1; break end
                        local out={}
                        for _,row in ipairs(c.rows) do
                            if not used[row.o] then
                                local k,v=parse(row)
                                if k then out[#out+1]={field=k,value=v,path=row.path} end
                            end
                        end
                        if #out>0 then
                            result.cards[#result.cards+1]={species=known[c.k],path=anonymizePath(c.p:GetFullName()),fields=out,association="candidate_only"}
                            for _,row in ipairs(c.rows) do used[row.o]=true end
                        end
                    end
                    return #result.cards.." cartoes candidatos"
                end)
                local function collectFields(predicate)
                    local n=0
                    for _,card in ipairs(result.cards) do
                        for _,f in ipairs(card.fields) do
                            if predicate(f.field) and add(card.species,f.field,f.value,"visible_card_candidate",f.path) then n=n+1 end
                        end
                    end
                    return n.." campos"
                end
                phase(7,"Raridades",function() return collectFields(function(k) return k=="rarity" end) end)
                phase(8,"Economia",function() return collectFields(function(k) return k=="incomePerSecond" or k=="baseIncomePerSecond" or k=="incomeText" end) end)
                phase(9,"Peso e outros campos",function() return collectFields(function(k) return k~="rarity" and k~="incomePerSecond" and k~="baseIncomePerSecond" and k~="incomeText" end) end)
                phase(10,"Eventos visiveis",function()
                    for _,row in ipairs(labels) do
                        if matchesTerm(row.path,{"event","evento","season","festival","temporada"}) then
                            if #result.events>=150 then result.omitted=result.omitted+1; break end
                            result.events[#result.events+1]={path=row.path,text=row.text}
                        end
                    end
                    return #result.events.." rotulos de evento"
                end)
                phase(11,"Comparacao temporal",function()
                    local old={}
                    if prior and type(prior.cards)=="table" then
                        for i,c in ipairs(prior.cards) do
                            if i>300 then break end
                            if type(c)=="table" and type(c.path)=="string" and type(c.species)=="string" and type(c.fields)=="table" then
                                for _,f in ipairs(c.fields) do
                                    if type(f)=="table" and type(f.field)=="string" then old[speciesKey(c.species).."\31"..c.path.."\31"..f.field]=f.value end
                                end
                            end
                        end
                    end
                    for _,c in ipairs(result.cards) do
                        for _,f in ipairs(c.fields) do
                            local v=old[speciesKey(c.species).."\31"..c.path.."\31"..f.field]
                            if v~=nil and v~=f.value and #result.changes<300 then
                                result.changes[#result.changes+1]={species=c.species,field=f.field,before=v,after=f.value,path=c.path,note="Same card path; specimen identity unverified"}
                            end
                        end
                    end
                    return #result.changes.." mudancas candidatas"
                end)
                phase(12,"Fusao e conflitos",function()
                    -- Current evidence is inserted first; previous evidence fills remaining space.
                    if prior and type(prior.evidence)=="table" then
                        for i,e in ipairs(prior.evidence) do
                            if i>4500 then result.omitted=result.omitted+1; break end
                            if i%200==0 then task.wait(); checkpoint() end
                            if type(e)=="table" then add(e.species,e.field,e.value,e.source,e.path,e.observedAt) end
                        end
                    end
                    local by={}
                    local replica,estimates,cardIncome,importedIncome={},{},{},{}
                    for _,e in ipairs(result.evidence) do
                        yieldBudget()
                        local sk=speciesKey(e.species)
                        if e.field=="rarity" and e.source=="replicated_catalog" then replica[sk]=true end
                        if e.field=="rarity" and (e.source=="community_estimate" or e.source=="public_import") then estimates[sk]=true end
                        if e.field=="incomePerSecond" and e.source=="visible_card_candidate" then cardIncome[sk]=true end
                        if e.field=="incomePerSecond" and e.source=="public_import" then importedIncome[sk]=true end
                        local k=speciesKey(e.species)
                        local sp=by[k]
                        if not sp then sp={species=known[k] or e.species,rarityValues={},baseIncomeValues={},observedIncomeMin=nil,observedIncomeMax=nil}; by[k]=sp end
                        if e.field=="rarity" then sp.rarityValues[e.value]=true
                        elseif e.field=="baseIncomePerSecond" then sp.baseIncomeValues[tostring(e.value)]=true
                        elseif e.field=="incomePerSecond" then
                            sp.observedIncomeMin=math.min(sp.observedIncomeMin or e.value,e.value)
                            sp.observedIncomeMax=math.max(sp.observedIncomeMax or e.value,e.value)
                        end
                    end
                    local counts={species=0,rarityCandidates=0,rarityConflicts=0,baseIncomeCandidates=0,baseIncomeConflicts=0,observedIncomeSpecies=0}
                    result.species={}
                    for _,sp in pairs(by) do
                        local nr,nb=0,0
                        for _ in pairs(sp.rarityValues) do nr=nr+1 end
                        for _ in pairs(sp.baseIncomeValues) do nb=nb+1 end
                        counts.species=counts.species+1
                        if nr>0 then counts.rarityCandidates=counts.rarityCandidates+1 end
                        if nr>1 then counts.rarityConflicts=counts.rarityConflicts+1 end
                        if nb>0 then counts.baseIncomeCandidates=counts.baseIncomeCandidates+1 end
                        if nb>1 then counts.baseIncomeConflicts=counts.baseIncomeConflicts+1 end
                        if sp.observedIncomeMin~=nil then counts.observedIncomeSpecies=counts.observedIncomeSpecies+1 end
                        sp.rarityConflict=nr>1
                        sp.baseIncomeConflict=nb>1
                        result.species[#result.species+1]=sp
                    end
                    table.sort(result.species,function(a,b) return a.species<b.species end)
                    for _,entry in ipairs({{replica,"replicatedRaritySpecies"},{estimates,"estimatedRaritySpecies"},{cardIncome,"cardIncomeCandidates"},{importedIncome,"importedIncomeSpecies"}}) do
                        local n=0; for _ in pairs(entry[1]) do n=n+1 end; counts[entry[2]]=n
                    end
                    result.coverage=counts
                    result.partial=result.omitted>0
                    return counts.species.." especies; "..counts.rarityConflicts.." conflitos"
                end)
                phase(13,"Validacao intermediaria",function()
                    local json=HS:JSONEncode(result)
                    local decoded=HS:JSONDecode(json)
                    if decoded.schema~=result.schema or #decoded.evidence~=#result.evidence then error("Integridade JSON") end
                    return #json.." bytes antes das analises adicionais"
                end)
                local function screen(name,terms)
                    local indices={}
                    for i,row in ipairs(labels) do
                        yieldBudget()
                        for _,term in ipairs(terms) do
                            if row.normalPath:find(term,1,true) or row.normalText:find(term,1,true) then indices[#indices+1]=i; break end
                        end
                    end
                    result.screens[name]=indices
                    return #indices.." rotulos candidatos"
                end
                phase(14,"Indice de especies",function() return screen("index",{"fishindex","index","indice","catalog","bestiary","bestiario","collection"}) end)
                phase(15,"Evolucao",function() return screen("growth",{"growth","evolution","evolucao","crescimento","stage","maturity"}) end)
                phase(16,"Alimentacao",function() return screen("feeding",{"feed","feeding","food","aliment","comida","fome"}) end)
                phase(17,"Inventario",function() return screen("inventory",{"inventory","inventario","bag","bolsa","backpack"}) end)
                phase(18,"Aquario",function() return screen("aquarium",{"aquarium","aquario","fishpen","fishpond","penboard","tank","income","renda"}) end)
                phase(19,"Melhores peixes",function() return screen("best",{"equipbest","equipar","melhores","bestfish","baseincome","baserate","rendabase"}) end)
                phase(20,"Notificacoes de captura",function() return screen("catch",{"caught","capture","captura","pesquei","catch","fishobtained"}) end)
                phase(21,"Anuncios publicos",function() return screen("announcements",{"announcement","anuncio","broadcast","servermessage"}) end)
                phase(22,"Recordes",function() return screen("records",{"record","recorde","personalbest","heaviest","maiorpeso"}) end)
                phase(23,"Mutacoes",function() return screen("mutations",{"mutation","mutacao","variant","variante","multiplier","multiplicador"}) end)
                phase(24,"Eventos",function() return screen("events",{"event","evento","season","temporada","festival","reward","recompensa"}) end)
                phase(25,"Progressao",function() return screen("progression",{"depth","profund","unlock","desbloque","progress","upgrade"}) end)
                local function external(kind)
                    local count=0
                    for _,src in ipairs(result.publicSources) do if src.kind==kind then count=count+1 end end
                    if count==0 then return "Requer JSON publico fornecido com sourceKind="..kind,"awaiting_input" end
                    return count.." registros fornecidos; nao verificados","imported"
                end
                phase(26,"Wiki publica",function() return external("wiki") end)
                phase(27,"Guias publicos",function() return external("guide") end)
                phase(28,"Videos de gameplay",function() return external("video") end)
                phase(29,"Texto de capturas",function() return external("ocr") end)
                phase(30,"Historico de rotulos",function()
                    local seenRaw={}
                    local function remember(row)
                        if type(row)~="table" or type(row.path)~="string" or type(row.text)~="string" or (not safeLabel(row.text) and not known[speciesKey(row.text)]) then return end
                        local path=anonymizePath(row.path)
                        local stamp=type(row.observedAtMs)=="number" and row.observedAtMs or (type(row.observedAt)=="number" and row.observedAt*1000 or 0)
                        local key=path.."\31"..row.text.."\31"..tostring(stamp).."\31"..tostring(row.sequence or 0)
                        if seenRaw[key] then return end
                        seenRaw[key]=true
                        if #result.rawHistory>=6000 then result.omitted=result.omitted+1; return end
                        result.rawHistory[#result.rawHistory+1]={path=path,text=row.text,name=type(row.name)=="string" and row.name or "",observedAt=math.floor(stamp/1000),observedAtMs=stamp,sequence=row.sequence or 0}
                    end
                    for _,row in ipairs(result.rawLabels) do remember(row) end
                    if prior then
                        local old=prior.rawHistory or prior.rawLabels
                        if type(old)=="table" then
                            for i,row in ipairs(old) do
                                yieldBudget()
                                if i>6000 then result.omitted=result.omitted+1; break end
                                remember(row)
                            end
                        end
                    end
                    return #result.rawHistory.." observacoes temporais acumuladas"
                end)
                phase(31,"Evidencias sem associacao",function()
                    local linked={}
                    for _,card in ipairs(result.cards) do for _,f in ipairs(card.fields) do linked[f.path]=true end end
                    for i,row in ipairs(labels) do
                        yieldBudget()
                        local k,v=parse(row)
                        if k and not linked[row.path] then result.unassociated[#result.unassociated+1]={rawIndex=i,field=k,value=v,association="unknown"} end
                    end
                    return #result.unassociated.." campos sem especie verificada"
                end)
                phase(32,"Estatistica descritiva",function()
                    local sourceCounts={}
                    local groups={}
                    for _,e in ipairs(result.evidence) do
                        yieldBudget()
                        sourceCounts[e.source]=(sourceCounts[e.source] or 0)+1
                        if e.field=="incomePerSecond" and type(e.value)=="number" then
                            local key=speciesKey(e.species).."\31"..e.source
                            local g=groups[key] or {species=e.species,source=e.source,n=0,min=e.value,max=e.value}
                            g.n=g.n+1; g.min=math.min(g.min,e.value); g.max=math.max(g.max,e.value); groups[key]=g
                        end
                    end
                    result.statistics={sourceCounts=sourceCounts,incomeRanges={},formulaVerified=false}
                    for _,g in pairs(groups) do result.statistics.incomeRanges[#result.statistics.incomeRanges+1]=g end
                    return #result.statistics.incomeRanges.." intervalos por fonte; nenhuma formula inferida"
                end)
                phase(33,"Auditoria de cobertura",function()
                    local counts={completed=0,no_data=0,awaiting_input=0,imported=0,error=0}
                    for _,p in ipairs(result.phases) do counts[p.status]=(counts[p.status] or 0)+1 end
                    result.methodStatus=counts
                    result.coverage.rawLabels=#result.rawLabels
                    result.coverage.accumulatedRawLabels=#result.rawHistory
                    result.coverage.unassociatedFields=#result.unassociated
                    result.coverage.unassociatedIncome=0
                    for _,item in ipairs(result.unassociated) do if item.field=="incomePerSecond" then result.coverage.unassociatedIncome=result.coverage.unassociatedIncome+1 end end
                    result.performance.totalMs=math.floor((os.clock()-startedAt)*1000)
                    result.partial=result.omitted>0 or #result.errors>0
                    result.catalogComplete=false
                    result.observations={captureAt=result.capturedAt,retained=#result.rawLabels,excluded=result.privacy.excludedLabels,previousEvidence=prior and type(prior.evidence)=="table" and #prior.evidence or 0}
                    return "Cobertura medida; catalogo completo nao comprovado"
                end)
                result.methodStatus[result.phases[33].status]=(result.methodStatus[result.phases[33].status] or 0)+1
                result.partial=result.partial or #result.errors>0
                interrupted=nil
                return result
            end
            local function summaryText()
                if not unifiedResult then return "Sem coleta concluida. "..lastOutcome end
                local cov=unifiedResult.coverage
                return string.format("Leituras %d | Etapas %d/33 | Erros %d\nRaridade replicada %d | Estimada %d | Renda candidata %d\nRotulos %d | Omitidos %d | %s",
                    completed,#unifiedResult.phases,#unifiedResult.errors,cov.replicatedRaritySpecies or 0,cov.estimatedRaritySpecies or 0,cov.cardIncomeCandidates or 0,
                    #unifiedResult.rawHistory,unifiedResult.omitted,lastOutcome)
            end
            local function validateReport(data)
                if type(data)~="table" or data.schema~="public_catalog1" then return false,"schema" end
                for _,k in ipairs({"evidence","rawLabels","rawHistory","phases","cards","errors","publicSources","changes","unassociated"}) do
                    if type(data[k])~="table" then return false,k end
                end
                if #data.phases~=33 or type(data.coverage)~="table" then return false,"coverage" end
                for i,p in ipairs(data.phases) do if type(p)~="table" or p.step~=i or type(p.status)~="string" then return false,"phase "..i end end
                for _,e in ipairs(data.evidence) do
                    if type(e)~="table" or type(e.species)~="string" or type(e.source)~="string" or type(e.field)~="string" then return false,"evidence" end
                end
                for _,rows in ipairs({data.rawLabels,data.rawHistory}) do
                    for _,row in ipairs(rows) do if type(row)~="table" or type(row.text)~="string" or type(row.path)~="string" then return false,"raw row" end end
                end
                for _,row in ipairs(data.unassociated) do
                    if type(row.rawIndex)~="number" or not data.rawLabels[row.rawIndex] then return false,"raw reference" end
                end
                return true
            end
            local function getJSON()
                if not unifiedResult then return nil,"Nenhuma coleta concluida." end
                local ok,valid,reason=pcall(validateReport,unifiedResult)
                if not ok or not valid then return nil,"Estrutura invalida: "..tostring(reason or valid) end
                local encoded,json=pcall(function() return HS:JSONEncode(unifiedResult) end)
                if not encoded then return nil,"Erro JSON: "..tostring(json) end
                local verified,decoded=pcall(function() return HS:JSONDecode(json) end)
                if not verified then return nil,"Falha de leitura JSON" end
                local checked,good,why=pcall(validateReport,decoded)
                if not checked or not good then return nil,"JSON invalido: "..tostring(why or good) end
                for _,k in ipairs({"evidence","rawLabels","rawHistory","phases","cards","errors","publicSources","changes","unassociated"}) do
                    if #decoded[k]~=#unifiedResult[k] then return nil,"Contagem diferente: "..k end
                end
                return json
            end
            local function showReportPage()
                pageInfo.Text=string.format("Catalogo | Pagina %d/%d",reportPage,#reportPages)
                pageText.Text=reportPages[reportPage] or ""
            end
            local function preparePages(json)
                reportPages={}
                reportPage=1
                local first=1
                while first<=#json do
                    local last=math.min(#json,first+3999)
                    while last<#json and json:byte(last+1)>=128 and json:byte(last+1)<192 do last=last-1 end
                    reportPages[#reportPages+1]=json:sub(first,last)
                    first=last+1
                end
                showReportPage()
            end
            local function persist(json)
                if not fileWriter then return "Cache indisponivel" end
                if #json>cacheLimit then return "Cache acima de 8 MB; preserve o arquivo exportado" end
                local wrote,err=pcall(fileWriter,cacheName,json)
                if not wrote then return "Cache falhou: "..tostring(err) end
                if fileReader then
                    local got,content=pcall(fileReader,cacheName)
                    if got and content==json then return "Cache verificado" end
                    return "Cache nao verificado"
                end
                return "Cache gravacao solicitada"
            end
            local function exportUnified(mode)
                local json,err=getJSON()
                if not json then report.Text=err; return end
                if mode=="preview" then
                    preparePages(json)
                    report.Text=summaryText().."\n"..#json.." bytes | "..#reportPages.." paginas"
                elseif mode=="save" then
                    report.Text=summaryText().."\n"..saveExact(json).."\n"..persist(json)
                else
                    local status=copyExact(json)
                    report.Text=summaryText().."\n"..#json.." bytes | "..status.."\n"..persist(json)
                    if not clipboardReader or not copyFunction or not status:find("^Clipboard verificado:") then preparePages(json) end
                end
            end
            connect(copyPage.Activated,function()
                if #reportPages==0 then report.Text="Gere as paginas primeiro."; return end
                report.Text="Pagina "..reportPage.."/"..#reportPages.."\n"..copyExact(reportPages[reportPage])
            end)
            connect(selfTest.Activated,function()
                local tests={
                    {"income",function() local k,v=incomeParts("$8.4B/s"); return k=="incomePerSecond" and v==8400000000 end},
                    {"base",function() local k,v=incomeParts("Renda base: $2.5M/s"); return k=="baseIncomePerSecond" and v==2500000 end},
                    {"ambiguous",function() local k=incomeParts("$1,234/s"); return k=="incomeText" end},
                    {"rarity",function() return safeLabel("RARIDADE: MÍTICO") end},
                    {"privacy",function() return not safeLabel("contact@example.invalid") and anonymizePath("Players.Sample.PlayerGui.Test.Rate")=="PlayerGui.Test.Rate" end},
                    {"JSON",function() local fixture={name="Sample",value=42}; local back=HS:JSONDecode(HS:JSONEncode(fixture)); return back.name==fixture.name and back.value==fixture.value end}
                }
                local passed,failed=0,{}
                for _,test in ipairs(tests) do local ok,value=pcall(test[2]); if ok and value==true then passed=passed+1 else failed[#failed+1]=test[1] end end
                report.Text=string.format("Testes locais: %d/%d\nFalhas: %s",passed,#tests,table.concat(failed,", "))
            end)
            connect(validateButton.Activated,function()
                local json,err=getJSON()
                report.Text=json and ("Estrutura e contagens validadas: "..#json.." bytes") or err
            end)
            connect(copyDiag.Activated,function()
                local p=interrupted
                local data={version="0.49",schema="catalog_diagnostic1",completed=completed,running=running,collecting=unifiedBusy,outcome=lastOutcome,
                    coverage=unifiedResult and unifiedResult.coverage,phases=unifiedResult and unifiedResult.phases,errors=unifiedResult and unifiedResult.errors,
                    performance=unifiedResult and unifiedResult.performance,partialAttempt=p and {phases=p.phases,errors=p.errors,retained=#p.rawLabels},fpsEstimate=fps}
                local ok,json=pcall(function() return HS:JSONEncode(data) end)
                report.Text=ok and copyExact(json) or ("Erro JSON: "..tostring(json))
            end)
            connect(again.Activated,function() exportUnified("copy") end)
            connect(saveAll.Activated,function() exportUnified("save") end)
            connect(preview.Activated,function() exportUnified("preview") end)
            connect(previousPage.Activated,function()
                if reportPage>1 then reportPage=reportPage-1; showReportPage() end
            end)
            connect(followingPage.Activated,function()
                if reportPage<#reportPages then reportPage=reportPage+1; showReportPage() end
            end)
            connect(button.Activated,function()
                if running then
                    running=false
                    lastOutcome="stopped"
                    generation=generation+1
                    button.Text="COLETA 33 ETAPAS: OFF"
                    paint(button,false)
                    report.Text="Coleta desligada. Ultimo relatorio preservado.\n"..summaryText()
                    return
                end
                if unifiedBusy or collecting or catalogRunning or eventBusy or centralActive() then report.Text="Outra leitura ou minigame ativo."; return end
                running=true
                generation=generation+1
                local token=generation
                button.Text="COLETA 33 ETAPAS: ON"
                paint(button,true)
                task.spawn(function()
                    while alive and running and generation==token do
                        if not unifiedBusy and not collecting and not catalogRunning and not eventBusy and not centralActive() then
                            unifiedBusy=true
                            local ok,data=pcall(collectUnified,token)
                            unifiedBusy=false
                            if not alive or not running or generation~=token then break end
                            if ok then
                                unifiedResult=data
                                lastOutcome=data.partial and "partial" or "completed"
                                completed=completed+1
                                report.Text=summaryText().."\nProxima leitura em 30s. Exporte quando quiser."
                            else
                                lastOutcome="interrupted"
                                report.Text="Leitura interrompida; ultimo relatorio preservado.\n"..tostring(data)
                            end
                            for _=1,interval*2 do
                                if not alive or not running or generation~=token then break end
                                task.wait(0.5)
                            end
                        else
                            task.wait(1)
                        end
                    end
                end)
            end)
        end
        setupUnified()
        local footer=make("TextLabel",auditPanel,{Position=UDim2.new(0,8,1,-28),Size=UDim2.new(1,-16,0,22),BackgroundTransparency=1,TextColor3=palette.muted,TextSize=11,Font=Enum.Font.Gotham,Text="FPS: -- | Peixes: --",ZIndex=13})
        local top=make("TextLabel",auditPanel,{Position=UDim2.fromOffset(8,6),Size=UDim2.new(1,-16,0,25),BackgroundTransparency=1,TextColor3=palette.accent,TextSize=15,Font=Enum.Font.GothamBold,Text="HARPOON MOBILE / ZYON 0.49",ZIndex=13})
        local tabs=make("Frame",auditPanel,{Position=UDim2.fromOffset(8,36),Size=UDim2.new(1,-16,0,64),BackgroundTransparency=1,ZIndex=13})
        make("UIGridLayout",tabs,{CellSize=UDim2.new(1/3,-4,0,30),CellPadding=UDim2.fromOffset(4,4),SortOrder=Enum.SortOrder.LayoutOrder})
        auditScroll.Position=UDim2.fromOffset(8,106)
        auditScroll.Size=UDim2.new(1,-16,1,-140)
        auditPanel.Size=UDim2.fromScale(0.94,0.94)
        local groups={}
        local tabButtons={}
        local names={"Principal","Filtros","Eventos","Experimentos","Sistema","Fechar"}
        local function group(o)
            if o==closeAudit then return "Fechar" end
            if o==quick then return "Principal" end
            if o==eventTitle or o==eventScan or o==eventInfo or o==eventCopy then return "Eventos" end
            if o==experiments or o==experimentInfo then return "Experimentos" end
            if o.LayoutOrder<filtersHeading.LayoutOrder then return "Principal" end
            if o.LayoutOrder<diagHeading.LayoutOrder then return "Filtros" end
            return "Sistema"
        end
        for _,o in ipairs(auditScroll:GetChildren()) do
            if o:IsA("GuiObject") then groups[o]=group(o) end
        end
        local function selectTab(name)
            if name=="Fechar" then closeSettings(); return end
            for o,g in pairs(groups) do o.Visible=g==name end
            for n,b in pairs(tabButtons) do paint(b,n==name) end
            auditScroll.CanvasPosition=Vector2.zero
        end
        for i,name in ipairs(names) do
            local b=make("TextButton",tabs,{LayoutOrder=i,Text=name,TextSize=11,TextColor3=palette.text,BackgroundColor3=palette.surface,BorderSizePixel=0,Font=Enum.Font.GothamBold,ZIndex=14})
            make("UICorner",b,{CornerRadius=UDim.new(0,6)})
            tabButtons[name]=b
            connect(b.Activated,function() selectTab(name) end)
        end
        quick.LayoutOrder=0
        selectTab("Principal")
        local frames,elapsed=0,0
        connect(RunService.Heartbeat,function(dt)
            frames=frames+1
            elapsed=elapsed+dt
            if elapsed>=1 then
                fps=math.floor(frames/elapsed+0.5)
                frames,elapsed=0,0
                if auditPanel.Visible then
                    local n=0
                    for _ in pairs(models) do n=n+1 end
                    footer.Text=string.format("FPS ~%d | Modelos %d | %s",fps,n,lightMode and "LEVE" or "DETALHADO")
                end
            end
        end)
    end
    task.spawn(function()
        local last=-math.huge
        while alive and gui.Parent do
            local now=os.clock()
            if not collecting and not catalogRunning and not unifiedBusy and (requested or (automatic and now-last>=15)) and now-last>=1 then
                if not busy and not valid(cache) and now-reelLockSince>=0.25 and not (enabled and exclusiveReel and centralActive()) then
                    collecting=true
                    last=now
                    local ok,result,why=pcall(collect)
                    collecting=false
                    if not alive then break end
                    if ok and result then
                        requested=false
                        latest=result
                        sampleCount=sampleCount+1
                        local cov=result.coverage
                        history[#history+1]={t=result.finished,state=result.state,reason=result.reason,position=result.camera.position,
                            coverage=cov,selected=result.selected,sentShots=result.sentShots,reelInputs=result.reelInputs,
                            controlEvidence=result.controlEvidence}
                        if #history>120 then table.remove(history,1) end
                        summary.Text=string.format("Leituras %d | Peixes %d | Raridade %d | Renda %d\nHUD %d rotulos | Estado: %s",sampleCount,cov.weight,cov.rarity,cov.income,#result.hud,result.state)
                    else
                        lastError=ok and why or tostring(result)
                        summary.Text="Coleta: "..tostring(lastError)
                    end
                end
            end
            task.wait(0.5)
        end
    end)
end
local diagnosticsOK,diagnosticsError=pcall(initializeDiagnostics)
if not diagnosticsOK then
    warn("HM diagnostics initialization: "..tostring(diagnosticsError))
end
print("HarpoonMobile v0.49 | relatorios temporais e validacao de dados publicos")

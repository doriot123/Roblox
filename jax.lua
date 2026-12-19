local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local StarterGui = game:GetService("StarterGui")
local StarterPlayer = game:GetService("StarterPlayer")
local SoundService = game:GetService("SoundService")
local Teams = game:GetService("Teams")
local Chat = game:GetService("Chat")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

math.randomseed(os.clock() * 1000000 % 1000000007 + 7919)

local Targets = {
  Farm = {},
}

local ACCENT = Color3.fromRGB(124, 92, 255)
local BG = Color3.fromRGB(15, 17, 23)
local BG2 = Color3.fromRGB(22, 25, 34)
local BG3 = Color3.fromRGB(31, 36, 48)
local TEXT = Color3.fromRGB(232, 234, 240)
local MUTED = Color3.fromRGB(138, 145, 160)
local DANGER = Color3.fromRGB(255, 92, 92)
local OKC = Color3.fromRGB(64, 214, 140)
local WHITE = Color3.fromRGB(255, 255, 255)
local FONT = Enum.Font.GothamMedium
local BOLD = Enum.Font.GothamBold
local BLACK = Enum.Font.GothamBlack
local MONO = Enum.Font.Code
local SW_OFF = Color3.fromRGB(55, 62, 80)

local function corner(inst, radius)
  local c = Instance.new("UICorner")
  c.CornerRadius = (radius == nil) and UDim.new(0, 8) or radius
  c.Parent = inst
  return c
end

if type(getgenv) == "function" then
  local ok, env = pcall(getgenv)
  if ok and env and type(env.JAX_GUI) == "table" and type(env.JAX_GUI.unload) == "function" then
    pcall(env.JAX_GUI.unload)
  end
end

local alive = true
local cleanups = {}
local function onUnload(fn)
  cleanups[#cleanups + 1] = fn
end

local scr

local function unload()
  if not alive then return end
  alive = false
  for i = #cleanups, 1, -1 do
    pcall(cleanups[i])
  end
  cleanups = {}
  if scr then
    pcall(function() scr:Destroy() end)
    scr = nil
  end
  if type(getgenv) == "function" then
    local ok, env = pcall(getgenv)
    if ok and env then env.JAX_GUI = nil end
  end
  print("[JAX] unloaded")
end

local function resolveParent()
  if type(gethui) == "function" then
    local ok, res = pcall(gethui)
    if ok and res then return res end
  end
  local ok, cg = pcall(function() return game:GetService("CoreGui") end)
  if ok and cg then return cg end
  return LocalPlayer:WaitForChild("PlayerGui")
end

local parent = resolveParent()

local function destroyOld(name)
  local roots = {parent}
  local ok2, cg = pcall(function() return game:GetService("CoreGui") end)
  if ok2 and cg then roots[#roots + 1] = cg end
  local pg = LocalPlayer:FindFirstChild("PlayerGui")
  if pg then roots[#roots + 1] = pg end
  for _, root in ipairs(roots) do
    local ok, old = pcall(function() return root:FindFirstChild(name) end)
    if ok and old then pcall(function() old:Destroy() end) end
  end
end

destroyOld("JaxUI")

scr = Instance.new("ScreenGui")
scr.Name = "JaxUI"
scr.ResetOnSpawn = false
scr.IgnoreGuiInset = true
scr.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
scr.DisplayOrder = 999999
local okParent = pcall(function() scr.Parent = parent end)
if not okParent then
  scr.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(620, 430)
main.Position = UDim2.new(0.5, -310, 0.5, -215)
main.BackgroundColor3 = BG
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.Parent = scr
corner(main, UDim.new(0, 12))
local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(42, 47, 64)
mainStroke.Thickness = 1
mainStroke.Parent = main

local titleBar = Instance.new("Frame")
titleBar.Name = "TitleBar"
titleBar.Size = UDim2.new(1, 0, 0, 44)
titleBar.BackgroundTransparency = 1
titleBar.Active = true
titleBar.Parent = main

local brand = Instance.new("TextLabel")
brand.Position = UDim2.fromOffset(16, 0)
brand.Size = UDim2.fromOffset(70, 44)
brand.BackgroundTransparency = 1
brand.Text = "JAX"
brand.Font = BLACK
brand.TextSize = 18
brand.TextColor3 = ACCENT
brand.TextXAlignment = Enum.TextXAlignment.Left
brand.Parent = titleBar

local gameInfo = Instance.new("TextLabel")
gameInfo.AnchorPoint = Vector2.new(1, 0)
gameInfo.Position = UDim2.new(1, -84, 0, 0)
gameInfo.Size = UDim2.fromOffset(300, 44)
gameInfo.BackgroundTransparency = 1
gameInfo.Text = game.Name .. "  •  " .. tostring(game.PlaceId) .. "  •  " .. tostring(#Players:GetPlayers()) .. " players"
gameInfo.Font = FONT
gameInfo.TextSize = 11
gameInfo.TextColor3 = MUTED
gameInfo.TextXAlignment = Enum.TextXAlignment.Right
gameInfo.TextTruncate = Enum.TextTruncate.AtEnd
gameInfo.Parent = titleBar

local reopen = Instance.new("TextButton")
reopen.Name = "Reopen"
reopen.Size = UDim2.fromOffset(58, 34)
reopen.Position = UDim2.fromOffset(18, 60)
reopen.BackgroundColor3 = ACCENT
reopen.BorderSizePixel = 0
reopen.AutoButtonColor = true
reopen.Text = "JAX"
reopen.Font = BLACK
reopen.TextSize = 14
reopen.TextColor3 = WHITE
reopen.Visible = false
reopen.Parent = scr
corner(reopen, UDim.new(1, 0))

local function setMainVisible(v)
  main.Visible = v and true or false
  reopen.Visible = not main.Visible
end

local function windowButton(text, xOffset, hoverColor, callback)
  local b = Instance.new("TextButton")
  b.AnchorPoint = Vector2.new(1, 0.5)
  b.Position = UDim2.new(1, xOffset, 0.5, 0)
  b.Size = UDim2.fromOffset(28, 28)
  b.BackgroundTransparency = 1
  b.Text = text
  b.Font = BOLD
  b.TextSize = 16
  b.TextColor3 = MUTED
  b.AutoButtonColor = false
  b.Parent = titleBar
  b.MouseEnter:Connect(function() b.TextColor3 = hoverColor end)
  b.MouseLeave:Connect(function() b.TextColor3 = MUTED end)
  b.Activated:Connect(callback)
  return b
end

windowButton("-", -50, TEXT, function() setMainVisible(false) end)
windowButton("×", -14, DANGER, function() unload() end)

local dragging = false
local dragStart, dragOrigin
titleBar.InputBegan:Connect(function(input)
  if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
    dragging = true
    dragStart = input.Position
    dragOrigin = main.Position
    input.Changed:Connect(function()
      if input.UserInputState == Enum.UserInputState.End then
        dragging = false
      end
    end)
  end
end)
UIS.InputChanged:Connect(function(input)
  if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
    local delta = input.Position - dragStart
    main.Position = UDim2.new(dragOrigin.X.Scale, dragOrigin.X.Offset + delta.X, dragOrigin.Y.Scale, dragOrigin.Y.Offset + delta.Y)
  end
end)

local pillDrag, pillStart, pillOrigin, pillMoved = false, nil, nil, false
reopen.InputBegan:Connect(function(input)
  if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
    pillDrag = true
    pillMoved = false
    pillStart = input.Position
    pillOrigin = reopen.Position
    input.Changed:Connect(function()
      if input.UserInputState == Enum.UserInputState.End then
        pillDrag = false
      end
    end)
  end
end)
UIS.InputChanged:Connect(function(input)
  if pillDrag and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
    local delta = input.Position - pillStart
    if math.abs(delta.X) > 4 or math.abs(delta.Y) > 4 then
      pillMoved = true
    end
    if pillMoved then
      reopen.Position = UDim2.new(pillOrigin.X.Scale, pillOrigin.X.Offset + delta.X, pillOrigin.Y.Scale, pillOrigin.Y.Offset + delta.Y)
    end
  end
end)
reopen.Activated:Connect(function()
  if not pillMoved then
    setMainVisible(true)
  end
end)

local sidebar = Instance.new("Frame")
sidebar.Position = UDim2.fromOffset(12, 52)
sidebar.Size = UDim2.new(0, 130, 1, -64)
sidebar.BackgroundColor3 = BG2
sidebar.BorderSizePixel = 0
sidebar.Parent = main
corner(sidebar, UDim.new(0, 10))

local sideList = Instance.new("UIListLayout")
sideList.Padding = UDim.new(0, 6)
sideList.SortOrder = Enum.SortOrder.LayoutOrder
sideList.Parent = sidebar

local sidePad = Instance.new("UIPadding")
sidePad.PaddingTop = UDim.new(0, 8)
sidePad.PaddingLeft = UDim.new(0, 8)
sidePad.PaddingRight = UDim.new(0, 8)
sidePad.PaddingBottom = UDim.new(0, 8)
sidePad.Parent = sidebar

local footer = Instance.new("TextLabel")
footer.AnchorPoint = Vector2.new(0.5, 1)
footer.Position = UDim2.new(0.5, 0, 1, -10)
footer.Size = UDim2.new(1, -16, 0, 16)
footer.BackgroundTransparency = 1
footer.Text = "RightCtrl  •  toggle UI"
footer.Font = FONT
footer.TextSize = 10
footer.TextColor3 = MUTED
footer.Parent = sidebar

local content = Instance.new("Frame")
content.Position = UDim2.fromOffset(152, 52)
content.Size = UDim2.new(1, -164, 1, -64)
content.BackgroundColor3 = BG2
content.BorderSizePixel = 0
content.ClipsDescendants = true
content.Parent = main
corner(content, UDim.new(0, 10))

local tabs = {}
local tabOrder = {}

local function createTab(id, titleText, order)
  local btn = Instance.new("TextButton")
  btn.Size = UDim2.new(1, 0, 0, 34)
  btn.BackgroundColor3 = BG3
  btn.BackgroundTransparency = 1
  btn.AutoButtonColor = false
  btn.Text = titleText
  btn.Font = FONT
  btn.TextSize = 13
  btn.TextColor3 = MUTED
  btn.TextXAlignment = Enum.TextXAlignment.Left
  btn.LayoutOrder = order
  btn.Parent = sidebar
  corner(btn, UDim.new(0, 8))
  local pad = Instance.new("UIPadding")
  pad.PaddingLeft = UDim.new(0, 12)
  pad.Parent = btn

  local scroll = Instance.new("ScrollingFrame")
  scroll.Size = UDim2.fromScale(1, 1)
  scroll.Position = UDim2.fromOffset(0, 0)
  scroll.BackgroundTransparency = 1
  scroll.BorderSizePixel = 0
  scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
  scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
  scroll.ScrollBarThickness = 4
  scroll.ScrollBarImageColor3 = ACCENT
  scroll.ScrollBarImageTransparency = 0.35
  scroll.Visible = false
  scroll.Parent = content

  local list = Instance.new("UIListLayout")
  list.Padding = UDim.new(0, 8)
  list.SortOrder = Enum.SortOrder.LayoutOrder
  list.Parent = scroll

  local padS = Instance.new("UIPadding")
  padS.PaddingTop = UDim.new(0, 8)
  padS.PaddingBottom = UDim.new(0, 8)
  padS.PaddingLeft = UDim.new(0, 10)
  padS.PaddingRight = UDim.new(0, 10)
  padS.Parent = scroll

  local tab = {id = id, btn = btn, scroll = scroll, order = 0}
  function tab:push(inst)
    self.order = self.order + 1
    inst.LayoutOrder = self.order
    inst.Parent = self.scroll
    return inst
  end

  tabs[id] = tab
  tabOrder[#tabOrder + 1] = tab
  return tab
end

local mainTab = createTab("main", "Main", 1)
local playerTab = createTab("player", "Player", 2)
local farmTab = createTab("farm", "Farm", 3)
local remoteTab = createTab("remote", "Remote", 4)
local logTab = createTab("log", "Log", 5)

local function selectTab(id)
  local selected = tabs[id]
  if not selected then return end
  for _, t in ipairs(tabOrder) do
    local active = (t == selected)
    t.scroll.Visible = active
    t.btn.BackgroundTransparency = active and 0 or 1
    t.btn.BackgroundColor3 = active and ACCENT or BG3
    t.btn.TextColor3 = active and WHITE or MUTED
  end
end

for _, t in ipairs(tabOrder) do
  t.btn.MouseEnter:Connect(function()
    if not t.scroll.Visible then
      t.btn.BackgroundTransparency = 0
      t.btn.BackgroundColor3 = BG3
      t.btn.TextColor3 = TEXT
    end
  end)
  t.btn.MouseLeave:Connect(function()
    if not t.scroll.Visible then
      t.btn.BackgroundTransparency = 1
      t.btn.TextColor3 = MUTED
    end
  end)
  t.btn.Activated:Connect(function() selectTab(t.id) end)
end

local logScroll, logLabel
local logLines = {}

local function log(msg)
  local line = "[" .. os.date("%H:%M:%S") .. "] " .. tostring(msg)
  print("[JAX] " .. line)
  logLines[#logLines + 1] = line
  if #logLines > 250 then table.remove(logLines, 1) end
  if logLabel then
    logLabel.Text = table.concat(logLines, "\n")
    if logScroll then
      task.defer(function()
        if logScroll and logScroll.Parent then
          local maxPos = math.max(0, logScroll.AbsoluteCanvasSize.Y - logScroll.AbsoluteSize.Y)
          logScroll.CanvasPosition = Vector2.new(0, maxPos)
        end
      end)
    end
  end
end

local activePopup

local function closePopup()
  if activePopup then
    pcall(function() activePopup:Destroy() end)
    activePopup = nil
  end
end

local function openPopup(anchor, rawOptions, currentValue, onSelect)
  closePopup()
  local options = {}
  for _, opt in ipairs(rawOptions or {}) do
    if type(opt) == "table" then
      options[#options + 1] = {label = tostring(opt.label ~= nil and opt.label or opt.value), value = opt.value}
    else
      options[#options + 1] = {label = tostring(opt), value = opt}
    end
  end

  local backdrop = Instance.new("TextButton")
  backdrop.Text = ""
  backdrop.BackgroundTransparency = 1
  backdrop.AutoButtonColor = false
  backdrop.Size = UDim2.fromScale(1, 1)
  backdrop.ZIndex = 100
  backdrop.Parent = scr

  local width = math.max(anchor.AbsoluteSize.X, 220)
  local height = math.min(math.max(#options, 1) * 26 + 10, 190)
  local view = scr.AbsoluteSize
  local px = math.clamp(anchor.AbsolutePosition.X, 0, math.max(0, view.X - width))
  local py = anchor.AbsolutePosition.Y + anchor.AbsoluteSize.Y + 4
  if py + height > view.Y then
    py = math.max(0, view.Y - height - 4)
  end

  local frame = Instance.new("Frame")
  frame.Position = UDim2.fromOffset(px, py)
  frame.Size = UDim2.fromOffset(width, height)
  frame.BackgroundColor3 = BG3
  frame.BorderSizePixel = 0
  frame.ZIndex = 101
  frame.ClipsDescendants = true
  frame.Parent = backdrop
  corner(frame, UDim.new(0, 8))
  local st = Instance.new("UIStroke")
  st.Color = Color3.fromRGB(62, 70, 92)
  st.Thickness = 1
  st.Parent = frame

  local sf = Instance.new("ScrollingFrame")
  sf.Size = UDim2.fromScale(1, 1)
  sf.BackgroundTransparency = 1
  sf.BorderSizePixel = 0
  sf.CanvasSize = UDim2.new(0, 0, 0, 0)
  sf.AutomaticCanvasSize = Enum.AutomaticSize.Y
  sf.ScrollBarThickness = 3
  sf.ScrollBarImageColor3 = ACCENT
  sf.ZIndex = 102
  sf.Parent = frame

  local ll = Instance.new("UIListLayout")
  ll.Padding = UDim.new(0, 2)
  ll.SortOrder = Enum.SortOrder.LayoutOrder
  ll.Parent = sf

  local pd = Instance.new("UIPadding")
  pd.PaddingTop = UDim.new(0, 4)
  pd.PaddingBottom = UDim.new(0, 4)
  pd.PaddingLeft = UDim.new(0, 4)
  pd.PaddingRight = UDim.new(0, 4)
  pd.Parent = sf

  for i, opt in ipairs(options) do
    local selected = (currentValue ~= nil and opt.value == currentValue)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 24)
    b.BackgroundColor3 = selected and ACCENT or BG3
    b.BackgroundTransparency = selected and 0 or 1
    b.AutoButtonColor = true
    b.Text = opt.label
    b.Font = FONT
    b.TextSize = 12
    b.TextColor3 = selected and WHITE or TEXT
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.TextTruncate = Enum.TextTruncate.AtEnd
    b.LayoutOrder = i
    b.ZIndex = 102
    corner(b, UDim.new(0, 6))
    b.Parent = sf
    local ip = Instance.new("UIPadding")
    ip.PaddingLeft = UDim.new(0, 8)
    ip.PaddingRight = UDim.new(0, 8)
    ip.Parent = b
    b.Activated:Connect(function()
      closePopup()
      onSelect(opt.value, opt.label)
    end)
  end

  if #options == 0 then
    local empty = Instance.new("TextLabel")
    empty.Size = UDim2.new(1, 0, 0, 24)
    empty.BackgroundTransparency = 1
    empty.Text = "— kosong —"
    empty.Font = FONT
    empty.TextSize = 12
    empty.TextColor3 = MUTED
    empty.ZIndex = 102
    empty.Parent = sf
  end

  backdrop.Activated:Connect(closePopup)
  activePopup = backdrop
end

local function section(tab, text)
  local f = Instance.new("TextLabel")
  f.Size = UDim2.new(1, 0, 0, 20)
  f.BackgroundTransparency = 1
  f.Text = string.upper(text)
  f.Font = BOLD
  f.TextSize = 11
  f.TextColor3 = ACCENT
  f.TextXAlignment = Enum.TextXAlignment.Left
  tab:push(f)
  return f
end

local function heading(tab, text)
  local f = Instance.new("TextLabel")
  f.Size = UDim2.new(1, 0, 0, 26)
  f.BackgroundTransparency = 1
  f.Text = text
  f.Font = BOLD
  f.TextSize = 18
  f.TextColor3 = TEXT
  f.TextXAlignment = Enum.TextXAlignment.Left
  f.TextTruncate = Enum.TextTruncate.AtEnd
  tab:push(f)
  return f
end

local function label(tab, text, muted, mono)
  local f = Instance.new("TextLabel")
  f.Size = UDim2.new(1, 0, 0, 0)
  f.AutomaticSize = Enum.AutomaticSize.Y
  f.BackgroundTransparency = 1
  f.Text = text
  f.Font = mono and MONO or FONT
  f.TextSize = 12
  f.TextColor3 = muted and MUTED or TEXT
  f.TextXAlignment = Enum.TextXAlignment.Left
  f.TextWrapped = true
  tab:push(f)
  return f
end

local function button(tab, text, callback, accent)
  local b = Instance.new("TextButton")
  b.Size = UDim2.new(1, 0, 0, 32)
  b.BackgroundColor3 = accent and ACCENT or BG3
  b.BorderSizePixel = 0
  b.AutoButtonColor = true
  b.Text = text
  b.Font = FONT
  b.TextSize = 13
  b.TextColor3 = accent and WHITE or TEXT
  corner(b, UDim.new(0, 8))
  b.Activated:Connect(function()
    local ok, err = xpcall(callback, debug.traceback)
    if not ok then log("button '" .. text .. "': " .. tostring(err)) end
  end)
  tab:push(b)
  return b
end

local function toggle(tab, text, default, callback)
  local row = Instance.new("TextButton")
  row.Size = UDim2.new(1, 0, 0, 34)
  row.BackgroundColor3 = BG3
  row.BorderSizePixel = 0
  row.AutoButtonColor = false
  row.Text = ""
  corner(row, UDim.new(0, 8))

  local lbl = Instance.new("TextLabel")
  lbl.Position = UDim2.fromOffset(12, 0)
  lbl.Size = UDim2.new(1, -68, 1, 0)
  lbl.BackgroundTransparency = 1
  lbl.Text = text
  lbl.Font = FONT
  lbl.TextSize = 13
  lbl.TextColor3 = TEXT
  lbl.TextXAlignment = Enum.TextXAlignment.Left
  lbl.TextTruncate = Enum.TextTruncate.AtEnd
  lbl.Parent = row

  local sw = Instance.new("Frame")
  sw.AnchorPoint = Vector2.new(1, 0.5)
  sw.Position = UDim2.new(1, -12, 0.5, 0)
  sw.Size = UDim2.fromOffset(36, 20)
  sw.BackgroundColor3 = default and ACCENT or SW_OFF
  sw.BorderSizePixel = 0
  corner(sw, UDim.new(1, 0))
  sw.Parent = row

  local knob = Instance.new("Frame")
  knob.AnchorPoint = Vector2.new(0, 0.5)
  knob.Position = default and UDim2.new(1, -30, 0.5, 0) or UDim2.new(1, -46, 0.5, 0)
  knob.Size = UDim2.fromOffset(16, 16)
  knob.BackgroundColor3 = WHITE
  knob.BorderSizePixel = 0
  corner(knob, UDim.new(1, 0))
  knob.Parent = row

  local state = default and true or false
  local api = {}
  local tweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

  local function render(animate)
    local targetPos = state and UDim2.new(1, -30, 0.5, 0) or UDim2.new(1, -46, 0.5, 0)
    local targetColor = state and ACCENT or SW_OFF
    if animate then
      TweenService:Create(knob, tweenInfo, {Position = targetPos}):Play()
      TweenService:Create(sw, tweenInfo, {BackgroundColor3 = targetColor}):Play()
    else
      knob.Position = targetPos
      sw.BackgroundColor3 = targetColor
    end
  end

  local function apply(v)
    state = v and true or false
    render(true)
    if callback then
      local ok, err = pcall(callback, state)
      if not ok then log("toggle '" .. text .. "': " .. tostring(err)) end
    end
  end

  api.get = function() return state end
  api.set = function(v)
    v = v and true or false
    if v ~= state then apply(v) end
  end

  row.Activated:Connect(function() api.set(not state) end)
  onUnload(function()
    if state then api.set(false) end
  end)
  tab:push(row)
  return api
end

local function slider(tab, text, min, max, default, step, callback)
  local row = Instance.new("Frame")
  row.Size = UDim2.new(1, 0, 0, 46)
  row.BackgroundColor3 = BG3
  row.BorderSizePixel = 0
  corner(row, UDim.new(0, 8))

  local lbl = Instance.new("TextLabel")
  lbl.Position = UDim2.fromOffset(12, 5)
  lbl.Size = UDim2.new(1, -80, 0, 18)
  lbl.BackgroundTransparency = 1
  lbl.Text = text
  lbl.Font = FONT
  lbl.TextSize = 12
  lbl.TextColor3 = TEXT
  lbl.TextXAlignment = Enum.TextXAlignment.Left
  lbl.Parent = row

  local val = Instance.new("TextLabel")
  val.AnchorPoint = Vector2.new(1, 0)
  val.Position = UDim2.new(1, -12, 0, 5)
  val.Size = UDim2.fromOffset(60, 18)
  val.BackgroundTransparency = 1
  val.Text = tostring(default)
  val.Font = MONO
  val.TextSize = 12
  val.TextColor3 = ACCENT
  val.TextXAlignment = Enum.TextXAlignment.Right
  val.Parent = row

  local bar = Instance.new("Frame")
  bar.Position = UDim2.new(0, 12, 0, 30)
  bar.Size = UDim2.new(1, -24, 0, 5)
  bar.BackgroundColor3 = BG
  bar.BorderSizePixel = 0
  corner(bar, UDim.new(1, 0))
  bar.Parent = row

  local fill = Instance.new("Frame")
  fill.Size = UDim2.new(0, 0, 1, 0)
  fill.BackgroundColor3 = ACCENT
  fill.BorderSizePixel = 0
  corner(fill, UDim.new(1, 0))
  fill.Parent = bar

  local knob = Instance.new("Frame")
  knob.AnchorPoint = Vector2.new(0.5, 0.5)
  knob.Size = UDim2.fromOffset(14, 14)
  knob.BackgroundColor3 = WHITE
  knob.BorderSizePixel = 0
  corner(knob, UDim.new(1, 0))
  knob.Parent = bar

  local hit = Instance.new("TextButton")
  hit.Text = ""
  hit.BackgroundTransparency = 1
  hit.AutoButtonColor = false
  hit.Position = UDim2.new(0, 0, 0, 20)
  hit.Size = UDim2.new(1, 0, 0, 26)
  hit.Parent = row

  local value = default
  local function paint()
    local frac = (max > min) and ((value - min) / (max - min)) or 0
    frac = math.clamp(frac, 0, 1)
    fill.Size = UDim2.new(frac, 0, 1, 0)
    knob.Position = UDim2.new(frac, 0, 0.5, 0)
    if step >= 1 then
      val.Text = tostring(math.floor(value + 0.5))
    else
      val.Text = string.format("%.2f", value)
    end
  end

  local function setFromX(x)
    local frac = math.clamp((x - bar.AbsolutePosition.X) / math.max(1, bar.AbsoluteSize.X), 0, 1)
    local raw = min + frac * (max - min)
    local snapped = min + math.floor((raw - min) / step + 0.5) * step
    snapped = math.clamp(snapped, min, max)
    snapped = math.floor(snapped * 1000 + 0.5) / 1000
    if snapped ~= value then
      value = snapped
      paint()
      if callback then
        local ok, err = pcall(callback, value)
        if not ok then log("slider '" .. text .. "': " .. tostring(err)) end
      end
    end
  end

  local sDragging = false
  hit.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
      sDragging = true
      setFromX(input.Position.X)
    end
  end)
  UIS.InputChanged:Connect(function(input)
    if sDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
      setFromX(input.Position.X)
    end
  end)
  UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
      sDragging = false
    end
  end)

  paint()
  tab:push(row)
  return row
end

local function input(tab, text, placeholder, default, callback)
  local row = Instance.new("Frame")
  row.Size = UDim2.new(1, 0, 0, 36)
  row.BackgroundColor3 = BG3
  row.BorderSizePixel = 0
  corner(row, UDim.new(0, 8))

  local lbl = Instance.new("TextLabel")
  lbl.Position = UDim2.fromOffset(12, 0)
  lbl.Size = UDim2.new(0, 104, 1, 0)
  lbl.BackgroundTransparency = 1
  lbl.Text = text
  lbl.Font = FONT
  lbl.TextSize = 13
  lbl.TextColor3 = TEXT
  lbl.TextXAlignment = Enum.TextXAlignment.Left
  lbl.TextTruncate = Enum.TextTruncate.AtEnd
  lbl.Parent = row

  local box = Instance.new("TextBox")
  box.Position = UDim2.new(0, 118, 0, 6)
  box.Size = UDim2.new(1, -130, 0, 24)
  box.BackgroundColor3 = BG
  box.BorderSizePixel = 0
  box.Font = MONO
  box.TextSize = 12
  box.TextColor3 = TEXT
  box.PlaceholderText = placeholder or ""
  box.PlaceholderColor3 = MUTED
  box.Text = default or ""
  box.ClearTextOnFocus = false
  box.TextXAlignment = Enum.TextXAlignment.Left
  box.ClipsDescendants = true
  corner(box, UDim.new(0, 6))
  local pad = Instance.new("UIPadding")
  pad.PaddingLeft = UDim.new(0, 6)
  pad.PaddingRight = UDim.new(0, 6)
  pad.Parent = box
  box.Parent = row
  box.FocusLost:Connect(function()
    if callback then
      local ok, err = pcall(callback, box.Text)
      if not ok then log("input '" .. text .. "': " .. tostring(err)) end
    end
  end)
  tab:push(row)
  return box
end

local function dropdown(tab, text, optionsFn, defaultLabel, callback)
  local row = Instance.new("TextButton")
  row.Size = UDim2.new(1, 0, 0, 34)
  row.BackgroundColor3 = BG3
  row.BorderSizePixel = 0
  row.AutoButtonColor = false
  row.Text = ""
  corner(row, UDim.new(0, 8))

  local lbl = Instance.new("TextLabel")
  lbl.Position = UDim2.fromOffset(12, 0)
  lbl.Size = UDim2.new(0, 104, 1, 0)
  lbl.BackgroundTransparency = 1
  lbl.Text = text
  lbl.Font = FONT
  lbl.TextSize = 13
  lbl.TextColor3 = TEXT
  lbl.TextXAlignment = Enum.TextXAlignment.Left
  lbl.Parent = row

  local val = Instance.new("TextLabel")
  val.AnchorPoint = Vector2.new(1, 0)
  val.Position = UDim2.new(1, -30, 0, 0)
  val.Size = UDim2.new(1, -146, 1, 0)
  val.BackgroundTransparency = 1
  val.Text = defaultLabel or "(none)"
  val.Font = FONT
  val.TextSize = 12
  val.TextColor3 = ACCENT
  val.TextXAlignment = Enum.TextXAlignment.Right
  val.TextTruncate = Enum.TextTruncate.AtEnd
  val.Parent = row

  local arrow = Instance.new("TextLabel")
  arrow.AnchorPoint = Vector2.new(1, 0.5)
  arrow.Position = UDim2.new(1, -10, 0.5, 0)
  arrow.Size = UDim2.fromOffset(16, 16)
  arrow.BackgroundTransparency = 1
  arrow.Text = "v"
  arrow.Font = BOLD
  arrow.TextSize = 11
  arrow.TextColor3 = MUTED
  arrow.Parent = row

  local currentValue = nil

  row.Activated:Connect(function()
    local ok, opts = pcall(function()
      if type(optionsFn) == "function" then return optionsFn() end
      return optionsFn or {}
    end)
    if not ok then
      log("dropdown '" .. text .. "': " .. tostring(opts))
      return
    end
    openPopup(row, opts, currentValue, function(value, labelText)
      currentValue = value
      val.Text = labelText
      if callback then
        local ok2, err = xpcall(function() callback(value, labelText) end, debug.traceback)
        if not ok2 then log("dropdown '" .. text .. "': " .. tostring(err)) end
      end
    end)
  end)

  tab:push(row)
  return {
    get = function() return currentValue end,
    setLabel = function(l) val.Text = l end,
  }
end

local function isRemote(inst)
  if typeof(inst) ~= "Instance" then return false end
  local ok, yes = pcall(function()
    return inst:IsA("RemoteEvent") or inst:IsA("RemoteFunction") or inst:IsA("UnreliableRemoteEvent")
  end)
  return ok and yes
end

local function collectRemotes()
  local out, seen = {}, {}
  local function walk(root)
    if not root then return end
    local ok, desc = pcall(function() return root:GetDescendants() end)
    if not ok then return end
    for _, d in ipairs(desc) do
      if isRemote(d) and not seen[d] then
        seen[d] = true
        out[#out + 1] = d
      end
    end
  end
  for _, root in ipairs({ReplicatedStorage, Workspace, ReplicatedFirst, Lighting, StarterGui, StarterPlayer, SoundService, Teams, Chat, LocalPlayer}) do
    walk(root)
  end
  if type(getnilinstances) == "function" then
    local ok, list = pcall(getnilinstances)
    if ok and type(list) == "table" then
      for _, d in ipairs(list) do
        if isRemote(d) and not seen[d] then
          seen[d] = true
          out[#out + 1] = d
        end
      end
    end
  end
  return out
end

local remoteCache = {}
local remoteMap = {}

local function refreshRemoteCache()
  remoteCache = collectRemotes()
  remoteMap = {}
  for _, r in ipairs(remoteCache) do
    local ok, path = pcall(function() return r:GetFullName() end)
    if ok and path then remoteMap[path] = r end
  end
  return remoteCache
end

local function resolveRemote(pattern)
  if typeof(pattern) == "Instance" then return pattern end
  if type(pattern) ~= "string" or pattern == "" then return nil end
  if #remoteCache == 0 then refreshRemoteCache() end
  for _, r in ipairs(remoteCache) do
    local ok, path = pcall(function() return r:GetFullName() end)
    if ok and path == pattern then return r end
  end
  local low = pattern:lower()
  for _, r in ipairs(remoteCache) do
    local ok, path = pcall(function() return r:GetFullName() end)
    if ok and path and path:lower():find(low, 1, true) then return r end
  end
  refreshRemoteCache()
  for _, r in ipairs(remoteCache) do
    local ok, path = pcall(function() return r:GetFullName() end)
    if ok and path and (path == pattern or path:lower():find(low, 1, true)) then return r end
  end
  return nil
end

local function fmt(v, depth)
  depth = depth or 0
  local ty = typeof(v)
  if ty == "string" then
    return string.format("%q", v)
  elseif ty == "number" or ty == "boolean" or ty == "nil" then
    return tostring(v)
  elseif ty == "Instance" then
    local ok, n = pcall(function() return v:GetFullName() end)
    return "<" .. (ok and n or "Instance") .. ">"
  elseif ty == "table" then
    if depth >= 2 then return "{...}" end
    local parts, count = {}, 0
    for k, val in pairs(v) do
      count = count + 1
      if count > 12 then
        parts[#parts + 1] = "..."
        break
      end
      if type(k) == "number" then
        parts[#parts + 1] = fmt(val, depth + 1)
      else
        parts[#parts + 1] = tostring(k) .. "=" .. fmt(val, depth + 1)
      end
    end
    return "{" .. table.concat(parts, ", ") .. "}"
  end
  local ok, s = pcall(tostring, v)
  return ok and s or "?"
end

local function parseArgs(text)
  text = tostring(text or "")
  text = text:match("^%s*(.-)%s*$") or ""
  if text == "" then return {} end
  if type(loadstring) ~= "function" then error("loadstring tidak tersedia") end
  local fn, err = loadstring("return " .. text)
  if not fn then error(tostring(err)) end
  local results = table.pack(fn())
  local out = {}
  if results.n == 1 and type(results[1]) == "table" then
    for i, v in ipairs(results[1]) do out[i] = v end
    return out
  end
  for i = 1, results.n do out[i] = results[i] end
  return out
end

local function fireRemoteTimed(inst, args, timeout)
  timeout = timeout or 6
  local done, okCall, res = false, false, nil
  local isFn = false
  pcall(function() isFn = inst:IsA("RemoteFunction") end)
  task.spawn(function()
    local a, b = pcall(function()
      if isFn then
        return inst:InvokeServer(table.unpack(args, 1, #args))
      end
      inst:FireServer(table.unpack(args, 1, #args))
      return nil
    end)
    okCall, res = a, b
    done = true
  end)
  local t0 = os.clock()
  while not done and os.clock() - t0 < timeout do
    task.wait(0.05)
  end
  if not done then return false, "timeout" end
  return okCall, res
end

local function getHum()
  local char = LocalPlayer.Character
  if not char then return nil, nil end
  local hum = char:FindFirstChildOfClass("Humanoid")
  return char, hum
end

local antiAfkConn
local function setAntiAfk(on)
  if on then
    if antiAfkConn then return end
    local okVu, vu = pcall(function() return game:GetService("VirtualUser") end)
    if not okVu or not vu then
      log("Anti-AFK: VirtualUser tidak tersedia")
      return
    end
    local ok, conn = pcall(function()
      return LocalPlayer.Idled:Connect(function()
        pcall(function()
          vu:CaptureController()
          vu:ClickButton2(Vector2.new())
        end)
        log("Anti-AFK: idle terdeteksi, input dikirim")
      end)
    end)
    if ok then
      antiAfkConn = conn
      log("Anti-AFK on")
    else
      log("Anti-AFK gagal: " .. tostring(conn))
    end
  else
    if antiAfkConn then
      pcall(function() antiAfkConn:Disconnect() end)
      antiAfkConn = nil
      log("Anti-AFK off")
    end
  end
end

local fbSaved
local function setFullbright(on)
  if on then
    if not fbSaved then
      fbSaved = {
        Brightness = Lighting.Brightness,
        ClockTime = Lighting.ClockTime,
        Ambient = Lighting.Ambient,
        OutdoorAmbient = Lighting.OutdoorAmbient,
        FogEnd = Lighting.FogEnd,
        FogStart = Lighting.FogStart,
        GlobalShadows = Lighting.GlobalShadows,
      }
    end
    local ok = pcall(function()
      Lighting.Brightness = 3
      Lighting.ClockTime = 14
      Lighting.Ambient = Color3.fromRGB(255, 255, 255)
      Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
      Lighting.FogEnd = 1e6
      Lighting.FogStart = 0
      Lighting.GlobalShadows = false
    end)
    log(ok and "Fullbright on" or "Fullbright gagal (Lighting terkunci?)")
  else
    if fbSaved then
      local saved = fbSaved
      fbSaved = nil
      pcall(function()
        Lighting.Brightness = saved.Brightness
        Lighting.ClockTime = saved.ClockTime
        Lighting.Ambient = saved.Ambient
        Lighting.OutdoorAmbient = saved.OutdoorAmbient
        Lighting.FogEnd = saved.FogEnd
        Lighting.FogStart = saved.FogStart
        Lighting.GlobalShadows = saved.GlobalShadows
      end)
      log("Fullbright off")
    end
  end
end

local speedValue = 16
local speedTouched = false
local jumpValue = 50
local jumpTouched = false

task.spawn(function()
  while alive do
    task.wait(0.5)
    pcall(function()
      local _, hum = getHum()
      if not hum then return end
      if speedTouched and hum.WalkSpeed ~= speedValue then
        hum.WalkSpeed = speedValue
      end
      if jumpTouched then
        if hum.UseJumpPower ~= true then hum.UseJumpPower = true end
        if hum.JumpPower ~= jumpValue then hum.JumpPower = jumpValue end
      end
    end)
  end
end)

local noclipOn = false
local noclipSaved = {}

local function setNoclip(on)
  noclipOn = on and true or false
  if noclipOn then
    log("Noclip on")
    task.spawn(function()
      while alive and noclipOn do
        pcall(function()
          local char = LocalPlayer.Character
          if not char then return end
          for _, d in ipairs(char:GetDescendants()) do
            if d:IsA("BasePart") and d.CanCollide then
              noclipSaved[d] = true
              d.CanCollide = false
            end
          end
        end)
        task.wait(0.15)
      end
      pcall(function()
        for part in pairs(noclipSaved) do
          if typeof(part) == "Instance" and part.Parent then
            part.CanCollide = true
          end
        end
      end)
      table.clear(noclipSaved)
    end)
  else
    log("Noclip off")
  end
end

local infJump = false
UIS.JumpRequest:Connect(function()
  if not infJump or not alive then return end
  pcall(function()
    local _, hum = getHum()
    if hum and hum.Health > 0 then
      hum.Jump = true
      hum:ChangeState(Enum.HumanoidStateType.Jumping)
    end
  end)
end)

local espOn = false
local espEntries = {}
local espConns = {}

local function removeEsp(player)
  local e = espEntries[player]
  if not e then return end
  espEntries[player] = nil
  pcall(function() if e.hl then e.hl:Destroy() end end)
  pcall(function() if e.bb then e.bb:Destroy() end end)
end

local function addEsp(player)
  if not espOn or player == LocalPlayer then return end
  local char = player.Character
  if not char then return end
  local hrp = char:FindFirstChild("HumanoidRootPart")
  if not hrp then return end
  removeEsp(player)
  local entry = {}
  local ok = pcall(function()
    local hl = Instance.new("Highlight")
    hl.Name = "JaxESP"
    hl.Adornee = char
    hl.FillColor = Color3.fromRGB(0, 255, 128)
    hl.FillTransparency = 0.65
    hl.OutlineColor = WHITE
    hl.OutlineSize = 1
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Parent = char
    entry.hl = hl

    local bb = Instance.new("BillboardGui")
    bb.Name = "JaxESPTag"
    bb.Adornee = hrp
    bb.AlwaysOnTop = true
    bb.Size = UDim2.fromOffset(180, 24)
    bb.StudsOffset = Vector3.new(0, 3, 0)
    bb.Parent = hrp
    entry.bb = bb

    local tl = Instance.new("TextLabel")
    tl.Size = UDim2.fromScale(1, 1)
    tl.BackgroundTransparency = 1
    tl.Font = BOLD
    tl.TextSize = 13
    tl.TextColor3 = Color3.fromRGB(0, 255, 128)
    tl.TextStrokeTransparency = 0.15
    tl.Text = player.Name
    tl.Parent = bb
    entry.tl = tl
  end)
  if ok then
    espEntries[player] = entry
  else
    removeEsp(player)
  end
end

local function bindEspPlayer(player)
  if not espOn or player == LocalPlayer then return end
  addEsp(player)
  local conn = player.CharacterAdded:Connect(function()
    if not espOn then return end
    task.wait(0.5)
    if alive and espOn then addEsp(player) end
  end)
  espConns[#espConns + 1] = conn
end

local function clearEsp()
  for _, conn in ipairs(espConns) do
    pcall(function() conn:Disconnect() end)
  end
  espConns = {}
  for player in pairs(espEntries) do
    removeEsp(player)
  end
  espEntries = {}
end

local function setEsp(on)
  espOn = on and true or false
  if espOn then
    for _, p in ipairs(Players:GetPlayers()) do bindEspPlayer(p) end
    espConns[#espConns + 1] = Players.PlayerAdded:Connect(function(p)
      if espOn then bindEspPlayer(p) end
    end)
    espConns[#espConns + 1] = Players.PlayerRemoving:Connect(function(p)
      removeEsp(p)
    end)
    log("ESP on (" .. tostring(#Players:GetPlayers() - 1) .. " target)")
  else
    clearEsp()
    log("ESP off")
  end
end

task.spawn(function()
  while alive do
    task.wait(0.3)
    if espOn then
      pcall(function()
        local myChar = LocalPlayer.Character
        local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
        for player, e in pairs(espEntries) do
          if player.Parent == nil then
            removeEsp(player)
          elseif e.tl then
            local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
            if root and myRoot then
              e.tl.Text = string.format("%s  [%dm]", player.Name, math.floor((myRoot.Position - root.Position).Magnitude + 0.5))
            else
              e.tl.Text = player.Name
            end
          end
        end
      end)
    end
  end
end)

local function makeFarmRunner(def, isActive)
  local ctx = {
    fire = function(inst, args) return fireRemoteTimed(inst, args, 8) end,
    resolve = resolveRemote,
    log = log,
    fmt = fmt,
    sleep = function(lo, hi)
      lo = tonumber(lo) or 1
      hi = tonumber(hi) or lo
      if hi < lo then hi = lo end
      task.wait(lo + math.random() * (hi - lo))
    end,
  }
  if def.loop then
    return function()
      def.loop(isActive, ctx)
    end
  end
  return function()
    while alive and isActive() do
      local inst = resolveRemote(def.remote)
      if not inst then
        log(def.name .. ": remote tidak ditemukan (" .. tostring(def.remote) .. ")")
        task.wait(2)
      else
        local okA, args = pcall(function()
          if type(def.args) == "function" then return def.args(ctx) end
          return def.args or {}
        end)
        if not okA then
          log(def.name .. " args error: " .. tostring(args))
        else
          local okF, res = fireRemoteTimed(inst, args, 10)
          if def.logEach then
            log(def.name .. ": " .. (okF and ("OK " .. fmt(res)) or ("ERR " .. fmt(res))))
          end
        end
      end
      local d = def.delay or {1, 2}
      ctx.sleep(d[1], d[2])
    end
  end
end

local function addFarmFeature(tab, def)
  if def.desc and def.desc ~= "" then
    section(tab, def.name)
    label(tab, def.desc, true)
  end
  local active = false
  local tgl
  tgl = toggle(tab, def.name, false, function(on)
    active = on
    log(def.name .. (on and " on" or " off"))
    if not on then return end
    task.spawn(function()
      while active and alive do
        local runner = makeFarmRunner(def, function() return active and alive end)
        local ok, err = xpcall(runner, debug.traceback)
        if not ok then
          log(def.name .. ": " .. tostring(err))
          if active then
            task.defer(function() tgl.set(false) end)
          end
          break
        end
        if active and def.loop then
          task.wait(0.1)
        end
      end
    end)
  end)
  return tgl
end

section(mainTab, "Game")
heading(mainTab, tostring(game.Name))
local infoLabel = label(mainTab, "Place " .. tostring(game.PlaceId) .. "  •  " .. tostring(#Players:GetPlayers()) .. " players online", true, true)

task.spawn(function()
  while alive do
    task.wait(2)
    pcall(function()
      gameInfo.Text = game.Name .. "  •  " .. tostring(game.PlaceId) .. "  •  " .. tostring(#Players:GetPlayers()) .. " players"
      infoLabel.Text = "Place " .. tostring(game.PlaceId) .. "  •  " .. tostring(#Players:GetPlayers()) .. " players online"
    end)
  end
end)

section(mainTab, "Client")
toggle(mainTab, "Anti-AFK", false, function(on) setAntiAfk(on) end)
toggle(mainTab, "Fullbright", false, function(on) setFullbright(on) end)

section(mainTab, "Tools")
button(mainTab, "Scan remotes", function()
  local list = refreshRemoteCache()
  print(string.format("[JAX] %d remotes:", #list))
  for i, r in ipairs(list) do
    print(string.format("  %3d  %-19s %s", i, r.ClassName, r:GetFullName()))
  end
  log(string.format("Scan: %d remotes (detail di console)", #list))
end)
button(mainTab, "Copy remote list", function()
  local list = refreshRemoteCache()
  local lines = {}
  for _, r in ipairs(list) do
    lines[#lines + 1] = r.ClassName .. " " .. r:GetFullName()
  end
  local text = table.concat(lines, "\n")
  if type(setclipboard) == "function" then
    pcall(setclipboard, text)
    log(string.format("Copied %d remotes ke clipboard", #list))
  else
    print(text)
    log("setclipboard tidak tersedia — daftar dicetak ke console")
  end
end)
button(mainTab, "Dump map (saveinstance)", function()
  if type(saveinstance) == "function" then
    log("Dumping map... cek console")
    task.spawn(function()
      local ok, err = pcall(saveinstance)
      if ok then
        log("Dump selesai")
      else
        log("Dump gagal: " .. tostring(err))
      end
    end)
  else
    log("saveinstance tidak tersedia di executor ini")
  end
end)
button(mainTab, "Unload script", function() unload() end)
label(mainTab, "RightCtrl = show/hide UI. Tombol × = unload script.", true)

section(playerTab, "Movement")
slider(playerTab, "WalkSpeed", 16, 300, 16, 1, function(v)
  speedValue = v
  speedTouched = (v ~= 16)
  local _, hum = getHum()
  if hum then pcall(function() hum.WalkSpeed = v end) end
end)
slider(playerTab, "JumpPower", 50, 400, 50, 1, function(v)
  jumpValue = v
  jumpTouched = (v ~= 50)
  local _, hum = getHum()
  if hum then
    pcall(function()
      hum.UseJumpPower = true
      hum.JumpPower = v
    end)
  end
end)
toggle(playerTab, "Infinite Jump", false, function(on)
  infJump = on
  log("Infinite Jump " .. (on and "on" or "off"))
end)
toggle(playerTab, "Noclip", false, function(on) setNoclip(on) end)

section(playerTab, "ESP")
toggle(playerTab, "ESP players", false, function(on) setEsp(on) end)

section(playerTab, "Teleport")
local tpTarget = nil
dropdown(playerTab, "Target", function()
  local opts = {"(none)"}
  for _, p in ipairs(Players:GetPlayers()) do
    if p ~= LocalPlayer then
      opts[#opts + 1] = p.Name
    end
  end
  return opts
end, "(none)", function(v)
  tpTarget = (v ~= "(none)") and v or nil
end)
button(playerTab, "Teleport to player", function()
  if not tpTarget then
    log("Teleport: pilih target dulu")
    return
  end
  local target = Players:FindFirstChild(tpTarget)
  local _, hum = getHum()
  local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
  local troot = target and target.Character and target.Character:FindFirstChild("HumanoidRootPart")
  if not root or not troot then
    log("Teleport gagal: character/target tidak ditemukan")
    return
  end
  root.CFrame = troot.CFrame * CFrame.new(0, 0, 3)
  log("Teleported ke " .. tpTarget)
end)

local farmList = (Targets and Targets.Farm) or {}
if #farmList == 0 then
  label(farmTab, "Belum ada target game.", false)
  label(farmTab, "Kirim output recon (remotes + script) — fitur farm di-wire lewat Targets.Farm di awal script.", true)
else
  for _, def in ipairs(farmList) do
    addFarmFeature(farmTab, def)
  end
end

section(remoteTab, "Manual remote")
local selectedRemotePath = nil
dropdown(remoteTab, "Remote", function()
  if #remoteCache == 0 then refreshRemoteCache() end
  local opts = {}
  for _, r in ipairs(remoteCache) do
    local ok, path = pcall(function() return r:GetFullName() end)
    if ok and path then
      local cls = "RE"
      pcall(function()
        if r:IsA("RemoteFunction") then
          cls = "RF"
        elseif r:IsA("UnreliableRemoteEvent") then
          cls = "URE"
        end
      end)
      opts[#opts + 1] = {label = cls .. "  " .. path, value = path}
    end
  end
  table.sort(opts, function(a, b) return a.label < b.label end)
  return opts
end, "(none)", function(value, labelText)
  selectedRemotePath = value
  log("Remote dipilih: " .. tostring(labelText))
end)
button(remoteTab, "Refresh remote list", function()
  local list = refreshRemoteCache()
  log(string.format("Remote list refreshed: %d", #list))
end)
local argsBox = input(remoteTab, "Args (Lua)", "{1, \"x\"}", "{}")
local minDelayBox = input(remoteTab, "Min delay (s)", "0.5", "0.5")
local maxDelayBox = input(remoteTab, "Max delay (s)", "1.0", "1.0")
local remoteStatus = label(remoteTab, "Pilih remote, isi args, lalu Fire.", true, true)

local function currentRemote()
  if not selectedRemotePath then return nil end
  return remoteMap[selectedRemotePath] or resolveRemote(selectedRemotePath)
end

button(remoteTab, "Fire once", function()
  local inst = currentRemote()
  if not inst then
    remoteStatus.Text = "Belum ada remote dipilih."
    log("Fire: remote belum dipilih")
    return
  end
  local okA, args = pcall(parseArgs, argsBox.Text)
  if not okA then
    remoteStatus.Text = "Args error: " .. tostring(args)
    log("Fire args error: " .. tostring(args))
    return
  end
  remoteStatus.Text = "Firing " .. inst.Name .. "..."
  local ok, res = fireRemoteTimed(inst, args, 6)
  local msg = ok and (inst.Name .. " -> " .. fmt(res)) or (inst.Name .. " ERR: " .. fmt(res))
  remoteStatus.Text = msg
  log("Fire: " .. msg)
end, true)

local remoteLoopOn = false
local remoteLoopToggle
remoteLoopToggle = toggle(remoteTab, "Loop fire", false, function(on)
  remoteLoopOn = on and true or false
  if not on then
    log("Loop fire off")
    return
  end
  log("Loop fire on")
  task.spawn(function()
    while alive and remoteLoopOn do
      local inst = currentRemote()
      if not inst then
        log("Loop fire: remote tidak ditemukan")
        remoteLoopToggle.set(false)
        break
      end
      local okA, args = pcall(parseArgs, argsBox.Text)
      if not okA then
        log("Loop args error: " .. tostring(args))
        remoteLoopToggle.set(false)
        break
      end
      local lo = tonumber(minDelayBox.Text) or 0.5
      local hi = tonumber(maxDelayBox.Text) or lo
      if lo < 0 then lo = 0 end
      if hi < lo then hi = lo end
      local ok, res = fireRemoteTimed(inst, args, 10)
      local msg = ok and (inst.Name .. " -> " .. fmt(res)) or (inst.Name .. " ERR: " .. fmt(res))
      remoteStatus.Text = msg
      log("Loop " .. msg)
      task.wait(lo + math.random() * (hi - lo))
    end
  end)
end)

logScroll = logTab.scroll
logLabel = label(logTab, "", true, true)
button(logTab, "Clear log", function()
  logLines = {}
  if logLabel then logLabel.Text = "" end
end)

selectTab("main")
log("JAX loaded — " .. tostring(game.Name))

local keyConn = UIS.InputBegan:Connect(function(input, processed)
  if input.KeyCode == Enum.KeyCode.RightControl then
    setMainVisible(not main.Visible)
  end
end)
onUnload(function()
  pcall(function() keyConn:Disconnect() end)
end)
onUnload(function() closePopup() end)

if type(getgenv) == "function" then
  local ok, env = pcall(getgenv)
  if ok and env then
    env.JAX_GUI = {unload = unload}
  end
end

print("[JAX] GUI loaded. RightCtrl = show/hide. Tombol × = unload. Farm targets: " .. tostring(#farmList))

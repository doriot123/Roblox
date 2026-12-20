local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local StarterGui = game:GetService("StarterGui")
local StarterPlayer = game:GetService("StarterPlayer")
local SoundService = game:GetService("SoundService")
local Teams = game:GetService("Teams")
local Chat = game:GetService("Chat")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

local recon = {}
local state = {
  hooked = false,
  ignore = false,
  log = {},
  max = 3000,
  hookMode = nil,
  quiet = false,
  noise = true,
  muted = {},
  lastEntry = nil,
  lastKey = nil,
  autoPath = nil,
  autoRunning = false,
  seq = 0,
  ui = nil,
}

local function fullName(inst)
  local ok, n = pcall(function() return inst:GetFullName() end)
  if ok and type(n) == "string" and n ~= "" then return n end
  if inst and inst.Name then return inst.Name end
  return tostring(inst)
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

local function collectScripts()
  local out, seen = {}, {}
  local function add(s)
    if s and not seen[s] then
      seen[s] = true
      out[#out + 1] = s
    end
  end
  if type(getscripts) == "function" then
    local ok, list = pcall(getscripts)
    if ok and type(list) == "table" then
      for _, s in ipairs(list) do
        local isScript = false
        pcall(function() isScript = s:IsA("LuaSourceContainer") end)
        if isScript then add(s) end
      end
    end
  end
  local function walk(root)
    if not root then return end
    local ok, desc = pcall(function() return root:GetDescendants() end)
    if not ok then return end
    for _, d in ipairs(desc) do
      local yes = false
      pcall(function() yes = d:IsA("LuaSourceContainer") end)
      if yes then add(d) end
    end
  end
  for _, root in ipairs({ReplicatedStorage, Workspace, ReplicatedFirst, StarterGui, StarterPlayer, Lighting, LocalPlayer}) do
    walk(root)
  end
  return out
end

local function fmt(v, depth)
  depth = depth or 0
  local ty = typeof(v)
  if ty == "string" then
    return string.format("%q", v)
  elseif ty == "number" or ty == "boolean" or ty == "nil" then
    return tostring(v)
  elseif ty == "Instance" then
    return "<" .. fullName(v) .. ">"
  elseif ty == "table" then
    if depth >= 2 then return "{...}" end
    local parts, count = {}, 0
    for k, val in pairs(v) do
      count = count + 1
      if count > 16 then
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
  return ok and s or "<?>"
end

local function fmtArgs(args)
  local parts = {}
  for i = 1, args.n do
    parts[#parts + 1] = fmt(args[i])
  end
  return table.concat(parts, ", ")
end

local NOISE_PATTERNS = {
  "usergenerated.analytics",
  "analytics.client",
  "analyticsservice",
  ".pingsender",
  ".performancesender",
}

local function isNoise(rname)
  if not state.noise then return false end
  local low = string.lower(tostring(rname))
  for _, p in ipairs(NOISE_PATTERNS) do
    if string.find(low, p, 1, true) then return true end
  end
  return false
end

local function clockText()
  local ok, t = pcall(os.date, "%H:%M:%S")
  if ok and type(t) == "string" then return t end
  return string.format("%.1f", os.clock())
end

function recon.remotes(pattern)
  local list = collectRemotes()
  local shown = 0
  print(string.format("[recon] %d remote(s) ditemukan", #list))
  for i, r in ipairs(list) do
    local name = fullName(r)
    if not pattern or name:lower():find(tostring(pattern):lower(), 1, true) then
      shown = shown + 1
      print(string.format("  %3d  %-19s %s", i, r.ClassName, name))
    end
  end
  if pattern then
    print(string.format("[recon] %d cocok untuk '%s'", shown, tostring(pattern)))
  end
  return list
end

function recon.find(pattern)
  pattern = tostring(pattern or ""):lower()
  local out = {}
  for _, r in ipairs(collectRemotes()) do
    if fullName(r):lower():find(pattern, 1, true) then
      out[#out + 1] = r
    end
  end
  for i, r in ipairs(out) do
    print(string.format("  %d  %-19s %s", i, r.ClassName, fullName(r)))
  end
  if #out == 0 then
    print("[recon] tidak ada remote cocok: " .. pattern)
  end
  return out
end

function recon.scripts(pattern)
  local list = collectScripts()
  local out = {}
  pattern = pattern and tostring(pattern):lower() or nil
  for _, s in ipairs(list) do
    local name = fullName(s)
    if not pattern or name:lower():find(pattern, 1, true) then
      out[#out + 1] = s
    end
  end
  for i, s in ipairs(out) do
    print(string.format("  %3d  %-14s %s", i, s.ClassName, fullName(s)))
  end
  print(string.format("[recon] %d/%d script", #out, #list))
  return out
end

function recon.decompile(s)
  if type(decompile) ~= "function" then
    print("[recon] executor tidak punya decompile()")
    return nil
  end
  local ok, src = pcall(decompile, s)
  if not ok then
    print("[recon] decompile gagal: " .. tostring(src))
    return nil
  end
  return src
end

function recon.src(pattern, index)
  if typeof(pattern) == "Instance" then
    local src = recon.decompile(pattern)
    if src then print(src) end
    recon.lastSrc = src
    return src
  end
  local matches = recon.scripts(pattern)
  if #matches == 0 then return nil end
  local target = matches[index or 1]
  local src = recon.decompile(target)
  print("[recon] ==== " .. fullName(target) .. " ====")
  if src then print(src) end
  recon.lastSrc = src
  return src
end

function recon.save(name, text)
  if type(writefile) ~= "function" then
    print("[recon] writefile tidak tersedia")
    return false
  end
  local ok, err = pcall(writefile, tostring(name), text or recon.lastSrc or "")
  if ok then
    print("[recon] saved: " .. tostring(name))
  else
    print("[recon] save gagal: " .. tostring(err))
  end
  return ok
end

function recon.hook(on)
  if on == nil then on = true end
  if not on then
    state.ignore = true
    print("[recon] hook di-off (traffic tidak dicatat)")
    return
  end
  state.ignore = false
  if state.hooked then
    print("[recon] hook sudah aktif")
    return true
  end

  local old, mt
  if type(getrawmetatable) == "function" then
    local ok, res = pcall(getrawmetatable, game)
    if ok and type(res) == "table" then
      mt = res
      local ok2, fn = pcall(function() return mt.__namecall end)
      if ok2 and type(fn) == "function" then old = fn end
    end
  end

  local function record(self, method, ...)
    local rname = fullName(self)
    if state.muted[rname] or isNoise(rname) then return nil end
    local args = table.pack(...)
    local base = string.format("%s:%s(%s)", rname, method, fmtArgs(args))
    local last = state.lastEntry
    if last and state.lastKey == base and state.log[#state.log] == last and (os.clock() - (last.time or 0)) <= 10 then
      last.n = (last.n or 1) + 1
      last.time = os.clock()
      last.stamp = clockText()
      state.seq = (state.seq or 0) + 1
      return last
    end
    local caller = "?"
    if type(getcallingscript) == "function" then
      local ok, s = pcall(getcallingscript)
      if ok and s then caller = fullName(s) end
    end
    if caller == "?" then
      local ok, where = pcall(function()
        if debug and debug.info then
          for level = 3, 7 do
            local src = debug.info(level, "s")
            if type(src) == "string" and src ~= "" and src ~= "[C]" then return src end
          end
        end
        return nil
      end)
      if ok and where then caller = where end
    end
    local entry = {
      time = os.clock(),
      stamp = clockText(),
      n = 1,
      remote = rname,
      method = method,
      args = args,
      caller = caller,
      base = base,
      search = string.lower(base),
    }
    state.log[#state.log + 1] = entry
    if #state.log > state.max then table.remove(state.log, 1) end
    state.lastEntry = entry
    state.lastKey = base
    state.seq = (state.seq or 0) + 1
    if not state.quiet then
      pcall(print, string.format("[%s] %s  <- %s", entry.stamp, base, caller))
    end
    return entry
  end

  local wrap = (type(newcclosure) == "function" and newcclosure) or function(f) return f end
  local handler = wrap(function(self, ...)
    local method
    if type(getnamecallmethod) == "function" then
      local ok, m = pcall(getnamecallmethod)
      if ok then method = m end
    end
    local watched = (method == "FireServer" or method == "InvokeServer" or method == "Fire")
    local entry
    if watched and not state.ignore then
      local ok, e = pcall(record, self, method, ...)
      if ok then entry = e end
    end
    if method == "InvokeServer" then
      if not old then return nil end
      local results = table.pack(old(self, ...))
      if entry and not state.ignore then
        entry.result = results
        local echo = results.n == 1 and type(results[1]) == "string" and results[1] == entry.remote
        local rtext = echo and "" or (" -> " .. (results.n > 0 and fmtArgs(results) or "nil"))
        if rtext ~= "" then
          entry.resText = rtext
          entry.search = (entry.search or "") .. string.lower(rtext)
          state.seq = (state.seq or 0) + 1
          if not state.quiet then
            pcall(print, "[hook]" .. rtext)
          end
        end
      end
      return table.unpack(results, 1, results.n)
    end
    if old then
      return old(self, ...)
    end
  end)

  local installed = false
  if type(hookmetamethod) == "function" then
    local ok, res = pcall(function() return hookmetamethod(game, "__namecall", handler) end)
    if ok then
      installed = true
      state.hookMode = "hookmetamethod"
      if type(res) == "function" then old = res end
    end
  end
  if not old and mt then
    local ok, fn = pcall(function() return mt.__namecall end)
    if ok and type(fn) == "function" and fn ~= handler then old = fn end
  end
  if not installed and mt and type(setreadonly) == "function" then
    local ok1 = pcall(setreadonly, mt, false)
    local ok2 = pcall(function() mt.__namecall = handler end)
    pcall(setreadonly, mt, true)
    if ok1 and ok2 then
      installed = true
      state.hookMode = "rawmt"
    end
  end
  if not installed then
    print("[recon] gagal hook __namecall: hookmetamethod/getrawmetatable tidak tersedia")
    return false
  end
  state.hooked = true
  print("[recon] hook aktif (" .. tostring(state.hookMode) .. ") — lakukan aksi di game sekarang")
  return true
end

function recon.logs(n)
  n = n or 20
  local list = state.log
  local start = math.max(1, #list - n + 1)
  for i = start, #list do
    local e = list[i]
    local res = ""
    if e.result then
      res = " -> " .. (e.result.n > 0 and fmtArgs(e.result) or "nil")
    end
    local cnt = (e.n or 1) > 1 and string.format(" x%d", e.n) or ""
    print(string.format("[%s] %s:%s(%s)%s%s  <- %s", e.stamp or string.format("%.1f", e.time), e.remote, e.method, fmtArgs(e.args), cnt, res, e.caller))
  end
  print(string.format("[recon] %d entri (menampilkan %d terakhir)", #list, #list - start + 1))
end

function recon.clear()
  state.log = {}
  state.seq = (state.seq or 0) + 1
  print("[recon] log dibersihkan")
end

local function entryLine(e, withCaller)
  local base = e.base
  if not base then
    base = string.format("%s:%s(%s)", tostring(e.remote), tostring(e.method), fmtArgs(e.args))
  end
  local res = e.resText or ""
  if res == "" and e.result then
    res = " -> " .. (e.result.n > 0 and fmtArgs(e.result) or "nil")
  end
  local line = base .. ((e.n or 1) > 1 and string.format(" x%d", e.n) or "") .. res
  if withCaller and e.caller and e.caller ~= "?" then
    line = line .. "  <- " .. tostring(e.caller)
  end
  return line
end

local function formatLog(n, from)
  local list = state.log
  local start = from or math.max(1, #list - (n or 100) + 1)
  local lines = {}
  for i = start, #list do
    local e = list[i]
    lines[#lines + 1] = (e.stamp and ("[" .. e.stamp .. "] ") or "") .. entryLine(e, true)
  end
  return table.concat(lines, "\n"), #lines
end

function recon.quiet(on)
  if on == nil then on = true end
  state.quiet = on and true or false
  print("[recon] print hook: " .. (state.quiet and "off (tetap direkam, panggil recon.export / recon.logs)" or "on"))
  return state.quiet
end

function recon.noise(on)
  if on == nil then on = true end
  state.noise = on and true or false
  print("[recon] filter noise: " .. (state.noise and "ON (analytics/ping disembunyikan)" or "OFF (semua remote direkam)"))
  return state.noise
end

function recon.mute(pattern)
  if pattern == nil then
    local n = 0
    for name in pairs(state.muted) do
      n = n + 1
      print("  mute  " .. name)
    end
    print("[recon] " .. n .. " remote di-mute")
    return n
  end
  local matches = recon.find(pattern)
  for _, r in ipairs(matches) do
    state.muted[fullName(r)] = true
  end
  print("[recon] mute " .. #matches .. " remote")
  return #matches
end

function recon.unmute()
  state.muted = {}
  state.seq = (state.seq or 0) + 1
  print("[recon] semua mute dihapus")
end

function recon.stats(n)
  n = n or 25
  local counts, order = {}, {}
  for _, e in ipairs(state.log) do
    local key = tostring(e.remote) .. ":" .. tostring(e.method)
    if not counts[key] then
      counts[key] = 0
      order[#order + 1] = key
    end
    counts[key] = counts[key] + (e.n or 1)
  end
  table.sort(order, function(a, b) return counts[a] > counts[b] end)
  local lines = {}
  for i = 1, math.min(n, #order) do
    lines[#lines + 1] = string.format("%5d  %s", counts[order[i]], order[i])
  end
  local text = table.concat(lines, "\n")
  print(text)
  print("[recon] " .. #order .. " remote unik di buffer")
  if type(setclipboard) == "function" then pcall(setclipboard, text) end
  return text
end

local function collectValues()
  local out = {}
  local function add(name, v)
    if type(v) == "number" then out[name] = v end
  end
  local okA, attrs = pcall(function() return LocalPlayer:GetAttributes() end)
  if okA and type(attrs) == "table" then
    for k, v in pairs(attrs) do add("attr." .. tostring(k), v) end
  end
  local okD, desc = pcall(function() return LocalPlayer:GetDescendants() end)
  if okD then
    for _, d in ipairs(desc) do
      local yes = false
      pcall(function() yes = d:IsA("ValueBase") end)
      if yes then
        local okV, v = pcall(function() return d.Value end)
        if okV then add(fullName(d), v) end
      end
    end
  end
  return out
end

function recon.snap()
  local vals = collectValues()
  local keys = {}
  for k in pairs(vals) do keys[#keys + 1] = k end
  table.sort(keys)
  local lines = {}
  for _, k in ipairs(keys) do
    lines[#lines + 1] = string.format("%s = %s", k, tostring(vals[k]))
  end
  local text = table.concat(lines, "\n")
  print(text)
  print("[recon] " .. #keys .. " nilai angka di player")
  if type(setclipboard) == "function" then pcall(setclipboard, text) end
  return vals
end

function recon.probe(name, ...)
  local matches = recon.find(name)
  if #matches == 0 then return nil end
  local remote = matches[1]
  for _, r in ipairs(matches) do
    if fullName(r) == name then
      remote = r
      break
    end
  end
  local isFn = false
  pcall(function() isFn = remote:IsA("RemoteFunction") end)
  local args = table.pack(...)
  local before = collectValues()
  local ok, res
  if isFn then
    ok, res = pcall(function()
      return remote:InvokeServer(table.unpack(args, 1, args.n))
    end)
  else
    ok, res = pcall(function()
      remote:FireServer(table.unpack(args, 1, args.n))
      return nil
    end)
  end
  task.wait(0.8)
  local after = collectValues()
  local keys, seen = {}, {}
  for k in pairs(before) do
    if not seen[k] then seen[k] = true; keys[#keys + 1] = k end
  end
  for k in pairs(after) do
    if not seen[k] then seen[k] = true; keys[#keys + 1] = k end
  end
  local changes = {}
  for _, k in ipairs(keys) do
    local a, b = before[k], after[k]
    if a ~= b then
      changes[#changes + 1] = string.format("%s: %s -> %s", k, tostring(a or "-"), tostring(b or "-"))
    end
  end
  local text = table.concat(changes, "\n")
  print(string.format("[probe] %s  %s", fullName(remote), ok and "ok" or ("ERR " .. tostring(res))))
  if #changes == 0 then
    print("[probe] tidak ada nilai angka yang berubah (cek UI/currency manual)")
  else
    for _, l in ipairs(changes) do print("  " .. l) end
  end
  if type(setclipboard) == "function" then pcall(setclipboard, text) end
  return text
end

function recon.autosave(path, seconds)
  if path == false then
    state.autoPath = nil
    print("[recon] autosave off")
    return
  end
  state.autoPath = tostring(path or "recon_log.txt")
  seconds = tonumber(seconds) or 5
  print("[recon] autosave -> " .. state.autoPath .. " tiap " .. tostring(seconds) .. "s")
  if state.autoRunning then return end
  state.autoRunning = true
  task.spawn(function()
    local last = -1
    while state.autoRunning do
      task.wait(seconds)
      local p = state.autoPath
      if p and #state.log ~= last then
        if type(writefile) == "function" then
          local ok = pcall(writefile, p, formatLog(nil, 1))
          if ok then last = #state.log end
        else
          state.autoPath = nil
          state.autoRunning = false
          print("[recon] autosave gagal: writefile tidak tersedia")
        end
      end
    end
    state.autoRunning = false
  end)
end

function recon.loadLog(path)
  path = tostring(path or state.autoPath or "recon_log.txt")
  if type(readfile) ~= "function" then
    print("[recon] readfile tidak tersedia")
    return nil
  end
  local ok, data = pcall(readfile, path)
  if ok and type(data) == "string" then
    if type(setclipboard) == "function" then
      pcall(setclipboard, data)
      print("[recon] isi " .. path .. " dicopy ke clipboard (" .. #data .. " byte)")
    else
      print(data)
    end
    return data
  end
  print("[recon] gagal baca " .. path .. ": " .. tostring(data))
  return nil
end

function recon.export(n, path)
  local text, count = formatLog(n)
  if path and type(writefile) == "function" then
    local ok, err = pcall(writefile, tostring(path), text)
    if ok then
      print("[recon] " .. count .. " entri disimpan ke file: " .. tostring(path))
    else
      print("[recon] gagal tulis file: " .. tostring(err))
    end
  end
  if type(setclipboard) == "function" then
    pcall(setclipboard, text)
    print("[recon] " .. count .. " entri dicopy ke clipboard")
  elseif not path then
    print(text)
  end
  return text
end

function recon.ui(on)
  if on == nil then on = true end
  if not on then
    if state.ui and state.ui.destroy then
      pcall(state.ui.destroy)
      state.ui = nil
    end
    return nil
  end
  if state.ui and state.ui.alive then
    if state.ui.show then pcall(state.ui.show) end
    return state.ui
  end

  local function candidateParents()
    local out = {}
    if type(gethui) == "function" then
      local ok, p = pcall(gethui)
      if ok and p then out[#out + 1] = p end
    end
    local ok, cg = pcall(function() return game:GetService("CoreGui") end)
    if ok and cg then out[#out + 1] = cg end
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if pg then out[#out + 1] = pg end
    return out
  end

  for _, p in ipairs(candidateParents()) do
    pcall(function()
      for _, c in ipairs(p:GetChildren()) do
        if c.Name == "ReconLogUI" then c:Destroy() end
      end
    end)
  end

  local gui = Instance.new("ScreenGui")
  gui.Name = "ReconLogUI"
  gui.ResetOnSpawn = false
  gui.IgnoreGuiInset = true
  gui.DisplayOrder = 9990
  gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
  local parentOk = false
  for _, p in ipairs(candidateParents()) do
    if not parentOk then
      parentOk = pcall(function() gui.Parent = p end)
    end
  end
  if not parentOk then
    pcall(function() gui.Parent = LocalPlayer:WaitForChild("PlayerGui", 5) end)
  end

  local C_BG = Color3.fromRGB(16, 17, 24)
  local C_PANEL = Color3.fromRGB(28, 30, 42)
  local C_CTRL = Color3.fromRGB(44, 47, 64)
  local C_ON = Color3.fromRGB(36, 130, 76)
  local C_TXT = Color3.fromRGB(232, 234, 244)
  local C_DIM = Color3.fromRGB(150, 155, 175)
  local C_ROW = Color3.fromRGB(19, 21, 30)

  local win = Instance.new("Frame")
  win.Name = "Win"
  win.Position = UDim2.new(0, 14, 0, 80)
  win.Size = UDim2.new(0, 372, 0, 400)
  win.BackgroundColor3 = C_BG
  win.BackgroundTransparency = 0.04
  win.BorderSizePixel = 0
  win.ClipsDescendants = true
  win.Parent = gui
  local winCorner = Instance.new("UICorner")
  winCorner.CornerRadius = UDim.new(0, 10)
  winCorner.Parent = win

  local title = Instance.new("Frame")
  title.Size = UDim2.new(1, 0, 0, 32)
  title.BackgroundColor3 = C_PANEL
  title.BorderSizePixel = 0
  title.Active = true
  title.Parent = win

  local titleLabel = Instance.new("TextLabel")
  titleLabel.BackgroundTransparency = 1
  titleLabel.Position = UDim2.new(0, 10, 0, 0)
  titleLabel.Size = UDim2.new(1, -88, 1, 0)
  titleLabel.Font = Enum.Font.GothamBold
  titleLabel.TextSize = 12
  titleLabel.TextColor3 = C_TXT
  titleLabel.TextXAlignment = Enum.TextXAlignment.Left
  titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
  titleLabel.Text = "RECON"
  titleLabel.Parent = title

  local api = {}
  local alive = true
  local renderNow, toast, copyLog, saveLog, clearLog, showWin, hideWin, destroy

  local function titleBtn(txt, xoff)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 32, 0, 32)
    b.Position = UDim2.new(1, xoff, 0, 0)
    b.BackgroundTransparency = 1
    b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamBold
    b.TextSize = 16
    b.TextColor3 = C_DIM
    b.Text = txt
    b.Parent = title
    return b
  end
  local minBtn = titleBtn("-", -68)
  local closeBtn = titleBtn("x", -34)

  local bar = Instance.new("Frame")
  bar.Position = UDim2.new(0, 6, 0, 36)
  bar.Size = UDim2.new(1, -12, 0, 28)
  bar.BackgroundTransparency = 1
  bar.Parent = win
  local barLayout = Instance.new("UIListLayout")
  barLayout.FillDirection = Enum.FillDirection.Horizontal
  barLayout.Padding = UDim.new(0, 4)
  barLayout.SortOrder = Enum.SortOrder.LayoutOrder
  barLayout.Parent = bar

  local function mkBtn(text, w, order)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, w, 1, 0)
    b.LayoutOrder = order
    b.BackgroundColor3 = C_CTRL
    b.BorderSizePixel = 0
    b.Font = Enum.Font.Gotham
    b.TextSize = 11
    b.TextColor3 = C_TXT
    b.Text = text
    b.Parent = bar
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = b
    return b
  end
  local hookBtn = mkBtn("Hook", 58, 1)
  local noiseBtn = mkBtn("Noise", 58, 2)
  local quietBtn = mkBtn("Quiet", 52, 3)
  local copyBtn = mkBtn("Copy", 40, 4)
  local saveBtn = mkBtn("Save", 40, 5)
  local clearBtn = mkBtn("Clear", 42, 6)

  local filterBox = Instance.new("TextBox")
  filterBox.Position = UDim2.new(0, 6, 0, 68)
  filterBox.Size = UDim2.new(1, -12, 0, 24)
  filterBox.BackgroundColor3 = Color3.fromRGB(12, 13, 18)
  filterBox.BorderSizePixel = 0
  filterBox.Font = Enum.Font.Gotham
  filterBox.TextSize = 12
  filterBox.TextColor3 = C_TXT
  filterBox.PlaceholderColor3 = C_DIM
  filterBox.PlaceholderText = "filter remote... (contoh: Claim)"
  filterBox.Text = ""
  filterBox.ClearTextOnFocus = false
  filterBox.TextXAlignment = Enum.TextXAlignment.Left
  filterBox.Parent = win
  local fCorner = Instance.new("UICorner")
  fCorner.CornerRadius = UDim.new(0, 6)
  fCorner.Parent = filterBox
  local fPad = Instance.new("UIPadding")
  fPad.PaddingLeft = UDim.new(0, 8)
  fPad.PaddingRight = UDim.new(0, 8)
  fPad.Parent = filterBox

  local filterText = ""
  filterBox:GetPropertyChangedSignal("Text"):Connect(function()
    filterText = filterBox.Text or ""
  end)

  local detail = Instance.new("TextBox")
  detail.Position = UDim2.new(0, 6, 1, -58)
  detail.Size = UDim2.new(1, -12, 0, 52)
  detail.BackgroundColor3 = Color3.fromRGB(12, 13, 18)
  detail.BorderSizePixel = 0
  detail.Font = Enum.Font.Code
  detail.TextSize = 11
  detail.TextColor3 = Color3.fromRGB(205, 208, 224)
  detail.TextXAlignment = Enum.TextXAlignment.Left
  detail.TextYAlignment = Enum.TextYAlignment.Top
  detail.TextWrapped = true
  detail.TextEditable = false
  detail.ClearTextOnFocus = false
  detail.Text = "klik baris = detail + copy | klik-kanan = mute remote"
  detail.Parent = win
  local dCorner = Instance.new("UICorner")
  dCorner.CornerRadius = UDim.new(0, 6)
  dCorner.Parent = detail

  local toastLabel = Instance.new("TextLabel")
  toastLabel.AnchorPoint = Vector2.new(0.5, 0)
  toastLabel.Position = UDim2.new(0.5, 0, 1, -86)
  toastLabel.Size = UDim2.new(0, 220, 0, 22)
  toastLabel.BackgroundColor3 = Color3.fromRGB(20, 22, 30)
  toastLabel.BackgroundTransparency = 0.08
  toastLabel.BorderSizePixel = 0
  toastLabel.Font = Enum.Font.Gotham
  toastLabel.TextSize = 11
  toastLabel.TextColor3 = Color3.fromRGB(130, 235, 160)
  toastLabel.Text = ""
  toastLabel.Visible = false
  toastLabel.ZIndex = 10
  toastLabel.Parent = win
  local tCorner = Instance.new("UICorner")
  tCorner.CornerRadius = UDim.new(0, 6)
  tCorner.Parent = toastLabel
  local toastToken = 0
  toast = function(msg)
    toastToken = toastToken + 1
    local t = toastToken
    toastLabel.Text = tostring(msg)
    toastLabel.Visible = true
    task.delay(1.6, function()
      if t == toastToken then toastLabel.Visible = false end
    end)
  end

  local list = Instance.new("ScrollingFrame")
  list.Position = UDim2.new(0, 6, 0, 96)
  list.Size = UDim2.new(1, -12, 1, -160)
  list.BackgroundColor3 = Color3.fromRGB(11, 12, 17)
  list.BorderSizePixel = 0
  list.ScrollBarThickness = 4
  list.ScrollingDirection = Enum.ScrollingDirection.Y
  list.CanvasSize = UDim2.new(0, 0, 0, 0)
  list.Parent = win
  local lCorner = Instance.new("UICorner")
  lCorner.CornerRadius = UDim.new(0, 6)
  lCorner.Parent = list

  local ROW_H = 26
  local RENDER_MAX = 80
  local rows = {}
  local rowEntry = {}
  local function ensureRows(n)
    for i = #rows + 1, n do
      local row = Instance.new("TextButton")
      row.Size = UDim2.new(1, -8, 0, ROW_H - 2)
      row.Position = UDim2.new(0, 4, 0, 4 + (i - 1) * ROW_H)
      row.BackgroundColor3 = C_ROW
      row.BackgroundTransparency = (i % 2 == 0) and 0 or 0.35
      row.BorderSizePixel = 0
      row.Font = Enum.Font.Code
      row.TextSize = 11
      row.TextColor3 = C_TXT
      row.TextXAlignment = Enum.TextXAlignment.Left
      row.TextTruncate = Enum.TextTruncate.AtEnd
      row.Text = ""
      row.Visible = false
      row.Parent = list
      local pos = i
      row.MouseButton1Click:Connect(function()
        local idx = rowEntry[pos]
        local e = idx and state.log[idx]
        if not e then return end
        local text = entryLine(e, true)
        local copied = false
        if type(setclipboard) == "function" then copied = pcall(setclipboard, text) end
        detail.Text = text
        toast(copied and "1 entri dicopy" or "detail ditampilkan")
      end)
      row.MouseButton2Click:Connect(function()
        local idx = rowEntry[pos]
        local e = idx and state.log[idx]
        if not e then return end
        local name = e.remote
        if state.muted[name] then
          state.muted[name] = nil
          toast("unmute: " .. name)
        else
          state.muted[name] = true
          toast("mute: " .. name)
        end
        state.seq = (state.seq or 0) + 1
      end)
      rows[i] = row
    end
  end

  local pill = Instance.new("TextButton")
  pill.Name = "Pill"
  pill.Size = UDim2.new(0, 44, 0, 44)
  pill.Position = UDim2.new(0, 10, 0, 100)
  pill.BackgroundColor3 = C_PANEL
  pill.BackgroundTransparency = 0.06
  pill.BorderSizePixel = 0
  pill.Font = Enum.Font.GothamBold
  pill.TextSize = 16
  pill.TextColor3 = Color3.fromRGB(130, 200, 255)
  pill.Text = "R"
  pill.Visible = false
  pill.Parent = gui
  local pCorner = Instance.new("UICorner")
  pCorner.CornerRadius = UDim.new(0, 22)
  pCorner.Parent = pill

  showWin = function()
    win.Visible = true
    pill.Visible = false
  end
  hideWin = function()
    win.Visible = false
    pill.Visible = true
  end
  pill.MouseButton1Click:Connect(function() showWin() end)
  minBtn.MouseButton1Click:Connect(function() hideWin() end)
  closeBtn.MouseButton1Click:Connect(function()
    if destroy then destroy() end
  end)

  local dragging, dragStart, startPos = false, nil, nil
  title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
      dragging = true
      dragStart = input.Position
      startPos = win.Position
      local conn
      conn = input.Changed:Connect(function()
        if input.UserInputState == Enum.UserInputState.End then
          dragging = false
          if conn then conn:Disconnect() end
        elseif dragging and input.UserInputState == Enum.UserInputState.Change then
          local d = input.Position - dragStart
          win.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
      end)
    end
  end)

  local function filteredIndices()
    local listData = state.log
    local f = string.lower(filterText)
    local out = {}
    for i = math.max(1, #listData - 1000 + 1), #listData do
      local e = listData[i]
      if f == "" or string.find(e.search or string.lower(e.base or ""), f, 1, true) then
        out[#out + 1] = i
      end
    end
    return out
  end

  renderNow = function()
    local listData = state.log
    local indices = filteredIndices()
    local total = #indices
    local startAt = math.max(1, total - RENDER_MAX + 1)
    local shown = total - startAt + 1
    if shown < 0 then shown = 0 end
    ensureRows(shown)
    for j = 1, #rows do
      local row = rows[j]
      if j <= shown then
        local idx = indices[startAt + j - 1]
        local e = listData[idx]
        rowEntry[j] = idx
        row.Text = (e.stamp and (e.stamp .. "  ") or "") .. entryLine(e, false)
        row.Visible = true
      else
        rowEntry[j] = nil
        row.Visible = false
      end
    end
    local canvasH = 6 + shown * ROW_H
    list.CanvasSize = UDim2.new(0, 0, 0, canvasH)
    list.CanvasPosition = Vector2.new(0, math.max(0, canvasH))
  end

  copyLog = function()
    local listData = state.log
    local f = string.lower(filterText)
    local lines = {}
    for i = 1, #listData do
      local e = listData[i]
      if f == "" or string.find(e.search or string.lower(e.base or ""), f, 1, true) then
        lines[#lines + 1] = entryLine(e, true)
      end
    end
    local text = table.concat(lines, "\n")
    if type(setclipboard) == "function" then
      local ok = pcall(setclipboard, text)
      toast(ok and (#lines .. " entri dicopy") or "setclipboard gagal")
    else
      toast("setclipboard tidak tersedia")
    end
  end

  saveLog = function()
    local listData = state.log
    local f = string.lower(filterText)
    local lines = {}
    for i = 1, #listData do
      local e = listData[i]
      if f == "" or string.find(e.search or string.lower(e.base or ""), f, 1, true) then
        lines[#lines + 1] = entryLine(e, true)
      end
    end
    local text = table.concat(lines, "\n")
    if type(writefile) == "function" then
      local ok = pcall(writefile, "recon_log.txt", text)
      toast(ok and ("tersimpan: recon_log.txt (" .. #lines .. ")") or "gagal tulis file")
    else
      toast("writefile tidak tersedia")
    end
  end

  clearLog = function()
    recon.clear()
    detail.Text = "log dibersihkan"
    toast("log dibersihkan")
  end

  hookBtn.MouseButton1Click:Connect(function()
    local active = state.hooked and not state.ignore
    recon.hook(not active)
  end)
  noiseBtn.MouseButton1Click:Connect(function()
    recon.noise(not state.noise)
  end)
  quietBtn.MouseButton1Click:Connect(function()
    recon.quiet(not state.quiet)
  end)
  copyBtn.MouseButton1Click:Connect(function() copyLog() end)
  saveBtn.MouseButton1Click:Connect(function() saveLog() end)
  clearBtn.MouseButton1Click:Connect(function() clearLog() end)

  destroy = function()
    if not alive then return end
    alive = false
    if state.ui == api then state.ui = nil end
    pcall(function() gui:Destroy() end)
  end

  api.alive = true
  api.show = showWin
  api.hide = hideWin
  api.destroy = function()
    destroy()
    print("[recon] UI ditutup")
  end
  api.win = win
  state.ui = api

  task.spawn(function()
    local lastSeq, lastFilter = -1, nil
    while alive do
      task.wait(0.35)
      if win.Visible then
        local hookOn = state.hooked and not state.ignore
        local mutedCount = 0
        for _ in pairs(state.muted) do mutedCount = mutedCount + 1 end
        titleLabel.Text = string.format("RECON | %s | %d entri%s", hookOn and "hook ON" or "hook OFF", #state.log, mutedCount > 0 and string.format(" | mute %d", mutedCount) or "")
        hookBtn.Text = hookOn and "Hook ON" or "Hook OFF"
        hookBtn.BackgroundColor3 = hookOn and C_ON or C_CTRL
        noiseBtn.Text = state.noise and "Noise ON" or "Noise OFF"
        noiseBtn.BackgroundColor3 = state.noise and C_ON or C_CTRL
        quietBtn.Text = state.quiet and "Quiet ON" or "Quiet OFF"
        quietBtn.BackgroundColor3 = state.quiet and C_ON or C_CTRL
        local f = string.lower(filterText)
        local s = state.seq or 0
        if s ~= lastSeq or f ~= lastFilter then
          lastSeq = s
          lastFilter = f
          renderNow()
        end
      end
    end
  end)

  print("[recon] UI dibuka (tombol R di kiri atas kalau di-minimize)")
  return api
end

function recon.fire(name, ...)
  local matches = recon.find(name)
  if #matches == 0 then return end
  local remote
  for _, r in ipairs(matches) do
    if fullName(r) == name then
      remote = r
      break
    end
  end
  if not remote then
    remote = matches[1]
    if #matches > 1 then
      print("[recon] " .. #matches .. " cocok, pakai pertama: " .. fullName(remote))
    end
  end
  local isFn = false
  pcall(function() isFn = remote:IsA("RemoteFunction") end)
  local args = table.pack(...)
  local done, okCall, res = false, false, nil
  task.spawn(function()
    local a, b = pcall(function()
      if isFn then
        return remote:InvokeServer(table.unpack(args, 1, args.n))
      end
      remote:FireServer(table.unpack(args, 1, args.n))
      return nil
    end)
    okCall, res = a, b
    done = true
  end)
  local t0 = os.clock()
  while not done and os.clock() - t0 < 5 do
    task.wait(0.05)
  end
  if not done then
    print("[recon] " .. fullName(remote) .. " timeout (5s)")
    return
  end
  if okCall then
    print(string.format("[recon] %s OK -> %s", fullName(remote), fmt(res)))
    return res
  end
  print(string.format("[recon] %s ERR: %s", fullName(remote), tostring(res)))
  return nil, res
end

function recon.prompts()
  local out = {}
  local ok, desc = pcall(function() return Workspace:GetDescendants() end)
  if ok then
    for _, d in ipairs(desc) do
      local yes = false
      pcall(function() yes = d:IsA("ProximityPrompt") end)
      if yes then out[#out + 1] = d end
    end
  end
  for i, p in ipairs(out) do
    print(string.format("  %3d  %s  [%s] hold=%.2f dist=%.0f enabled=%s", i, fullName(p), tostring(p.ActionText), p.HoldDuration, p.MaxActivationDistance, tostring(p.Enabled)))
  end
  print(string.format("[recon] %d ProximityPrompt", #out))
  return out
end

function recon.clicks()
  local out = {}
  local ok, desc = pcall(function() return Workspace:GetDescendants() end)
  if ok then
    for _, d in ipairs(desc) do
      local yes = false
      pcall(function() yes = d:IsA("ClickDetector") end)
      if yes then out[#out + 1] = d end
    end
  end
  for i, c in ipairs(out) do
    print(string.format("  %3d  %s  dist=%.0f", i, fullName(c), c.MaxActivationDistance))
  end
  print(string.format("[recon] %d ClickDetector", #out))
  return out
end

function recon.copyRemotes(pattern)
  local list = recon.find(pattern)
  local lines = {}
  for _, r in ipairs(list) do
    lines[#lines + 1] = r.ClassName .. " " .. fullName(r)
  end
  local text = table.concat(lines, "\n")
  if type(setclipboard) == "function" then
    pcall(setclipboard, text)
    print("[recon] " .. #lines .. " remote dicopy ke clipboard")
  else
    print(text)
  end
  return text
end

function recon.help()
  print("recon commands:")
  print("  recon.remotes([filter])      daftar RemoteEvent/RemoteFunction")
  print("  recon.copyRemotes([filter])  copy daftar remote ke clipboard")
  print("  recon.find(pattern)          cari remote by nama/path")
  print("  recon.scripts([filter])      daftar script yang bisa dilihat client")
  print("  recon.src(pattern[, index])  decompile script (index default 1)")
  print("  recon.save(file)             simpan source terakhir ke file")
  print("  recon.hook(true|false)       hook FireServer/InvokeServer, log args + caller")
  print("  recon.logs([n]) / recon.clear()")
  print("  recon.export([n][, file])    copy log ke clipboard / tulis ke file")
  print("  recon.quiet([true|false])    matikan print per hook biar console nggak kepenuhan")
  print("  recon.noise([true|false])    sembunyikan remote analytics/ping bawaan game (default ON)")
  print("  recon.mute([pattern])        mute remote (tanpa argumen: daftar mute)")
  print("  recon.unmute()               hapus semua mute")
  print("  recon.stats([n])             remote paling sering dipanggil (top n, copy ke clipboard)")
  print("  recon.snap()                 dump nilai angka di player (leaderstats/atribut)")
  print("  recon.probe(remote, ...)     fire/invoke lalu print nilai yang berubah")
  print("  recon.autosave([file][,sec]) simpan log ke file otomatis (default recon_log.txt)")
  print("  recon.loadLog([file])        copy isi file log ke clipboard")
  print("  recon.ui([true|false])       panel log in-game (auto-buka; tombol Copy/Save/Clear/Filter)")
  print("  recon.fire(name, ...)        tes fire remote")
  print("  recon.prompts()              daftar ProximityPrompt")
  print("  recon.clicks()               daftar ClickDetector")
end

recon.help()
print("[recon] loaded")

if type(getgenv) == "function" then
  local ok, env = pcall(getgenv)
  if ok and env then
    local old = env.recon
    if old and type(old.ui) == "function" then pcall(old.ui, false) end
    env.recon = recon
  end
end

pcall(recon.ui, true)

return recon

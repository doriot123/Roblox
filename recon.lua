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
  max = 400,
  hookMode = nil,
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
    local args = table.pack(...)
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
      remote = fullName(self),
      method = method,
      args = args,
      caller = caller,
    }
    state.log[#state.log + 1] = entry
    if #state.log > state.max then table.remove(state.log, 1) end
    pcall(print, string.format("[hook %.2f] %s:%s(%s)  <- %s", entry.time, entry.remote, method, fmtArgs(args), caller))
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
        pcall(function()
          print(string.format("[hook]   -> %s", results.n > 0 and fmtArgs(results) or "nil"))
        end)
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
    print(string.format("[%d] %.2f %s:%s(%s)%s  <- %s", i, e.time, e.remote, e.method, fmtArgs(e.args), res, e.caller))
  end
  print(string.format("[recon] %d entri (menampilkan %d terakhir)", #list, #list - start + 1))
end

function recon.clear()
  state.log = {}
  print("[recon] log dibersihkan")
end

function recon.export(n)
  local list = state.log
  local start = math.max(1, #list - (n or 100) + 1)
  local lines = {}
  for i = start, #list do
    local e = list[i]
    local res = ""
    if e.result then
      res = " -> " .. (e.result.n > 0 and fmtArgs(e.result) or "nil")
    end
    lines[#lines + 1] = string.format("%s:%s(%s)%s  <- %s", e.remote, e.method, fmtArgs(e.args), res, e.caller)
  end
  local text = table.concat(lines, "\n")
  if type(setclipboard) == "function" then
    pcall(setclipboard, text)
    print("[recon] " .. #lines .. " entri dicopy ke clipboard")
  else
    print(text)
  end
  return text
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
  print("  recon.logs([n]) / recon.clear() / recon.export([n])")
  print("  recon.fire(name, ...)        tes fire remote")
  print("  recon.prompts()              daftar ProximityPrompt")
  print("  recon.clicks()               daftar ClickDetector")
end

recon.help()
print("[recon] loaded")

if type(getgenv) == "function" then
  local ok, env = pcall(getgenv)
  if ok and env then
    env.recon = recon
  end
end

return recon

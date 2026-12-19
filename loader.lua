local FILES = {
  {
    name = "recon.lua",
    url = "https://raw.githubusercontent.com/doriot123/Roblox/refs/heads/main/recon.lua",
  },
  {
    name = "jax.lua",
    url = "https://raw.githubusercontent.com/doriot123/Roblox/refs/heads/main/jax.lua",
  },
}

local function fetch(name, url)
  local ok, src = pcall(function() return game:HttpGet(url) end)
  if ok and type(src) == "string" and #src > 0 then
    return src
  end
  if type(readfile) == "function" then
    local ok2, data = pcall(readfile, name)
    if ok2 and type(data) == "string" and #data > 0 then
      return data
    end
  end
  error("gagal ambil " .. name .. ": " .. tostring(ok and "respons kosong" or src))
end

for _, file in ipairs(FILES) do
  local src = fetch(file.name, file.url)
  local fn, err = loadstring(src)
  if not fn then
    error("syntax error di " .. file.name .. ": " .. tostring(err))
  end
  local ok, runErr = xpcall(fn, debug.traceback)
  if not ok then
    error("runtime error di " .. file.name .. ": " .. tostring(runErr))
  end
end

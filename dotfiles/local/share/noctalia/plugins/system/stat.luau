noctalia.setUpdateInterval(1000)

local GIB = 1024 ^ 3

local function percent(value)
  return string.format("%.0f%%", value)
end

local function usage(used, total)
  return string.format("%.1f / %.1f GiB", used, total)
end

-- Tooltips cut values off at about 24 characters
local function diskUsage(disk)
  local used = (disk.totalBytes - disk.freeBytes) / GIB
  return string.format("%.0f / %.0f GiB (%s)", used, disk.totalBytes / GIB, percent(disk.usagePercent))
end

local function diskFree(disk)
  return string.format("%.1f GiB", disk.availableBytes / GIB)
end

-- Each returns the bar text, whether it's critical, and the tooltip rows
local stats = {}

function stats.cpu(system)
  local rows = {}
  if system.cpu.freqMhz ~= nil then
    table.insert(rows, { "Frequency", string.format("%.1f GHz", system.cpu.freqMhz / 1000) })
  end
  if system.loadAvg ~= nil then
    table.insert(rows, { "Load (1, 5, 15 min)", string.format("%.2f  %.2f  %.2f", table.unpack(system.loadAvg)) })
  end
  return percent(system.cpu.usagePercent), system.cpu.usagePercent >= 90, rows
end

function stats.memory(system)
  local ram, swap = system.ram, system.swap
  local rows = { { "Memory", usage(ram.usedMb / 1024, ram.totalMb / 1024) } }
  if swap.totalMb > 0 then
    table.insert(rows, { "Swap", usage(swap.usedMb / 1024, swap.totalMb / 1024) })
  end
  return percent(ram.usagePercent), ram.usagePercent >= 90, rows
end

function stats.temperature(system)
  local cpu, gpu = system.cpu.tempC, system.gpu.tempC
  local rows = {}
  if cpu ~= nil then
    table.insert(rows, { "CPU", string.format("%.0f°C", cpu) })
  end
  if gpu ~= nil then
    table.insert(rows, { "GPU", string.format("%.0f°C", gpu) })
  end
  return if cpu ~= nil then string.format("%.0f°C", cpu) else "--", cpu ~= nil and cpu >= 85, rows
end

function stats.disk()
  local home, root = noctalia.diskStats("/home"), noctalia.diskStats("/")
  if home == nil or root == nil then
    return "--", false, {}
  end
  local rows = {
    { "/home", diskUsage(home) },
    { "/", diskUsage(root) },
    { "Free on /", diskFree(root) },
  }
  return diskFree(home), home.usagePercent >= 90, rows
end

local glyphs = { cpu = "cpu-usage", memory = "memory", temperature = "cpu-temperature", disk = "storage" }
local stat = noctalia.getConfig("stat")
barWidget.setGlyph(glyphs[stat])
if stat == "temperature" then
  noctalia.setGpuMonitoring(true)
end

function update()
  local system = noctalia.systemStats()
  if system == nil then
    barWidget.setText("--")
    return
  end
  local text, critical, rows = stats[stat](system)
  barWidget.setText(text)
  barWidget.setTooltip(rows)
  -- on_surface restores the colours set in config.toml
  local color = if critical then "error" else "on_surface"
  barWidget.setColor(color)
  barWidget.setGlyphColor(color)
end

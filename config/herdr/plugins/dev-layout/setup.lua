-- Dev Layout Bootstrap
--
-- Builds a three-pane workspace around the current pane:
--
--   +----------+-------------+
--   | left-top |             |
--   +----------+   right     |
--   | left-bot |  (full ht)  |
--   +----------+-------------+
--
-- Two stacked panes on the left, one full-height pane on the right.
-- All three are plain shells; wire up your own commands per pane.

-- ---------------------------------------------------------------------------
-- Tweakables
-- ---------------------------------------------------------------------------
local RIGHT_WIDTH = 0.5 -- fraction of the total width given to the right pane
local LEFT_SPLIT = 0.5  -- fraction of the left column given to the bottom pane

-- ---------------------------------------------------------------------------
-- Environment
-- ---------------------------------------------------------------------------
local herdr_bin = os.getenv("HERDR_BIN_PATH") or "herdr"
local root_pane = os.getenv("HERDR_PANE_ID") or ""

if root_pane == "" then
  io.stderr:write("missing HERDR_PANE_ID\n")
  os.exit(0)
end

-- ---------------------------------------------------------------------------
-- Helpers (mirrors the herdr example plugin's command handling)
-- ---------------------------------------------------------------------------
local function shell_quote(value)
  value = tostring(value)
  return "'" .. value:gsub("'", "'\\''") .. "'"
end

local function command_string(args)
  local quoted = {}
  for index, value in ipairs(args) do
    quoted[index] = shell_quote(value)
  end
  return table.concat(quoted, " ")
end

local function ok_status(result)
  return result == true or result == 0
end

local function run(args)
  local command = command_string(args) .. " >/dev/null"
  local result, _, code = os.execute(command)
  if ok_status(result) then
    return
  end
  io.stderr:write("command failed: " .. command_string(args) .. "\n")
  os.exit(code or 1)
end

local function capture(args)
  local command = command_string(args) .. " 2>&1"
  local handle = assert(io.popen(command, "r"))
  local output = handle:read("*a")
  local result, _, code = handle:close()
  if not ok_status(result) then
    io.stderr:write("command failed: " .. command_string(args) .. "\n")
    io.stderr:write(output)
    os.exit(code or 1)
  end
  return output
end

local function pane_id_from_json(json)
  return json:match([["pane_id"%s*:%s*"([^"]+)"]])
end

local function herdr(...)
  run({ herdr_bin, ... })
end

local function herdr_capture(...)
  return capture({ herdr_bin, ... })
end

local function split(target, direction, ratio)
  local json = herdr_capture(
    "pane", "split", target,
    "--direction", direction,
    "--ratio", tostring(ratio),
    "--no-focus"
  )
  local pane = pane_id_from_json(json)
  if not pane then
    io.stderr:write("failed to read pane id from split\n")
    io.stderr:write(json .. "\n")
    os.exit(1)
  end
  return pane
end

-- ---------------------------------------------------------------------------
-- Build the layout
-- ---------------------------------------------------------------------------

-- The current pane becomes the top-left pane.
herdr("pane", "rename", root_pane, "left-top")

-- Split it to the right to create the full-height right pane.
local right_pane = split(root_pane, "right", RIGHT_WIDTH)
herdr("pane", "rename", right_pane, "right")

-- Split the left column downward into a bottom-left pane.
local left_bottom = split(root_pane, "down", LEFT_SPLIT)
herdr("pane", "rename", left_bottom, "left-bottom")

print("created dev layout:")
print("  left-top:    " .. root_pane)
print("  left-bottom: " .. left_bottom)
print("  right:       " .. right_pane)

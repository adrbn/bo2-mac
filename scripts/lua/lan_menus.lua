-- LAN play from the game's own menus, in Multiplayer and Zombies.
--
-- runtime/win32/dw_local.cpp serves this file to the game's `execlua` command as "bo2lan.lua", with this copy's
-- join code prepended (`local bo2lanCode = "XXXX-XXXX"`), and runs it every few seconds: the game reloads its menu
-- scripts (after a match, for instance), which drops what this file changed, so each run puts back only what is
-- missing. The menu system refuses new globals, so the state lives in LUI.bo2lan.
--
--   JOIN LAN GAME (main lobby)    opens the game's keyboard; the code typed there goes back to the runtime as
--                                 `execlua bo2lan_join_<code>`, which joins the host's party (bo2_lan_join).
--   CUSTOM GAMES lobby (host)     LAN GAME, a switch remembered between sessions: OFF, nothing on the network reaches
--                                 the game; on, the line shows the code to give the other players. With Tailscale,
--                                 a TAILSCALE line gives the code for players on the tailnet, wherever they are.
--   The network                   open only while the host's LAN GAME is on or a code was typed in JOIN LAN GAME,
--                                 closed again back at the main menu (bo2lan_open / bo2lan_close, dw_local.cpp).
--   "0 Online"                    hidden: it counts players on Activision's servers, which this port never contacts.
local LUI = rawget(_G, "LUI")
local Engine = rawget(_G, "Engine")
local UIExpression = rawget(_G, "UIExpression")
local CoD = rawget(_G, "CoD")
if not (LUI and LUI.createMenu and Engine and CoD and CoD.MainLobby and CoD.PrivateGameLobby) then
  return false
end
local state = rawget(LUI, "bo2lan")
if not state then
  state = {wrappers = {}}
  rawset(LUI, "bo2lan", state)
end
state.code = bo2lanCode
state.overlayCode = bo2lanOverlayCode
state.hostOn = bo2lanHost

local KEYBOARD_TYPE = 7 -- a plain text field (CoD.KEYBOARD_TYPE_TEXT_MESSAGE)
local JOIN_EVENT = "bo2lan_join_with_code"

local function log(text)
  local hex = ""
  for i = 1, math.min(#text, 400) do hex = hex .. string.format("%02x", string.byte(text, i)) end
  Engine.Exec(0, "execlua bo2lanlog_" .. hex)
end

local function safely(f, ...)
  local ok, err = pcall(f, ...)
  if not ok then pcall(log, "error: " .. tostring(err)) end
end

-- Replaces tbl[key] with make(original) once; again only after the game has put its own function back.
local function wrapField(tbl, key, make)
  if type(tbl) ~= "table" or type(tbl[key]) ~= "function" then return end
  local mine = state.wrappers[tbl]
  if mine and mine[key] == tbl[key] then return end
  local wrapper = make(tbl[key])
  tbl[key] = wrapper
  if not mine then
    mine = {}
    state.wrappers[tbl] = mine
  end
  mine[key] = wrapper
end

local function openKeyboard(controller, title)
  state.controller = controller
  -- the last argument is the buffer size, terminator included: 16 leaves room for "XXXX-XXXX" and stray spaces.
  Engine.Exec(controller, "ui_keyboard_new " .. KEYBOARD_TYPE .. " \"" .. title .. "\" \"\" 16")
end

-- The runtime's answer to a code (dw_local.cpp): false when the code does not decode to a local address. The
-- game's own error popup says so; it opens over the menu that holds the JOIN LAN GAME button.
local function showJoinResult(ok)
  if ok then return end
  local menu = state.pane
  while menu and not menu.openPopup do menu = menu:getParent() end
  if not menu then return log("invalid code, no menu for the popup") end
  local popup = menu:openPopup("Error", state.controller or 0)
  popup:setMessage("That code does not match a game on your network. Check the code in the host's CUSTOM GAMES lobby and try again.")
  popup.anyControllerAllowed = true
  popup.callingMenu = menu
end
state.joinResult = function(ok) safely(showJoinResult, ok) end

local function onKeyboardInput(self, event)
  if event.type ~= KEYBOARD_TYPE or not state.waitingForCode then return end
  state.waitingForCode = false
  local code = string.gsub(string.upper(event.input or ""), "[^%w]", "")
  if code == "" then return end
  log("join code typed: " .. code)
  Engine.Exec(event.controller or state.controller or 0, "execlua bo2lan_join_" .. code)
end

-- priority: right under CUSTOM GAMES (3 in Multiplayer, 4 in Zombies).
local function addJoinButton(pane, priority)
  local list = pane.body and pane.body.buttonList
  if not list then return end
  local button = list:addButton("JOIN LAN GAME", nil, priority)
  button.hintText = "Join a game on your local network with the code the host's lobby shows."
  button:setActionEventName(JOIN_EVENT)
  pane:registerEventHandler(JOIN_EVENT, function(self, event)
    state.waitingForCode = true
    state.pane = self
    openKeyboard(event.controller or 0, "ENTER THE HOST'S CODE")
  end)
  pane:registerEventHandler("ui_keyboard_input", onKeyboardInput)
end

local function codeOrOff(code)
  return state.hostOn and tostring(code) or "OFF"
end

-- One line each: a second line would run onto the map picture under the list.
local function lanGameHint()
  return state.hostOn and "Give this code to players on your network." or "Let players on your network join you."
end

local function tailscaleHint()
  return state.hostOn and "Give this code to players on your Tailscale." or "Let players on your Tailscale join you."
end

-- A row laid out like GAME RECORDING: the label on the left, the value in the column on the right (GAME RECORDING's
-- in Multiplayer, 100 from the right edge; DIFFICULTY's in Zombies, 220 from the left edge).
local function addValueRow(list, label)
  local button = list:addButton(label)
  local zombies = CoD.isZombie == true
  local value = LUI.UIText.new({
    leftAnchor = zombies, rightAnchor = not zombies, left = zombies and 220 or -100, right = zombies and 420 or 60,
    topAnchor = false, bottomAnchor = false,
    top = -CoD.textSize.Condensed / 2, bottom = CoD.textSize.Condensed / 2,
    font = CoD.fonts.Condensed, alignment = LUI.Alignment.Left,
  })
  button:addElement(value)
  return button, value
end

-- The host's switch, last in the CUSTOM GAMES list: LAN GAME with this Mac's code, and TAILSCALE with its code on the
-- Tailscale network when it has one. Enter on either turns LAN play on or off.
local function addLanGameButton(pane)
  local list = pane.body and pane.body.buttonList
  if not list then return end
  if not CoD.PrivateGameLobby.IsHost(pane, pane.panelManager.m_ownerController) then return end
  local rows = {{"LAN GAME", state.code, lanGameHint}}
  if state.overlayCode then table.insert(rows, {"TAILSCALE", state.overlayCode, tailscaleHint}) end
  local shown = {}
  local function refresh()
    for _, r in ipairs(shown) do
      r.value:setText(codeOrOff(r.code))
      r.button.hintText = r.hint()
    end
  end
  local function toggle(self, event)
    state.hostOn = not state.hostOn
    Engine.Exec(event.controller or 0, "execlua bo2lan_host_" .. (state.hostOn and "1" or "0"))
    safely(refresh)
    local hint = list.hintText                                       -- Zombies' list shows the focused row's hint
    if hint and hint.setText then hint:setText(self.hintText) end
  end
  for _, row in ipairs(rows) do
    local button, value = addValueRow(list, row[1])
    button:registerEventHandler("button_action", toggle)
    table.insert(shown, {button = button, value = value, code = row[2], hint = row[3]})
  end
  refresh()
  Engine.Exec(0, "execlua bo2lan_open")   -- opens only when the switch is on
end

-- A Zombies guest's lobby has no buttons at all (nothing to set up without classes): say what it is waiting for.
local function addGuestNote(pane)
  local list = pane.body and pane.body.buttonList
  if not list or CoD.isZombie ~= true then return end
  if CoD.PrivateGameLobby.IsHost(pane, pane.panelManager.m_ownerController) then return end
  local note = LUI.UIText.new({
    leftAnchor = true, rightAnchor = true, left = 0, right = 0,
    topAnchor = true, bottomAnchor = false, top = 0, bottom = CoD.textSize.Condensed,
    font = CoD.fonts.Condensed, alignment = LUI.Alignment.Left,
  })
  note:setText("Waiting for the host to start the game.")
  list:addElement(note)
end

-- Back at the main menu: nothing to host or join, the network closes (unless this copy is in another's party).
local function closeNetwork()
  if UIExpression.PrivatePartyHost() == 0 or Engine.IsJoiningAnotherParty() == 1 then return end
  Engine.Exec(0, "execlua bo2lan_close")
end

-- Other scripts served with this one (scripts/lua/unc_menus.lua) add their rows through LUI.bo2lan.hooks instead of
-- wrapping the same functions: two scripts that each put their wrapper back every few seconds would stack wrappers.
local function runHooks(kind, pane)
  for _, hook in pairs(state.hooks or {}) do
    if type(hook[kind]) == "function" then safely(hook[kind], pane) end
  end
end

local function install()
  -- "0 Online" under the MULTIPLAYER menu counts players on Activision's servers, which this port never contacts.
  wrapField(CoD.Menu, "GetOnlinePlayerCountText", function()
    return function() return "" end
  end)
  for key, priority in pairs({PopulateButtons_Multiplayer = 3.5, PopulateButtons_Zombie = 4.5}) do
    wrapField(CoD.MainLobby, key, function(original)
      return function(pane, ...)
        local result = original(pane, ...)
        safely(addJoinButton, pane, priority)
        runHooks("mainLobby", pane)
        safely(closeNetwork)
        return result
      end
    end)
  end
  wrapField(CoD.PrivateGameLobby, "PopulateButtons", function(original)
    return function(pane, ...)
      local result = original(pane, ...)
      safely(addLanGameButton, pane)
      safely(addGuestNote, pane)
      runHooks("privateLobby", pane)
      return result
    end
  end)
end

safely(install)
if not state.announced then
  state.announced = true
  log("lan_menus installed, code " .. tostring(state.code))
end
return true

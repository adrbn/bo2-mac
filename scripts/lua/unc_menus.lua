-- UNC ONLINE: online play through Unbound Network Crossplay (https://unc-bo2.fun/), in Multiplayer and Zombies.
--
-- runtime/win32/dw_local.cpp serves this file as "bo2lanunc.lua" when BO2_UNC_INDEX names a directory, and runs it
-- every few seconds after scripts/lua/lan_menus.lua. It adds its rows through LUI.bo2lan.hooks (lan_menus.lua), never
-- by wrapping the menus itself. The state lives in LUI.bo2unc (the menu system refuses new globals).
--
--   UNC ONLINE (main lobby)        the server browser: the lobbies UNC lists, with players, ping and a PIN mark;
--                                  REFRESH; select joins (a private lobby asks for its PIN first).
--   UNC ONLINE (host, CUSTOM GAMES) a switch: on, this lobby is listed on UNC (map, mode, players) while it is hosted.
--   UNC ONLINE (guest lobby)       a line saying the lobby came through UNC.
-- "UNC" stays on screen while browsing, while a join is on its way and in the lobby, as UNC's integration rules ask.
--
-- Requests go to the runtime as `execlua bo2lanunc_<request>` (dw_local.cpp unc_request); bo2lanunc_state answers
-- with LUI.bo2unc.snap: list state, rows {id, ping, info}, count, join state and refusal, host listing.
local LUI = rawget(_G, "LUI")
local Engine = rawget(_G, "Engine")
local UIExpression = rawget(_G, "UIExpression")
local CoD = rawget(_G, "CoD")
if not (LUI and LUI.createMenu and Engine and CoD and CoD.Menu and CoD.ButtonList and CoD.MainLobby) then
  return false
end
local lan = rawget(LUI, "bo2lan")
if not lan then return false end            -- lan_menus.lua runs first and owns the hooks
local state = rawget(LUI, "bo2unc")
if not state then
  state = {snap = {}, hosting = false, pins = {}}
  rawset(LUI, "bo2unc", state)
end

local BROWSER = "BO2UNCBrowser"
local KEYBOARD_TYPE = 7                       -- a plain text field, as lan_menus.lua
local MODE = CoD.isZombie == true and "zm" or "mp"
local IDLE, WAITING, DONE, FAILED = 0, 1, 2, 3

local function hex(text)
  local out = {}
  for i = 1, #text do out[i] = string.format("%02x", string.byte(text, i)) end
  return table.concat(out)
end

local function request(controller, what)
  Engine.Exec(controller or 0, "execlua bo2lanunc_" .. what)
end

local function log(text)
  pcall(Engine.Exec, 0, "execlua bo2lanlog_" .. hex("unc: " .. string.sub(text, 1, 380)))
end

local function safely(f, ...)
  local ok, err = pcall(f, ...)
  if not ok then log("error: " .. tostring(err)) end
end

-- \key\value from an info string.
local function info(text, key)
  return string.match(text or "", "\\" .. key .. "\\([^\\]*)") or ""
end

local function dvar(name)
  local ok, v = pcall(UIExpression.DvarString, nil, name)
  return ok and type(v) == "string" and v or ""
end

-- ---- the browser ----
local function rows()
  local out = {}
  for _, r in ipairs(state.snap.rows or {}) do
    local i = r[3] or ""
    table.insert(out, {
      id = r[1], ping = r[2] or -1, host = info(i, "hostname"), map = info(i, "mapname"),
      mode = info(i, "gametype"), players = info(i, "players"), max = info(i, "max"),
      match = info(i, "state") == "match", lock = info(i, "lock") == "1", plat = info(i, "plat"),
    })
  end
  return out
end

local function mapName(map)
  local ok, name = pcall(function() return Engine.Localize(UIExpression.TableLookup(nil, UIExpression.GetCurrentMapTableName(), 0, map, 3)) end)
  return ok and type(name) == "string" and name ~= "" and name or map
end

local function rowText(r)
  local ping = r.ping >= 0 and (tostring(r.ping) .. " ms") or "-"
  return (r.lock and "[PIN] " or "") .. r.host .. "   " .. mapName(r.map) .. "   " .. r.mode .. "   " ..
         r.players .. "/" .. r.max .. "   " .. ping
end

local function statusText()
  local s = state.snap
  if s.configured == false then return "UNC ONLINE: the directory does not answer yet." end
  local head = "UNC ONLINE"
  if s.counted then head = head .. string.format(": %d players online, %d lobbies", s.online or 0, s.lobbies or 0) end
  if s.list == WAITING then return head .. ". Asking UNC for lobbies ..." end
  if s.list == FAILED then return head .. ". " .. (s.listError ~= "" and s.listError or "UNC did not answer.") end
  if #(s.rows or {}) == 0 then return head .. ". No lobbies right now: host one from CUSTOM GAMES, or refresh." end
  return head
end

local function joinText()
  local s = state.snap
  if not state.joining then return "" end
  if s.join == WAITING then return "UNC ONLINE: joining " .. (state.joiningName or "") .. " ..." end
  if s.join == DONE then return "UNC ONLINE: host found, joining its lobby ..." end
  if s.join == FAILED then
    if s.joinCode == "locked" then return "This lobby is private: enter its PIN." end
    if s.joinCode == "badpin" then return "Wrong PIN. Try again." end
    return "Could not join: " .. ((s.joinError ~= "" and s.joinError) or "UNC did not answer.")
  end
  return ""
end

local function askPin(controller, r)
  state.pinFor = r
  state.controller = controller
  Engine.Exec(controller, "ui_keyboard_new " .. KEYBOARD_TYPE .. " \"PIN FOR " .. string.upper(r.host) .. "\" \"\" 8")
end

local function join(controller, r, pin)
  if r.match then
    state.notice = "That lobby is in a match: joining a running match comes later. Pick a waiting lobby."
    return
  end
  state.joining, state.joiningName, state.joinRow = true, r.host, r
  request(controller, "join_" .. r.id .. ((pin and pin ~= "") and ("_" .. pin) or ""))
  log("join " .. r.id .. (pin and " with PIN" or ""))
end

local function onKeyboard(self, event)
  if event.type ~= KEYBOARD_TYPE or not state.pinFor then return end
  local r = state.pinFor
  state.pinFor = nil
  local pin = string.gsub(event.input or "", "[^%d]", "")
  if pin == "" then return end
  state.pins[r.id] = pin
  join(event.controller or state.controller or 0, r, pin)
end

LUI.createMenu[BROWSER] = function(controller)
  local menu = CoD.Menu.New(BROWSER)
  menu:setOwner(controller)
  if menu.addLargePopupBackground then menu:addLargePopupBackground() end
  menu:addTitle("UNC ONLINE  SERVER BROWSER")
  menu:addBackButton()
  menu:addSelectButton()
  local top = CoD.Menu.TitleHeight
  local function line(y, r, g, b)
    local t = LUI.UIText.new({leftAnchor = true, rightAnchor = true, left = 0, right = 0, topAnchor = true,
      bottomAnchor = false, top = y, bottom = y + CoD.textSize.Default, font = CoD.fonts.Default,
      alignment = LUI.Alignment.Left, red = r, green = g, blue = b})
    menu:addElement(t)
    return t
  end
  local status = line(top + 4, 1, 1, 1)
  local joining = line(top + 32, 1, 0.56, 0.15)
  local list
  local shown = nil
  local function build()
    if list then list:close() end
    list = CoD.ButtonList.new({leftAnchor = true, rightAnchor = false, left = 0, right = 760,
      topAnchor = true, bottomAnchor = true, top = top + 64, bottom = 0})
    menu.buttonList = list
    menu:addElement(list)
    local again = list:addButton("REFRESH")
    again.hintText = "Ask UNC for the list again. To host, turn UNC ONLINE on in your CUSTOM GAMES lobby."
    again:registerEventHandler("button_action", function(self, event)
      request(event.controller or controller, "list_" .. MODE)
      request(event.controller or controller, "count")
      return true
    end)
    for _, r in ipairs(rows()) do
      local b = list:addButton(rowText(r))
      b.hintText = (r.match and "In a match. " or "Waiting in its lobby. ") .. "Platform: " ..
                   (r.plat ~= "" and r.plat or "unknown") .. (r.lock and ". Private: asks for a PIN." or ".")
      b:registerEventHandler("button_action", function(self, event)
        local c = event.controller or controller
        if r.lock and not state.pins[r.id] then askPin(c, r) else join(c, r, state.pins[r.id]) end
        return true
      end)
    end
    list:processEvent({name = "gain_focus", controller = controller})
  end
  local ticks, pinged = 0, false
  menu:registerEventHandler("bo2unc_poll", function(self, event)
    safely(function()
      ticks = ticks + 1
      request(controller, "state")
      if not pinged and state.snap.list == DONE then pinged = true; request(controller, "ping") end   -- once a list
      if state.snap.list == WAITING then pinged = false end
      if ticks % 80 == 0 then request(controller, "list_" .. MODE); request(controller, "count") end   -- 20 s
      status:setText(statusText())
      local s = state.snap
      local key = tostring(s.list) .. ":" .. #(s.rows or {})
      local answered = 0                                    -- rebuilt as pings arrive, not at every poll
      for _, r in ipairs(s.rows or {}) do if (r[2] or -1) >= 0 then answered = answered + 1 end end
      key = key .. ":" .. answered
      if s.list ~= WAITING and key ~= shown then shown = key; build() end
      local jt = state.notice or joinText()
      joining:setText(jt)
      if state.joining and s.join == FAILED then
        state.joining = false
        local r = state.joinRow
        if r and (s.joinCode == "locked" or s.joinCode == "badpin") then state.pins[r.id] = nil; askPin(controller, r) end
      end
      if state.joining and s.join == DONE then state.joining = false; state.viaUnc = true end
    end)
    return true
  end)
  menu:registerEventHandler("ui_keyboard_input", onKeyboard)
  menu:addElement(LUI.UITimer.new(250, "bo2unc_poll", false, menu))
  state.notice, state.joining = nil, false
  request(controller, "open")
  request(controller, "list_" .. MODE)
  request(controller, "count")
  request(controller, "presence_" .. MODE .. "_menu")
  build()
  return menu
end

-- ---- the main lobby's button ----
local OPEN_EVENT = "bo2unc_open_browser"
local function addBrowserButton(pane)
  local list = pane.body and pane.body.buttonList
  if not list then return end
  local priority = CoD.isZombie == true and 4.4 or 3.4      -- above JOIN LAN GAME (lan_menus.lua)
  local button = list:addButton("UNC ONLINE", nil, priority)
  button.hintText = "Play online through Unbound Network Crossplay: browse and join lobbies on every platform."
  button:setActionEventName(OPEN_EVENT)
  pane:registerEventHandler(OPEN_EVENT, function(self, event)
    local menu = self
    while menu and not menu.openPopup do menu = menu:getParent() end
    if menu then menu:openPopup(BROWSER, event.controller or 0) end
  end)
  -- back at the main lobby: this copy no longer hosts a UNC lobby
  if state.hosting then state.hosting = false; request(0, "unhost") end
  request(0, "presence_" .. MODE .. "_menu")
end

-- ---- the host's switch and the guest's line (CUSTOM GAMES lobby) ----
local function hostInfo()
  local name = dvar("name")
  if name == "" then name = "Mac host" end
  local players, max = 1, 0
  pcall(function() players, max = Engine.PartyGetPlayerCount(), Engine.PartyGetMaxPlayerCount() end)
  -- the runtime adds protocol, mode, platform and player id; no PIN: bo2-mac lists public lobbies only for now
  return "\\hostname\\" .. string.gsub(name, "[\\\n\"]", "") .. "\\mapname\\" .. dvar("ui_mapname") ..
         "\\gametype\\" .. dvar("ui_gametype") .. "\\players\\" .. tostring(players or 1) ..
         "\\max\\" .. tostring(max or 0) .. "\\state\\lobby"
end

local function publish()
  if not state.hosting then return end
  local text = hostInfo()
  if text ~= state.sentInfo then state.sentInfo = text; request(0, "host_" .. hex(text)) end
end

local function addHostSwitch(pane)
  local list = pane.body and pane.body.buttonList
  if not list then return end
  local isHost = CoD.PrivateGameLobby.IsHost(pane, pane.panelManager.m_ownerController)
  if not isHost and not state.viaUnc then return end          -- a LAN guest's lobby stays as lan_menus.lua made it
  local zombies = CoD.isZombie == true
  local function valueText()
    if not state.hosting then return "OFF" end
    return state.snap.listed and "LISTED" or "LISTING ..."
  end
  local button = list:addButton("UNC ONLINE")
  local value = LUI.UIText.new({
    leftAnchor = zombies, rightAnchor = not zombies, left = zombies and 220 or -100, right = zombies and 420 or 60,
    topAnchor = false, bottomAnchor = false, top = -CoD.textSize.Condensed / 2, bottom = CoD.textSize.Condensed / 2,
    font = CoD.fonts.Condensed, alignment = LUI.Alignment.Left,
  })
  button:addElement(value)
  if not isHost then
    value:setText("JOINED")
    button.hintText = "You joined this lobby through Unbound Network Crossplay."
    return
  end
  button.hintText = "List this lobby on Unbound Network Crossplay: players on every platform can find and join it."
  value:setText(valueText())
  button:registerEventHandler("button_action", function(self, event)
    state.hosting = not state.hosting
    state.sentInfo = nil
    if state.hosting then
      request(event.controller or 0, "open")
      publish()
      request(event.controller or 0, "presence_" .. MODE .. "_host")
    else
      request(event.controller or 0, "unhost")
      request(event.controller or 0, "presence_" .. MODE .. "_lobby")
    end
    value:setText(valueText())
  end)
  value:registerEventHandler("bo2unc_lobby_poll", function(self, event)
    safely(function()
      request(0, "state")
      publish()
      self:setText(valueText())
    end)
    return true
  end)
  value:addElement(LUI.UITimer.new(1000, "bo2unc_lobby_poll", false, value))
end

lan.hooks = lan.hooks or {}
lan.hooks.unc = {mainLobby = addBrowserButton, privateLobby = addHostSwitch}
-- every run: a listed lobby keeps its info current (players joining, the map or mode changing)
safely(publish)
if not state.announced then
  state.announced = true
  log("unc_menus installed")
end
return true

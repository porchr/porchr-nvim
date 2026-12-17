-- 글 두 언어 검사: init.lua를 가짜 porchr로 언어마다 읽어서 키 설명·묶음 이름·알림을 모은다.
-- 돌리기: 이 저장소 폴더에서 `lua tests/i18n.lua` (Lua 5.4: porchr-ui가 넣은 mlua lua54와 같다). 문제가 있으면 끝 코드 1
-- 보는 것: 영어에 한글이 없다, 두 언어의 키맵·묶음이 같고 설명이 둘 다 있거나 둘 다 없다, 두 언어가 같은 설명은 정한 것만,
-- porchr.lang이 없거나 모르는 값이면 영어

local root = (arg and arg[0] or ""):match("^(.*)/tests/[^/]*$") or "."
local entry = root .. "/init.lua"
local THREE = "[\224-\239][\128-\191][\128-\191]" -- UTF-8 3바이트 글자 (한글 음절·자모가 여기 든다)

local function has_hangul(s)
  for c in s:gmatch(THREE) do
    local b1, b2, b3 = c:byte(1, 3)
    local cp = (b1 - 0xE0) * 4096 + (b2 - 0x80) * 64 + (b3 - 0x80)
    if cp >= 0xAC00 and cp <= 0xD7A3 or cp >= 0x3131 and cp <= 0x318E then return true end
  end
  return false
end

-- 가짜 porchr: init.lua가 부르는 것만. lang = nil이면 porchr.lang이 없다
local function load_with(lang)
  local got = { maps = {}, groups = {}, notes = {}, handlers = {} }
  local p = {
    opt = {},
    mode = { define = function() end, set = function() end },
    keymap = {
      set = function(modes, keys, target, opts)
        if type(modes) == "string" then modes = { modes } end
        local desc, win = opts, nil
        if type(opts) == "table" then desc, win = opts.desc, opts.win end
        for _, m in ipairs(modes) do
          got.maps[m .. " " .. keys .. " " .. (win or "")] = desc or false
        end
      end,
      group = function(keys, name) got.groups[keys] = name end,
    },
    state = function() return { focus = "input" } end,
    action = function() end,
    on = function(event, f) got.handlers[event] = f end,
    notify = function(msg) table.insert(got.notes, msg) end,
  }
  if lang ~= nil then p.lang = function() return lang end end
  _G.porchr = p
  dofile(entry)
  _G.porchr = nil
  -- 플러그인이 내는 알림: 멈춘 턴 (지난 이벤트를 다시 받는 동안은 알리지 않으니 seq가 있다: state()에 replay_seq가 없으면 0)
  got.handlers.turn_ended({ seq = 1, payload = { stopReason = "cancelled" } })
  got.handlers.turn_ended({ seq = 2, payload = { stopReason = "end_turn" } })
  return got
end

local problems = {}
local function bad(fmt, ...) table.insert(problems, string.format(fmt, ...)) end

local function texts(got)
  local out = {}
  for k, d in pairs(got.maps) do if d then out["키 " .. k] = d end end
  for k, n in pairs(got.groups) do out["묶음 " .. k] = n end
  for i, m in ipairs(got.notes) do out["알림 " .. i] = m end
  return out
end

local ko, en = load_with("ko"), load_with("en")
local ko_t, en_t = texts(ko), texts(en)

-- 영어에 한글이 없다
for k, s in pairs(en_t) do
  if has_hangul(s) then bad("영어에 한글: %s = %q", k, s) end
end
-- 두 언어의 키맵·묶음·알림이 같고, 설명은 둘 다 있거나 둘 다 없다
for _, side in ipairs({ { ko.maps, en.maps, "ko", "en" }, { en.maps, ko.maps, "en", "ko" } }) do
  for k, d in pairs(side[1]) do
    local other = side[2][k]
    if other == nil then bad("%s에만 있는 키맵: %s", side[3], k)
    elseif (d == false) ~= (other == false) then bad("한 언어에만 설명: %s (%s %q)", k, side[3], tostring(d)) end
  end
end
for k in pairs(ko.groups) do if en.groups[k] == nil then bad("ko에만 있는 묶음: %s", k) end end
for k in pairs(en.groups) do if ko.groups[k] == nil then bad("en에만 있는 묶음: %s", k) end end
if #ko.notes ~= #en.notes then bad("알림 수가 다르다: ko %d, en %d", #ko.notes, #en.notes) end
if #ko.notes ~= 1 then bad("멈춘 턴만 알린다: 알림 %d개", #ko.notes) end
-- 두 언어가 같은 설명은 정한 것만: 모드 이름, 사용자가 정한 말 buffer·window (한국어 글에서도 그대로 쓴다. 다른 글은 L로 옮긴다).
-- 한국어에 L 없이 영어를 적으면 여기서 걸린다
local SAME = { NORMAL = true, INSERT = true, buffer = true, window = true }
for k, s in pairs(ko_t) do
  if en_t[k] == s and not SAME[s] then bad("두 언어가 같다 (L(한국어, 영어)로): %s = %q", k, s) end
  if en_t[k] ~= s and not has_hangul(s) and not SAME[s] then bad("한국어 쪽에 한글이 없다 (L의 순서가 바뀌었나): %s = %q", k, s) end
end
-- porchr.lang이 없거나(옛 porchr-ui) 모르는 값이면 영어
for _, lang in ipairs({ false, "fr" }) do
  local t = texts(load_with(lang or nil))
  for k, s in pairs(en_t) do
    if t[k] ~= s then bad("lang %s이면 영어여야 한다: %s = %q", tostring(lang or "없음"), k, tostring(t[k])) end
  end
end

local n = 0
for _ in pairs(en_t) do n = n + 1 end
if #problems > 0 then
  table.sort(problems)
  io.stderr:write("글 두 언어 문제 " .. #problems .. "개:\n  " .. table.concat(problems, "\n  ") .. "\n")
  os.exit(1)
end
print(string.format("PASS 글 두 언어: 글 %d개 (키 설명·묶음 이름·알림)", n))

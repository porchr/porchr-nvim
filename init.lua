-- porchr-nvim: porchr-ui를 nvim처럼 다루는 기본 플러그인 (ADR-0007, ADR-0011, ADR-0016).
-- 설치: porchr 설치 스크립트가 ~/.local/share/porchr/plugins/porchr-nvim/ 에 깔고, 설정이 없으면 porchr-ui가 켠다.
-- 개발: porchr ui --plugin <이 폴더>   (또는 이 파일. 설치된 것 대신 이것을 읽는다)
-- API: porchr-ui/src/plugin.rs 맨 위 주석 (플러그인 API 2, P3까지 바뀔 수 있다).
-- 키는 LazyVim 관례를 따른다 (porchr-meta/docs/ui-overhaul.md 6장). leader(Space)를 누르고 잠깐 있으면 which-key 창이 뜨고,
-- 전체 키는 Space sk로 본다. 그래서 바닥 안내 줄은 끈다.
-- 내장 전역 키(Ctrl+Q, Ctrl+X, Tab 등)는 끈다. 입력창 글 편집 키(Enter 보내기, Alt·Shift+Enter, BS, 화살표 등)는 porchr-ui 것이 남는다.
-- 키 제약: F키를 쓰지 않는다. Option+숫자는 AeroSpace가 쓴다.

local p = porchr

p.opt.leader = " "
-- 한글 입력 상태에서도 normal 모드 키가 먹게, 두벌식 자모를 같은 자리의 영문 키로 바꾼다 (ㅓ→j, ㅏ→k, ㅎ→g, Space ㅂㅂ = Space qq).
-- 한계: Shift가 사라지는 자리가 있다 (G도 ㅎ). 조합 중인 글자가 늦게 오는 문제는 못 푼다 (porchr-meta/docs/p0-prototype.md S9)
p.opt.hangul_keys = true
p.opt.builtin_keys = false
p.opt.hintline = false
p.opt.timeoutlen = 300

p.mode.define("normal", { label = "NORMAL", focus = "transcript", input = false, cursor = "block" })
p.mode.define("insert", { label = "INSERT", focus = "input", input = true, cursor = "bar" })
p.mode.set("normal")

local n, i = "normal", "insert"
local map = p.keymap.set
local group = p.keymap.group

-- 모드
map(n, "i", "mode.insert", "입력")
map(n, "a", "mode.insert", "입력")
map(i, "<Esc>", "mode.normal", "NORMAL")
-- insert에서 Enter는 보내기, Alt·Shift+Enter는 줄바꿈 (porchr-ui 입력창 키). 보낸 뒤에도 insert에 남는다

-- 대화 기록: 블록 단위 (본문 vim 모드는 단계 4 묶음 D)
map(n, "j", "block.next")
map(n, "k", "block.prev")
map(n, "}", "block.next")
map(n, "{", "block.prev")
map(n, "gg", "block.first")
map(n, "G", "block.last")
map(n, "<C-d>", "block.page_down")
map(n, "<C-u>", "block.page_up")
map(n, "za", "block.toggle")
map(n, "<CR>", "block.toggle")

-- 에이전트 (LazyVim의 <leader>a = AI 묶음).
-- 답 창(권한 요청·질문·계획 승인)은 ↑↓·Ctrl+N/P·숫자·Enter·Esc를 이 키맵보다 먼저 받는다.
-- 답 창에 있을 때 j/k(block.next/prev)는 답 줄을 옮긴다. y/n은 묶지 않는다: 한글 상태의 ㅛ/ㅜ는 Enter와 같이 와서
-- 엉뚱한 답이 될 수 있다 (porchr-meta/docs/p0-prototype.md 9장)
group("<leader>a", "에이전트")
map(n, "<leader>aa", "ask.focus", "답 창으로")
map(n, "<leader>ac", "agent.cancel", "턴 멈추기")
map(n, "<leader>aj", "session.next_waiting", "답 대기 세션으로")
map(n, "<leader>ar", "core.reconnect", "코어 다시 붙기")

-- 세션 (LazyVim의 버퍼 자리: <leader>, 바꾸기, [b ]b, <leader>bb, <leader>e 탐색기, <leader>fn 새 파일)
map(n, "<leader>,", "session.pick", "세션 고르기")
map(n, "<leader>e", "side.toggle", "세션 목록")
group("[", "이전")
group("]", "다음")
map(n, "[b", "session.prev", "이전 세션")
map(n, "]b", "session.next", "다음 세션")
group("<leader>b", "세션")
map(n, "<leader>bb", "session.other", "바로 전 세션")
group("<leader>f", "새로 만들기")
map(n, "<leader>fn", "session.new", "새 세션")

-- 찾기·알림·나가기
group("<leader>s", "찾기")
map(n, "<leader>sk", "keymap.list", "키맵 목록")
map(n, "<leader>n", "notify.history", "지난 알림")
group("<leader>q", "나가기")
map(n, "<leader>qq", "quit", "나가기")
group("g", "가기")
group("z", "접기")

-- 상태줄: 모드 │ 세션 상태 │ 로그인 │ 권한 모드 │ 문맥 │ 사용률 │ MCP 연결 중 │ 답 대기 │ 다른 세션 대기 │ 연결
-- (단계 4 묶음 B에서 대화 맨 아래의 에이전트 줄로 바뀐다)
local function pct(v)
  if v == nil then return "?" end
  return string.format("%d%%", math.floor(v * 100 + 0.5))
end

p.statusline(function(s)
  local parts = { " " .. (s.mode_label or "?"), s.session_state or "?" }
  if s.login == "subscription" then
    table.insert(parts, "구독")
  elseif s.login then
    table.insert(parts, s.login)
  end
  if s.permission_mode then table.insert(parts, "권한 " .. s.permission_mode) end
  if s.context then table.insert(parts, "문맥 " .. pct(s.context)) end
  if s.rate_limit then table.insert(parts, "5h " .. pct(s.rate_limit.five_hour) .. " 7d " .. pct(s.rate_limit.seven_day)) end
  if s.mcp_pending > 0 then table.insert(parts, "MCP 연결 중 " .. s.mcp_pending) end
  if s.pending > 0 then
    local what = ({ permission = "권한 대기", plan = "계획 승인 대기", question = "질문 대기" })[s.ask_kind] or "답 대기"
    table.insert(parts, what .. " " .. s.pending .. " (Space aa)")
  end
  if s.waiting_others > 0 then table.insert(parts, "다른 세션 대기 " .. s.waiting_others .. " (Space aj)") end
  if not s.connected then table.insert(parts, "코어 끊김 (Space ar)") end
  return table.concat(parts, " │ ") .. " "
end)

-- 코어 이벤트: 멈춘 턴은 알려 준다. 이벤트는 코어가 보낸 모양 그대로다 (payload 필드는 camelCase)
p.on("turn_ended", function(ev)
  if ev.payload.stopReason == "cancelled" then
    p.notify("턴을 멈췄다 (porchr-nvim)")
  end
end)

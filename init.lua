-- porchr-nvim: porchr-ui를 nvim처럼 다루는 기본 플러그인 (ADR-0007, ADR-0011).
-- 설치: porchr 설치 스크립트가 ~/.local/share/porchr/plugins/porchr-nvim/ 에 깔고, 설정이 없으면 porchr-ui가 켠다.
-- 개발: porchr ui --plugin <이 폴더>   (또는 이 파일. 설치된 것 대신 이것을 읽는다)
-- API: porchr-ui/src/plugin.rs 맨 위 주석 (플러그인 API 1, P3까지 바뀔 수 있다).
--      묶지 않은 키는 porchr-ui 내장 키맵으로 넘어간다 (Tab, Ctrl+X, Ctrl+Q 등)
-- 키 제약: F키를 쓰지 않는다. Option+숫자는 AeroSpace가 쓴다.

local p = porchr

p.opt.leader = " "
-- 한글 입력 상태에서도 normal 모드 키가 먹게, 두벌식 자모를 같은 자리의 영문 키로 바꾼다 (ㅓ→j, ㅏ→k, ㅎ→g).
-- 한계: Shift가 사라지는 자리가 있다 (G도 ㅎ). 조합 중인 글자가 늦게 오는 문제는 못 푼다 (porchr-meta/docs/p0-prototype.md S9)
p.opt.hangul_keys = true

p.mode.define("normal", { label = "NORMAL", focus = "transcript", input = false, cursor = "block" })
p.mode.define("insert", { label = "INSERT", focus = "input", input = true, cursor = "bar" })
p.mode.set("normal")

local n, i = "normal", "insert"

-- 모드
p.keymap.set(n, "i", "mode.insert", "입력")
p.keymap.set(n, "a", "mode.insert", "입력")
p.keymap.set(i, "<Esc>", "mode.normal", "NORMAL")

-- 블록 이동 (대화 기록)
p.keymap.set(n, "j", "block.next")
p.keymap.set(n, "k", "block.prev")
p.keymap.set(n, "gg", "block.first")
p.keymap.set(n, "G", "block.last")
p.keymap.set(n, "<C-d>", "block.page_down")
p.keymap.set(n, "<C-u>", "block.page_up")
p.keymap.set(n, "za", "block.toggle")
p.keymap.set(n, "<CR>", "block.toggle")

-- 답 창 (권한 요청·질문·계획 승인): ↑↓·Ctrl+N/P·숫자·Enter·Esc는 porchr-ui가 이 키맵보다 먼저 받는다.
-- 답 창에 있을 때 j/k(block.next/prev)는 답 줄을 옮긴다. y/n은 묶지 않는다: 한글 상태의 ㅛ/ㅜ는 Enter와 같이 와서
-- 엉뚱한 답이 될 수 있다 (porchr-meta/docs/p0-prototype.md 9장)
p.keymap.set(n, "<leader>a", "ask.focus", "답 창")

-- 여러 세션 (LazyVim의 버퍼 바꾸기 <leader>, · 파일 탐색 <leader>e 자리). 고르기 창이 열리면 모든 키를 고르기 창이 받는다
p.keymap.set(n, "<leader>,", "session.pick", "세션 고르기")
p.keymap.set(n, "<leader>e", "side.toggle", "곁 창")
p.keymap.set(n, "<leader>j", "session.next_waiting", "답 대기 세션으로")

-- 에이전트와 세션 (leader = Space)
p.keymap.set(n, "<leader>c", "agent.cancel")
p.keymap.set(n, "<leader>n", "session.new")
p.keymap.set(n, "<leader>r", "core.reconnect")
p.keymap.set(n, "<leader>q", "quit")

-- insert에서 Enter는 보내기(내장 키맵 그대로). 보낸 뒤에도 insert에 남는다. Esc로 normal

-- 상태줄: 모드 │ 세션 상태 │ 로그인 │ 권한 모드 │ 문맥 │ 사용률 │ MCP 연결 중 │ 답 대기 │ 다른 세션 대기 │ 연결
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
    table.insert(parts, what .. " " .. s.pending .. " (Tab)")
  end
  if s.waiting_others > 0 then table.insert(parts, "다른 세션 대기 " .. s.waiting_others .. " (Space j)") end
  if not s.connected then table.insert(parts, "코어 끊김 (Space r)") end
  return table.concat(parts, " │ ") .. " "
end)

-- 코어 이벤트: 멈춘 턴은 알려 준다. 이벤트는 코어가 보낸 모양 그대로다 (payload 필드는 camelCase)
p.on("turn_ended", function(ev)
  if ev.payload.stopReason == "cancelled" then
    p.notify("턴을 멈췄다 (porchr-nvim)")
  end
end)

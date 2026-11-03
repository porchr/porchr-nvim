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

-- normal은 창을 옮기지 않는다: 입력창에서 Esc를 누르면 입력창에 남는다 (nvim과 같다). 창 사이는 Ctrl+h/j/k/l
p.mode.define("normal", { label = "NORMAL", input = false, cursor = "block" })
p.mode.define("insert", { label = "INSERT", focus = "input", input = true, cursor = "bar" })
p.mode.set("normal")

local n, i = "normal", "insert"
local map = p.keymap.set
local group = p.keymap.group

-- 모드: i·a는 입력창에서만 INSERT로 간다. 본문(대화 창)에서는 아무것도 하지 않는다 (읽기 전용 버퍼, ADR-0016)
local function insert_here()
  if p.state().focus == "input" then p.mode.set("insert") end
end
map(n, "i", insert_here, "입력 (입력창에서)")
map(n, "a", insert_here, "입력 (입력창에서)")
map(i, "<Esc>", "mode.normal", "NORMAL")
-- Ctrl+C도 NORMAL로 (vim·LazyVim과 같다. 사용자 결정 2026-11-03). 쓰던 글은 그대로 남는다
map(i, "<C-c>", "mode.normal", "NORMAL")
-- insert에서 Enter는 보내기, Alt·Shift+Enter는 줄바꿈 (porchr-ui 입력창 키). 보낸 뒤에도 insert에 남는다

-- 창 이동 (LazyVim Go to Window + vim-tmux-navigator). 가장자리에서 더 가면 tmux 패인으로 간다.
-- 사용자 tmux의 is_vim에 porchr-ui가 있어야 키가 여기까지 온다 (ADR-0017). INSERT에서는 묶지 않는다 (Ctrl+h는 지우기)
map(n, "<C-h>", "window.left", "왼쪽 창")
map(n, "<C-j>", "window.down", "아래 창")
map(n, "<C-k>", "window.up", "위 창")
map(n, "<C-l>", "window.right", "오른쪽 창")
group("<leader>u", "화면")
map(n, "<leader>ui", "input.toggle", "입력창 켜기/끄기")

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
-- Enter: 대화 창에서는 블록 펼치기/접기, 입력창(normal)에서는 보내기
map(n, "<CR>", function()
  if p.state().focus == "input" then p.action("prompt.submit") else p.action("block.toggle") end
end, "펼치기/접기 · 입력창에서는 보내기")

-- 에이전트 (LazyVim의 <leader>a = AI 묶음).
-- 답 창(권한 요청·질문·계획 승인)은 ↑↓·Ctrl+N/P·숫자·Enter·Esc를 이 키맵보다 먼저 받는다.
-- 답 창에 있을 때 j/k(block.next/prev)는 답 줄을 옮긴다. y/n은 묶지 않는다: 한글 상태의 ㅛ/ㅜ는 Enter와 같이 와서
-- 엉뚱한 답이 될 수 있다 (porchr-meta/docs/p0-prototype.md 9장)
group("<leader>a", "에이전트")
map(n, "<leader>aa", "ask.focus", "답 창으로")
map(n, "<leader>ac", "agent.cancel", "턴 멈추기")
map(n, "<leader>aj", "session.next_waiting", "답 대기 세션으로")
map(n, "<leader>ar", "core.reconnect", "코어 다시 붙기")

-- 세션 (LazyVim의 버퍼 자리: <leader>, 바꾸기, [b ]b, <leader>bb, <leader>bd 지우기, <leader>e 탐색기, <leader>fn 새 파일)
map(n, "<leader>,", "session.pick", "세션 고르기")
map(n, "<leader>e", "tree.toggle", "세션 트리")
group("[", "이전")
group("]", "다음")
map(n, "[b", "session.prev", "이전 세션")
map(n, "]b", "session.next", "다음 세션")
group("<leader>b", "세션")
map(n, "<leader>bb", "session.other", "바로 전 세션")
map(n, "<leader>bd", "session.delete", "세션 지우기")
group("<leader>f", "새로 만들기")
map(n, "<leader>fn", "session.new", "새 세션")

-- 세션 트리 (LazyVim neo-tree 자리, 왼쪽 위아래 끝까지). 트리 창에서만 먹는 키다 (win = "tree"):
-- 트리에 있으면 같은 키로 시작하는 보통 키보다 먼저 찾는다 (j는 블록 이동 대신 줄 이동). Ctrl+h/j/k/l은 그대로 창 이동.
-- 숫자 접두가 된다 (3j, 2}, 5G = 다섯째 줄). ?는 이 창의 키 도움말 (기본 vim 이동은 hidden으로 빼 둔다)
-- 여러 개 고르기: V로 범위를 시작하고 j k gg G로 늘린다. Enter는 범위(없으면 커서 줄)를 고르거나 풀고, d는 고른 것을 지운다
local function tmap(keys, target, desc, hidden)
  map(n, keys, target, { desc = desc, win = "tree", hidden = hidden })
end
tmap("j", "tree.down", "아래", true)
tmap("k", "tree.up", "위", true)
tmap("<Down>", "tree.down", "아래", true)
tmap("<Up>", "tree.up", "위", true)
tmap("gg", "tree.first", "맨 위", true)
tmap("G", "tree.last", "맨 아래", true)
tmap("{", "tree.prev_folder", "앞 폴더", true)
tmap("}", "tree.next_folder", "다음 폴더", true)
tmap("<CR>", "tree.open", "열기 · 폴더 접기/펴기 · 고르기 중이면 고르기/풀기")
tmap("a", "tree.new", "새 세션 (이 폴더)")
tmap("d", "tree.delete", "지우기 (확인 창: y·Enter 예, n·Esc 아니오)")
tmap("V", "tree.select", "여러 개 고르기 (j k gg G로 범위, Enter 고르기/풀기)")
tmap("<Esc>", "tree.cancel", "고르기 그만")
tmap("q", "tree.toggle", "트리 닫기")
tmap("?", "keymap.window", "이 도움말")

-- 찾기·알림·나가기
group("<leader>s", "찾기")
map(n, "<leader>sk", "keymap.list", "키맵 목록")
map(n, "<leader>n", "notify.history", "지난 알림")
group("<leader>q", "나가기")
map(n, "<leader>qq", "quit", "나가기")
group("g", "가기")
group("z", "접기")

-- 에이전트 상태는 porchr-ui 기본 에이전트 줄(대화 맨 아래)에 보인다. 문구를 바꾸려면 p.agentline(function(s) ... end)

-- 코어 이벤트: 멈춘 턴은 알려 준다. 이벤트는 코어가 보낸 모양 그대로다 (payload 필드는 camelCase)
p.on("turn_ended", function(ev)
  if ev.payload.stopReason == "cancelled" then
    p.notify("턴을 멈췄다 (porchr-nvim)")
  end
end)

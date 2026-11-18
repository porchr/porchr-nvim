-- porchr-nvim: porchr-ui를 nvim처럼 다루는 기본 플러그인 (ADR-0007, ADR-0011, ADR-0016).
-- 설치: porchr 설치 스크립트가 ~/.local/share/porchr/plugins/porchr-nvim/ 에 깔고, 설정이 없으면 porchr-ui가 켠다.
-- 개발: porchr ui --plugin <이 폴더>   (또는 이 파일. 설치된 것 대신 이것을 읽는다)
-- API: porchr-ui/src/plugin.rs 맨 위 주석 (플러그인 API 2, P3까지 바뀔 수 있다).
-- 키는 LazyVim 관례를 따른다 (비공개 설계 기록 ui-overhaul.md 6장). leader(Space)를 누르고 잠깐 있으면 which-key 창이 뜨고,
-- 전체 키는 Space sk로 본다. 그래서 바닥 안내 줄은 끈다.
-- 입력창은 vim처럼 편집한다 (묶음 D): normal·insert·visual, 이동·연산자·텍스트 객체·붙이기·실행 취소. 엔진은 porchr-ui(Rust),
-- 여기서는 키만 묶는다 (ADR-0016). 대화 창(본문)은 읽기 전용 버퍼다 (묶음 D-2): 글자 커서로 같은 이동을 쓰고, v V y로 고르고 복사한다.
-- 트리·맥락 보드·답 창은 창 전용 키(win)가 먼저라 같은 j k가 그 창의 동작이 된다.
-- 내장 전역 키(Ctrl+Q, Ctrl+X, Tab 등)는 끈다. 입력창 글 편집 키(Enter 보내기, Alt·Shift+Enter, BS, 화살표 등)는 porchr-ui 것이 남는다.
-- 키 제약: F키를 쓰지 않는다. Option+숫자는 AeroSpace가 쓴다.

local p = porchr

-- 글 언어 (로드맵 8c, ADR-0028·0032): 키 설명·묶음 이름·알림은 설정 파일 맨 위 lang을 따른다 (porchr.lang(), "ko" | "en").
-- porchr.lang이 없는 옛 porchr-ui면 영어. 모드 이름(NORMAL 등)은 두 언어 같다. 두 언어가 다 있는지는 tests/i18n.lua가 본다
local ko = type(p.lang) == "function" and p.lang() == "ko"
local function L(ko_text, en_text)
  if ko then return ko_text end
  return en_text
end

p.opt.leader = " "
-- 한글 입력 상태에서도 normal 모드 키가 먹게, 두벌식 자모를 같은 자리의 영문 키로 바꾼다 (ㅓ→j, ㅏ→k, ㅎ→g, Space ㅂㅂ = Space qq).
-- 한계: Shift가 사라지는 자리가 있다 (G도 ㅎ). 조합 중인 글자가 늦게 오는 문제는 못 푼다 (비공개 설계 기록 p0-prototype.md S9)
p.opt.hangul_keys = true
p.opt.builtin_keys = false
p.opt.hintline = false
p.opt.timeoutlen = 300
-- y d c x는 시스템 클립보드에도 넣고, p는 시스템 클립보드에서 꺼낸다 (LazyVim의 clipboard=unnamedplus와 같다)
p.opt.clipboard = "unnamedplus"
-- 들여쓰기 (nvim 기본 autoindent·smarttab, LazyVim shiftwidth=2·expandtab): o O 줄바꿈이 윗줄 들여쓰기를 따르고,
-- 들여쓰기만 두고 나가면 지운다. 줄 앞 공백에서 BS는 shiftwidth만큼. >> << INSERT Ctrl+t Ctrl+d도 shiftwidth
p.opt.autoindent = true
p.opt.shiftwidth = 2
-- INSERT에서 Enter로 보내면 NORMAL로 간다 (점검 A 2026-11-09 사용자 요청). 끄려면 ~/.config/porchr/init.lua에
-- porchr.opt.normal_after_submit = false. 턴이 도는 중이라 보내지 못했으면 INSERT 그대로
p.opt.normal_after_submit = true
-- 찾기: 소문자만 치면 대소문자를 가리지 않고, 대문자가 있으면 가린다 (LazyVim 기본). hlsearch·incsearch·wrapscan은 porchr-ui 기본(켬)
p.opt.ignorecase = true
p.opt.smartcase = true
-- 테마·아이콘은 정하지 않는다 (porchr-ui 기본: terminal 테마 = 터미널 색, plain 아이콘). nerd font가 없는 터미널에서 네모 글자가
-- 보이지 않게 하려는 것이다. 바꾸려면 설정 파일 [ui] theme = "catppuccin-mocha", [ui] icons = "nerd" (이 값보다 먼저다).
-- 테마는 Space uC로 미리 보며 고른다
-- p.opt.theme = "terminal"
-- p.opt.icons = "plain"

-- normal은 창을 옮기지 않는다: 입력창에서 Esc를 누르면 입력창에 남는다 (nvim과 같다). 창 사이는 Ctrl+h/j/k/l
p.mode.define("normal", { label = "NORMAL", input = false, cursor = "block" })
p.mode.define("insert", { label = "INSERT", focus = "input", input = true, cursor = "bar" })
-- 바꿔 쓰기 (R, nvim Replace 모드. 로드맵 T-2b): 친 글자가 커서 글자를 덮고, BS는 덮은 글자를 되살린다. Insert 키로 INSERT와 오간다
p.mode.define("replace", { label = "REPLACE", focus = "input", input = true, cursor = "underline", replace = true })
p.mode.define("visual", { label = "VISUAL", visual = "char", cursor = "block" })
p.mode.define("vline", { label = "V-LINE", visual = "line", cursor = "block" })
-- 블록 visual (Ctrl+v, 로드맵 T-2c): 화면 열로 네모나게 고른다. $면 줄마다 줄 끝까지
p.mode.define("vblock", { label = "V-BLOCK", visual = "block", cursor = "block" })
p.mode.set("normal")

local n, i, v, vl, vb = "normal", "insert", "visual", "vline", "vblock"
local vis = { v, vl, vb }
local nv = { n, v, vl, vb }
-- 연산자(d c y) 뒤에 먼저 찾는 키맵 (nvim의 omap). 이동 키는 normal 것을 그대로 쓴다
local o = "operator"
local map = p.keymap.set
local group = p.keymap.group

-- INSERT로: 편집 동작은 입력창에서만 먹는다. 본문(대화 창)은 읽기 전용이라 i a o p x d c u 등은 아무것도 하지 않는다 (ADR-0016)
map(n, "i", "edit.insert", L("여기서 입력", "Insert here"))
map(n, "a", "edit.append", L("뒤에서 입력", "Append after cursor"))
map(n, "I", "edit.insert_start", L("줄 첫 글자에서 입력", "Insert at first char of line"))
map(n, "A", "edit.append_end", L("줄 끝에서 입력", "Append at end of line"))
map(n, "o", "edit.open_below", L("아래에 줄 열기", "Open line below"))
map(n, "O", "edit.open_above", L("위에 줄 열기", "Open line above"))
map(i, "<Esc>", "mode.normal", "NORMAL")
map("replace", "<Esc>", "mode.normal", "NORMAL")
map("replace", "<C-c>", "mode.normal", "NORMAL")
map(i, "<Insert>", "mode.replace", { desc = L("바꿔 쓰기", "Replace mode"), hidden = true })
map("replace", "<Insert>", "mode.insert", { desc = "INSERT", hidden = true })
-- Ctrl+C도 NORMAL로 (vim·LazyVim과 같다. 사용자 결정 2026-11-03). 쓰던 글은 그대로 남는다
map(i, "<C-c>", "mode.normal", "NORMAL")
-- insert에서 Enter는 보내기, Alt·Shift+Enter는 줄바꿈, Option+← →는 단어 처음·단어 끝 뒤 (porchr-ui 입력창 키).
-- 보내면 NORMAL로 간다 (위 normal_after_submit, 2026-11-09)

-- vim 이동 (묶음 D). normal·visual에서, 숫자 접두가 된다 (3w, 2dd, d3w). 화살표·Home·End도 이동이다.
-- 입력창과 대화 창이 같은 키를 쓴다. 대화 창에서 j k(숫자 없는 gg G도)는 화면 줄 단위다 (LazyVim의 j → gj와 같다)
for _, m in ipairs({
  { "h", "motion.left" }, { "l", "motion.right" }, { "j", "motion.down" }, { "k", "motion.up" },
  { "w", "motion.word_next" }, { "b", "motion.word_prev" }, { "e", "motion.word_end" },
  { "W", "motion.WORD_next" }, { "B", "motion.WORD_prev" }, { "E", "motion.WORD_end" },
  { "0", "motion.line_start" }, { "^", "motion.first_char" }, { "$", "motion.line_end" },
  { "gg", "motion.first_line" }, { "G", "motion.last_line" },
}) do
  map(nv, m[1], m[2], { hidden = true })
end
-- 여러 줄 이동: { } 앞·다음 빈 줄(문단, 대화 창에서는 블록), Ctrl+d·Ctrl+u 반 화면 (보이는 곳도 같이)
map(nv, "{", "motion.paragraph_prev", L("앞 빈 줄 (문단)", "Previous blank line (paragraph)"))
map(nv, "}", "motion.paragraph_next", L("다음 빈 줄 (문단)", "Next blank line (paragraph)"))
map(nv, "<C-d>", "scroll.half_down", L("반 화면 아래", "Half page down"))
map(nv, "<C-u>", "scroll.half_up", L("반 화면 위", "Half page up"))
-- 연산자 + 이동·텍스트 객체 (dw, ciw, yy). 같은 연산자를 두 번 누르면 줄 단위 (dd cc yy). 대화 창에서는 y만 먹는다
map(n, "d", "op.delete", L("지우기", "Delete"))
map(n, "c", "op.change", L("바꾸기", "Change"))
map(n, "y", "op.yank", L("복사", "Yank (copy)"))
map(o, "iw", "textobj.inner_word")
-- 연산자 뒤 v V: 다음 이동을 글자·줄 단위로 (dvj, dVw. nvim o_v o_V, 로드맵 T-2b)
map(o, "v", "op.force_char")
map(o, "V", "op.force_line")
-- 연산자 뒤 Ctrl+v: 다음 이동을 블록으로 (d<C-v>2j. nvim o_CTRL-V, 로드맵 T-2c)
map(o, "<C-v>", "op.force_block")
map(o, "aw", "textobj.a_word")
map(n, "x", "edit.delete_char")
map(n, "X", "edit.delete_char_back")
map(n, "D", "edit.delete_to_end")
map(n, "C", "edit.change_to_end")
map(n, "p", "edit.paste_after")
map(n, "P", "edit.paste_before")
map(n, "u", "edit.undo")
map(n, "<C-r>", "edit.redo")
-- visual: v는 글자, V는 줄. 입력창과 대화 창에서 (대화 창에서는 y로 복사만)
local function visual(mode)
  return function()
    local f = p.state().focus
    if f == "input" or f == "transcript" then p.mode.set(mode) end
  end
end
map(n, "v", visual(v), L("고르기 (글자)", "Select (charwise)"))
map(n, "V", visual(vl), L("고르기 (줄)", "Select (linewise)"))
map(n, "<C-v>", visual(vb), L("고르기 (블록)", "Select (blockwise)"))
map(v, "v", "mode.normal", L("고르기 그만", "Stop selecting"))
map(v, "V", "mode.vline", L("줄로 고르기", "Select lines"))
map(vl, "V", "mode.normal", L("고르기 그만", "Stop selecting"))
map(vl, "v", "mode.visual", L("글자로 고르기", "Select chars"))
map({ v, vl }, "<C-v>", "mode.vblock", L("블록으로 고르기", "Select block"))
map(vb, "<C-v>", "mode.normal", L("고르기 그만", "Stop selecting"))
map(vb, "v", "mode.visual", L("글자로 고르기", "Select chars"))
map(vb, "V", "mode.vline", L("줄로 고르기", "Select lines"))
map(vis, "<Esc>", "mode.normal", L("고르기 그만", "Stop selecting"))
map(vis, "<C-c>", "mode.normal", L("고르기 그만", "Stop selecting"))
map(vis, "o", "visual.swap")
map(vis, "iw", "textobj.inner_word")
map(vis, "aw", "textobj.a_word")
map(vis, "d", "op.delete", L("지우기", "Delete"))
map(vis, "x", "op.delete", L("지우기", "Delete"))
map(vis, "c", "op.change", L("바꾸기", "Change"))
map(vis, "y", "op.yank", L("복사", "Yank (copy)"))

-- nvim 기본 동작 (로드맵 T-2, 비공개 설계 기록 vim-actions.md): nvim :h index와 맞대어 입력창·본문에서 뜻이 있는 것을 넣었다.
-- 동작은 porchr-ui가 nvim과 같게 한다 (porchr-ui/tests/vim/cases.txt를 nvim --headless 결과와 맞댄다). 다 아는 키라 which-key에서는 숨긴다
local function hmap(modes, keys, target)
  map(modes, keys, target, { hidden = true })
end
for _, m in ipairs({
  { "ge", "motion.word_end_prev" }, { "gE", "motion.WORD_end_prev" },
  { "f", "motion.find_forward" }, { "F", "motion.find_backward" }, { "t", "motion.till_forward" }, { "T", "motion.till_backward" },
  { ";", "motion.repeat_find" }, { ",", "motion.repeat_find_back" },
  { "%", "motion.match_pair" }, { "(", "motion.sentence_prev" }, { ")", "motion.sentence_next" },
  { "+", "motion.next_line_first" }, { "-", "motion.prev_line_first" }, { "_", "motion.line_first_down" },
  { "g_", "motion.last_nonblank" }, { "|", "motion.column" }, { "go", "motion.byte" },
  { "gj", "motion.screen_down" }, { "gk", "motion.screen_up" }, { "g0", "motion.screen_line_start" },
  { "g^", "motion.screen_first_char" }, { "g$", "motion.screen_line_end" }, { "gm", "motion.screen_middle" }, { "gM", "motion.line_middle" },
  { "<C-n>", "motion.down" }, { "<C-p>", "motion.up" }, { "<BS>", "motion.left_wrap" },
  { "<C-Left>", "motion.word_prev" }, { "<S-Left>", "motion.word_prev" }, { "<C-Right>", "motion.word_next" }, { "<S-Right>", "motion.word_next" },
  { "<C-Home>", "motion.buffer_start" }, { "<C-End>", "motion.buffer_end" },
}) do
  hmap(nv, m[1], m[2])
end
-- 화면 스크롤 (로드맵 T-2b): Ctrl+e Ctrl+y 한 줄, Ctrl+f Ctrl+b(PageDown PageUp Shift+↓↑) 한 쪽, zt zz zb 커서 줄을 위·가운데·아래로
-- (z<CR> z. z-는 첫 글자로), z+ z^ 다음·앞 쪽, H M L 보이는 곳의 위·가운데·아래 줄. 입력창과 대화 창에서.
-- 끝에서는 빈 줄 없이 채운다 (nvim은 글 끝 아래 빈 줄까지 내린다. 커서는 nvim과 같은 줄로 간다)
local scrolls = {
  { "<C-e>", "scroll.line_down" }, { "<C-y>", "scroll.line_up" }, { "<C-f>", "scroll.page_down" }, { "<C-b>", "scroll.page_up" },
  { "<PageDown>", "scroll.page_down" }, { "<PageUp>", "scroll.page_up" }, { "<S-Down>", "scroll.page_down" }, { "<S-Up>", "scroll.page_up" },
  { "zt", "scroll.cursor_top" }, { "z<CR>", "scroll.cursor_top_first" }, { "zz", "scroll.cursor_middle" }, { "z.", "scroll.cursor_middle_first" },
  { "zb", "scroll.cursor_bottom" }, { "z-", "scroll.cursor_bottom_first" }, { "z+", "scroll.below_window" }, { "z^", "scroll.above_window" },
  { "H", "motion.window_top" }, { "M", "motion.window_middle" }, { "L", "motion.window_bottom" },
}
for _, m in ipairs(scrolls) do
  hmap(nv, m[1], m[2])
end
for _, k in ipairs({ "<PageDown>", "<PageUp>", "<S-Down>", "<S-Up>" }) do
  hmap({ i, "replace" }, k, k:find("Down") and "scroll.page_down" or "scroll.page_up")
end
-- 텍스트 객체: 연산자 뒤와 visual (iw aw 위에 있다)
local textobjs = {
  { "iW", "textobj.inner_WORD" }, { "aW", "textobj.a_WORD" },
  { 'i"', "textobj.inner_dquote" }, { 'a"', "textobj.a_dquote" }, { "i'", "textobj.inner_squote" }, { "a'", "textobj.a_squote" },
  { "i`", "textobj.inner_backtick" }, { "a`", "textobj.a_backtick" },
  { "ip", "textobj.inner_paragraph" }, { "ap", "textobj.a_paragraph" }, { "is", "textobj.inner_sentence" }, { "as", "textobj.a_sentence" },
  { "it", "textobj.inner_tag" }, { "at", "textobj.a_tag" },
}
for _, b in ipairs({ { "(", ")", "b", "paren" }, { "[", "]", nil, "bracket" }, { "{", "}", "B", "brace" }, { "<lt>", ">", nil, "angle" } }) do
  for _, k in ipairs({ b[1], b[2], b[3] }) do
    table.insert(textobjs, { "i" .. k, "textobj.inner_" .. b[4] })
    table.insert(textobjs, { "a" .. k, "textobj.a_" .. b[4] })
  end
end
for _, t in ipairs(textobjs) do
  map(o, t[1], t[2])
  map(vis, t[1], t[2])
end
-- 연산자: gu gU g~ g? (대소문자·rot13), > < (들여쓰기). guu gUU g~~ g?? >> <<는 같은 연산자 두 번 (줄)
for _, m in ipairs({ { "gu", "op.lower" }, { "gU", "op.upper" }, { "g~", "op.toggle_case" }, { "g?", "op.rot13" }, { ">", "op.shift_right" }, { "<lt>", "op.shift_left" } }) do
  hmap(nv, m[1], m[2])
end
-- g??는 g? 뒤의 ?(찾기 키)를 porchr-ui가 같은 연산자 두 번으로 친다 (연산자 뒤 ?는 뒤로 찾기: d?글<CR>)
for _, m in ipairs({ { "u", "op.lower" }, { "U", "op.upper" }, { "~", "op.toggle_case" } }) do
  map(o, m[1], m[2])
end
-- 편집 (입력창): r 글자 바꾸기, J gJ 줄 잇기, ~ 대소문자, s S, Y(y$), gp gP, gI, Ctrl+a Ctrl+x 숫자, . 되풀이, gv 지난 고르기
for _, m in ipairs({
  { "r", "edit.replace_char" }, { "J", "edit.join" }, { "gJ", "edit.join_nospace" }, { "~", "edit.toggle_case_char" },
  { "s", "edit.substitute" }, { "S", "edit.substitute_line" }, { "Y", "edit.yank_to_end" },
  { "gp", "edit.paste_after_move" }, { "gP", "edit.paste_before_move" }, { "gI", "edit.insert_col1" },
  { "<C-a>", "edit.increment" }, { "<C-x>", "edit.decrement" }, { ".", "edit.repeat" }, { "gv", "visual.reselect" },
}) do
  hmap(n, m[1], m[2])
end
-- visual: u U ~ g? 대소문자, > < 들여쓰기(숫자만큼), r J gJ p P, D X Y C S R(고른 줄), s(c), Ctrl+a Ctrl+x, g Ctrl+a(늘려 가며), O(다른 끝)
for _, m in ipairs({
  { "u", "op.lower" }, { "U", "op.upper" }, { "~", "op.toggle_case" }, { "g?", "op.rot13" },
  { "r", "edit.replace_char" }, { "J", "edit.join" }, { "gJ", "edit.join_nospace" },
  { "p", "edit.paste_after" }, { "P", "edit.paste_before" },
  { "D", "edit.delete_to_end" }, { "X", "edit.delete_to_end" }, { "Y", "edit.yank_to_end" },
  { "C", "edit.change_to_end" }, { "S", "edit.substitute_line" }, { "R", "edit.substitute_line" }, { "s", "edit.substitute" },
  { "<C-a>", "edit.increment" }, { "<C-x>", "edit.decrement" }, { "g<C-a>", "edit.increment_seq" }, { "g<C-x>", "edit.decrement_seq" },
  { "O", "visual.swap_corner" }, { "zp", "edit.paste_after_inner" }, { "zP", "edit.paste_before_inner" }, { "zy", "edit.yank_trim" },
}) do
  hmap(vis, m[1], m[2])
end
-- 블록 visual (로드맵 T-2c, nvim v_b_I v_b_A): I A 블록 앞·뒤에 입력 (나오면 고른 줄마다), X Y는 블록 지우기·복사
-- (D C는 줄 끝까지), O 같은 줄의 다른 모서리로. zy는 줄마다 뒤 공백 없이 복사, zp zP는 뒤 공백 없이 붙이기
for _, m in ipairs({ { "I", "edit.insert_start" }, { "A", "edit.append_end" }, { "X", "op.delete" }, { "Y", "op.yank" } }) do
  hmap(vb, m[1], m[2])
end
hmap(n, "zp", "edit.paste_after_inner")
hmap(n, "zP", "edit.paste_before_inner")
hmap(n, "zy", "op.yank")
-- INSERT (nvim i_CTRL-…): Ctrl+w 앞 단어, Ctrl+u 줄 앞 (입력을 시작한 곳에서 한 번 멈춘다), Ctrl+t Ctrl+d 들여쓰기,
-- Ctrl+y 윗줄 글자, Ctrl+v·Ctrl+q 다음 키 그대로(Tab도), Ctrl+r " · Ctrl+r + 레지스터·클립보드 넣기, Shift·Ctrl+화살표 단어 이동
for _, m in ipairs({
  { "<C-w>", "edit.delete_word_back" }, { "<A-BS>", "edit.delete_word_back" }, { "<C-u>", "edit.delete_line_back" },
  { "<C-t>", "edit.indent" }, { "<C-d>", "edit.dedent" }, { "<C-y>", "edit.char_above" },
  { "<C-v>", "edit.insert_literal" }, { "<C-q>", "edit.insert_literal" }, { "<C-r>", "edit.insert_register" },
  { "<S-Left>", "motion.word_prev" }, { "<C-Left>", "motion.word_prev" }, { "<S-Right>", "motion.word_next" }, { "<C-Right>", "motion.word_next" },
  { "<C-Home>", "motion.buffer_start" }, { "<C-End>", "motion.buffer_end" },
}) do
  hmap({ i, "replace" }, m[1], m[2])
end
-- 줄 옮기기 (LazyVim <A-j> <A-k>, nvim :move): 지금 줄(visual이면 고른 줄들)을 아래·위로, 숫자만큼. INSERT·visual은 그대로.
-- Cmd+j·Cmd+k로 쓰려면 Ghostty 설정에 `keybind = super+j=text:\x1bj`·`keybind = super+k=text:\x1bk` (README "Cmd로 줄 옮기기")
for _, m in ipairs({ { "<A-j>", "edit.move_line_down", L("줄 아래로 옮기기", "Move line down") }, { "<A-k>", "edit.move_line_up", L("줄 위로 옮기기", "Move line up") } }) do
  map({ n, v, vl, vb, i, "replace" }, m[1], m[2], m[3])
end
-- INSERT Ctrl+o: normal 명령 하나를 하고 돌아온다 (모드 이름은 (INSERT)). 바꿔 쓰기에서도
map({ i, "replace" }, "<C-o>", "edit.normal_once", { desc = L("normal 명령 하나", "One normal command"), hidden = true })

-- 찾기 (묶음 D-3): 지금 창(대화 창·입력창)의 글. / ?는 머리줄 자리에 찾기 줄을 연다 (LazyVim noice bottom_search 자리).
-- 치는 동안 찾은 곳으로 따라가고(Esc면 원래 자리로), 대화 창에서는 접힌 블록 안도 찾아서 편다. 찾은 곳 칠하기는 Esc로 끈다 (LazyVim과 같다)
map(nv, "/", "search.forward", L("찾기", "Search"))
map(nv, "?", "search.backward", L("뒤로 찾기", "Search backward"))
map(nv, "n", "search.next", L("다음 찾은 곳", "Next match"))
map(nv, "N", "search.prev", L("앞 찾은 곳", "Previous match"))
map(nv, "*", "search.word_forward", L("커서 낱말 찾기", "Search word under cursor"))
map(nv, "#", "search.word_backward", L("커서 낱말 뒤로 찾기", "Search word under cursor backward"))
map(n, "<Esc>", "search.clear", { desc = L("찾은 곳 칠하기 끄기", "Clear search highlight"), hidden = true })
-- 찾기 잇기 (로드맵 T-2b): gn gN 다음·앞 찾은 곳 고르기 (연산자 뒤면 그 곳: cgn으로 바꾸고 . 로 다음 곳도), g* g# 낱말 일부도 찾기,
-- gd gD 커서 낱말이 처음 나오는 곳 (글에는 함수가 없어 둘이 같다). 연산자 뒤 / ? n N은 찾은 곳 바로 앞까지 (d/글<CR>, dn)
for _, m in ipairs({ { "gn", "textobj.next_match" }, { "gN", "textobj.prev_match" } }) do
  hmap(nv, m[1], m[2])
  map(o, m[1], m[2])
end
for _, m in ipairs({ { "g*", "search.part_forward" }, { "g#", "search.part_backward" }, { "gd", "search.declaration" }, { "gD", "search.declaration" } }) do
  hmap(nv, m[1], m[2])
end
-- 턴 점프·마크 (묶음 D-3, 대화 창에서 먹는다). 블록 { }가 vim 문단이면 턴은 한 단계 큰 절(section) [[ ]]다.
-- 마크: m + a~z로 두고, ' + 글자는 그 줄로, ` + 글자는 그 글자로. ''는 뛰기 전 자리 (/ n N * # gg G { } [[ ]] 마크로 가기).
-- ' `를 누르고 기다리면 which-key 창에 마크 목록이 뜬다
map(nv, "]]", "turn.next", L("다음 턴", "Next turn"))
map(nv, "[[", "turn.prev", L("앞 턴 (턴 가운데면 그 턴 처음)", "Previous turn (mid-turn: start of this turn)"))
map(n, "m", "mark.set", L("마크 두기 (+ a~z)", "Set mark (+ a-z)"))
map(nv, "'", "mark.jump_line", L("마크 줄로 (+ a~z, '' 뛰기 전)", "Jump to mark line (+ a-z, '' before the jump)"))
map(nv, "`", "mark.jump", L("마크 글자로 (+ a~z)", "Jump to mark position (+ a-z)"))
-- 뛰기 (로드맵 T-2b): Ctrl+o Ctrl+i 뛰기 목록 (입력창·대화 창 따로. Ctrl+i는 터미널이 Tab과 가를 때: Ghostty 등 kitty 키 방식.
-- tmux 안에서는 Tab으로 온다: porchr-ui README "tmux에서"의 Ctrl+i 줄),
-- g; g, 바꾼 곳 목록, gi 지난 INSERT 자리에서 입력 (입력창), ]` [` 다음·앞 마크, ]' [' 그 줄.
-- 입력창 마크: a~z, ''(뛰기 전), '[ '](바꾸거나 복사한 곳), '< '>(지난 고르기), '^(INSERT에서 나온 자리), '.(마지막으로 바꾼 곳),
-- '( ') '{ '}(지금 문장·문단). 연산자 뒤에서도 된다 (d'a, y`a). 대화 창은 a~z와 ''
for _, m in ipairs({
  { "<C-o>", "jump.older" }, { "<C-i>", "jump.newer" }, { "g;", "change.older" }, { "g,", "change.newer" },
  { "]`", "mark.next" }, { "[`", "mark.prev" }, { "]'", "mark.next_line" }, { "['", "mark.prev_line" },
}) do
  hmap(nv, m[1], m[2])
end
hmap(n, "gi", "edit.insert_last")
hmap(n, "U", "edit.undo_line")
hmap(n, "R", "edit.replace_mode")
-- 그 밖 (로드맵 T-2b): [( [{ ]) ]} 짝 없는 괄호, ]p [p 지금 줄 들여쓰기에 맞춰 붙이기, ga g8 g Ctrl+g 글자·자리 정보 (알림),
-- gx 커서의 주소·경로 열기 (macOS open). 숫자를 세다가 Del은 끝 자리를 지운다 (porchr-ui)
for _, m in ipairs({
  { "[(", "motion.unmatched_paren_prev" }, { "[{", "motion.unmatched_brace_prev" }, { "])", "motion.unmatched_paren_next" }, { "]}", "motion.unmatched_brace_next" },
  { "ga", "info.char" }, { "g8", "info.bytes" }, { "g<C-g>", "info.position" }, { "gx", "open.cursor" },
}) do
  hmap(nv, m[1], m[2])
end
-- visual에서 gv는 지금 고르기와 지난 고르기를 바꾼다
hmap(vis, "gv", "visual.reselect")
hmap(n, "]p", "edit.paste_after_indent")
hmap(n, "[p", "edit.paste_before_indent")
-- 입력창 글을 $EDITOR(nvim)로 편집한다 (Claude Code의 Ctrl+G). 저장하고 닫으면 입력창 글이 바뀐다 (보내지 않는다, u로 되돌린다)
map({ n, i, "replace" }, "<C-g>", "editor.open", L("에디터로 입력창 편집 ($EDITOR)", "Edit input in $EDITOR"))

-- 자동완성 (P1 단계 4 F5, LazyVim blink.cmp `enter` 프리셋). 엔진은 porchr-ui (슬래시 명령 + 입력창·보낸 글·본문의 낱말).
-- 슬래시 명령은 /에서 창이 뜨고(글 가운데는 스킬만) 첫 줄을 미리 고른다. 낱말은 두 글자부터 첫 후보를 흐리게 보이고 Tab으로 받는다.
-- 낱말 창은 Ctrl+Space·Ctrl+N으로 열 때만 뜨고 미리 고르지 않는다 (Enter는 보내기).
-- 메뉴가 열려 있을 때만 먹는 키는 win = "completion". 그 동작이 할 일이 없으면(고른 줄 없이 Enter 등) 원래 키로 간다 (blink fallback).
-- 닫힌 메뉴는 Ctrl+Space로 열고 열린 메뉴는 Ctrl+Space로 닫는다. Ctrl+N도 연다 (vim INSERT의 Ctrl+N 낱말 완성. macOS에서 Ctrl+Space가 입력 소스 바꾸기일 수 있다).
-- 옵션: p.opt.completion = { ghost = true, auto_show = false, min_length = 2, docs = true }
map({ i, "replace" }, "<C-Space>", "completion.show", L("자동완성 열기", "Open completion"))
map({ i, "replace" }, "<C-n>", "completion.show", L("자동완성 열기", "Open completion"))
-- 흐린 글 받기: 낱말의 첫 후보(쓰는 대로 커서 뒤에 흐리게), 빈 입력창의 다음 질문 추천 (Claude Code와 같다, 사용자 결정 2026-11-04).
-- 흐린 글이 없으면 Tab은 아무것도 하지 않는다 (LazyVim도 AI 흐린 글을 Tab으로 받는다)
map({ i, "replace" }, "<Tab>", "completion.accept_ghost", L("흐린 글 받기 (낱말·다음 질문 추천)", "Accept ghost text (word·prompt suggestion)"))
-- NORMAL Tab: 입력창의 다음 질문 추천 받기. 받은 뒤 NORMAL Enter가 바로 보낸다 (사용자 요청 2026-11-06).
-- 추천이 없거나 입력창이 아니면 아무것도 하지 않는다 (전에도 NORMAL Tab은 비어 있었다)
map(n, "<Tab>", "completion.accept_ghost", L("다음 질문 추천 받기 (입력창)", "Accept prompt suggestion (input box)"))
for _, m in ipairs({
  -- Ctrl+Space는 열기·닫기를 오간다 (blink는 열린 메뉴에서 설명 창을 켜고 끄지만, 설명 창은 저절로 뜬다. 사용자 요청 2026-11-04)
  { "<C-Space>", "completion.hide", L("자동완성 닫기", "Close completion") },
  { "<C-e>", "completion.hide", L("자동완성 닫기", "Close completion") },
  { "<CR>", "completion.accept", L("고른 후보 넣기 (없으면 보내기)", "Insert selected item (none selected: send)") },
  { "<C-y>", "completion.select_and_accept", L("고르고 넣기", "Select and insert") },
  { "<C-n>", "completion.next", L("다음 후보", "Next item") },
  { "<C-p>", "completion.prev", L("앞 후보", "Previous item") },
  { "<Down>", "completion.next", L("다음 후보", "Next item") },
  { "<Up>", "completion.prev", L("앞 후보", "Previous item") },
  { "<C-f>", "completion.docs_down", L("설명 아래로", "Scroll docs down") },
  { "<C-b>", "completion.docs_up", L("설명 위로", "Scroll docs up") },
}) do
  map({ i, "replace" }, m[1], m[2], { desc = m[3], win = "completion" })
end

-- 창 이동 (LazyVim Go to Window + vim-tmux-navigator). 가장자리에서 더 가면 tmux 패인으로 간다.
-- 사용자 tmux의 is_vim에 porchr-ui가 있어야 키가 여기까지 온다 (ADR-0017). INSERT에서는 묶지 않는다 (Ctrl+h는 지우기)
map(n, "<C-h>", "window.left", L("왼쪽 창", "Left window"))
map(n, "<C-j>", "window.down", L("아래 창", "Lower window"))
map(n, "<C-k>", "window.up", L("위 창", "Upper window"))
map(n, "<C-l>", "window.right", L("오른쪽 창", "Right window"))
group("<leader>u", L("화면", "ui"))
map(n, "<leader>ui", "input.toggle", L("입력창 켜기/끄기", "Toggle input box"))
map(n, "<leader>uC", "theme.pick", L("테마 고르기 (미리 보기)", "Pick theme (preview)"))
-- 끝난 도구 블록 숨기기 (porchr#9): 이어진 숨긴 블록은 흐린 자리 줄 하나(`⋯ 도구 3 숨김`)로 남는다. 그 porchr-ui 전체에 걸리고
-- 켤 때마다 꺼진 채로 시작한다. 숨긴 채로 시작하려면 ~/.config/porchr/init.lua에 porchr.opt.hide_tools = true
map(n, "<leader>ut", "transcript.toggle_tools", L("끝난 도구 블록 숨기기/보이기", "Hide/show finished tool blocks"))

-- 대화 창(본문): 이동은 위의 vim 이동 그대로 (글자 커서). 대화 창에서만 먹는 키는 블록 단위다 (win = "transcript").
-- { }는 앞·다음 블록 처음으로 (블록 가운데에서 {는 그 블록 처음으로, 숫자 접두가 된다. visual에서는 고른 범위를 늘린다),
-- za·Enter는 커서가 있는 블록 펼치기/접기, Y는 그 블록의 원문 복사 (에이전트 글은 Markdown, 도구는 명령과 결과 전체)
local function cmap(modes, keys, target, desc)
  map(modes, keys, target, { desc = desc, win = "transcript" })
end
cmap(nv, "}", "block.next", L("다음 블록", "Next block"))
cmap(nv, "{", "block.prev", L("앞 블록 (블록 가운데면 그 블록 처음)", "Previous block (mid-block: start of this block)"))
cmap(n, "za", "block.toggle", L("펼치기/접기", "Toggle fold"))
-- 도구 블록은 접힘 ↔ 앞 30줄 (za·Enter). zO는 전부(명령·입력 전체·결과 전체·서브에이전트 안쪽까지), zc는 한 단계 접기 (고치기-2, 사용자 결정 2026-11-06)
cmap(n, "zO", "block.full", L("전부 펴기", "Open fully"))
cmap(n, "zc", "block.close", L("한 단계 접기", "Close one level"))
-- 본문 접기 (로드맵 T-2b, nvim 접기 키. 블록 하나가 접기 하나다): zo 한 단계 펴기 (zc의 거꾸로: 접힘 → 30줄 → 전부), zC 다 접기,
-- zA 접혔으면 전부 ↔ 다 접기, zR zM 모든 블록 전부 펴기·접기, zv 커서 블록이 접혔으면 펴기,
-- zj 다음 접는 블록(생각·도구·출력) 처음, zk 앞 접는 블록 끝, [z ]z 펼친 접는 블록의 처음·끝
for _, m in ipairs({
  { "zo", "block.open", L("한 단계 펴기", "Open one level") }, { "zC", "block.close_all", L("다 접기", "Close fully") }, { "zA", "block.toggle_all", L("전부 펴기 ↔ 다 접기", "Open fully ↔ close fully") },
  { "zR", "block.open_every", L("모든 블록 전부 펴기", "Open all blocks fully") }, { "zM", "block.close_every", L("모든 블록 접기", "Close all blocks") }, { "zv", "block.reveal", L("접혔으면 펴기", "Open if closed") },
  { "zj", "block.next_fold", L("다음 접는 블록", "Next fold") }, { "zk", "block.prev_fold", L("앞 접는 블록 끝", "End of previous fold") },
}) do
  cmap(nv, m[1], m[2], m[3])
end
-- [ ]로 시작하는 대화 창 전용 키를 두면 그 창에서 [[ [b가 가려진다: [z ]z는 보통 키 (다른 창에서는 아무것도 안 한다)
hmap(nv, "[z", "block.fold_start")
hmap(nv, "]z", "block.fold_end")
-- 대화 창 전용 z 키(za zO zc)가 있으면 그 창에서는 z로 시작하는 보통 키를 보지 않는다: 화면 스크롤 z 키도 대화 창에 묶는다
for _, m in ipairs(scrolls) do
  if m[1]:sub(1, 1) == "z" then
    map(nv, m[1], m[2], { win = "transcript", hidden = true })
  end
end
cmap(n, "Y", "block.yank", L("블록 원문 복사", "Copy block raw text"))
-- zy도 z로 시작해서 대화 창에 묶는다 (블록이면 줄마다 뒤 공백 없이 복사)
map(vis, "zy", "edit.yank_trim", { win = "transcript", hidden = true })
-- 답 창: j k는 답 줄을 옮긴다 (↑↓·Ctrl+N/P·숫자·Enter·Esc는 답 창이 먼저 받는다)
map(n, "j", "block.next", { desc = L("아래 답", "Next answer"), win = "permission", hidden = true })
map(n, "k", "block.prev", { desc = L("위 답", "Previous answer"), win = "permission", hidden = true })
-- Enter: 대화 창에서는 블록 펼치기/접기, 입력창(normal)에서는 보내기
map(n, "<CR>", function()
  if p.state().focus == "input" then p.action("prompt.submit") else p.action("block.toggle") end
end, L("펼치기/접기 · 입력창에서는 보내기", "Toggle fold · send in input box"))

-- 에이전트 (LazyVim의 <leader>a = AI 묶음).
-- 답 창(권한 요청·질문·계획 승인)은 ↑↓·Ctrl+N/P·숫자·Enter·Esc를 이 키맵보다 먼저 받는다.
-- 답 창에 y/n은 묶지 않는다 (y는 복사 연산자라 답 창에서는 아무것도 안 한다): 한글 상태의 ㅛ/ㅜ는 Enter와 같이 와서
-- 엉뚱한 답이 될 수 있다 (비공개 설계 기록 p0-prototype.md 9장)
group("<leader>a", L("에이전트", "agent"))
map(n, "<leader>aa", "ask.focus", L("답 창으로", "Go to answer pane"))
map(n, "<leader>ac", "agent.cancel", L("턴 멈추기", "Stop turn"))
map(n, "<leader>aj", "session.next_waiting", L("답 대기 세션으로", "Go to session waiting for an answer"))
map(n, "<leader>ar", "core.reconnect", L("코어 다시 붙기", "Reconnect to core"))
-- 처음 실행 창 다시 열기: 새 세션을 어떤 권한 모드로 띄울지 (porchr-ui 7-1a, ADR-0024. CLI는 porchr setup)
map(n, "<leader>ap", "setup.permission", L("권한 모드 다시 고르기", "Pick permission mode again"))
-- 입력창 Shift+Tab: 이 세션의 권한 모드를 다음 것으로 (Claude Code 터미널의 Shift+Tab과 같은 차례, porchr-ui 로드맵 U-b).
-- manual(Claude Code의 default) → acceptEdits → plan → (그렇게 띄웠으면) bypassPermissions → (계정에서 켜졌으면) auto → manual.
-- claude가 아직 안 떴으면 띄운 뒤 바꾼다. 새 세션을 어떤 모드로 띄울지는 위의 <leader>ap
map({ n, i, "replace" }, "<S-Tab>", "permission_mode.next", { desc = L("다음 권한 모드 (Shift+Tab)", "Next permission mode (Shift+Tab)"), win = "input" })
-- 입력창 밑 백그라운드 작업 줄의 작업을 띄운 블록으로 (누를 때마다 다음 작업, porchr-ui 로드맵 8b3)
map(n, "<leader>ab", "tasks.jump", L("백그라운드 작업으로", "Go to background task"))
-- 입력창 밑 도는 sub 줄의 sub로 (porchr-ui 로드맵 P4-2b): main이면 첫 sub, 도는 sub면 다음 sub, 끝이면 main
map(n, "<leader>as", "subs.jump", L("도는 sub로", "Go to running sub session"))
-- 흐름 (로드맵 P4-3b, ADR-0036): 단계 줄·보고 보기, 입력창의 글(비었으면 에이전트의 마지막 글)을 보고로 다음 단계에 넘기기
map(n, "<leader>af", "flow.view", L("흐름 보기", "Flow view"))
map(n, "<leader>ah", "flow.handoff", L("흐름 넘기기 (입력창의 글이 보고)", "Hand off the flow (input is the report)"))
-- 구독 사용량 창 (porchr-ui 로드맵 U-c): 코어가 모든 세션에서 모은 에이전트마다의 최근 한도 값 (5시간·7일 창, 풀리는 때, 추가 사용량)
map(n, "<leader>au", "usage.view", L("구독 사용량", "Subscription usage"))

-- 세션 (LazyVim의 버퍼 자리: <leader>, 바꾸기, [b ]b, <leader>bb, <leader>bd 지우기, <leader>e 탐색기, <leader>fn 새 파일)
map(n, "<leader>,", "session.pick", L("세션 고르기", "Pick session"))
map(n, "<leader>e", "tree.toggle", L("세션 트리", "Session tree"))
group("[", L("이전", "prev"))
group("]", L("다음", "next"))
map(n, "[b", "session.prev", L("이전 세션", "Previous session"))
map(n, "]b", "session.next", L("다음 세션", "Next session"))
group("<leader>b", L("세션", "session"))
map(n, "<leader>bb", "session.other", L("바로 전 세션", "Alternate session"))
map(n, "<leader>bd", "session.delete", L("세션 지우기", "Delete session"))
-- 지금 세션 이름 바꾸기 (트리 r과 같은 창, 비우고 Enter면 자동 이름으로), 세션 정보 (창 안 Enter 그 값 복사·y id 복사·r 이름 바꾸기), id 복사
map(n, "<leader>br", "session.rename", L("세션 이름 바꾸기", "Rename session"))
map(n, "<leader>bc", "session.info", L("세션 정보", "Session info"))
map(n, "<leader>by", "session.yank", L("세션 id 복사", "Copy session id"))
-- 지금 세션 fork (porchr-ui 로드맵 U-d2): 같은 폴더에 새 세션, 그 대화는 이 세션의 대화를 이어받는다 (지금 세션은 그대로). 턴 도중이면 하지 않는다
map(n, "<leader>bf", "session.fork", L("세션 fork", "Fork session"))
group("<leader>f", L("새로 만들기", "new"))
map(n, "<leader>fn", "session.new", L("새 세션", "New session"))
-- 폴더 골라 새 세션 (로드맵 5b T8): 세션을 연 폴더가 최근 순, 치면 거른다. / ~ . 로 시작하면 경로 (Tab 채우기, 상대 경로는 지금 세션의 폴더에서).
-- Enter로 그 폴더에 새 세션. 없는 폴더는 만들지 않고 알린다. 창 안 키는 porchr-ui가 받는다 (세션 고르기 창과 같다)
map(n, "<leader>fN", "session.new_folder", L("새 세션 (폴더 고르기)", "New session (pick folder)"))
-- sub 세션 (로드맵 P4-1, ADR-0018): 지금 세션이 main이면 그 아래, sub면 그 main 아래에, 지금 세션의 폴더로. 권한 모드는 부모 것
map(n, "<leader>fs", "session.new_sub", L("sub 세션 (지금 main 아래)", "Sub session (under the current main)"))
-- 에이전트 세션 이어받기 (porchr-ui 로드맵 U-d2): porchr 밖(터미널)에서 만든 세션이나 지운 porchr 세션의 대화를 새 porchr 세션으로 잇는다.
-- 그 CLI 기록의 세션 목록, 치면 거르고 Enter, 맞는 줄이 없으면 친 글을 세션 id·이름으로. 창 안 키는 porchr-ui가 받는다 (충돌 창 y f n도)
map(n, "<leader>fa", "session.adopt", L("에이전트 세션 이어받기", "Adopt an agent session"))

-- 세션 트리 (LazyVim neo-tree 자리, 왼쪽 위아래 끝까지). 트리 창에서만 먹는 키다 (win = "tree"):
-- 트리에 있으면 같은 키로 시작하는 보통 키보다 먼저 찾는다 (j는 블록 이동 대신 줄 이동). Ctrl+h/j/k/l은 그대로 창 이동.
-- 숫자 접두가 된다 (3j, 2}, 5G = 다섯째 줄). ?는 이 창의 키 도움말 (기본 vim 이동은 hidden으로 빼 둔다)
-- 여러 개 고르기: V로 범위를 시작하고 j k gg G로 늘린다. Enter는 범위(없으면 커서 줄)를 고르거나 풀고, d는 고른 것을 지운다
-- 폴더 접기 (neo-tree와 같다): h 접기(세션 줄이면 그 폴더 줄로 올라가 접기), l 펴기(펼친 폴더면 첫 세션으로), za 접기/펴기.
-- 트리는 경로 > main > sub (로드맵 P4-1): sub가 있는 main 줄도 같은 키로 접는 블록이다 (sub 줄의 h는 그 main으로 올라가 접는다).
-- 보기 범위: 기본은 porchr ui를 띄운 폴더와 그 아래 세션만 (지금 세션은 늘 보인다). H로 모든 세션 ↔ 아래 (neo-tree의 숨긴 것 보기 자리),
-- M으로 지금 main과 그 sub만 ↔ 되돌리기
local function tmap(keys, target, desc, hidden)
  map(n, keys, target, { desc = desc, win = "tree", hidden = hidden })
end
tmap("j", "tree.down", L("아래", "Down"), true)
tmap("k", "tree.up", L("위", "Up"), true)
tmap("<Down>", "tree.down", L("아래", "Down"), true)
tmap("<Up>", "tree.up", L("위", "Up"), true)
tmap("gg", "tree.first", L("맨 위", "Top"), true)
tmap("G", "tree.last", L("맨 아래", "Bottom"), true)
tmap("{", "tree.prev_folder", L("앞 폴더", "Previous folder"), true)
tmap("}", "tree.next_folder", L("다음 폴더", "Next folder"), true)
tmap("<C-d>", "tree.half_down", L("반 화면 아래", "Half page down"))
tmap("<C-u>", "tree.half_up", L("반 화면 위", "Half page up"))
tmap("<CR>", "tree.open", L("열기 · 폴더 접기/펴기 · 고르기 중이면 고르기/풀기", "Open · toggle folder · while selecting: select/unselect"))
tmap("h", "tree.collapse", L("접기 (블록 안이면 그 폴더·main으로 올라가 접기)", "Close (inside a block: go up to its folder or main and close it)"))
tmap("l", "tree.expand", L("펴기 (펼친 폴더·main이면 첫 줄로)", "Open (if open: go to its first row)"))
tmap("<Left>", "tree.collapse", L("폴더 접기", "Close folder"), true)
tmap("<Right>", "tree.expand", L("폴더 펴기", "Open folder"), true)
tmap("za", "tree.fold", L("접기/펴기 (폴더·main)", "Toggle (folder or main)"))
tmap("H", "tree.scope", L("모든 세션 ↔ 띄운 폴더 아래", "All sessions ↔ under the launch folder"))
tmap("M", "tree.scope_main", L("지금 main만 ↔ 되돌리기", "Current main only ↔ back"))
tmap("a", "tree.new", L("새 세션 (이 폴더)", "New session (this folder)"))
tmap("s", "tree.new_sub", L("sub 세션 (이 main 아래)", "Sub session (under this main)"))
tmap("A", "session.new_folder", L("새 세션 (폴더 고르기)", "New session (pick folder)"))
-- y: 커서 세션의 id 전체를 복사 (폴더 줄이면 폴더 경로, neo-tree y 자리). 본문 y와 같이 시스템 클립보드에도 (clipboard = "unnamedplus")
tmap("y", "tree.yank", L("세션 id 복사 (폴더 줄이면 경로)", "Copy session id (on a folder: its path)"))
-- r: 이름 바꾸기 (neo-tree r 자리, 한 줄 창. 비우고 Enter면 자동 이름으로), e: 가장 긴 줄만큼 넓게 ↔ 되돌리기 (neo-tree e 자리)
tmap("r", "tree.rename", L("이름 바꾸기", "Rename"))
tmap("e", "tree.toggle_width", L("넓게 ↔ 되돌리기", "Widen ↔ back"))
-- c: 커서 줄 세션을 fork (neo-tree c copy 자리, Space bf와 같다). 폴더 줄이면 알리기만
tmap("c", "tree.fork", L("fork (커서 세션)", "Fork (cursor session)"))
-- <A-j> <A-k>: 같은 폴더의 main끼리·같은 main의 sub끼리·폴더끼리 자리를 맞바꾼다 (차례는 코어가 가져서 모든 UI가 같다)
tmap("<A-j>", "tree.move_down", L("아래로 옮기기", "Move down"))
tmap("<A-k>", "tree.move_up", L("위로 옮기기", "Move up"))
tmap("d", "tree.delete", L("지우기 (확인 창: y·Enter 예, n·Esc 아니오, sub가 딸린 main이면 m main만)", "Delete (confirm: y·Enter yes, n·Esc no, m main only when it has subs)"))
tmap("V", "tree.select", L("여러 개 고르기 (j k gg G로 범위, Enter 고르기/풀기)", "Select multiple (range with j k gg G, Enter select/unselect)"))
tmap("<Esc>", "tree.cancel", L("고르기 그만", "Stop selecting"))
tmap("q", "tree.toggle", L("트리 닫기", "Close tree"))
tmap("?", "keymap.window", L("이 도움말", "This help"))

-- 맥락 보드 (P1 단계 5-2, ADR-0020. LazyVim의 outline·Trouble 자리: 오른쪽 위아래 끝까지).
-- Claude가 porchr MCP 도구로 결정·정할 것·할 일·메모를 적고, 여기서 보고 고친다. 원본은 세션 폴더의 board.md (nvim으로 고쳐도 된다).
-- Space mm 열기/닫기 (열면 보드로), Space ma 대화 창의 지금 블록(visual이면 고른 글)을 보드에 (더하기 창이 뜬다. 칸은 Tab으로)
group("<leader>m", L("맥락 보드", "context board"))
map(n, "<leader>mm", "board.toggle", L("맥락 보드 열기/닫기", "Toggle context board"))
map(nv, "<leader>ma", function()
  local visual = p.state().visual ~= nil
  p.action("board.add_block")
  if visual then p.mode.set("normal") end
end, L("지금 블록(고른 글)을 보드에", "Add this block (selection) to the board"))
-- 보드 창에서만 먹는 키 (win = "board", 트리와 같은 방식). Ctrl+h로 대화 쪽, 대화 쪽에서 Ctrl+l로 보드.
-- Enter는 원래 메시지로 (대화 창의 그 블록. '' 로 돌아온다), p는 대화 창만 옮겨 미리 본다 (보드에 남는다).
-- 그 뒤 입력창으로 가도 대화 창은 그 자리를 지킨다 (보드와 그 메시지를 보며 쓴다). 보내면 다시 맨 아래를 따라간다.
-- 더하기·고치기 창: 첫 줄이 글, Alt+Enter로 다음 줄부터 자세히, Tab 칸 바꾸기, Enter 저장, Esc 그만
local function bmap(keys, target, desc, hidden)
  map(n, keys, target, { desc = desc, win = "board", hidden = hidden })
end
bmap("j", "board.down", L("아래", "Down"), true)
bmap("k", "board.up", L("위", "Up"), true)
bmap("<Down>", "board.down", L("아래", "Down"), true)
bmap("<Up>", "board.up", L("위", "Up"), true)
bmap("gg", "board.first", L("맨 위", "Top"), true)
bmap("G", "board.last", L("맨 아래", "Bottom"), true)
bmap("{", "board.prev_section", L("앞 칸", "Previous section"), true)
bmap("}", "board.next_section", L("다음 칸", "Next section"), true)
bmap("<C-d>", "board.half_down", L("반 화면 아래", "Half page down"))
bmap("<C-u>", "board.half_up", L("반 화면 위", "Half page up"))
bmap("<CR>", "board.open", L("원래 메시지로 · 칸 접기/펴기", "Go to original message · toggle section"))
bmap("p", "board.preview", L("미리 보기 (대화 창만 옮긴다)", "Preview (moves only the conversation)"))
bmap("a", "board.add", L("더하기 (커서 칸에)", "Add (to the cursor section)"))
-- 사용자 칸 (ADR-0021, neo-tree의 a 파일·A 폴더처럼): A는 이 세션에 칸 더하기 (첫 줄 이름, Alt+Enter 설명).
-- 세션 칸 제목에서 r 이름·설명 바꾸기, d 칸 지우기(항목은 메모로). 모든 세션에 둘 칸은 설정 파일 [board] sections
bmap("A", "board.section_add", L("칸 더하기 (이 세션)", "Add section (this session)"))
bmap("K", "board.info", L("칸·항목 정보 (출처·설명·원래 메시지)", "Section·item info (source·description·original message)"))
-- 앞 세션의 보드에서 가져오기 (/clear 앞 세션 ADR-0033, fork한 앞 세션 ADR-0038, 흐름의 앞 단계 세션 ADR-0036, p 미리 보기의 짝): 그 보드의 항목 목록 창, Tab으로 여럿 고르고 Enter로 복사.
-- 가져온 항목의 원래 메시지는 앞 세션의 그 메시지다 (Enter로 그 세션에 간다)
bmap("P", "board.copy_prev", L("앞 세션(/clear 앞·fork 앞·앞 단계)에서 가져오기 (Tab 고르기, Enter)", "Copy from the session before (/clear, fork, previous step) (Tab pick, Enter)"))
bmap("r", "board.edit", L("고치기 (첫 줄 글, 다음 줄부터 자세히. 세션 칸 제목이면 이름·설명)", "Edit (first line: text, next lines: details. On a session section title: name·description)"))
bmap("x", "board.done", L("끝 표시 (할 일·정할 것·사용자 칸)", "Mark done (To do·Open questions·user sections)"))
bmap("d", "board.delete", L("지우기 (확인 창. 세션 칸 제목이면 칸, 항목은 메모로)", "Delete (confirm. On a session section title: the section, its items move to Notes)"))
bmap("za", "board.fold", L("칸 접기/펴기", "Toggle section"))
bmap("q", "board.toggle", L("보드 닫기", "Close board"))
bmap("?", "keymap.window", L("이 도움말", "This help"))

-- 찾기·알림·나가기
group("<leader>s", L("찾기", "search"))
map(n, "<leader>sk", "keymap.list", L("키맵 목록", "Keymaps"))
-- 세션 찾기 (P1 단계 6-2, ADR-0026. LazyVim의 grep 자리): 모든 세션의 기록(질문·답·생각·도구 제목·질문 창·보드·출력)에서 찾는
-- 가운데 창. 치고 멈추면 찾는다. 창 안: Ctrl+N/P·↑↓ 옮기기, Enter 가기(그 세션의 그 메시지, 찾은 말이 / 찾는 글이 되어 n N),
-- Esc 닫기, Ctrl+T 이 폴더 아래만 ↔ 모든 세션. 다시 열면 지난 말·결과가 그대로다. 다른 세션에서 왔으면 Space bb로 돌아간다
-- 세션 id 앞 4글자 이상(또는 전체 id)을 치면 그 세션 줄이 결과 맨 위에 뜬다 (Enter로 그 세션으로, porchr ui <id 앞자리>와 같은 규칙)
map(n, "<leader>sg", "search.sessions", L("세션 찾기 (모든 세션)", "Search sessions (all sessions)"))
map(n, "<leader>/", "search.sessions", L("세션 찾기 (모든 세션)", "Search sessions (all sessions)"))
map(nv, "<leader>sw", function()
  local visual = p.state().visual ~= nil
  p.action("search.sessions_word")
  if visual then p.mode.set("normal") end
end, L("커서 낱말·고른 글로 세션 찾기", "Search sessions for word·selection"))
map(n, "<leader>n", "notify.history", L("지난 알림", "Notification history"))
group("<leader>q", L("나가기", "quit"))
map(n, "<leader>qq", "quit", L("나가기", "Quit"))
group("g", L("가기", "goto"))
group("z", L("접기", "fold"))

-- 에이전트 상태는 porchr-ui 기본 에이전트 줄(대화 맨 아래)에 보인다. 문구를 바꾸려면 p.agentline(function(s) ... end)

-- 코어 이벤트: 멈춘 턴은 알려 준다. 이벤트는 코어가 보낸 모양 그대로다 (payload 필드는 camelCase)
p.on("turn_ended", function(ev)
  if ev.payload.stopReason == "cancelled" then
    p.notify(L("턴을 멈췄다 (porchr-nvim)", "Turn stopped (porchr-nvim)"))
  end
end)

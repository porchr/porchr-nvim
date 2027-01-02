# porchr-nvim 안내서

[English](guide.md) · 한국어

자세한 안내서다. 짧은 판은 [README](../README.ko.md).

## 목적

porchr-ui를 nvim/LazyVim처럼 다루게 하는 기본 플러그인. 키맵과 모드를 정한다 (테마·아이콘은 정하지 않는다: 아래 "테마·아이콘").

**기본 플러그인:** `porchr`를 설치하면 화면 묶음 [porchr-code](https://github.com/porchr/porchr-code)와 같이 켜진 채로 깔린다. porchr-code에는 normal 조작(`porchr-code.keymap`: Claude Code처럼 모드 없는 입력)도 있고, porchr-ui는 조작 플러그인을 하나만 읽는다: 처음 실행할 때 처음 실행 창이 어느 것을 쓸지 묻는다 (아래 "조작 고르기"). 다른 것을 고르지 않으면 porchr의 조작은 nvim식이다.

- **하는 것**: porchr-ui의 기능에 nvim/LazyVim식 키를 묶는다. 모달 편집(NORMAL·INSERT·VISUAL·REPLACE), leader 키와 which-key 창, 대화 기록을 키보드로 다니기(`j`/`k`/`gg`/`G`, `/` 찾기, 마크), 세션 찾기·입력창의 보낸 글 불러오기·sub 세션과 흐름·세션 이어받기와 fork 키. 기능(편집 엔진, 동작)은 porchr-ui에, 화면(세션 트리, 머리줄, 답 창, 목록 창)은 porchr-code에 있고 여기서는 키만 묶는다
- **하지 않는 것**: 특정 에이전트 CLI(Claude Code 등)의 원래 UI를 고치는 것. 에이전트 작업을 nvim에서 실시간으로 보는 것(nvim ↔ 에이전트 브리지).

## 기본 플러그인: 설치와 켜기

- 파일: `porchr-plugin.toml`(매니페스트: `name`, `version`, `api = 3`, `entry = "init.lua"`, `kind = "keymap"`, `style = "nvim"`, 처음 실행 창에 보이는 `description`), `init.lua`
- **porchr 설치 스크립트가 깔고 켠다** ([설치](https://github.com/porchr/porchr/blob/main/docs/guide.ko.md#설치), Homebrew도). 설치 위치는 `~/.local/share/porchr/plugins/porchr-nvim/`이고 (`~/.config` 밖. Homebrew는 `<prefix>/share/porchr/plugins/porchr-nvim`) porchr-code가 그 옆이다. 설정 파일(`~/.config/porchr/config.toml`)에 `[ui] plugins`가 없고 다른 조작을 고르지 않았으면 porchr-ui가 설치된 porchr-nvim을 켠다. 그래서 설치 스크립트가 `~/.config`에 쓰지 않는다
- **조작 고르기:** 처음 실행이고(처음 실행 창에서도 설정 파일에서도 권한 모드를 아직 고르지 않았다) 조작 플러그인이 둘 이상 깔려 있고 `--plugin`도 `[ui] plugins`도 없으면, 처음 실행 창이 권한 모드 앞에 어느 것을 쓸지 묻는다 (이 플러그인, porchr-code의 normal 조작 …). 답은 porchr의 state 폴더에 남는다 (설정 파일은 쓰지 않는다). 다시 고르기는 `<leader>ak`(normal 조작이면 `Ctrl+X k`)나 `porchr setup --keymap <이름>`(`porchr-nvim`, `porchr-code.keymap`). `[ui] plugins`·`--plugin`에 조작 플러그인을 적었으면 그것이 답보다 이긴다. 세션 트리 같은 화면 창 안의 키는 고른 조작을 따른다: 화면 플러그인마다 조작 모양에 맞는 자기 키를 묶는다 (`porchr.style()`)
- 끄기: 설정에 `[ui] plugins = []`, 또는 `porchr ui --no-keymap`: porchr-ui 내장 키맵으로 돌고 porchr-code의 화면은 남는다. `porchr ui --no-plugins`는 porchr-code까지 플러그인을 하나도 읽지 않는다. 플러그인이 없거나 고장 나면 porchr-ui 내장 키맵으로 돈다
- 개발: `porchr ui --plugin <이 저장소 폴더>`로 설치된 것 대신 이 폴더를 읽는다 (화면 묶음은 `--screen <porchr-code 폴더>`로 같게)
- **글 언어:** 키 설명(which-key 창·`<leader>sk`·창 도움말 `?`)·묶음 이름·이 플러그인의 알림은 설정 파일 맨 위 `lang`을 따른다 (`lang = "ko"`면 한국어, 없으면 영어. porchr-ui의 `porchr.lang()`). `porchr.lang`이 없는 옛 porchr-ui면 영어다. 모드 이름(NORMAL 등)은 두 언어 같다. 코드 주석은 한국어다
- **시험:** `lua tests/i18n.lua` (Lua 5.4): 두 언어의 글이 다 있는지, 영어에 한글이 없는지. 화면에서 키가 닿는지는 porchr-ui `tests/ui_tmux.sh`가 이 저장소를 읽어 본다 (영어 장면도 있다)
- **답 창:** 권한 요청·질문·계획 승인의 답 창과 그 키(↑↓·Ctrl+N/P·숫자·Enter·Esc. 질문이 여럿이면 ←→, 여럿 고르기 질문은 Space도, 계획은 PgUp/PgDn도. 이 조작이면 `j`/`k`도 답 줄을 옮긴다)는 화면 묶음 porchr-code의 ask 플러그인이 갖고, 이 플러그인 키맵보다 먼저 받는다 (그 창이 받지 않는 Space·Tab·Ctrl+h/j/k/l은 이 플러그인 키로). 그 플러그인이 없거나 porchr-ui의 최소판 답 고르기가 그 위에 떴을 때도 `j`/`k`는 최소판의 답 줄을 옮긴다 (다른 키는 같다). `y`/`n`은 묶지 않는다 (한글 상태의 ㅛ/ㅜ는 Enter와 같이 와서 엉뚱한 답이 될 수 있다). `<leader>aa`로 답 창에 간다
- **키 이름:** LazyVim 문서처럼 `<leader>ap`는 leader 키, `a`, `p` 차례다. leader는 Space이고, 바꾸려면 `~/.config/porchr/init.lua`에 `porchr.opt.leader = ","` (porchr는 그 파일을 이 플러그인 뒤에 읽는다). which-key 창, 키맵 목록(제목에 `<leader> = Space`), porchr-ui의 안내 글도 같은 모양으로 쓴다. 그냥 `Space`는 Space 키 그 자체다 (대화 창 블록 접기, 답 창 체크)
- **옵션:** 이 플러그인은 `porchr.opt`를 이렇게 정한다: `leader = " "`, `hangul_keys = true`, `builtin_keys = false`, `hintline = false` (porchr-code statusline 플러그인의 옵션), `timeoutlen = 300` (which-key 창이 뜨기까지 ms), `clipboard = "unnamedplus"`, `autoindent = true`, `shiftwidth = 2`, `normal_after_submit = true`, `ignorecase = true`, `smartcase = true`. 바꾸려면 `~/.config/porchr/init.lua`에 적는다 (예: `porchr.opt.normal_after_submit = false`). porchr-ui의 다른 옵션은 기본값 그대로 두고, 같은 자리에서 바꾼다: `transcript_padding_top` (대화 창 위 빈 줄 수, 기본 1, 0~3), `hide_work` (띄울 때 작업 과정을 숨겨 두기, 기본 `false`, 아래 `<leader>ut`), `completion` (아래 "자동완성"), `theme`·`icons` (아래 "테마·아이콘"). porchr-ui의 옵션은 [플러그인 API 설명서](https://github.com/porchr/porchr-ui/blob/main/docs/plugin-api.ko.md)에 있다. 세션 트리의 옵션(`tree_open`·`tree_width`·`tree_scope`)은 porchr-code tree 플러그인의 것이다 (아래 "세션 트리")
- **키 (LazyVim 관례):** Space를 누르고 잠깐 있으면 which-key 창이 뜨고, 전체 키는 `<leader>sk`로 본다. 그래서 바닥 안내 줄은 끈다(`hintline = false`). porchr-ui 내장 전역 키(Ctrl+Q, Ctrl+X, Tab 등)는 끈다(`builtin_keys = false`). 입력창 글 편집 키(Enter 보내기, Alt·Shift+Enter, BS, 화살표)는 porchr-ui 것이 남는다. which-key 창의 묶음: `<leader>a` 에이전트, `<leader>b` 세션, `<leader>f` 새로 만들기, `<leader>s` 찾기, `<leader>u` 화면, `<leader>q` 나가기, `[` 이전, `]` 다음, `g` 가기, `z` 접기

  | 키 | 동작 |
  |---|---|
  | `<leader>qq` | 나가기 (그 뒤 코어가 할 일은 코어 설정 `[core] on_ui_quit`대로, `stop`이고 도는 턴이나 백그라운드 작업이 있으면 porchr-ui가 먼저 묻는다: porchr-ui 안내서) |
  | `<leader>aa` / `<leader>ac` / `<leader>aj` / `<leader>ar` | 답 창으로 / 턴 멈추기 / 답 대기 세션으로 / 코어 다시 붙기 |
  | `<leader>ap` | 권한 모드 다시 고르기 (porchr-ui 처음 실행 창, `setup.permission`) |
  | `<leader>ak` | 조작 플러그인 다시 고르기 (porchr-ui 처음 실행 창, `setup.keymap`: 이 플러그인, 화면 묶음 porchr-code의 normal 조작 …, 고르면 바로 다시 읽는다. `[ui] plugins`·`--plugin`에 조작 플러그인을 적었으면 그것이 이긴다) |
  | `<leader>al` | 지금 세션의 에이전트 CLI 로그인 (`agent.login`): Claude Code는 porchr 안(`claude -p`)에서 `/login`을 막는다. `$EDITOR`처럼 화면을 넘겨 `porchr login`(Claude Code의 `claude auth login`)을 돌리고, 끝나면 Claude Code가 쓴 글을 읽을 수 있게 Enter를 기다렸다가 돌아온다. 0이 아닌 값으로 끝나면 알린다 |
  | `<leader>au` | 구독 사용량 창: 코어가 모든 세션에서 모은 에이전트마다의 최근 값 (Claude Code: 5시간·7일 창(계정에 따라 다른 창도)의 쓴 비율·풀릴 때까지 남은 시간·풀리는 시각·상태, 추가 사용량, 받은 때, 알린 세션). 값은 Claude Code가 API를 부를 때 알린 그대로다. 거르기 줄 없이 `j` `k` `gg` `G`로 움직이고 `q`로 닫는다 (`usage.view`) |
  | `<leader>ab` | 백그라운드 작업으로: 입력창 밑 줄(도는 서브에이전트·백그라운드 명령)의 작업을 띄운 블록으로, 누를 때마다 다음 작업 (`tasks.jump`) |
  | `<leader>as` | 도는 sub로: 입력창 밑 도는 sub 줄의 sub로. main(이나 돌지 않는 sub)이면 첫 sub, 도는 sub면 다음 sub, 끝이면 main (`subs.jump`) |
  | `<leader>af` | 흐름 보기: 지금 세션(sub면 그 main)이 든 흐름의 단계 줄·상태·보고 미리 보기. `Enter` 그 단계 세션, `Ctrl+G` 그 보고 파일을 `$EDITOR`로, `Ctrl+E` 흐름 끝내기·끝낸 흐름 다시 열기 (`flow.view`) |
  | `<leader>ah` | 흐름 넘기기: 입력창의 글(비었으면 에이전트의 마지막 글)을 보고로, 같은 폴더의 새 main인 다음 단계에 (확인 창 `y`·`Enter`, `flow.handoff`). 흐름에 들지 않은 세션이면 이 세션이 1단계인 흐름이 생긴다. main만 넘긴다. 턴 도중에는 입력창의 글만 보고가 되고, 그 턴이 끝나면 다음 단계가 뜬다 |
  | `<leader><Space>` / `<leader>,` | 세션 고르기 (모든 세션, 지금 window에) / 이 탭 buffer 고르기 (buffer는 세션의 대화나 Markdown 파일(canvas), 목록은 탭마다) |
  | `H` `L` · `[b` `]b` / `[B` `]B` / `<leader>bb` | 이 탭 buffer 목록의 앞·뒤를 이 window에 (LazyVim처럼 `H` `L`이 보이는 곳 위·아래 줄을 덮는다: 그 이동은 visual·연산자 뒤에만) / 지금 buffer의 목록 차례를 앞·뒤로 / 이 window의 바로 전 buffer (목록에서 뺀 것도 원래 자리에 다시 넣는다: nvim `:e #`) |
  | `<leader>bd` / `<leader>bo` / `<leader>bl` / `<leader>br` / `<leader>bD` | 목록에서 빼기 (세션은 지우지 않는다): 지금 것 / 다른 것 모두 / 왼쪽 것들 / 오른쪽 것들. 보일 것이 없는 window는 바로 전 buffer로, 없으면 지금 세션 (다른 window에 보여도 window는 남는다, 마지막 window면 welcome: 목록에 세션이 없으면 글을 보내 새 세션을 연다). 뺀 것은 `<leader>bb`로 다시 연다 / 지금 세션 지우기 (트리 `d`와 같은 확인 창) |
  | `gf` / `<C-w>f` / `<C-w>gf` | 커서의 파일을 canvas로: 대화 글의 파일 경로, 도구 블록(Write·Edit)이 쓴 파일, canvas 안 상대 링크(그 파일의 폴더에서). 커서 아래가 경로가 아니면 같은 줄 뒤에서 찾는다. 지금 window가 canvas·welcome이면 그 window에, 대화면 오른쪽에 나눠서 / 아래로 나눠서 / 새 탭에. 캔버스가 아니면(`.md`가 아니거나 세션 main 폴더의 `.porchr/canvas/` 밖) 읽지 않고 알리기만 (`open.file`·`open.file_split`·`open.file_tab`) |
  | `<leader>ff` | canvas 열기: 캔버스만 (main 세션 폴더의 `.porchr/canvas/` 아래 `.md`, 하위 폴더까지). 대화를 보이는 window에서 열면 오른쪽에 나눠서, canvas window면 그 window에. canvas는 읽기 전용이고 파일이 바뀌면 다시 그린다 (`canvas.pick`) |
  | `<leader>fc` | 에이전트가 마지막으로 쓴 캔버스 열기 (이 porchr-ui가 보는 세션에서. 알림 "에이전트가 캔버스를 썼다"가 이 키를 보인다). 이 탭에 보이면 그 window로, 아니면 대화 window에서 `porchr.opt.canvas_split` 쪽에 나눠서 (`canvas.open_last`) |
  | `<C-w>` + `h` `j` `k` `l` / `s` `v` / `c` `q` / `o` / `w` `W` / `>` `<` `+` `-` `=` · `<leader>-` `<leader>\|` · `<leader>wd` · `<leader>wm` | window 옮기기 / 아래·오른쪽으로 나누기 (새 window도 같은 buffer: 대화 window면 그 세션, 스크롤·커서는 window마다. 그 뒤로는 window마다 buffer가 따로라 다른 세션을 나란히 볼 수 있고, 입력창은 지금 window(마지막으로 포커스가 있던 window)의 세션으로 보낸다. 지금 window에 닿는 나눔 줄은 입력창 테두리 색) / 닫기 (탭의 마지막 window를 닫으면 다른 탭이 있으면 그 탭을 닫고, 마지막 탭이면 welcome: buffer 목록도 빈다. 나가기는 `<leader>qq`) / 지금 window만 (세션 트리도 닫는다) / 다음·앞 window / 크기 · 나누기 · 닫기 · 크게 ↔ 되돌리기 |
  | `<leader><tab><tab>` / `<leader><tab>]` `<leader><tab>[` · `gt` `gT` / `<leader><tab>f` `<leader><tab>l` / `<leader><tab>d` / `<leader><tab>o` | 새 탭 (welcome, 맨 끝) / 다음·앞 탭 (돈다. `3gt`는 셋째 탭, `2gT`는 둘 앞) / 처음·마지막 탭 / 탭 닫기 (오른쪽 탭으로, 마지막 탭이면 왼쪽. 탭이 하나면 welcome) / 다른 탭 모두 닫기. 탭마다 window 나눔·buffer 목록·지금 세션·세션 트리가 따로다 (LazyVim과 같은 키). 탭이 둘 이상이면 buffer 줄 오른쪽에 탭 번호. 세션 트리 `t`·고르기 창 `Ctrl+T`도 새 탭에 연다. 탭을 닫아도 세션은 지우지 않는다 |
  | `<leader>bR` / `<leader>bc` / `<leader>by` | 지금 세션 이름 바꾸기 (지금 이름이 든 한 줄 창, 비우고 Enter면 자동 이름으로. 사용자가 정한 이름이 자동 이름보다 늘 이기고, 코어가 가져서 모든 UI에 같다) / 세션 정보 (이름과 그 출처, porchr 세션 id, claude 세션 id, 폴더, main·sub, 세션의 출처(이어받은·fork로 이어받은 Claude 세션, fork한 앞 세션, fork해 간 세션), 흐름 단계, 만든 때, 상태, 모델·effort, 정한 spec과 그 출처, 권한 모드, 로그인, 세션 폴더. 거르기 줄 없이 `j` `k` `gg` `G`로 움직이고 `q`로 닫는다. `Enter` 그 줄의 값 복사, `y` 세션 id 복사, `r` 이름 바꾸기) / 지금 세션 id 복사 |
  | `<leader>bf` | 지금 세션 fork: 같은 폴더에 새 porchr 세션을 내고, 그 대화는 지금 세션의 대화를 이어받는다 (첫 질문 때 뜬다, 지금 세션은 그대로). 보던 화면이 새 세션으로 간다. 아래 "이어받기·fork" (`session.fork`) |
  | `<leader>bx` | 지금 세션의 에이전트 프로세스 닫기: 대화 기록은 남고 다음 글을 보내면 다시 띄운다 (`porchr close`와 같다, buffer를 목록에서 빼는 `<leader>bd`와 다르다). 턴이 도는 중이거나 백그라운드 작업(백그라운드 명령·하위 에이전트)이 남았으면 확인 창으로 묻는다 (닫으면 같이 끝난다), 쉬면 바로, 끝남이면 알리기만. 트리에서는 `x`가 커서 세션 (`session.close_agent`) |
  | `<leader>bm` | 지금 세션의 모델·effort·권한 모드 창. 다른 에이전트의 모델도 있고, 그것을 고르면 새 세션을 연다 (porchr-code의 창: 입력창 `/model`·`/effort`도 이 창을 연다, `session.spec`. `/login`·`/status`·`/resume` 같은 porchr가 맡는 다른 슬래시 명령은 porchr-code 안내서에). 이 조작에서는 거르기 줄 없이 열린다: `j` `k` 모델, `h` `l` effort, `gg` `G`, `H` 판 보이기·감추기, `Tab` 권한 모드, `Ctrl+F` 거르기 줄 켜기·끄기, `Enter` 정하기, `q`·`Esc` 닫기 |
  | `<leader>fn` / `<leader>fN` | 새 세션 (지금 세션의 폴더에) / 폴더 골라 새 세션 (세션을 연 폴더가 최근 순, 치면 거르기, `/` `~` `.`로 시작하면 경로를 치고 Tab으로 채우기, Enter. 없는 폴더는 만들지 않는다) |
  | `<leader>fA` | 에이전트 골라 새 세션 (`<leader>fn`은 기본 에이전트로 연다: 설정 파일 `default_agent`) |
  | `<leader>fs` | sub 세션: 지금 세션이 main이면 그 아래, sub면 그 main 아래에 지금 세션의 폴더로 (권한 모드는 main의 지금 모드, main이 계획 모드면 main에 정한 모드. `session.new_sub`) |
  | `<leader>fa` | 에이전트 세션 이어받기 창: porchr 밖(터미널)에서 만든 Claude Code 세션이나 지운 porchr 세션의 대화를 새 porchr 세션으로 잇는다. 그 CLI 기록의 세션 목록(고친 때가 늦은 것부터, 지금 세션의 폴더와 그 아래가 먼저), 치면 거르고 `Enter`. 아래 "이어받기·fork" (`session.adopt`) |
  | `<leader>ft` | 휴지통 창: 지운 세션과 크기. `Enter` 되살려 열기, `Ctrl+R` 되살리기만, `Ctrl+E` 영구히 지우기, 맨 아래 줄은 비우기 (영구히 지우기는 늘 먼저 묻는다) (`trash.view`) |
  | `<leader>sk` / `<leader>n` | 키맵 목록 / 지난 알림 |
  | `<leader>sg` · `<leader>/` / `<leader>sw` | 세션 찾기 (모든 세션의 기록. 세션 id 앞 4글자 이상을 치면 그 세션 줄이 맨 위) / 커서 낱말·고른 글로 세션 찾기 |
  | `<leader>si` | 보낸 글 찾기 창 (Claude Code의 `Ctrl+R` 창, 아래 "보낸 글 불러오기", `search.history`) |
  | 목록 창 (키맵, 세션 고르기, 세션 찾기, 폴더 고르기, 이어받기, 테마, 지난 알림, 흐름 보기, 세션 정보, 구독 사용량): `Ctrl+d` `Ctrl+u` | 목록 반 화면 아래·위 (LazyVim snacks picker) |
  | 세션 찾기 창: `Ctrl+N` `Ctrl+P` `↑` `↓` / `Enter` / `Ctrl+T` / `Esc` | 옮기기 / 그 세션의 그 메시지로 (찾은 말이 `/` 찾는 글이 되어 `n` `N`, 다른 세션에서 왔으면 `<leader>bb`로 돌아온다) / 이 폴더 아래만 ↔ 모든 세션 / 닫기 (다시 열면 그대로) |
  | 보낸 글 찾기 창: `Ctrl+N` `Ctrl+P` `↑` `↓` / `Enter` / `Ctrl+T` / `Esc` | 옮기기 / 고른 글을 입력창에 넣기 (보내지 않는다) / 범위 모든 세션(기본) → 이 폴더 → 이 세션 / 닫기 (쓰던 글 그대로) |
  | `Ctrl+h/j/k/l` | 창 이동 (위에서부터 대화 → 답 창 → 입력창). 가장자리면 tmux 패인으로. NORMAL에서만 |
  | `<leader>ui` | 입력창 켜기/끄기 (켜면 입력창으로) |
  | `<leader>uC` | 테마 고르기: 커서를 옮기면 화면이 바로 그 테마로 바뀐다 (미리 보기). Enter 정하기, Esc 되돌리기. 고른 것은 porchr-ui를 닫을 때까지 |
  | `<leader>ut` | 작업 과정 숨기기·보이기: 턴마다 사용자 글(또는 그 턴을 연 메시지)과 에이전트의 마지막 글 사이(생각·명령·도구 호출·중간 글). 숨긴 작업 과정은 줄이 하나도 없다. 턴 끝 줄(`✻ Worked for 30s`)은 남고, 권한 요청·질문·오류와 porchr가 남긴 줄(agent spec 바꿈·자동 이어 가기·`/clear`·fork·흐름 이어짐)은 늘 보이고 작업 과정을 가른다 (턴 중에 모델을 바꾸면 spec 줄 앞뒤로 나뉜다). `/` 찾기가 숨긴 작업 과정 안에서 맞거나 그 안 블록으로 뛰면 그 작업 과정을 보인다. 끄면 작업 과정마다 펼침·접힘이 그대로 돌아온다. 그 porchr-ui 전체에 걸리고 (세션을 바꿔도 그대로) 켤 때마다 꺼진 채로 시작한다. 숨긴 채로 시작하려면 `porchr.opt.hide_work = true` (`transcript.toggle_work`). 숨김은 보기일 뿐이라 기록은 그대로다 |
  | `i` `a` `I` `A` `o` `O` (입력창에서) / `Esc` `Ctrl+C` | INSERT (여기서·뒤에서·줄 첫 글자·줄 끝·아래 줄·위 줄) / NORMAL. 본문(대화 창)에서는 아무것도 하지 않는다 |
  | `Enter` | 대화 창: 커서가 있는 블록 펼치기/접기, 입력창(NORMAL): 보내기. 대화 창 질문 밑 그림 줄(`[Image #2] 8×4 png`)이면 그 질문의 그림을 그 그림부터 크게 보이는 갤러리 창 (그 줄이나 질문 그림 상자를 눌러도, 상자는 첫 그림부터). 갤러리에서 `h`/`l`·`←`/`→` 앞·다음 그림, `Esc`·`q` 닫기 (창과 키는 화면 묶음 porchr-code의 transcript 플러그인 것) |
  | `Enter` (INSERT) | 보내기. 보내면 NORMAL로 간다 (`normal_after_submit = true`). 턴이 도는 중이라 못 보냈으면 INSERT 그대로. INSERT에 남으려면 `~/.config/porchr/init.lua`에 `porchr.opt.normal_after_submit = false` |
  | `h l j k w b e W B E 0 ^ $ gg G` | 이동 (숫자 접두: `3w`, `10l`, `5G` = 다섯째 줄). 화살표·Home·End도 이동. 입력창과 대화 창이 같다. `j` `k`(와 ↑ ↓)는 숫자가 없으면 화면 줄, 숫자를 주면 글 줄 (LazyVim과 같다, 길게 감긴 줄에서 다른 줄처럼 움직인다). 대화 창에서는 숫자를 줘도 화면 줄이고, 숫자 없는 `gg` `G`도 화면 줄 단위 |
  | `{` `}` / `Ctrl+d` `Ctrl+u` | 앞·다음 빈 줄(vim 문단, 공백만 있는 줄은 빈 줄이 아니다. 입력창은 `d}`, 대화 창은 `y}`도 된다. 대화 창에서는 블록 안 빈 줄(에이전트 글의 문단 사이, 출력 안 빈 줄)과 블록 사이 빈 줄에 선다) / 반 화면 (보이는 곳과 커서를 같이). 입력창은 커서 위아래에 4줄을 남기고 스크롤한다 |
  | 입력창: `d` `c` `y` + 이동·`iw`·`aw`, `dd` `cc` `yy` | 지우기·바꾸기·복사 (`d2w` = `2dw`). 누르는 중인 키는 입력창 제목에 (`· d2`) |
  | 입력창: `x` `X` `D` `C` / `p` `P` / `u` `Ctrl+r` / `g-` `g+` | 글자 지우기 / 붙이기 / 실행 취소·다시 하기 (INSERT 하나가 실행 취소 한 번) / 바꾼 차례로 앞·뒤 상태 (nvim처럼 실행 취소 나무: 되돌린 뒤 고쳐도 되돌린 상태가 갈래로 남고, `g-` `g+`는 갈래를 건너 간다) |
  | 입력창: `Alt+j` `Alt+k` (`<A-j>` `<A-k>`, NORMAL·visual·INSERT) | 지금 줄(visual이면 고른 줄들)을 숫자만큼 아래·위로 옮기기 (LazyVim과 같은 키, 고른 것·INSERT는 그대로). Cmd+j·Cmd+k로 쓰려면 아래 "Cmd로 줄 옮기기" |
  | 입력창: `Shift+Tab` (NORMAL·INSERT) | 이 세션의 권한 모드를 다음 것으로 (Claude Code 터미널의 Shift+Tab과 같은 차례: manual(Claude Code의 `default`) → acceptEdits → plan → bypassPermissions(그렇게 띄운 세션만) → auto(계정에서 켜졌을 때만) → manual, `permission_mode.next`). 새 세션의 모드는 `<leader>ap` |
  | 입력창: `Ctrl+P` / `Ctrl+N` (NORMAL·INSERT) | 앞 보낸 글 / 뒤 보낸 글 (가장 새 글을 지나면 쓰던 글로). 여러 줄 글이어도 커서 자리와 상관없이. 아래 "보낸 글 불러오기" (`input.history_prev`·`input.history_next`) |
  | 입력창: `v` `V` → 이동·`iw`·`aw`·`o` → `d` `x` `c` `y` / `Esc` | 글자·줄로 고르고 지우기·바꾸기·복사 / 그만 |
  | 대화 창: `y` + 이동·`iw`·`aw`, `yy`, `v` `V` → `y` | 복사 (본문은 읽기 전용이라 `y`만. 화면에서 감긴 문단은 한 줄로, 줄 앞 장식은 빼고, 목록 표시는 남긴다). 복사한 곳이 잠깐 노랗다 |
  | 대화 창·canvas window: `i` `a` / `I` / `A` | 입력창으로 가서 INSERT (위에 나눈 window에서 `Ctrl+j`를 여러 번 누르지 않아도 된다): 입력창의 지난 커서 자리 (`i`는 그 글자 앞, `a`는 뒤: `Esc`로 INSERT를 나왔으면 쓰던 자리) / 글 맨 앞 / 글 맨 끝. 숫자 접두는 버린다. 연산자 뒤(`yiw`)·visual의 `i` `a`와 `Enter`는 그대로 |
  | 시작 화면: `f` `c` `s` `r` `n` `/` `e` `q` | porchr-ui를 세션 없이 켜면 입력창 없는 시작 화면이 뜬다: 세션 찾기 (세션 고르기 창) · 캔버스 찾기 · Restore (이 폴더에서 지난번 닫을 때의 탭·window를 묻지 않고 되살린다) · 최근 세션 (최근 활동 순) · 새 세션 (띄운 폴더에 바로 연다) · 세션 글 찾기 · 세션 트리 (`<leader>e`도) · 나가기. 화면 묶음 porchr-code의 normal 조작과 같은 키 (`win = "start"`) |
  | 대화 창: `]]` `[[` / `za` / `zO` / `zc` / `Y` / `Ctrl+d` `Ctrl+u` | 다음·앞 블록 처음(블록 가운데에서 `[[`는 그 블록 처음, visual에서는 고른 범위를 블록 단위로 늘린다) / 커서 블록 펼치기·접기 (도구는 앞 30줄, 질문 밑 그림 줄에서는 `Enter`처럼 그림 갤러리) / 전부 펴기 (도구는 명령·입력 전체·결과 전체·서브에이전트 안쪽까지) / 한 단계 접기 (전부 → 30줄 → 접힘. 이미 접혔거나 접을 수 없는 블록에서는 그 블록이 든 작업 과정을 흐린 한 줄 `⋯ 작업 과정 · 도구 3 · 생각 2 · 글 1`로 접는다: nvim에서 접힌 접기의 `zc`가 바깥 접기를 접듯이. 그 줄에서 `za`·`Enter`면 다시 편다) / 커서 블록 원문 복사(에이전트 글은 Markdown, 도구는 명령과 결과 전체) / 반 화면. `za` `zO` `zc` `Y`는 대화 창 전용 키다 (`win = "transcript"`). `]]` `[[`는 그 창에서 `]t` `]b` `]z`를 가리지 않게 보통 키로 묶었다 (다른 창에서는 아무것도 안 한다) |
  | `/` `?` / `n` `N` / `*` `#` / `Esc` | 찾기 (머리줄 자리에 찾기 줄, 치는 동안 따라간다, Esc는 원래 자리로) / 다음·앞 찾은 곳 (끝에서 돌면 `W`) / 커서 낱말 찾기 / 찾은 곳 칠하기 끄기. 입력창과 대화 창의 글을 찾는다. 소문자만 치면 대소문자를 가리지 않는다 (smartcase). 대화 창에서는 접힌 블록 안도 찾아서 편다 |
  | 대화 창: `]t` `[t` | 다음·앞 턴 처음 (t = turn, 사용자 질문 블록. `[t`는 턴 가운데면 그 턴 처음, 더 없으면 맨 아래·맨 위 줄) |
  | 대화 창: `]l` `[l` | 다음·앞 링크 글 처음 (l = link. Markdown 링크는 뒤에 보이는 주소가 아니라 링크 글, 맨 주소는 그 주소. 파일 경로는 링크가 아니다. `[l`은 링크 가운데면 그 링크 처음, 더 없으면 그대로. canvas window에서도) |
  | 대화 창: `m` + a~z / `'` + 글자 / `` ` `` + 글자 / `''` | 마크 두기 / 그 줄로 / 그 글자로 / 뛰기 전 자리 (`/ n N * # gg G { } ( ) % [[ ]] [t ]t [l ]l`와 마크로 가기가 뛰기). `'`를 누르고 기다리면 마크 목록 |
  | `Ctrl+g` (NORMAL·INSERT) | 입력창 글을 `$EDITOR`(nvim)로 편집 (Claude Code의 Ctrl+G). 저장하고 닫으면 입력창 글이 바뀐다 (보내지 않는다, `u`로 되돌린다). `:cq`면 그대로 |

  **세션 찾기:** LazyVim의 grep 자리(`<leader>sg` `<leader>/` `<leader>sw`)다. 찾는 창과 그 키는 porchr-code의 pickers 플러그인 것이다 (어느 조작 플러그인이든 같은 키). 치고 멈추면 찾는다. 도는 턴의 글은 그 턴이 끝나야 찾히니, 지금 세션의 도는 턴은 `/`로 찾는다. 셸에서는 `porchr search`, 그 자리에서 열기는 `porchr ui <id> --seq <n>`
  **이어받기·fork:** 이어받기 창(`<leader>fa`)의 줄마다 이름·폴더·고친 때가 있고, 그 대화를 가진 porchr 세션이면 `porchr <이름>`, porchr 밖에서 열려 있으면 `열림 pid …`이 붙는다. 치면 이름·첫 글·폴더·브랜치·id·가진 porchr 세션으로 거른다. `Enter`는 그 대화를 가진 porchr 세션이 있으면 그 세션으로 가고 (그 세션이 지우는 중이면 알리기만), 없으면 이어받는다. 맞는 줄이 없으면 친 글을 세션 id·이름으로 이어받는다 (Claude Code `/status`에 둘 다 보인다). 이어받은 세션 맨 위에는 "이어받음" 줄과 그 CLI가 내보낸 앞 대화 블록이 있다 (처음에 접혀 있다, 마지막 압축 뒤만). 창과 그 키는 porchr-code의 pickers 플러그인 것이다 (세션 고르기 창과 같다). 고른 대화가 porchr 밖에서 열려 있으면 **충돌 창**이 뜬다: `y`·`Enter` 다시 (그 프로세스를 닫은 뒤), `f` fork (원래 세션은 그대로 두고 그 대화를 이어받은 새 대화로), `n`·`Esc` 그만. 같은 충돌 창은 질문을 보냈는데 그 세션(어느 세션이든)의 대화가 porchr 밖에서 열려 있을 때도 뜬다 (`y` 그 프로세스를 닫은 뒤 다시 보내기, `f` 이 세션을 fork해서 그 글을 새 세션에 보내기, `n`·`Esc` 그만: 글은 입력창에 남는다). 그 세션의 porchr claude가 내내 떠 있었으면 `y`는 그 claude로 보내는데 그 claude는 바깥에서 한 턴을 모른다: 먼저 `porchr close <세션>`으로 끝낸다. **fork**(`<leader>bf`, 트리 `c`)한 새 세션 맨 위와 앞 세션 끝에는 서로를 가리키는 줄이 있다 (`Enter`로 오간다). 턴 도중이거나 아직 대화가 없으면 fork하지 않고 알린다
  **세션 트리:** 트리의 키(`<leader>e`와 트리 창 안의 키)와 옵션(`tree_open`·`tree_width`·`tree_scope`)은 기본 화면 묶음 porchr-code의 tree 플러그인이 갖는다. 이 플러그인을 조작 플러그인으로 쓰면 tree 플러그인이 nvim 모양 키(neo-tree식)로 묶는다. 키 표는 [porchr-code 안내서](https://github.com/porchr/porchr-code/blob/main/docs/guide.ko.md#세션-트리)에 있다. Ctrl+h로 트리에 들어가고 Ctrl+l로 나온다. 지운 세션은 휴지통(상태 폴더의 `trash/`)으로 간다.
  숫자 접두는 NORMAL 어디서나 된다 (대화 창에서 `3j`는 세 화면 줄, `2}`는 두 블록).
  NORMAL은 창을 옮기지 않는다: 처음에는 입력창에서 NORMAL로 시작하고, INSERT에서 Esc를 누르면 입력창에 남는다 (nvim과 같다). 에이전트 상태는 대화 맨 아래의 진행 줄과 입력창 아래의 머리줄에 보인다 (porchr-code의 statusline 플러그인).
  **tmux 패인과 Ctrl+h/j/k/l:** 이 플러그인은 `porchr.opt.tmux_pane_is_vim = true`로 porchr-ui가 tmux 패인에 `@pane-is-vim` 표시(smart-splits.nvim과 같은 관례)를 두게 한다. tmux 설정의 Ctrl+h/j/k/l 바인딩이 `#{@pane-is-vim}`을 보면 porchr-ui까지 온다 (줄은 porchr-ui 안내서 "tmux에서". vim-tmux-navigator의 `is_vim` 정규식에 `porchr-ui`를 넣었으면 뺀다: 모드 없는 normal 조작으로 띄운 porchr-ui에서도 그 키를 가져간다).
  한글 입력 상태에서도 normal 모드 키가 먹는다 (`<leader>ㅂㅂ` = `<leader>qq`, `ㅇㅇ` = `dd`, `hangul_keys`. Shift 글자 `A` `I` `D` 등은 한글 상태에서 소문자가 된다: 아래 "한·중·일 입력기").
  **한·중·일 입력기:** 한글 상태의 Shift 글자는 터미널이 Shift를 빼고 자모만 보낸다 (두벌식에서 Shift가 글자를 바꾸지 않는 19개 `A` `S` `D` `F` `G` `H` `J` `K` `L` `Z` `X` `C` `V` `B` `N` `M` `Y` `U` `I`. Ghostty는 Shift만 누른 글자 키에 수식을 붙이지 않는다). 그래서 porchr-ui가 `A`와 `a`를 가를 수 없다. 메시지는 한글로 치고 NORMAL·답 창에서는 영문으로 쓰려면, INSERT를 나가거나 답 창으로 갈 때 macOS 입력기를 영문으로 바꾸는 도구를 붙인다 (nvim의 im-select.nvim과 같은 자리). porchr는 입력기를 바꾸지 않는다. 아래는 [macism](https://github.com/laishulu/macism)(`brew install laishulu/homebrew/macism`)으로 하는 예다. `~/.config/porchr/init.lua`에 넣는다:

  ```lua
  -- 영문 입력기 id는 영문 상태에서 터미널에 `macism`을 치면 나온다 (com.apple.keylayout.ABC, …US 등)
  local function english()
    -- 뒤에서 돌려 화면이 멈추지 않게. 끝의 0: 우회 창 없이 (영문으로 갈 때는 macOS 버그가 없다)
    os.execute("macism com.apple.keylayout.ABC 0 >/dev/null 2>&1 &")
  end
  -- NORMAL·VISUAL로 (켤 때도). once: INSERT Ctrl+o의 명령 하나는 INSERT로 돌아오니 그대로 둔다
  porchr.on_ui("mode", function(ev) if not ev.input and not ev.once then english() end end)
  porchr.on_ui("focus", function(ev) if ev.to == "permission" then english() end end)  -- 답 창으로
  ```

  macism이 PATH에 없으면 아무 말 없이 아무 일도 없다 (`>/dev/null`). 안 바뀌면 porchr-ui를 띄운 셸에서 `command -v macism`을 보거나 절대 경로(`/opt/homebrew/bin/macism`)로 적는다. 답 창은 포커스가 갈 때다: 권한 요청이 와도 입력창에 쓰던 글이 있으면 답 창으로 저절로 가지 않아서, Tab·`<leader>aa`로 갈 때 바뀐다. `/` 찾기 줄은 알리지 않고, 화면 플러그인의 창(세션 고르기 창, 이름 바꾸기 창 …)에서는 이 예가 바꾸지 않는다: 거기서 한글로 바꿨다면 닫은 뒤 한/영 키를 누른다. 한글로 되돌리지는 않는다 (INSERT에 들어가서 한/영 키를 누른다. 되돌리기는 macOS 버그로 늦거나 안 먹을 때가 있다). INSERT 안의 한글 상태 Ctrl 키(Ctrl+N 자동완성 등)는 이것 없이도 된다 (porchr-ui 안내서 "키보드 확장"). SSH로 다른 컴퓨터의 porchr-ui에 붙으면 그 컴퓨터에서 돌아서 이 Mac의 입력기를 바꾸지 못한다. `porchr.on_ui`는 porchr-ui [플러그인 API 설명서](https://github.com/porchr/porchr-ui/blob/main/docs/plugin-api.ko.md)에 있다
  **입력창 vim 편집:** 엔진은 porchr-ui에 있고 여기서는 키만 묶는다. 연산자 뒤 텍스트 객체는 `operator` 키맵(nvim omap)에 묶는다. `clipboard = "unnamedplus"`라 `y` `d` `c` `x`는 시스템 클립보드에도 들어가고 `p`는 시스템 클립보드에서 꺼낸다 (LazyVim과 같다). 단어는 nvim처럼 글자 갈래로 나눈다 (`porchr를`은 두 단어, `W`는 하나).
  **nvim 기본 동작:** nvim `:h index`와 맞대어 입력창·본문에서 뜻이 있는 것을 넣었다. 엔진은 porchr-ui이고, 같은 글·같은 키를 `nvim --headless`에 넣은 결과와 맞대는 시험이 있다 (porchr-ui `tests/vim/cases.txt`). 다 아는 vim 키라 which-key에서는 숨겼다 (`<leader>sk`에는 보인다).
  - flash (LazyVim의 flash.nvim, porchr-ui `tests/vim/flash.txt`가 flash.nvim을 얹은 nvim과 맞댄다): `f` `F` `t` `T`는 줄을 넘어 찾고 소문자로 치면 대소문자를 가리지 않는다. 찾는 동안 찾는 쪽 글이 흐려지고 보이는 찾는 글자가 칠해진다. 칠이 남은 동안 `f` `t`는 글자를 묻지 않고 처음 찾은 쪽으로 하나 더, `F` `T`는 반대쪽으로 (`;` `,`도). `s`는 친 글이 맞는 보이는 곳마다 그 뒤 글자에 이름표를 붙이고, 이름표를 치면 그리로 간다 (Enter는 다음 맞는 곳, 연산자 뒤면 그 글자까지, visual이면 고른 범위를 늘린다). 바꾸기 `s` `S`는 LazyVim처럼 없다 (`cl` `cc`)
  - 이동: `ge` `gE` `f` `F` `t` `T` `;` `,` `%`(숫자면 그 % 줄) `(` `)` `+` `-` `_` `g_` `|` `go` `gj` `gk` `g0` `g^` `g$` `gm` `gM`, `Ctrl+n` `Ctrl+p`(j k), `BS`(줄 처음이면 앞 줄 끝), Ctrl·Shift+화살표(단어), `Ctrl+Home` `Ctrl+End`(이 둘은 INSERT에서도). 본문에서도 먹는다 (`gj` `gk`는 `j` `k`와 같다)
  - 텍스트 객체: `iW` `aW` `i"` `a"` `i'` `a'` `` i` `` `` a` `` `i(` `a(`(`ib` `)`도) `i[` `i{`(`iB` `}`도) `i<` `ip` `ap` `is` `as` `it` `at`
  - 편집 (입력창): `r` `J` `gJ` `~` `Y`(= `y$`) `gp` `gP` `gI` `Ctrl+a` `Ctrl+x` `.`(되풀이) `gv`, 연산자 `gu` `gU` `g~` `g?` `>` `<` (두 번이면 줄: `guu` `gUU` `>>`), 숫자 붙은 INSERT(`3ia`, `2o`)
  - visual: `u` `U` `~` `g?` `>` `<` `r` `J` `gJ` `p` `P` `D` `X` `Y` `C` `R` `Ctrl+a` `Ctrl+x` `g Ctrl+a` `g Ctrl+x` `O`
  - INSERT: `←` `→`(줄 안에서만: 줄 끝·처음에서 멈춘다, nvim 기본 `whichwrap`. REPLACE도) `Ctrl+w` `Alt+BS`(앞 단어, nvim 단어 갈래) `Ctrl+u`(줄 앞) `Ctrl+t` `Ctrl+d`(들여쓰기) `Ctrl+y`(윗줄 글자) `Ctrl+v` `Ctrl+q`(다음 키 그대로, Tab도) `Ctrl+r "`·`Ctrl+r +`(레지스터·클립보드), `Alt+v`(클립보드 그림을 질문에 `[Image #N]`으로, porchr-ui `input.paste_image`. `Ctrl+v`는 vim의 그대로 넣기로 두고, Alt+V는 Claude Code가 Windows에서 쓰는 키다. macOS Ghostty는 `macos-option-as-alt`를 켰을 때만 Option+v를 Alt+v로 보낸다. 터미널에 끌어 놓은 그림 파일은 INSERT·NORMAL 어디서나 붙는다. 터미널이 붙여넣기 이벤트를 하면(Ghostty 1.4.0 이상, tmux 안이면 `focus-events on`) Cmd+V로도 화면 갈무리가 붙는다: porchr-ui 안내서 "질문에 그림"), Option+←·Option+→(단어 처음·단어 끝 뒤, 셸·macOS와 같다. Ghostty는 기본 키로 보낸다. Option+b·f는 Ghostty `macos-option-as-alt`를 켰을 때. porchr-ui 입력창 편집 키라 여기서 묶지 않는다)
  - 들여쓰기: `autoindent = true`, `shiftwidth = 2` (nvim autoindent·smarttab, LazyVim shiftwidth): `o` `O`·줄바꿈이 윗줄 들여쓰기를 따르고, 들여쓰기만 두고 나가면 지운다. `cc`는 들여쓰기를 남긴다
  **nvim 기본 동작 더:** 같은 방식으로 맞댄다 (화면 스크롤은 porchr-ui `tests/vim/screen.txt`: 창 높이 10, scrolloff 4)
  - 화면 (입력창·본문): `Ctrl+e` `Ctrl+y` 한 줄, `Ctrl+f` `Ctrl+b`(`PageDown` `PageUp` `Shift+↓↑`, 이것들은 INSERT에서도) 한 쪽, `zt` `zz` `zb`(`z<CR>` `z.` `z-`는 첫 글자로) `z+` `z^`, `M`, `H` `L`(visual·연산자 뒤만: normal은 앞·뒤 buffer). 끝에서는 빈 줄 없이 채운다 (nvim은 글 끝 아래 빈 줄까지 내린다. 커서는 nvim과 같은 줄)
  - 뛰기: `Ctrl+o` `Ctrl+i`(입력창·대화 창 따로. `Ctrl+i`는 터미널이 Tab과 가를 때: tmux 밖 Ghostty 등. **tmux 안에서는 Tab으로 와서 흐린 글 받기가 된다.** tmux 안에서도 쓰려면 porchr-ui 안내서 "tmux에서"의 Ctrl+i 줄을 tmux 설정에 더한다), `g;` `g,` 바꾼 곳, `gi` 지난 INSERT 자리, `` ]` `` `` [` `` `]'` `['` 다음·앞 마크. 입력창에도 마크 `m{a-z}`와 특별 마크 `'[ '] '< '> '^ '. '( ') '{ '}` (연산자 뒤에서도: `d'a`)
  - 찾기 잇기: `gn` `gN`(`cgn` 뒤 `.`는 다음 찾은 곳), `g*` `g#`(낱말 일부도), `gd` `gD`(커서 줄 앞에서 처음 나오는 곳), 연산자 뒤 `/` `?` `n` `N`(`d/글<CR>`), 연산자 뒤 `v` `V`(`dvj`)
  - 본문 접기 (블록 하나가 접기 하나, 작업 과정이 그 바깥 접기): `zo`(한 단계 펴기, `zc`의 거꾸로) `zC`(작업 과정도 접는다) `zA` `zR` `zM`(모든 블록과 모든 작업 과정) `zv` `zj` `zk` `[z` `]z`. 접힌 작업 과정 줄에서 `zo` `zO` `zA` `zv`는 그 작업 과정을 편다
  - 그 밖: `R` 바꿔 쓰기(REPLACE, `Insert` 키로 INSERT와 오간다), INSERT `Ctrl+o`(normal 명령 하나), `U` 줄 되돌리기, visual 바꾸기의 `.`(같은 넓이), `[(` `[{` `])` `]}`, `]p` `[p`(들여쓰기 맞춤), `ga` `g8` `g Ctrl+g`(알림), `gx`(커서의 주소·경로 열기, 커서가 링크 위면 그 링크 주소: 대화 창 링크 글·표 안 링크, 입력창 `[글](주소)`의 글·괄호), 숫자를 세다가 `Del`은 끝 자리를 지운다. Finder가 만든 NFD 한글·결합 부호·ZWJ 그림 글자도 글자 하나다
  - `Ctrl+l`(다시 그리기)은 창 이동이라 그대로, INSERT `Ctrl+k`(다이그래프)는 아직 없다

  **블록 visual:** `Ctrl+v`로 V-BLOCK (`v` `V` `Ctrl+v`로 서로 오간다). 화면 열로 네모나게 고른다 (탭은 8칸까지, 한글·그림 글자는 2칸). 입력창과 대화 창에서 (대화 창은 보이는 대로의 네모, 복사만)
  - 모든 visual 키가 블록에도 먹는다: `d` `x` `c` `y` `r` `~` `u` `U` `g?` `>` `<` `J` `gJ` `p` `P` `Ctrl+a` `Ctrl+x` `g Ctrl+a`, `$`(줄마다 줄 끝까지), `o`
  - 블록에서만: `I` `A`(블록 앞·뒤에 입력하고 나오면 고른 줄마다. `A`는 짧은 줄을 블록 끝까지 채운다, `$A`는 줄 끝마다), `D` `C`(줄 끝까지), `X` `Y`(블록 지우기·복사), `R`(고른 줄 바꾸기), `O`(같은 줄의 다른 모서리)
  - `zy`(줄마다 뒤 공백 없이 복사), `zp` `zP`(블록을 뒤 공백 없이 붙이기). 블록 레지스터는 `p` `P` `gp` `gP` `]p` `[p`와 INSERT `Ctrl+r "`도 받는다. 한 줄 글을 블록에 `p`하면 고른 줄마다 들어간다 (nvim과 같다)
  - 연산자 뒤 `Ctrl+v`: 다음 이동을 블록으로 (`d<C-v>2j`). `.`는 같은 줄 수·칸 수의 블록에 되풀이한다
  - visual에서 짧은 줄로 `j`하면 커서가 줄 끝 너머 한 칸에 선다 (nvim과 같다: 그 줄의 줄바꿈까지 고른다)
  **본문 읽기 전용 버퍼:** 대화 창에 글자 커서가 생겼다. 들어가면 맨 아래 줄(기억한 자리가 화면에 보이면 그 자리)이고, 커서가 맨 아래 줄이면 새 글을 따라간다. 커서 위아래에 4줄을 남기고 스크롤한다
  **마우스:** 누르면 입력창·대화 창의 그 글자로 커서가 간다 (INSERT에서 입력창 밖을 누르면 NORMAL로). 두 번은 낱말, 세 번은 줄(V-LINE)을 고르고, 끌면 누른 창 안에서 고른다: 고른 것은 VISUAL로 남으니 평소처럼 `y`로 복사한다. 누르면 고르기는 끝난다. 바퀴는 마우스 밑 창으로 가서 그 창을 넘긴다 (`porchr.opt.mousescroll`, 3줄). 대화 창의 링크(링크 글·보이는 주소·표 안 링크 글)는 porchr-ui가 누르기로 연다: macOS Ghostty·Warp는 그냥 클릭(Cmd+클릭도), 그 밖은 Ctrl·Alt+클릭이고, 두 번 누르기 시간(0.5초)이 지나면 연다 (두 번 누르면 낱말을 고르고 열지 않는다. 끄기는 `porchr.opt.mouselinks = false`, porchr-ui 안내서 "링크"). 마우스 없이 열려면 `gx` (링크 글 위에서도)
  **찾기·턴 점프·마크·`$EDITOR`:** `ignorecase = true`, `smartcase = true` (LazyVim 기본). 찾기 줄은 porchr-ui가 받는다 (BS·Ctrl+W·Ctrl+U, ↑↓ 지난 찾기, 한글은 그대로). 마크는 세션마다, porchr-ui를 끄면 사라진다. `[[` `]]` `[t` `]t` `[l` `]l`은 입력창에서는 아무것도 하지 않는다 (입력창 마크는 보내면 비운다)
- **Cmd로 줄 옮기기 (Cmd+j·Cmd+k):** Cmd 키는 porchr-ui에 오지 않는다: Ghostty가 기본으로 `super+k`(화면 지우기)·`super+j`(선택으로 스크롤)를 쓰고, tmux 3.5a는 Ctrl·Alt·Shift만 넘긴다. `<A-j>` `<A-k>`(입력창 줄 옮기기, 트리 옮기기)를 Cmd+j·Cmd+k로 쓰려면 Ghostty 설정에 아래 두 줄을 넣어 Cmd+j·Cmd+k가 Alt+j·Alt+k를 보내게 한다 (Ghostty의 기본 키 둘을 덮는다. LazyVim도 같은 키라 nvim에서도 줄을 옮긴다). porchr는 Ghostty 설정을 고치지 않는다
  ```
  keybind = super+j=text:\x1bj
  keybind = super+k=text:\x1bk
  ```
- **보낸 글 불러오기 (셸·Claude Code의 지난 글 불러오기):** 입력창 NORMAL·INSERT에서 `Ctrl+P`는 앞 보낸 글, `Ctrl+N`은 뒤 보낸 글이다. 입력창 글이 여러 줄이어도 커서 자리와 상관없다 (줄 이동은 `↑` `↓`·`k` `j`). 불러오는 글은 이 세션에서 보낸 글 다음 같은 폴더의 다른 세션 글, 새 것부터 100개다 (슬래시 명령도 든다. 다른 세션·에이전트가 보낸 글, 사용량 한도 뒤 porchr가 이어 간 글은 들지 않는다). 보내지 않은 글은 기록에 들지 않는다: 처음 `Ctrl+P`를 누를 때 쓰던 글과 커서 자리를 따로 두고, `Ctrl+N`으로 가장 새 글을 지나면 그 글로 돌아온다 (한 번 더 눌러도 그대로). 불러온 글을 고친 것은 보내거나 쓰던 글로 돌아올 때까지 그 자리에 남고, 기록은 바뀌지 않는다. 자동완성 메뉴가 열려 있으면 `Ctrl+N` `Ctrl+P`는 다음·앞 후보다 (아래). 대화 창의 `Ctrl+N` `Ctrl+P`, 입력창 visual, 연산자 뒤(`d<C-n>`)는 vim처럼 줄 아래·위 그대로다. 한글 입력 상태와 tmux 설정은 아래 자동완성의 `Ctrl+N`·`Ctrl+P`와 같다

  **보낸 글 찾기 창** `<leader>si`(Claude Code의 `Ctrl+R` 창)는 사용자가 보낸 글을 치는 말로 거른다. 창 안 `Ctrl+T`로 범위를 바꾸고 (모든 세션(기본) → 이 폴더 → 이 세션), `Enter`면 고른 글을 입력창에 넣는다 (보내지 않는다). 창과 그 키는 porchr-code의 창 것이다. INSERT `Ctrl+R`은 vim처럼 레지스터 넣기 그대로다
- **자동완성 (LazyVim blink.cmp `enter` 프리셋):** 엔진은 porchr-ui이고 메뉴와 설명 창은 porchr-code의 pickers 플러그인이 그린다. 여기서는 키만 묶는다. 슬래시 명령은 `/`에서 창이 뜨고(이름·별칭으로 거른다, 첫 줄을 미리 고른다, 오른쪽에 설명 창. 글 가운데의 `/`는 스킬만: 모델이 쓸 수 있는 것만), 고르면 `/이름 `까지 넣고 보내지 않는다 (인자 힌트가 입력창에 흐리게 보인다). **`@` 파일 경로**는 글 맨 앞이나 빈칸 뒤의 `@`에서 창이 뜨고(후보는 Claude Code의 `@` 후보, 첫 줄을 미리 고른다), `Enter`면 `@경로 `까지 넣는다 (폴더는 `@폴더/`까지 넣고 그 안을 보인다). 경로는 Claude Code의 지금 폴더 기준이고, 세션 폴더와 다르면 창 제목에 보인다 (`@ · ./docs`). **낱말**(입력창 > 이 세션에서 보낸 글 > 본문)은 두 글자부터 첫 후보의 남은 글자를 커서 뒤에 흐리게 보이고 `Tab`으로 받는다. 낱말 창은 `Ctrl+Space`로 열 때만 뜨고 미리 고르지 않는다 (여는 키는 이것 하나다: 입력창의 `Ctrl+N`은 뒤 보낸 글이다). **다음 질문 추천**(claude가 턴 끝에 짐작한 다음 질문, 코어 설정 `[claude] prompt_suggestions`, 기본 켬)은 빈 입력창에 흐리게 보이고 `Tab`으로 넣는다 (Claude Code와 같다). 메뉴가 열려 있을 때만 먹는 키는 `{ win = "completion" }`으로 묶었다. 할 일이 없으면 원래 키로 간다 (blink `fallback`: 고른 줄이 없으면 Enter는 보내기). **NORMAL `Tab`은 입력창의 다음 질문 추천만 넣고 커서를 마지막 글자에 둔다. 그대로 NORMAL `Enter`면 바로 보낸다**

  | 키 (INSERT) | 메뉴가 열려 있을 때 | 닫혀 있을 때 |
  |---|---|---|
  | `Tab` | — | 흐린 글 받기 (낱말의 남은 글자, 빈 입력창의 다음 질문 추천). 없으면 아무것도 하지 않는다 |
  | `Ctrl+Space` | 닫기 | 열기 |
  | `Ctrl+N` `↓` / `Ctrl+P` `↑` | 다음·앞 후보 (고른 글을 미리 넣는다) | `Ctrl+N` `Ctrl+P`는 뒤·앞 보낸 글 (위), `↓` `↑`는 원래 키 (줄 이동) |
  | `Enter` | 고른 후보 넣기 (고른 줄이 없으면 보내기) | 보내기 |
  | `Ctrl+Y` / `Ctrl+E` | 고르고 넣기 (고른 줄이 없으면 첫 줄) / 닫기 | — |
  | `Ctrl+F` `Ctrl+B` | 설명 창 아래·위로 | — |
  | `Esc` | 닫고 NORMAL로 | NORMAL로 |

  blink는 열린 메뉴의 `Ctrl+Space`로 설명 창을 켜고 끄지만, 여기서는 닫기다 (설명 창은 고른 줄에 잠깐 머물면 저절로 뜬다). 한글 입력 상태의 `Ctrl+N`·`Ctrl+P`(Ctrl+ㅜ·ㅔ)도 후보를 옮기고 메뉴가 닫혀 있으면 보낸 글을 불러온다 (porchr-ui가 Ctrl과 같이 친 자모를 영문 키로 바꾼다). tmux 안에서는 바깥 터미널과 tmux 설정에 달렸다 (porchr-ui 안내서 "tmux에서"): 기본값 tmux(`extended-keys off`)와 Ghostty 1.4.0에서는 Ctrl+N·Ctrl+P로 와서 된다. `extended-keys on`이면 Ctrl이 빠진 `ㅜ`·`ㅔ`로 와서 글자로 들어간다. 그때는 `↓`·`↑`를 쓴다. 옵션 `porchr.opt.completion = { ghost = true, auto_show = false, min_length = 2, docs = true }`: 흐린 낱말을 끄려면 `ghost = false`, 낱말 창을 쓰는 대로 띄우려면 `auto_show = true`. macOS에서 `Ctrl+Space`가 입력 소스 바꾸기에 묶여 있으면 porchr-ui까지 오지 않는다: 시스템 설정 > 키보드 > 키보드 단축키 > 입력 소스에서 그 키를 끄거나, `~/.config/porchr/init.lua`에서 다른 키를 묶는다 (예: `porchr.keymap.set({ "insert", "replace" }, "<C-x>", "completion.show")`)
- **테마·아이콘:** 이 플러그인은 테마와 아이콘을 정하지 않는다. 테마와 아이콘은 porchr-code의 theme 플러그인 것이다: 테마 `terminal`(터미널 색을 따른다, 기본), `catppuccin-mocha`, `catppuccin-latte`와 `nerd` 아이콘 세트 (porchr-ui 기본 아이콘은 `plain`, theme 플러그인이 없으면 porchr-ui는 색 없이 그린다). `~/.config/porchr/themes/*.toml`에 테마 파일을 두면 같이 고를 수 있다 (모양은 porchr-ui [플러그인 API 설명서](https://github.com/porchr/porchr-ui/blob/main/docs/plugin-api.ko.md#테마-파일), 예는 porchr-code `theme/themes/`). 늘 쓸 테마·아이콘은 설정 파일에 적는다:

  ```toml
  [ui]
  theme = "catppuccin-mocha"
  icons = "nerd"   # Nerd Font가 깔린 터미널에서 (글꼴은 터미널이 정한다)
  ```

  플러그인이 기본값을 정하려면 `porchr.opt.theme`·`porchr.opt.icons`를 쓴다 (설정 파일이 먼저다). 플러그인 폴더의 `themes/*.toml`도 테마로 읽힌다
- **플러그인 API는 안정판이라고 밝힐 때까지 바뀔 수 있다.** 지금 API(플러그인 API 3)는 porchr-ui [플러그인 API 설명서](https://github.com/porchr/porchr-ui/blob/main/docs/plugin-api.ko.md)에 있다. porchr-ui가 아는 API 버전과 매니페스트의 `api`가 다르면 porchr-ui는 이 플러그인을 읽지 않고 알린다

## 라이선스

[Apache-2.0](../LICENSE).

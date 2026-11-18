# porchr-nvim

[English](README.md) · 한국어

## 목적

porchr-ui를 nvim/LazyVim처럼 다루게 하는 기본 플러그인. 키맵과 모드를 정한다 (테마·아이콘은 정하지 않는다: 아래 "테마·아이콘").

**기본 플러그인:** `porchr`를 설치하면 켜진 채로 깔린다. 그래서 porchr의 기본 조작은 nvim식이다. nvim 말고 다른 조작 플러그인이 생기면 처음 실행할 때 고르는 창을 띄울 계획이다.

- **하는 것**: porchr-ui의 기능에 nvim/LazyVim식 키를 묶는다. 모달 편집(NORMAL·INSERT·VISUAL·REPLACE), leader 키와 which-key 창, 대화 기록을 키보드로 다니기(`j`/`k`/`gg`/`G`, `/` 찾기, 마크), 세션 트리·맥락 보드·세션 찾기·sub 세션과 흐름·세션 이어받기와 fork 키. 기능(편집 엔진, 창)은 porchr-ui에 있고 여기서는 키만 묶는다 (ADR-0016)
- **하지 않는 것**: 특정 에이전트 CLI(Claude Code 등)의 원래 UI를 고치는 것. 에이전트 작업을 nvim에서 실시간으로 보는 것(nvim ↔ 에이전트 브리지).

## 기본 플러그인: 설치와 켜기

- 파일: `porchr-plugin.toml`(매니페스트: `name`, `version`, `api = 2`, `entry = "init.lua"`), `init.lua`
- **porchr 설치 스크립트가 깔고 켠다** ([설치](https://github.com/porchr/porchr/blob/main/README.ko.md#설치), Homebrew도). 설치 위치는 `~/.local/share/porchr/plugins/porchr-nvim/`이다 (`~/.config` 밖). 설정 파일(`~/.config/porchr/config.toml`)에 `[ui] plugins`가 없으면 porchr-ui가 설치된 porchr-nvim을 켠다. 그래서 설치 스크립트가 `~/.config`에 쓰지 않는다
- 끄기: 설정에 `[ui] plugins = []`, 또는 `porchr ui --no-plugins`. 플러그인이 없거나 고장 나면 porchr-ui 내장 키맵으로 돈다
- 개발: `porchr ui --plugin <이 저장소 폴더>`로 설치된 것 대신 이 폴더를 읽는다
- **글 언어:** 키 설명(which-key 창·`<leader>sk`·창 도움말 `?`)·묶음 이름·이 플러그인의 알림은 설정 파일 맨 위 `lang`을 따른다 (`lang = "ko"`면 한국어, 없으면 영어. porchr-ui의 `porchr.lang()`, ADR-0028·0032). `porchr.lang`이 없는 옛 porchr-ui면 영어다. 모드 이름(NORMAL 등)은 두 언어 같다. 코드 주석은 한국어다
- **시험:** `lua tests/i18n.lua` (Lua 5.4): 두 언어의 글이 다 있는지, 영어에 한글이 없는지. 화면에서 키가 닿는지는 porchr-ui `tests/ui_tmux.sh`가 이 저장소를 읽어 본다 (영어 장면도 있다)
- **답 창:** 권한 요청·질문·계획 승인의 답 창 키(↑↓·Ctrl+N/P·숫자·Enter·Esc. 질문이 여럿이면 ←→, 여럿 고르기 질문은 Space도, 계획은 PgUp/PgDn도)는 porchr-ui가 이 플러그인 키맵보다 먼저 받는다. 답 창에 있을 때 `j`/`k`는 답 줄을 옮긴다. `y`/`n`은 묶지 않는다 (한글 상태의 ㅛ/ㅜ는 Enter와 같이 와서 엉뚱한 답이 될 수 있다). `<leader>aa`로 답 창에 간다
- **키 이름:** LazyVim 문서처럼 `<leader>ap`는 leader 키, `a`, `p` 차례다. leader는 Space이고, 바꾸려면 `~/.config/porchr/init.lua`에 `porchr.opt.leader = ","` (porchr는 그 파일을 이 플러그인 뒤에 읽는다). which-key 창, 키맵 목록(제목에 `<leader> = Space`), porchr-ui의 안내 글도 같은 모양으로 쓴다. 그냥 `Space`는 Space 키 그 자체다 (대화 창 블록 접기, 답 창 체크)
- **옵션:** 이 플러그인은 `porchr.opt`를 이렇게 정한다: `leader = " "`, `hangul_keys = true`, `builtin_keys = false`, `hintline = false`, `timeoutlen = 300` (which-key 창이 뜨기까지 ms), `clipboard = "unnamedplus"`, `autoindent = true`, `shiftwidth = 2`, `normal_after_submit = true`, `ignorecase = true`, `smartcase = true`. 바꾸려면 `~/.config/porchr/init.lua`에 적는다 (예: `porchr.opt.normal_after_submit = false`). porchr-ui의 다른 옵션은 기본값 그대로 두고, 같은 자리에서 바꾼다: `tree_scope` (트리의 처음 보기 범위: 기본 `"under"`, 또는 `"all"`), `tree_open`·`board_open` (띄울 때 트리·보드를 열어 두기, 기본 `false`), `tree_width`·`board_width` (기본 32·36), `transcript_padding_top` (대화 창 위 빈 줄 수, 기본 1, 0~3), `hide_tools` (띄울 때 끝난 도구 블록을 숨겨 두기, 기본 `false`, 아래 `<leader>ut`), `completion` (아래 "자동완성"), `theme`·`icons` (아래 "테마·아이콘"). 옵션 전체는 porchr-ui `src/plugin.rs` 맨 위 주석에 있다
- **키 (LazyVim 관례):** Space를 누르고 잠깐 있으면 which-key 창이 뜨고, 전체 키는 `<leader>sk`로 본다. 그래서 바닥 안내 줄은 끈다(`hintline = false`). porchr-ui 내장 전역 키(Ctrl+Q, Ctrl+X, Tab 등)는 끈다(`builtin_keys = false`). 입력창 글 편집 키(Enter 보내기, Alt·Shift+Enter, BS, 화살표)는 porchr-ui 것이 남는다. which-key 창의 묶음: `<leader>a` 에이전트, `<leader>b` 세션, `<leader>f` 새로 만들기, `<leader>m` 맥락 보드, `<leader>s` 찾기, `<leader>u` 화면, `<leader>q` 나가기, `[` 이전, `]` 다음, `g` 가기, `z` 접기

  | 키 | 동작 |
  |---|---|
  | `<leader>qq` | 나가기 |
  | `<leader>aa` / `<leader>ac` / `<leader>aj` / `<leader>ar` | 답 창으로 / 턴 멈추기 / 답 대기 세션으로 / 코어 다시 붙기 |
  | `<leader>ap` | 권한 모드 다시 고르기 (porchr-ui 처음 실행 창, `setup.permission`) |
  | `<leader>au` | 구독 사용량 창: 코어가 모든 세션에서 모은 에이전트마다의 최근 값 (Claude Code: 5시간·7일 창(계정에 따라 다른 창도)의 쓴 비율·풀릴 때까지 남은 시간·풀리는 시각·상태, 추가 사용량, 받은 때, 알린 세션). 값은 Claude Code가 API를 부를 때 알린 그대로다. 거르기 줄 없이 `j` `k` `gg` `G`로 움직이고 `q`로 닫는다 (`usage.view`) |
  | `<leader>ab` | 백그라운드 작업으로: 입력창 밑 줄(도는 서브에이전트·백그라운드 명령)의 작업을 띄운 블록으로, 누를 때마다 다음 작업 (`tasks.jump`) |
  | `<leader>as` | 도는 sub로: 입력창 밑 도는 sub 줄의 sub로. main(이나 돌지 않는 sub)이면 첫 sub, 도는 sub면 다음 sub, 끝이면 main (`subs.jump`) |
  | `<leader>af` | 흐름 보기: 지금 세션(sub면 그 main)이 든 흐름의 단계 줄·상태·보고 미리 보기. `Enter` 그 단계 세션, `Ctrl+G` 그 보고 파일을 `$EDITOR`로 (`flow.view`, ADR-0036) |
  | `<leader>ah` | 흐름 넘기기: 입력창의 글(비었으면 에이전트의 마지막 글)을 보고로, 같은 폴더의 새 main인 다음 단계에 (확인 창 `y`·`Enter`, `flow.handoff`). 흐름에 들지 않은 세션이면 이 세션이 1단계인 흐름이 생긴다. main만 넘긴다. 턴 도중에는 입력창의 글만 보고가 되고, 그 턴이 끝나면 다음 단계가 뜬다 |
  | `<leader>,` / `<leader>e` | 세션 고르기 / 세션 트리 (열면 트리로, 열려 있으면 닫기) |
  | `[b` / `]b` / `<leader>bb` / `<leader>bd` | 이전·다음 세션(만든 순서) / 바로 전 세션 / 지금 세션 지우기 (트리 `d`와 같은 확인 창) |
  | `<leader>br` / `<leader>bc` / `<leader>by` | 지금 세션 이름 바꾸기 (지금 이름이 든 한 줄 창, 비우고 Enter면 자동 이름으로. 사용자가 정한 이름이 자동 이름보다 늘 이기고, 코어가 가져서 모든 UI에 같다) / 세션 정보 (이름과 그 출처, porchr 세션 id, claude 세션 id, 폴더, main·sub, 세션의 출처(이어받은·fork로 이어받은 Claude 세션, fork한 앞 세션, fork해 간 세션), 흐름 단계, 만든 때, 상태, 모델·effort, 권한 모드, 로그인, 세션 폴더. 거르기 줄 없이 `j` `k` `gg` `G`로 움직이고 `q`로 닫는다. `Enter` 그 줄의 값 복사, `y` 세션 id 복사, `r` 이름 바꾸기) / 지금 세션 id 복사 |
  | `<leader>bf` | 지금 세션 fork: 같은 폴더에 새 porchr 세션을 내고, 그 대화는 지금 세션의 대화를 이어받는다 (첫 질문 때 뜬다, 지금 세션은 그대로). 보던 화면이 새 세션으로 간다. 아래 "이어받기·fork" (`session.fork`) |
  | `<leader>fn` / `<leader>fN` | 새 세션 (지금 세션의 폴더에) / 폴더 골라 새 세션 (세션을 연 폴더가 최근 순, 치면 거르기, `/` `~` `.`로 시작하면 경로를 치고 Tab으로 채우기, Enter. 없는 폴더는 만들지 않는다) |
  | `<leader>fs` | sub 세션: 지금 세션이 main이면 그 아래, sub면 그 main 아래에 지금 세션의 폴더로 (권한 모드는 main의 지금 모드, main이 계획 모드면 main에 정한 모드. `session.new_sub`) |
  | `<leader>fa` | 에이전트 세션 이어받기 창: porchr 밖(터미널)에서 만든 Claude Code 세션이나 지운 porchr 세션의 대화를 새 porchr 세션으로 잇는다. 그 CLI 기록의 세션 목록(고친 때가 늦은 것부터, 지금 세션의 폴더와 그 아래가 먼저), 치면 거르고 `Enter`. 아래 "이어받기·fork" (`session.adopt`) |
  | `<leader>sk` / `<leader>n` | 키맵 목록 / 지난 알림 |
  | `<leader>sg` · `<leader>/` / `<leader>sw` | 세션 찾기 (모든 세션의 기록. 세션 id 앞 4글자 이상을 치면 그 세션 줄이 맨 위) / 커서 낱말·고른 글로 세션 찾기 |
  | 목록 창 (키맵, 세션 고르기, 세션 찾기, 폴더 고르기, 이어받기, 테마, 지난 알림, 보드 가져오기, 흐름 보기, 세션 정보, 구독 사용량): `Ctrl+d` `Ctrl+u` | 목록 반 화면 아래·위 (LazyVim snacks picker) |
  | 세션 찾기 창: `Ctrl+N` `Ctrl+P` `↑` `↓` / `Enter` / `Ctrl+T` / `Esc` | 옮기기 / 그 세션의 그 메시지로 (찾은 말이 `/` 찾는 글이 되어 `n` `N`, 다른 세션에서 왔으면 `<leader>bb`로 돌아온다) / 이 폴더 아래만 ↔ 모든 세션 / 닫기 (다시 열면 그대로) |
  | `Ctrl+h/j/k/l` | 창 이동 (위에서부터 대화 → 답 창 → 입력창). 가장자리면 tmux 패인으로. NORMAL에서만 |
  | `<leader>ui` | 입력창 켜기/끄기 (켜면 입력창으로) |
  | `<leader>uC` | 테마 고르기: 커서를 옮기면 화면이 바로 그 테마로 바뀐다 (미리 보기). Enter 정하기, Esc 되돌리기. 고른 것은 porchr-ui를 닫을 때까지 |
  | `<leader>ut` | 끝난 도구 블록 숨기기·보이기 (Bash·서브에이전트 블록도). 이어진 숨긴 블록은 흐린 줄 하나 `⋯ 도구 3 숨김`으로 남고, 그 줄에서 `Enter`·`za`면 그 블록들이 보인다. `/` 찾기가 숨긴 블록 안에서 맞으면 그 블록을 편다. 도는·실패한 도구, 권한 요청·질문은 늘 보인다. 그 porchr-ui 전체에 걸리고 (세션을 바꿔도 그대로) 켤 때마다 꺼진 채로 시작한다. 숨긴 채로 시작하려면 `porchr.opt.hide_tools = true` (`transcript.toggle_tools`) |
  | `i` `a` `I` `A` `o` `O` (입력창에서) / `Esc` `Ctrl+C` | INSERT (여기서·뒤에서·줄 첫 글자·줄 끝·아래 줄·위 줄) / NORMAL. 본문(대화 창)에서는 아무것도 하지 않는다 |
  | `Enter` | 대화 창: 커서가 있는 블록 펼치기/접기, 입력창(NORMAL): 보내기 |
  | `Enter` (INSERT) | 보내기. 보내면 NORMAL로 간다 (`normal_after_submit = true`). 턴이 도는 중이라 못 보냈으면 INSERT 그대로. INSERT에 남으려면 `~/.config/porchr/init.lua`에 `porchr.opt.normal_after_submit = false` |
  | `h l j k w b e W B E 0 ^ $ gg G` | 이동 (숫자 접두: `3w`, `10l`, `5G` = 다섯째 줄). 화살표·Home·End도 이동. 입력창과 대화 창이 같다. 대화 창에서 `j` `k`(숫자 없는 `gg` `G`도)는 화면 줄 단위 |
  | 입력창: `{` `}` / `Ctrl+d` `Ctrl+u` | 앞·다음 빈 줄(문단, `d}`도 된다) / 반 화면 (보이는 곳과 커서를 같이). 입력창은 커서 위아래에 4줄을 남기고 스크롤한다 |
  | 입력창: `d` `c` `y` + 이동·`iw`·`aw`, `dd` `cc` `yy` | 지우기·바꾸기·복사 (`d2w` = `2dw`). 누르는 중인 키는 입력창 제목에 (`· d2`) |
  | 입력창: `x` `X` `D` `C` / `p` `P` / `u` `Ctrl+r` | 글자 지우기 / 붙이기 / 실행 취소·다시 하기 (INSERT 하나가 실행 취소 한 번) |
  | 입력창: `Alt+j` `Alt+k` (`<A-j>` `<A-k>`, NORMAL·visual·INSERT) | 지금 줄(visual이면 고른 줄들)을 숫자만큼 아래·위로 옮기기 (LazyVim과 같은 키, 고른 것·INSERT는 그대로). Cmd+j·Cmd+k로 쓰려면 아래 "Cmd로 줄 옮기기" |
  | 입력창: `Shift+Tab` (NORMAL·INSERT) | 이 세션의 권한 모드를 다음 것으로 (Claude Code 터미널의 Shift+Tab과 같은 차례: manual(Claude Code의 `default`) → acceptEdits → plan → bypassPermissions(그렇게 띄운 세션만) → auto(계정에서 켜졌을 때만) → manual, `permission_mode.next`). 새 세션의 모드는 `<leader>ap` |
  | 입력창: `v` `V` → 이동·`iw`·`aw`·`o` → `d` `x` `c` `y` / `Esc` | 글자·줄로 고르고 지우기·바꾸기·복사 / 그만 |
  | 대화 창: `y` + 이동·`iw`·`aw`, `yy`, `v` `V` → `y` | 복사 (본문은 읽기 전용이라 `y`만. 화면에서 감긴 문단은 한 줄로, 줄 앞 장식은 빼고, 목록 표시는 남긴다). 복사한 곳이 잠깐 노랗다 |
  | 대화 창: `{` `}` / `za` / `zO` / `zc` / `Y` / `Ctrl+d` `Ctrl+u` | 앞·다음 블록 처음(블록 가운데에서 `{`는 그 블록 처음) / 커서 블록 펼치기·접기 (도구는 앞 30줄) / 전부 펴기 (도구는 명령·입력 전체·결과 전체·서브에이전트 안쪽까지) / 한 단계 접기 (전부 → 30줄 → 접힘) / 커서 블록 원문 복사(에이전트 글은 Markdown, 도구는 명령과 결과 전체) / 반 화면. `{` `}` `za` `zO` `zc` `Y`는 대화 창 전용 키다 (`win = "transcript"`) |
  | `/` `?` / `n` `N` / `*` `#` / `Esc` | 찾기 (머리줄 자리에 찾기 줄, 치는 동안 따라간다, Esc는 원래 자리로) / 다음·앞 찾은 곳 (끝에서 돌면 `W`) / 커서 낱말 찾기 / 찾은 곳 칠하기 끄기. 입력창과 대화 창의 글을 찾는다. 소문자만 치면 대소문자를 가리지 않는다 (smartcase). 대화 창에서는 접힌 블록 안도 찾아서 편다 |
  | 대화 창: `]]` `[[` | 다음·앞 턴 처음 (사용자 질문 블록. `[[`는 턴 가운데면 그 턴 처음, 더 없으면 맨 아래·맨 위 줄) |
  | 대화 창: `m` + a~z / `'` + 글자 / `` ` `` + 글자 / `''` | 마크 두기 / 그 줄로 / 그 글자로 / 뛰기 전 자리 (`/ n N * # gg G { } [[ ]]`와 마크로 가기가 뛰기). `'`를 누르고 기다리면 마크 목록 |
  | `Ctrl+g` (NORMAL·INSERT) | 입력창 글을 `$EDITOR`(nvim)로 편집 (Claude Code의 Ctrl+G). 저장하고 닫으면 입력창 글이 바뀐다 (보내지 않는다, `u`로 되돌린다). `:cq`면 그대로 |
  | 트리에서: `j` `k` `↑` `↓` `gg` `G` `{` `}` / `Enter` | 줄 이동, 폴더 단위 이동 (숫자 접두: `3j`, `2}`, `5G`) / 그 세션으로 (포커스는 대화 쪽), 폴더 접기·펴기 |
  | 트리에서: `h` `←` / `l` `→` / `za` | 접기 (펼친 폴더·main 줄이면 접고, 그 안의 줄이면 그 폴더·main 줄로 올라가 접기) / 펴기 (펼친 폴더·main이면 첫 줄로) / 커서 줄의 폴더나 main 접기·펴기 (neo-tree와 같다). 트리는 경로 > main > sub이고 sub가 있는 main 줄도 접는 블록이다 |
  | 트리에서: `Ctrl+d` `Ctrl+u` | 반 화면 아래·위 (보이는 곳과 커서를 같이) |
  | 트리에서: `H` | 모든 세션 ↔ 띄운 폴더 아래. 기본은 `porchr ui`를 띄운 폴더와 그 아래 폴더의 세션만 보인다 (지금 세션은 늘 보인다). 고른 것은 그 porchr-ui를 닫을 때까지 (처음부터 모든 세션으로 보려면 `porchr.opt.tree_scope = "all"`). 제목이 `~/경로 아래 3/12` 또는 `모든 세션 12개`. 답 대기 수와 `<leader>aj`는 범위와 상관없이 모든 세션 |
  | 트리에서: `M` | 지금 main만 ↔ 되돌리기: 지금 세션의 main과 그 sub만 보인다 (제목 `지금 main만 3/12`, `H`는 이것을 끈다) |
  | 트리에서: `A` | 폴더 골라 새 세션 (`<leader>fN`과 같은 창) |
  | 트리에서: `s` | 커서 줄의 main 아래에 sub 세션 (sub 줄이면 그 main, 폴더는 main의 폴더). 폴더 줄이면 알리기만 한다 |
  | 트리에서: `a` / `d` / `q` / `?` | 커서 폴더에 새 세션 / 지우기 (확인 창: `y`·Enter, `n`·Esc. sub가 딸린 main이면 `y`는 sub도 같이, `m`은 main만 지우고 sub를 main으로) / 트리 닫기 / 이 창의 키 도움말 (트리 키만) |
  | 트리에서: `y` | 커서 세션의 id 전체 복사 (폴더 줄이면 폴더 경로). 시스템 클립보드에도 들어간다 |
  | 트리에서: `r` / `e` | 커서 세션 이름 바꾸기 (`<leader>br`과 같은 창) / 가장 긴 줄만큼 넓게 (화면 폭의 60%까지) ↔ `porchr.opt.tree_width`(기본 32)로 되돌리기 (neo-tree의 키) |
  | 트리에서: `c` | 커서 줄 세션을 fork (`<leader>bf`와 같다, neo-tree에서 copy인 `c` 자리). 폴더 줄이면 알리기만 한다 (`tree.fork`) |
  | 트리에서: `Alt+j` `Alt+k` | 커서 줄을 같은 묶음 안에서 아래·위로 옮기기: 폴더 안의 main끼리, main 안의 sub끼리, 폴더끼리. 차례는 코어가 가져서 모든 UI에 같고, 새 세션은 그대로 맨 위 |
  | 트리에서: `V` → `j k gg G` → `Enter` / `d` / `Esc` | 여러 개 고르기: 범위 → 고르기·풀기(범위를 닫는다) / 고른 것 지우기 / 그만 |
  | `<leader>mm` / `<leader>ma` | 맥락 보드 열기/닫기 (열면 보드로, 오른쪽 위아래 끝까지) / 대화 창의 지금 블록(visual이면 고른 글)을 보드에 (더하기 창이 뜬다, 칸은 메모부터) |
  | 보드에서: `j` `k` `↑` `↓` `gg` `G` `{` `}` / `Ctrl+d` `Ctrl+u` / `Enter` / `p` | 줄 이동, 칸 단위 이동 (숫자 접두) / 반 화면 아래·위 / 원래 메시지로 (대화 창의 그 블록, `''`로 돌아온다), 칸 제목이면 접기·펴기 / 미리 보기 (대화 창만 옮기고 보드에 남는다) |
  | 보드에서: `a` / `r` / `x` / `d` / `za` / `q` / `?` | 커서 칸에 더하기 / 고치기 / 끝 표시, 다시 누르면 풀기 (할 일·정할 것·사용자 칸) / 지우기 (확인 창) / 칸 접기·펴기 / 보드 닫기 / 이 창의 키 도움말 |
  | 보드에서: `A` / `K` / 세션 칸 제목에서 `r` `d` | 이 세션에 칸 더하기 (첫 줄 이름, Alt+Enter 설명) / 칸·항목 정보 (출처·설명·원래 메시지) / 칸 이름·설명 바꾸기, 칸 지우기 (항목은 메모로). 모든 세션에 둘 칸은 설정 파일 `[board] sections` (ADR-0021) |
  | 보드에서: `P` | 앞 세션에서 가져오기 (`/clear`로 연 세션이면 `/clear` 앞 세션 ADR-0033, 흐름의 다음 단계면 앞 단계 세션 ADR-0036, fork한 세션이면 fork 앞 세션): 그 보드의 항목 목록 창, `Tab`으로 여럿 고르고 `Enter`로 복사 (고른 것이 없으면 커서 줄). 가져온 항목의 `Enter`는 앞 세션의 그 메시지로. `p`(미리 보기)의 짝 |
  | 더하기·고치기 창: `Enter` / `Alt+Enter` / `Tab` `Shift+Tab` / `Esc` | 저장 / 다음 줄부터 자세히 / 칸 바꾸기 (정할 것 → 결정) / 그만 (이 창은 porchr-ui가 받는다: 한글 그대로) |

  **세션 찾기:** LazyVim의 grep 자리(`<leader>sg` `<leader>/` `<leader>sw`)다. 찾는 창은 porchr-ui가 받는다 (키맵을 보지 않는다). 치고 멈추면 찾는다. 도는 턴의 글은 그 턴이 끝나야 찾히니, 지금 세션의 도는 턴은 `/`로 찾는다. 셸에서는 `porchr search`, 그 자리에서 열기는 `porchr ui <id> --seq <n>`
  **맥락 보드:** Claude가 porchr MCP 도구로 결정·정할 것·할 일·메모를 적는다 (묻지 않는다). 원본은 세션 폴더의 `board.md`라 nvim으로 직접 고쳐도 1초쯤 뒤 보드가 바뀐다 (`porchr board <세션> --path`). 보드 키는 창 전용 키맵(`{ win = "board" }`)이다. Ctrl+l로 보드에 들어가고 Ctrl+h로 대화 쪽으로 나온다. **보드에서 Enter·`p`로 고른 뒤 입력창으로 가도 대화 창은 그 메시지에 남는다** (보드와 그 메시지를 보며 쓴다). 보내면 다시 맨 아래를 따라간다
  **이어받기·fork:** 이어받기 창(`<leader>fa`)의 줄마다 이름·폴더·고친 때가 있고, 그 대화를 가진 porchr 세션이면 `porchr <이름>`, porchr 밖에서 열려 있으면 `열림 pid …`이 붙는다. 치면 이름·첫 글·폴더·브랜치·id·가진 porchr 세션으로 거른다. `Enter`는 그 대화를 가진 porchr 세션이 있으면 그 세션으로 가고, 없으면 이어받는다. 맞는 줄이 없으면 친 글을 세션 id·이름으로 이어받는다 (Claude Code `/status`에 둘 다 보인다). 이어받은 세션 맨 위에는 "이어받음" 줄과 그 CLI가 내보낸 앞 대화 블록이 있다 (처음에 접혀 있다, 마지막 압축 뒤만). 창 안 키는 porchr-ui가 받는다 (세션 고르기 창과 같다). 고른 대화가 porchr 밖에서 열려 있으면 **충돌 창**이 뜬다: `y`·`Enter` 다시 (그 프로세스를 닫은 뒤), `f` fork (원래 세션은 그대로 두고 그 대화를 이어받은 새 대화로), `n`·`Esc` 그만. 같은 충돌 창은 질문을 보냈는데 그 세션(어느 세션이든)의 대화가 porchr 밖에서 열려 있을 때도 뜬다 (`y` 그 프로세스를 닫은 뒤 다시 보내기, `f` 이 세션을 fork해서 그 글을 새 세션에 보내기, `n`·`Esc` 그만: 글은 입력창에 남는다). 그 세션의 porchr claude가 내내 떠 있었으면 `y`는 그 claude로 보내는데 그 claude는 바깥에서 한 턴을 모른다: 먼저 `porchr close <세션>`으로 끝낸다. **fork**(`<leader>bf`, 트리 `c`)한 새 세션 맨 위와 앞 세션 끝에는 서로를 가리키는 줄이 있다 (`Enter`로 오간다). 새 세션의 보드는 비어 있고 보드 `P`로 앞 세션 항목을 가져온다. 턴 도중이거나 아직 대화가 없으면 fork하지 않고 알린다
  숫자 접두는 NORMAL 어디서나 된다 (대화 창에서 `3j`는 세 화면 줄, `2}`는 두 블록). 트리 도움말(`?`)에는 기본 vim 이동을 빼 두었다 (`hidden = true`). 트리 키는 창 전용 키맵(`{ win = "tree" }`)으로 묶었다. 트리에 있으면 같은 키로 시작하는 보통 키보다 먼저 찾는다 (nvim buffer-local, neo-tree `window.mappings`). Ctrl+h로 트리에 들어가고 Ctrl+l로 나온다. 지운 세션은 휴지통(상태 폴더의 `trash/`)으로 간다.
  NORMAL은 창을 옮기지 않는다: 처음에는 입력창에서 NORMAL로 시작하고, INSERT에서 Esc를 누르면 입력창에 남는다 (nvim과 같다). 에이전트 상태는 porchr-ui 기본 에이전트 줄(대화 맨 아래)에 보인다. 아래 상태줄은 없앴다.
  **tmux를 vim-tmux-navigator식으로 쓰면** `is_vim` 정규식에 `porchr-ui`를 더해야 Ctrl+h/j/k/l이 porchr-ui까지 온다.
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

  macism이 PATH에 없으면 아무 말 없이 아무 일도 없다 (`>/dev/null`). 안 바뀌면 porchr-ui를 띄운 셸에서 `command -v macism`을 보거나 절대 경로(`/opt/homebrew/bin/macism`)로 적는다. 답 창은 포커스가 갈 때다: 권한 요청이 와도 입력창에 쓰던 글이 있으면 답 창으로 저절로 가지 않아서, Tab·`<leader>aa`로 갈 때 바뀐다. 떠 있는 창(세션 고르기 창, `/` 찾기 줄, 보드 더하기 창)은 알리지 않는다: 거기서 한글로 바꿨다면 닫은 뒤 한/영 키를 누른다. 한글로 되돌리지는 않는다 (INSERT에 들어가서 한/영 키를 누른다. 되돌리기는 macOS 버그로 늦거나 안 먹을 때가 있다). INSERT 안의 한글 상태 Ctrl 키(Ctrl+N 자동완성 등)는 이것 없이도 된다 (porchr-ui README "키보드 확장"). SSH로 다른 컴퓨터의 porchr-ui에 붙으면 그 컴퓨터에서 돌아서 이 Mac의 입력기를 바꾸지 못한다. `porchr.on_ui`는 porchr-ui 플러그인 API다 (`porchr-ui/src/plugin.rs` 머리 주석)
  **입력창 vim 편집:** 엔진은 porchr-ui에 있고(ADR-0016) 여기서는 키만 묶는다. 연산자 뒤 텍스트 객체는 `operator` 키맵(nvim omap)에 묶는다. `clipboard = "unnamedplus"`라 `y` `d` `c` `x`는 시스템 클립보드에도 들어가고 `p`는 시스템 클립보드에서 꺼낸다 (LazyVim과 같다). 단어는 nvim처럼 글자 갈래로 나눈다 (`porchr를`은 두 단어, `W`는 하나).
  **nvim 기본 동작:** nvim `:h index`와 맞대어 입력창·본문에서 뜻이 있는 것을 넣었다. 엔진은 porchr-ui이고, 같은 글·같은 키를 `nvim --headless`에 넣은 결과와 맞대는 시험이 있다 (porchr-ui `tests/vim/cases.txt`). 다 아는 vim 키라 which-key에서는 숨겼다 (`<leader>sk`에는 보인다).
  - 이동: `ge` `gE` `f` `F` `t` `T` `;` `,` `%`(숫자면 그 % 줄) `(` `)` `+` `-` `_` `g_` `|` `go` `gj` `gk` `g0` `g^` `g$` `gm` `gM`, `Ctrl+n` `Ctrl+p`(j k), `BS`(줄 처음이면 앞 줄 끝), Ctrl·Shift+화살표(단어), `Ctrl+Home` `Ctrl+End`(이 둘은 INSERT에서도). 본문에서도 먹는다 (`gj` `gk`는 `j` `k`와 같다)
  - 텍스트 객체: `iW` `aW` `i"` `a"` `i'` `a'` `` i` `` `` a` `` `i(` `a(`(`ib` `)`도) `i[` `i{`(`iB` `}`도) `i<` `ip` `ap` `is` `as` `it` `at`
  - 편집 (입력창): `r` `J` `gJ` `~` `s` `S` `Y`(= `y$`) `gp` `gP` `gI` `Ctrl+a` `Ctrl+x` `.`(되풀이) `gv`, 연산자 `gu` `gU` `g~` `g?` `>` `<` (두 번이면 줄: `guu` `gUU` `>>`), 숫자 붙은 INSERT(`3ia`, `2o`)
  - visual: `u` `U` `~` `g?` `>` `<` `r` `J` `gJ` `p` `P` `D` `X` `Y` `C` `S` `R` `s` `Ctrl+a` `Ctrl+x` `g Ctrl+a` `g Ctrl+x` `O`
  - INSERT: `Ctrl+w` `Alt+BS`(앞 단어, nvim 단어 갈래) `Ctrl+u`(줄 앞) `Ctrl+t` `Ctrl+d`(들여쓰기) `Ctrl+y`(윗줄 글자) `Ctrl+v` `Ctrl+q`(다음 키 그대로, Tab도) `Ctrl+r "`·`Ctrl+r +`(레지스터·클립보드), Option+←·Option+→(단어 처음·단어 끝 뒤, 셸·macOS와 같다. Ghostty는 기본 키로 보낸다. Option+b·f는 Ghostty `macos-option-as-alt`를 켰을 때. porchr-ui 입력창 편집 키라 여기서 묶지 않는다)
  - 들여쓰기: `autoindent = true`, `shiftwidth = 2` (nvim autoindent·smarttab, LazyVim shiftwidth): `o` `O`·줄바꿈이 윗줄 들여쓰기를 따르고, 들여쓰기만 두고 나가면 지운다. `cc` `S`는 들여쓰기를 남긴다
  **nvim 기본 동작 더:** 같은 방식으로 맞댄다 (화면 스크롤은 porchr-ui `tests/vim/screen.txt`: 창 높이 10, scrolloff 4)
  - 화면 (입력창·본문): `Ctrl+e` `Ctrl+y` 한 줄, `Ctrl+f` `Ctrl+b`(`PageDown` `PageUp` `Shift+↓↑`, 이것들은 INSERT에서도) 한 쪽, `zt` `zz` `zb`(`z<CR>` `z.` `z-`는 첫 글자로) `z+` `z^`, `H` `M` `L`. 끝에서는 빈 줄 없이 채운다 (nvim은 글 끝 아래 빈 줄까지 내린다. 커서는 nvim과 같은 줄)
  - 뛰기: `Ctrl+o` `Ctrl+i`(입력창·대화 창 따로. `Ctrl+i`는 터미널이 Tab과 가를 때: tmux 밖 Ghostty 등. **tmux 안에서는 Tab으로 와서 흐린 글 받기가 된다.** tmux 안에서도 쓰려면 porchr-ui README "tmux에서"의 Ctrl+i 줄을 tmux 설정에 더한다), `g;` `g,` 바꾼 곳, `gi` 지난 INSERT 자리, `` ]` `` `` [` `` `]'` `['` 다음·앞 마크. 입력창에도 마크 `m{a-z}`와 특별 마크 `'[ '] '< '> '^ '. '( ') '{ '}` (연산자 뒤에서도: `d'a`)
  - 찾기 잇기: `gn` `gN`(`cgn` 뒤 `.`는 다음 찾은 곳), `g*` `g#`(낱말 일부도), `gd` `gD`(커서 줄 앞에서 처음 나오는 곳), 연산자 뒤 `/` `?` `n` `N`(`d/글<CR>`), 연산자 뒤 `v` `V`(`dvj`)
  - 본문 접기 (블록 하나가 접기 하나): `zo`(한 단계 펴기, `zc`의 거꾸로) `zC` `zA` `zR` `zM` `zv` `zj` `zk` `[z` `]z`
  - 그 밖: `R` 바꿔 쓰기(REPLACE, `Insert` 키로 INSERT와 오간다), INSERT `Ctrl+o`(normal 명령 하나), `U` 줄 되돌리기, visual 바꾸기의 `.`(같은 넓이), `[(` `[{` `])` `]}`, `]p` `[p`(들여쓰기 맞춤), `ga` `g8` `g Ctrl+g`(알림), `gx`(커서의 주소·경로 열기), 숫자를 세다가 `Del`은 끝 자리를 지운다. Finder가 만든 NFD 한글·결합 부호·ZWJ 그림 글자도 글자 하나다
  - `Ctrl+l`(다시 그리기)은 창 이동이라 그대로, `g+` `g-`·INSERT `Ctrl+k`(다이그래프)는 아직 없다

  **블록 visual:** `Ctrl+v`로 V-BLOCK (`v` `V` `Ctrl+v`로 서로 오간다). 화면 열로 네모나게 고른다 (탭은 8칸까지, 한글·그림 글자는 2칸). 입력창과 대화 창에서 (대화 창은 보이는 대로의 네모, 복사만)
  - 모든 visual 키가 블록에도 먹는다: `d` `x` `c` `s` `y` `r` `~` `u` `U` `g?` `>` `<` `J` `gJ` `p` `P` `Ctrl+a` `Ctrl+x` `g Ctrl+a`, `$`(줄마다 줄 끝까지), `o`
  - 블록에서만: `I` `A`(블록 앞·뒤에 입력하고 나오면 고른 줄마다. `A`는 짧은 줄을 블록 끝까지 채운다, `$A`는 줄 끝마다), `D` `C`(줄 끝까지), `X` `Y`(블록 지우기·복사), `S` `R`(고른 줄 바꾸기), `O`(같은 줄의 다른 모서리)
  - `zy`(줄마다 뒤 공백 없이 복사), `zp` `zP`(블록을 뒤 공백 없이 붙이기). 블록 레지스터는 `p` `P` `gp` `gP` `]p` `[p`와 INSERT `Ctrl+r "`도 받는다. 한 줄 글을 블록에 `p`하면 고른 줄마다 들어간다 (nvim과 같다)
  - 연산자 뒤 `Ctrl+v`: 다음 이동을 블록으로 (`d<C-v>2j`). `.`는 같은 줄 수·칸 수의 블록에 되풀이한다
  - visual에서 짧은 줄로 `j`하면 커서가 줄 끝 너머 한 칸에 선다 (nvim과 같다: 그 줄의 줄바꿈까지 고른다)
  **본문 읽기 전용 버퍼:** 대화 창에 글자 커서가 생겼다. 들어가면 맨 아래 줄(기억한 자리가 화면에 보이면 그 자리)이고, 커서가 맨 아래 줄이면 새 글을 따라간다. 커서 위아래에 4줄을 남기고 스크롤한다
  **찾기·턴 점프·마크·`$EDITOR`:** `ignorecase = true`, `smartcase = true` (LazyVim 기본). 찾기 줄은 porchr-ui가 받는다 (BS·Ctrl+W·Ctrl+U, ↑↓ 지난 찾기, 한글은 그대로). 마크는 세션마다, porchr-ui를 끄면 사라진다. `[[` `]]`는 입력창에서는 아무것도 하지 않는다 (입력창 마크는 보내면 비운다)
- **Cmd로 줄 옮기기 (Cmd+j·Cmd+k):** Cmd 키는 porchr-ui에 오지 않는다: Ghostty가 기본으로 `super+k`(화면 지우기)·`super+j`(선택으로 스크롤)를 쓰고, tmux 3.5a는 Ctrl·Alt·Shift만 넘긴다. `<A-j>` `<A-k>`(입력창 줄 옮기기, 트리 옮기기)를 Cmd+j·Cmd+k로 쓰려면 Ghostty 설정에 아래 두 줄을 넣어 Cmd+j·Cmd+k가 Alt+j·Alt+k를 보내게 한다 (Ghostty의 기본 키 둘을 덮는다. LazyVim도 같은 키라 nvim에서도 줄을 옮긴다). porchr는 Ghostty 설정을 고치지 않는다
  ```
  keybind = super+j=text:\x1bj
  keybind = super+k=text:\x1bk
  ```
- **자동완성 (LazyVim blink.cmp `enter` 프리셋):** 엔진은 porchr-ui, 여기서는 키만 묶는다. 슬래시 명령은 `/`에서 창이 뜨고(이름·별칭으로 거른다, 첫 줄을 미리 고른다, 오른쪽에 설명 창. 글 가운데의 `/`는 스킬만: 모델이 쓸 수 있는 것만), 고르면 `/이름 `까지 넣고 보내지 않는다 (인자 힌트가 입력창에 흐리게 보인다). **`@` 파일 경로**는 글 맨 앞이나 빈칸 뒤의 `@`에서 창이 뜨고(후보는 Claude Code의 `@` 후보, 첫 줄을 미리 고른다), `Enter`면 `@경로 `까지 넣는다 (폴더는 `@폴더/`까지 넣고 그 안을 보인다). 경로는 Claude Code의 지금 폴더 기준이고, 세션 폴더와 다르면 창 제목에 보인다 (`@ · ./docs`). **낱말**(입력창 > 이 세션에서 보낸 글 > 본문)은 두 글자부터 첫 후보의 남은 글자를 커서 뒤에 흐리게 보이고 `Tab`으로 받는다. 낱말 창은 `Ctrl+Space`·`Ctrl+N`으로 열 때만 뜨고 미리 고르지 않는다. **다음 질문 추천**(claude가 턴 끝에 짐작한 다음 질문, 코어 설정 `[claude] prompt_suggestions`, 기본 켬)은 빈 입력창에 흐리게 보이고 `Tab`으로 넣는다 (Claude Code와 같다). 메뉴가 열려 있을 때만 먹는 키는 `{ win = "completion" }`으로 묶었다. 할 일이 없으면 원래 키로 간다 (blink `fallback`: 고른 줄이 없으면 Enter는 보내기). **NORMAL `Tab`은 입력창의 다음 질문 추천만 넣고 커서를 마지막 글자에 둔다. 그대로 NORMAL `Enter`면 바로 보낸다**

  | 키 (INSERT) | 메뉴가 열려 있을 때 | 닫혀 있을 때 |
  |---|---|---|
  | `Tab` | — | 흐린 글 받기 (낱말의 남은 글자, 빈 입력창의 다음 질문 추천). 없으면 아무것도 하지 않는다 |
  | `Ctrl+Space` | 닫기 | 열기 |
  | `Ctrl+N` `↓` / `Ctrl+P` `↑` | 다음·앞 후보 (고른 글을 미리 넣는다) | `Ctrl+N`은 열기, 나머지는 원래 키 |
  | `Enter` | 고른 후보 넣기 (고른 줄이 없으면 보내기) | 보내기 |
  | `Ctrl+Y` / `Ctrl+E` | 고르고 넣기 (고른 줄이 없으면 첫 줄) / 닫기 | — |
  | `Ctrl+F` `Ctrl+B` | 설명 창 아래·위로 | — |
  | `Esc` | 닫고 NORMAL로 | NORMAL로 |

  blink는 열린 메뉴의 `Ctrl+Space`로 설명 창을 켜고 끄지만, 여기서는 닫기다 (설명 창은 고른 줄에 잠깐 머물면 저절로 뜬다). 한글 입력 상태의 `Ctrl+N`·`Ctrl+P`(Ctrl+ㅜ·ㅔ)도 후보를 옮긴다 (porchr-ui가 Ctrl과 같이 친 자모를 영문 키로 바꾼다). tmux 안이면 tmux 설정에 `set -s extended-keys on`과 `set -as terminal-features ',xterm*:extkeys'`가 있어야 한다 (porchr-ui README "tmux에서"). 없으면 Ctrl이 빠진 `ㅜ`·`ㅔ`로 와서 글자로 들어간다. 그때는 `↓`·`↑`를 쓴다. 옵션 `porchr.opt.completion = { ghost = true, auto_show = false, min_length = 2, docs = true }`: 흐린 낱말을 끄려면 `ghost = false`, 낱말 창을 쓰는 대로 띄우려면 `auto_show = true`
- **테마·아이콘:** 이 플러그인은 테마와 아이콘을 정하지 않는다. porchr-ui 기본은 `terminal` 테마(터미널 색을 따른다)와 `plain` 아이콘이다. 내장 테마는 `terminal`, `catppuccin-mocha`, `catppuccin-latte`이고, `~/.config/porchr/themes/*.toml`에 테마 파일을 두면 같이 고를 수 있다 (모양은 porchr-ui `src/theme.rs` 맨 위 주석, 예는 porchr-ui `themes/`). 늘 쓸 테마·아이콘은 설정 파일에 적는다:

  ```toml
  [ui]
  theme = "catppuccin-mocha"
  icons = "nerd"   # Nerd Font가 깔린 터미널에서 (글꼴은 터미널이 정한다)
  ```

  플러그인이 기본값을 정하려면 `porchr.opt.theme`·`porchr.opt.icons`를 쓴다 (설정 파일이 먼저다). 플러그인 폴더의 `themes/*.toml`도 테마로 읽힌다
- **플러그인 API는 안정판이라고 밝힐 때까지 바뀔 수 있다** (ADR-0007). 지금 API(플러그인 API 2)는 porchr-ui `src/plugin.rs` 맨 위 주석에 있다. porchr-ui가 아는 API 버전과 매니페스트의 `api`가 다르면 porchr-ui는 이 플러그인을 읽지 않고 알린다

## 라이선스

[Apache-2.0](LICENSE).

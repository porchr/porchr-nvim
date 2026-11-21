# Contributing · 기여하기

The rules for all porchr repositories (philosophy, where a change goes, commits, license) are in [porchr's CONTRIBUTING.md](https://github.com/porchr/porchr/blob/main/CONTRIBUTING.md). This page has only what is particular to porchr-nvim.

porchr의 모든 저장소에 같은 규칙(철학, 어디에 넣나, 커밋, 라이선스)은 [porchr의 CONTRIBUTING.md](https://github.com/porchr/porchr/blob/main/CONTRIBUTING.md)에 있다. 여기에는 porchr-nvim에만 있는 것만 둔다.

- **This plugin only binds keys** ([ADR-0039](https://github.com/porchr/porchr/blob/main/docs/adr/0039-ui-engine-plugin-screens.md)): the features (actions, the editing engine) are in [porchr-ui](https://github.com/porchr/porchr-ui), the screen (session tree, context board, header line, answer pane, list windows) is in the screen bundle [porchr-code](https://github.com/porchr/porchr-code), and this plugin says which key runs which action. A behavior that porchr-ui doesn't have yet goes to porchr-ui first. Keys inside a screen window (the tree, the board …) go to that screen plugin in porchr-code, which binds its own keys for the nvim style.
- **The plugin API** (actions, keymaps, modes, options) is in porchr-ui's [plugin API reference](https://github.com/porchr/porchr-ui/blob/main/docs/plugin-api.md).
- **Keys follow nvim and LazyVim.** If a key does something different from nvim or LazyVim, say why in the pull request.
- **Text** (key descriptions, group names, notifications) comes in both languages: `L("한국어", "English")` in `init.lua`. `lua tests/i18n.lua` (Lua 5.4) checks that both exist and that the English has no Hangul.
- **Screen tests** live in porchr-ui: `bash tests/ui_tmux.sh` there loads this repository from `../porchr-nvim` and the screen bundle from `../porchr-code`.
- **The README** comes in two files with the same lines: `README.md` (English) and `README.ko.md` (Korean). The input-method example in both is run by porchr-ui's screen test, so keep the Lua the same in both.

- **이 플러그인은 키만 묶는다** ([ADR-0039](https://github.com/porchr/porchr/blob/main/docs/adr/0039-ui-engine-plugin-screens.md)): 기능(동작, 편집 엔진)은 [porchr-ui](https://github.com/porchr/porchr-ui)에, 화면(세션 트리, 맥락 보드, 머리줄, 답 창, 목록 창)은 화면 묶음 [porchr-code](https://github.com/porchr/porchr-code)에 있고, 이 플러그인은 어느 키가 어느 동작을 부르는지 정한다. porchr-ui에 아직 없는 동작은 porchr-ui에 먼저 넣는다. 화면 창(트리, 보드 …) 안의 키는 porchr-code의 그 화면 플러그인에 넣는다 (화면 플러그인이 nvim 모양의 자기 키를 묶는다)
- **플러그인 API**(동작, 키맵, 모드, 옵션)는 porchr-ui [플러그인 API 설명서](https://github.com/porchr/porchr-ui/blob/main/docs/plugin-api.ko.md)에 있다
- **키는 nvim과 LazyVim을 따른다.** nvim·LazyVim과 다르게 하면 pull request에 까닭을 적는다
- **글**(키 설명, 묶음 이름, 알림)은 두 언어로: `init.lua`의 `L("한국어", "English")`. `lua tests/i18n.lua`(Lua 5.4)가 둘 다 있는지, 영어에 한글이 없는지 본다
- **화면 시험**은 porchr-ui에 있다: 거기서 `bash tests/ui_tmux.sh`가 `../porchr-nvim`의 이 저장소와 `../porchr-code`의 화면 묶음을 읽는다
- **README**는 같은 줄의 두 파일이다: `README.md`(영어), `README.ko.md`(한국어). 두 파일의 입력기 예는 porchr-ui 화면 시험이 돌리니 Lua를 같게 둔다

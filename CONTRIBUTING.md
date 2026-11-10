# Contributing · 기여하기

The rules for all three repositories (philosophy, where a change goes, commits, license) are in [porchr's CONTRIBUTING.md](https://github.com/porchr/porchr/blob/main/CONTRIBUTING.md). This page has only what is particular to porchr-nvim.

세 저장소에 같은 규칙(철학, 어디에 넣나, 커밋, 라이선스)은 [porchr의 CONTRIBUTING.md](https://github.com/porchr/porchr/blob/main/CONTRIBUTING.md)에 있다. 여기에는 porchr-nvim에만 있는 것만 둔다.

- **This plugin only binds keys** to porchr-ui actions ([ADR-0016](https://github.com/porchr/porchr/blob/main/docs/adr/0016-ui-plugin-boundary.md)). A behavior that porchr-ui doesn't have yet goes to [porchr-ui](https://github.com/porchr/porchr-ui) first. The actions and the plugin API are in the top comment of porchr-ui's `src/plugin.rs`.
- **Keys follow nvim and LazyVim.** If a key does something different from nvim or LazyVim, say why in the pull request.
- **Text** (key descriptions, group names, notifications) comes in both languages: `L("한국어", "English")` in `init.lua`. `lua tests/i18n.lua` (Lua 5.4) checks that both exist and that the English has no Hangul.
- **Screen tests** live in porchr-ui: `bash tests/ui_tmux.sh` there loads this repository from `../porchr-nvim`.
- **The README** comes in two files with the same lines: `README.md` (English) and `README.ko.md` (Korean). The input-method example in both is run by porchr-ui's screen test, so keep the Lua the same in both.

- **이 플러그인은 porchr-ui 동작에 키만 묶는다** ([ADR-0016](https://github.com/porchr/porchr/blob/main/docs/adr/0016-ui-plugin-boundary.md)). porchr-ui에 아직 없는 동작은 [porchr-ui](https://github.com/porchr/porchr-ui)에 먼저 넣는다. 동작과 플러그인 API는 porchr-ui `src/plugin.rs` 맨 위 주석에 있다
- **키는 nvim과 LazyVim을 따른다.** nvim·LazyVim과 다르게 하면 pull request에 까닭을 적는다
- **글**(키 설명, 묶음 이름, 알림)은 두 언어로: `init.lua`의 `L("한국어", "English")`. `lua tests/i18n.lua`(Lua 5.4)가 둘 다 있는지, 영어에 한글이 없는지 본다
- **화면 시험**은 porchr-ui에 있다: 거기서 `bash tests/ui_tmux.sh`가 `../porchr-nvim`의 이 저장소를 읽는다
- **README**는 같은 줄의 두 파일이다: `README.md`(영어), `README.ko.md`(한국어). 두 파일의 입력기 예는 porchr-ui 화면 시험이 돌리니 Lua를 같게 둔다

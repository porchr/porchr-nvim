# porchr-nvim

[English](README.md) · 한국어

[porchr-ui](https://github.com/porchr/porchr-ui)를 nvim/LazyVim처럼 다루게 하는 기본 플러그인: 모달 편집(NORMAL·INSERT·VISUAL·REPLACE), leader 키와 which-key 창, 대화를 키보드로 다니기. 키만 묶는다: 기능은 porchr-ui에, 화면은 [porchr-code](https://github.com/porchr/porchr-code)에 있다.

## 설치

porchr 설치 스크립트가 깔고 켠다 ([설치](https://github.com/porchr/porchr/blob/main/README.ko.md#설치), Homebrew도). porchr-code가 그 옆이다. 처음 실행할 때 porchr-ui가 어느 조작을 쓸지 묻는다 (이 플러그인이나 porchr-code의 normal 조작). 다시 고르기는 `<leader>ak`나 `porchr setup --keymap <이름>`(`porchr-nvim`, `porchr-code.keymap`).

- **끄기:** `~/.config/porchr/config.toml`에 `[ui] plugins = []`, 또는 `porchr ui --no-keymap`: porchr-ui 내장 키맵으로 돌고 porchr-code의 화면은 남는다.
- **개발:** `porchr ui --plugin <이 저장소 폴더>`로 설치된 것 대신 이 폴더를 읽는다.

## 키

leader는 Space다. 누르고 잠깐 있으면 which-key 창이 뜨고, 전체 키는 `<leader>sk`로 본다.

| 키 | 동작 |
|---|---|
| `i` `a` `o` (입력창에서) / `Esc` | INSERT / NORMAL |
| `Enter` | 보내기 (INSERT, 입력창의 NORMAL). 대화 창에서는 커서가 있는 블록 펼치기/접기 |
| `Ctrl+h/j/k/l` | 창 이동 (NORMAL) |
| `<leader><Space>` / `<leader>e` | 세션 고르기 / 세션 트리 |
| `<leader>fn` / `<leader>fs` | 새 세션 / sub 세션 |
| `<leader>fA` | 에이전트 골라 새 세션 |
| `<leader>ac` / `<leader>aa` / `<leader>aj` | 턴 멈추기 / 답 창으로 / 답 대기 세션으로 |
| `Shift+Tab` (입력창) | 다음 권한 모드 |
| `<leader>bm` | 모델·effort·권한 모드 창 |
| `<leader>sg` | 세션 찾기 |
| `<leader>ff` | canvas 열기 |
| `<leader>ft` | 휴지통: 지운 세션 되살리기 |
| `<leader>al` | 에이전트 로그인 |
| `<leader>qq` | 나가기 |

옵션은 `~/.config/porchr/init.lua`에서 바꾼다. 예: `porchr.opt.leader = ","`, `porchr.opt.normal_after_submit = false`.

## 더 보기

- [자세한 안내서](docs/guide.ko.md): 모든 키, vim 편집, 자동완성, 보낸 글 불러오기, 한·중·일 입력기, tmux
- porchr-ui [플러그인 API 설명](https://github.com/porchr/porchr-ui/blob/main/docs/plugin-api.ko.md)
- [CONTRIBUTING.md](CONTRIBUTING.md), [SECURITY.md](SECURITY.md)

## 라이선스

[Apache-2.0](LICENSE).

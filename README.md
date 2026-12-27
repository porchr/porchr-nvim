# porchr-nvim

English · [한국어](README.ko.md)

The default plugin that lets you drive [porchr-ui](https://github.com/porchr/porchr-ui) like nvim/LazyVim: modal editing (NORMAL·INSERT·VISUAL·REPLACE), the leader key and the which-key window, moving through the conversation by keyboard. It only binds keys: the features are in porchr-ui and the screen is in [porchr-code](https://github.com/porchr/porchr-code).

## Install

The porchr install script installs and enables it ([install](https://github.com/porchr/porchr#install), Homebrew too), next to porchr-code. On the first run, porchr-ui asks which controls to use (this plugin or porchr-code's normal controls). Pick again with `<leader>ak` or `porchr setup --keymap <name>` (`porchr-nvim`, `porchr-code.keymap`).

- **Turn off:** `[ui] plugins = []` in `~/.config/porchr/config.toml`, or `porchr ui --no-keymap`: porchr-ui runs with its built-in keymap and porchr-code's screen stays.
- **Development:** `porchr ui --plugin <this repository folder>` reads this folder instead of the installed one.

## Keys

The leader is Space. Press it and wait a moment for the which-key window; `<leader>sk` lists every key.

| Key | Action |
|---|---|
| `i` `a` `o` (input box) / `Esc` | INSERT / NORMAL |
| `Enter` | Send (INSERT, or NORMAL in the input box); in the conversation pane, toggle the block under the cursor |
| `Ctrl+h/j/k/l` | Move between windows (NORMAL) |
| `<leader><Space>` / `<leader>e` | Pick session / Session tree |
| `<leader>fn` / `<leader>fs` | New session / Sub session |
| `<leader>fA` | New session with a picked agent |
| `<leader>ac` / `<leader>aa` / `<leader>aj` | Stop turn / Go to answer pane / Go to session waiting for an answer |
| `Shift+Tab` (input box) | Next permission mode |
| `<leader>bm` | Model·effort·permission mode window |
| `<leader>sg` | Search sessions |
| `<leader>ff` | Open canvas |
| `<leader>ft` | Trash: restore deleted sessions |
| `<leader>al` | Agent login |
| `<leader>qq` | Quit |

Change options in `~/.config/porchr/init.lua`, for example `porchr.opt.leader = ","` or `porchr.opt.normal_after_submit = false`.

## More

- [Full guide](docs/guide.md): every key, vim editing, completion, recalling sent messages, CJK input methods, tmux
- porchr-ui's [plugin API reference](https://github.com/porchr/porchr-ui/blob/main/docs/plugin-api.md)
- [CONTRIBUTING.md](CONTRIBUTING.md), [SECURITY.md](SECURITY.md)

## License

[Apache-2.0](LICENSE).

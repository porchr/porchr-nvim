# porchr-nvim

English · [한국어](README.ko.md)

## Purpose

The default plugin that lets you drive porchr-ui like nvim/LazyVim. It sets the keymaps and modes (it doesn't set the theme or icons: see "Themes and icons" below).

**Default plugin:** Installing `porchr` installs it turned on. So porchr's default controls are nvim-style. If another control plugin appears later, the first run is planned to show a window to pick one.

- **What it does**: binds nvim/LazyVim-style keys to porchr-ui features. Modal editing (NORMAL·INSERT·VISUAL·REPLACE), the leader key and the which-key window, moving through the conversation history by keyboard (`j`/`k`/`gg`/`G`, `/` search, marks), keys for the session tree, context board, and search sessions. The features (editing engine, windows) are in porchr-ui; this plugin only binds keys (ADR-0016)
- **What it doesn't do**: change the original UI of a specific agent CLI (Claude Code etc.). Watching agent work live in nvim (an nvim ↔ agent bridge).

## Default plugin: install and enable

- Files: `porchr-plugin.toml` (manifest: `name`, `version`, `api = 2`, `entry = "init.lua"`), `init.lua`
- **The porchr install script installs and enables it** ([install](https://github.com/porchr/porchr#install), Homebrew too). It is installed in `~/.local/share/porchr/plugins/porchr-nvim/` (outside `~/.config`). If the config file (`~/.config/porchr/config.toml`) has no `[ui] plugins`, porchr-ui turns on the installed porchr-nvim. So the install script doesn't write to `~/.config`
- Turn off: `[ui] plugins = []` in the config, or `porchr ui --no-plugins`. If the plugin is missing or broken, porchr-ui runs with its built-in keymap
- Development: `porchr ui --plugin <this repository folder>` reads this folder instead of the installed one
- **Text language:** Key descriptions (the which-key window, `<leader>sk`, window help `?`), group names, and this plugin's notifications follow `lang` at the top of the config file (`lang = "ko"` is Korean; without it, English. porchr-ui's `porchr.lang()`, ADR-0028·0032). With an older porchr-ui that has no `porchr.lang`, it is English. Mode names (NORMAL etc.) are the same in both languages. Code comments are in Korean
- **Tests:** `lua tests/i18n.lua` (Lua 5.4): checks that every text exists in both languages and that the English has no Hangul. Whether keys work on screen is checked by porchr-ui `tests/ui_tmux.sh`, which loads this repository (it has English scenes too)
- **Answer pane:** porchr-ui takes the answer pane keys for permission requests, questions, and plan approval (↑↓·Ctrl+N/P·digits·Enter·Esc) before this plugin's keymap. In the answer pane, `j`/`k` move between answer lines. `y`/`n` are not bound (with the Korean input source on, ㅛ/ㅜ arrive together with Enter and can give the wrong answer). `<leader>aa` goes to the answer pane
- **Key names:** Like LazyVim's docs, `<leader>ap` means the leader key, then `a`, then `p`. The leader is Space; to change it, put `porchr.opt.leader = ","` in `~/.config/porchr/init.lua` (porchr reads that file after this plugin). The which-key window, the keymap list (whose title says `<leader> = Space`) and porchr-ui's hints write keys the same way. A plain `Space` is the Space key itself (toggling a block in the conversation pane, checking an item in the answer pane)
- **Keys (LazyVim conventions):** Press Space and wait a moment and the which-key window appears; see all keys with `<leader>sk`. So the bottom hint line is off (`hintline = false`). porchr-ui's built-in global keys (Ctrl+Q, Ctrl+X, Tab, etc.) are off (`builtin_keys = false`). The input box text editing keys (Enter to send, Alt·Shift+Enter, BS, arrows) stay porchr-ui's

  | Key | Action |
  |---|---|
  | `<leader>qq` | Quit |
  | `<leader>aa` / `<leader>ac` / `<leader>aj` / `<leader>ar` | Go to answer pane / Stop turn / Go to session waiting for an answer / Reconnect to core |
  | `<leader>ap` | Pick permission mode again (porchr-ui first-run window, `setup.permission`) |
  | `<leader>au` | Subscription usage window: the latest values per agent that the core collects from every session (Claude Code: used share, time left and reset time and state of the 5-hour and 7-day windows, extra usage, when it was received, which session reported it). The values are exactly what Claude Code reported when it called its API (`usage.view`) |
  | `<leader>ab` | Go to background task: to the block that started a task on the line under the input box (running subagents·background commands), the next task on each press (`tasks.jump`) |
  | `<leader>as` | Go to running sub session: to a sub on the running subs line under the input box. From the main, the first sub; from a running sub, the next one; after the last, the main (`subs.jump`) |
  | `<leader>af` | Flow view: the steps, their state and a report preview of the flow the current session is in. `Enter` goes to that step's session, `Ctrl+G` opens its report file in `$EDITOR` (`flow.view`, ADR-0036) |
  | `<leader>ah` | Hand off the flow: the input text (if empty, the agent's last message) goes to the next step as the report (confirm with `y`, `flow.handoff`) |
  | `<leader>,` / `<leader>e` | Pick session / Session tree (opening it moves to the tree; if open, closes it) |
  | `[b` / `]b` / `<leader>bb` / `<leader>bd` | Previous·next session (creation order) / Alternate session / Delete the current session |
  | `<leader>br` / `<leader>bc` / `<leader>by` | Rename the current session (a one-line window with the current name; empty + Enter goes back to the automatic name. Your name always wins over the automatic one, and the core keeps it, so every UI shows it) / Session info (name and where it came from, porchr session id, claude session id, folder, main·sub, flow step, created, state, model·effort, permission mode, login, session folder. `Enter` copies that row's value, `y` copies the session id, `r` renames) / Copy the current session id |
  | `<leader>fn` / `<leader>fN` | New session (in the current session's folder) / New session in a picked folder (folders sessions were opened in, most recent first; type to filter; start with `/` `~` `.` to type a path and complete it with Tab; Enter. Folders that don't exist are not created) |
  | `<leader>fs` | Sub session: under the current session if it is a main, or under its main if it is a sub, in the current session's folder (it uses the main's permission mode, `session.new_sub`) |
  | `<leader>sk` / `<leader>n` | Keymaps / Notification history |
  | `<leader>sg` · `<leader>/` / `<leader>sw` | Search sessions (records of all sessions. Type the first 4 or more characters of a session id and that session's row is at the top) / Search sessions for word·selection |
  | List windows (keymaps, session pick, search sessions, folder pick, themes, notification history, board copy, flow view): `Ctrl+d` `Ctrl+u` | Half a list down·up (LazyVim snacks picker) |
  | Search sessions window: `Ctrl+N` `Ctrl+P` `↑` `↓` / `Enter` / `Ctrl+T` / `Esc` | Move / Go to that message in that session (the searched words become the `/` search text for `n` `N`; if you came from another session, `<leader>bb` returns) / Only under this folder ↔ all sessions / Close (reopening keeps it as it was) |
  | `Ctrl+h/j/k/l` | Move between windows (from the top: conversation → answer pane → input box). At an edge, to the tmux pane. NORMAL only |
  | `<leader>ui` | Toggle input box (turning it on moves to the input box) |
  | `<leader>uC` | Pick theme: moving the cursor switches the screen to that theme right away (preview). Enter to choose, Esc to revert. The choice lasts until porchr-ui closes |
  | `i` `a` `I` `A` `o` `O` (in the input box) / `Esc` `Ctrl+C` | INSERT (here·after cursor·first char of line·end of line·line below·line above) / NORMAL. In the conversation pane they do nothing |
  | `Enter` | Conversation pane: toggle fold of the block under the cursor; input box (NORMAL): send |
  | `Enter` (INSERT) | Send. After sending, goes to NORMAL (`normal_after_submit = true`). If it couldn't send because a turn is running, stays in INSERT. To stay in INSERT, put `porchr.opt.normal_after_submit = false` in `~/.config/porchr/init.lua` |
  | `h l j k w b e W B E 0 ^ $ gg G` | Motion (count prefix: `3w`, `10l`, `5G` = fifth line). Arrows·Home·End move too. Same in the input box and the conversation pane. In the conversation pane, `j` `k` (and `gg` `G` without a count) move by screen line |
  | Input box: `{` `}` / `Ctrl+d` `Ctrl+u` | Previous·next blank line (paragraph, `d}` works too) / Half page (moves the view and the cursor together). The input box scrolls keeping 4 lines above and below the cursor |
  | Input box: `d` `c` `y` + motion·`iw`·`aw`, `dd` `cc` `yy` | Delete·change·copy (`d2w` = `2dw`). Keys being typed show in the input box title (`· d2`) |
  | Input box: `x` `X` `D` `C` / `p` `P` / `u` `Ctrl+r` | Delete chars / Paste / Undo·redo (one INSERT is one undo) |
  | Input box: `Shift+Tab` (NORMAL·INSERT) | Move this session to the next permission mode (the same order as Shift+Tab in the Claude Code terminal: default → acceptEdits → plan → bypassPermissions (only in a session started that way) → auto (only when your account has it) → default, `permission_mode.next`). New sessions' mode is `<leader>ap` |
  | Input box: `Alt+j` `Alt+k` (`<A-j>` `<A-k>`, NORMAL·visual·INSERT) | Move the current line (in visual, the selected lines) down·up, by the count (LazyVim's keys; the selection and INSERT stay). For Cmd+j·Cmd+k, see "Move lines with Cmd" below |
  | Input box: `v` `V` → motion·`iw`·`aw`·`o` → `d` `x` `c` `y` / `Esc` | Select by char·line, then delete·change·copy / Stop |
  | Conversation pane: `y` + motion·`iw`·`aw`, `yy`, `v` `V` → `y` | Copy (the conversation pane is read-only, so only `y`. A paragraph wrapped on screen becomes one line, decorations at line starts are dropped, list markers are kept). The copied area is yellow for a moment |
  | Conversation pane: `{` `}` / `za` / `zO` / `zc` / `Y` / `Ctrl+d` `Ctrl+u` | Start of previous·next block (in the middle of a block, `{` goes to the start of that block) / Toggle fold of the cursor block (tools: first 30 lines) / Open fully (tools: the command, full input, full result, and inside subagents) / Close one level (full → 30 lines → closed) / Copy the cursor block's raw text (agent text as Markdown, tools as the full command and result) / Half page (conversation pane keys, `win = "transcript"`) |
  | `/` `?` / `n` `N` / `*` `#` / `Esc` | Search (a search line in the header line's place, follows as you type, Esc goes back to where you were) / Next·previous match (`W` when it wraps past the end) / Search word under cursor / Clear search highlight. Searches the text of the input box and the conversation pane. Typing only lowercase ignores case (smartcase). In the conversation pane it also searches inside closed blocks and opens them |
  | Conversation pane: `]]` `[[` | Start of next·previous turn (the user question block. `[[` in the middle of a turn goes to the start of that turn; if there are no more, the bottom·top line) |
  | Conversation pane: `m` + a-z / `'` + char / `` ` `` + char / `''` | Set mark / To that line / To that char / Position before the jump (`/ n N * # gg G { } [[ ]]` and going to a mark are jumps). Press `'` and wait for the mark list |
  | `Ctrl+g` (NORMAL·INSERT) | Edit the input box text in `$EDITOR` (nvim) (Claude Code's Ctrl+G). Save and close and the input box text changes (it isn't sent, `u` reverts it). With `:cq`, it stays as it was |
  | In the tree: `j` `k` `↑` `↓` `gg` `G` `{` `}` / `Enter` | Move by line, move by folder (count prefix: `3j`, `2}`, `5G`) / Go to that session (focus goes to the conversation side), close·open a folder |
  | In the tree: `h` `←` / `l` `→` / `za` | Close (an open folder or main row: close it; a row inside one: go up to that folder or main row and close it) / Open (if the folder or main is open, go to its first row) / Toggle the cursor row's folder or main (same as neo-tree). The tree is path > main > sub, and a main with subs is a block that folds too |
  | In the tree: `Ctrl+d` `Ctrl+u` | Half page down·up (moves the view and the cursor together) |
  | In the tree: `H` | All sessions ↔ under the launch folder. By default only sessions in the folder `porchr ui` was launched in and the folders under it are shown (the current session is always shown). The choice lasts until that porchr-ui closes. The title is `Under ~/path 3/12` or `All sessions (12)`. The count of sessions waiting for an answer and `<leader>aj` cover all sessions, whatever the scope |
  | In the tree: `M` | Current main only ↔ back: only the current session's main and its subs are shown (title `Current main only 3/12`; `H` turns it off) |
  | In the tree: `A` | New session in a picked folder (same window as `<leader>fN`) |
  | In the tree: `s` | Sub session under the cursor row's main (on a sub row, its main; in the main's folder) |
  | In the tree: `a` / `d` / `q` / `?` | New session in the cursor's folder / Delete (confirm window: `y`·Enter, `n`·Esc. For a main with subs, `y` deletes the subs too and `m` deletes only the main, making its subs mains) / Close tree / Key help for this window (tree keys only) |
  | In the tree: `y` | Copy the full id of the cursor session (on a folder row, the folder path). It goes to the system clipboard too |
  | In the tree: `r` / `e` | Rename the cursor session (same window as `<leader>br`) / Widen to the longest row (up to 60% of the screen) ↔ back to `tree_width` (neo-tree's keys) |
  | In the tree: `Alt+j` `Alt+k` | Move the cursor row down·up within its group: mains within a folder, subs within their main, folders among folders. The core keeps the order, so every UI shows the same order; new sessions still go on top |
  | In the tree: `V` → `j k gg G` → `Enter` / `d` / `Esc` | Select multiple: range → select·unselect (closes the range) / Delete the selected ones / Stop |
  | `<leader>mm` / `<leader>ma` | Toggle context board (opening it moves to the board, right side, full height) / Add the current block of the conversation pane (in visual, the selected text) to the board (an add window opens, the section starts at Notes) |
  | In the board: `j` `k` `↑` `↓` `gg` `G` `{` `}` / `Ctrl+d` `Ctrl+u` / `Enter` / `p` | Move by line, move by section (count prefix) / Half page down·up / Go to the original message (that block in the conversation pane, `''` returns), on a section title close·open it / Preview (moves only the conversation pane, you stay in the board) |
  | In the board: `a` / `r` / `x` / `d` / `za` / `q` / `?` | Add to the cursor section / Edit / Mark done (To do·Open questions·user sections) / Delete (confirm window) / Toggle section / Close board / Key help for this window |
  | In the board: `A` / `K` / `r` `d` on a session section title | Add a section to this session (first line name, Alt+Enter description) / Section·item info (source·description·original message) / Change the section name·description, delete the section (its items move to Notes). Sections for all sessions go in the config file `[board] sections` (ADR-0021) |
  | In the board: `P` | Copy from the session before (the session before `/clear` for a session opened with `/clear`, ADR-0033; the previous step's session for a later flow step, ADR-0036): a list of that board's items, `Tab` picks several, `Enter` copies (the cursor row if none picked). `Enter` on a copied item goes to that message in the old session. Pairs with `p` (preview) |
  | Add·edit window: `Enter` / `Alt+Enter` / `Tab` `Shift+Tab` / `Esc` | Save / Details from the next line / Change section (Open questions → Decisions) / Cancel (porchr-ui takes this window's keys: Hangul as is) |

  **Search sessions:** It takes LazyVim's grep keys (`<leader>sg` `<leader>/` `<leader>sw`). porchr-ui takes the keys of the search window (it doesn't look at the keymap). It searches when you stop typing. Text of a running turn can be found only after that turn ends, so search the running turn of the current session with `/`. In the shell, `porchr search`; to open at that spot, `porchr ui <id> --seq <n>`
  **Context board:** Claude writes decisions, open questions, to-dos, and notes with the porchr MCP tools (it doesn't ask). The source is `board.md` in the session folder, so if you edit it directly in nvim the board changes about a second later (`porchr board <session> --path`). Board keys are a window-only keymap (`{ win = "board" }`). Ctrl+l enters the board and Ctrl+h goes back to the conversation side. **After you pick with Enter·`p` in the board, the conversation pane stays on that message even when you go to the input box** (you write while looking at the board and that message). After you send, it follows the bottom again
  Count prefixes work anywhere in NORMAL (in the conversation pane `3j` is three screen lines, `2}` two blocks). Tree help (`?`) leaves out the basic vim motions (`hidden = true`). Tree keys are bound as a window-only keymap (`{ win = "tree" }`). In the tree they are looked up before normal keys that start with the same key (nvim buffer-local, neo-tree `window.mappings`). Ctrl+h enters the tree and Ctrl+l leaves it. Deleted sessions go to the trash (`trash/` in the state folder).
  NORMAL doesn't move between windows: at first you start in NORMAL in the input box, and Esc in INSERT keeps you in the input box (same as nvim). Agent status shows in porchr-ui's default agent line (bottom of the conversation). The bottom status line is gone.
  **If you use tmux vim-tmux-navigator style**, add `porchr-ui` to the `is_vim` regex so Ctrl+h/j/k/l reach porchr-ui.
  NORMAL mode keys work with the Korean input source on too (`<leader>ㅂㅂ` = `<leader>qq`, `ㅇㅇ` = `dd`, `hangul_keys`. Shift letters `A` `I` `D` etc. become lowercase with the Korean input source on: see "CJK input methods" below).
  **CJK input methods:** With the Korean input source on, for Shift letters the terminal drops Shift and sends only the jamo (the 19 keys where Shift doesn't change the letter in Dubeolsik: `A` `S` `D` `F` `G` `H` `J` `K` `L` `Z` `X` `C` `V` `B` `N` `M` `Y` `U` `I`. Ghostty adds no modifier to a letter key pressed with only Shift). So porchr-ui can't tell `A` from `a`. To type messages in Korean and use NORMAL and the answer pane in English, add a tool that switches the macOS input source to English when you leave INSERT or go to the answer pane (the same role as nvim's im-select.nvim). porchr doesn't switch input sources. Below is an example with [macism](https://github.com/laishulu/macism) (`brew install laishulu/homebrew/macism`). Put it in `~/.config/porchr/init.lua`:

  ```lua
  -- The English input source id: type `macism` in a terminal with the English source on (com.apple.keylayout.ABC, …US, etc.)
  local function english()
    -- Run in the background so the screen doesn't freeze. The trailing 0: no workaround window (switching to English has no macOS bug)
    os.execute("macism com.apple.keylayout.ABC 0 >/dev/null 2>&1 &")
  end
  -- To NORMAL·VISUAL (also at startup). once: one command from INSERT Ctrl+o returns to INSERT, so leave it alone
  porchr.on_ui("mode", function(ev) if not ev.input and not ev.once then english() end end)
  porchr.on_ui("focus", function(ev) if ev.to == "permission" then english() end end)  -- to the answer pane
  ```

  If macism isn't on PATH, nothing happens and nothing is reported (`>/dev/null`). If it doesn't switch, check `command -v macism` in the shell that launched porchr-ui, or write the absolute path (`/opt/homebrew/bin/macism`). For the answer pane, it happens when focus moves there: when a permission request comes while you have text in the input box, focus doesn't move to the answer pane by itself, so the switch happens when you go there with Tab·`<leader>aa`. Floating windows (the session pick window, the `/` search line, the board add window) are not reported: if you switched to Korean there, press the Korean/English key after closing them. It doesn't switch back to Korean (enter INSERT and press the Korean/English key. Switching back is sometimes slow or doesn't work because of a macOS bug). Ctrl keys in INSERT with the Korean input source on (Ctrl+N completion etc.) work without this (porchr-ui README "Keyboard extensions"). If you connect over SSH to porchr-ui on another computer, it runs on that computer and can't switch this Mac's input source. `porchr.on_ui` is a porchr-ui plugin API (header comment of `porchr-ui/src/plugin.rs`)
  **Input box vim editing:** The engine is in porchr-ui (ADR-0016); this plugin only binds keys. Text objects after an operator are bound in the `operator` keymap (nvim omap). With `clipboard = "unnamedplus"`, `y` `d` `c` `x` also go to the system clipboard and `p` takes from the system clipboard (same as LazyVim). Words are split by character class like nvim (`porchr를` is two words, one for `W`).
  **nvim default actions:** Compared with nvim `:h index`, what makes sense in the input box and the conversation pane was added. The engine is porchr-ui, and a test compares it with the result of feeding the same text and keys to `nvim --headless` (porchr-ui `tests/vim/cases.txt`). These are well-known vim keys, so they are hidden in which-key (they show in `<leader>sk`).
  - Motions: `ge` `gE` `f` `F` `t` `T` `;` `,` `%`(with a count, that % line) `(` `)` `+` `-` `_` `g_` `|` `go` `gj` `gk` `g0` `g^` `g$` `gm` `gM`, `Ctrl+n` `Ctrl+p`(j k), `BS`(at line start, end of the previous line), Ctrl·Shift+arrows (words), `Ctrl+Home` `Ctrl+End`. They work in the conversation pane too (`gj` `gk` are the same as `j` `k`)
  - Text objects: `iW` `aW` `i"` `a"` `i'` `a'` `` i` `` `` a` `` `i(` `a(`(also `ib` `)`) `i[` `i{`(also `iB` `}`) `i<` `ip` `ap` `is` `as` `it` `at`
  - Editing (input box): `r` `J` `gJ` `~` `s` `S` `Y`(= `y$`) `gp` `gP` `gI` `Ctrl+a` `Ctrl+x` `.`(repeat) `gv`, operators `gu` `gU` `g~` `g?` `>` `<` (twice for a line: `guu` `gUU` `>>`), INSERT with a count (`3ia`, `2o`)
  - visual: `u` `U` `~` `g?` `>` `<` `r` `J` `gJ` `p` `P` `D` `X` `Y` `C` `S` `R` `s` `Ctrl+a` `Ctrl+x` `g Ctrl+a` `g Ctrl+x` `O`
  - INSERT: `Ctrl+w`(previous word, nvim word classes) `Ctrl+u`(to line start) `Ctrl+t` `Ctrl+d`(indent) `Ctrl+y`(char from the line above) `Ctrl+v` `Ctrl+q`(next key literally, Tab too) `Ctrl+r "`·`Ctrl+r +`(register·clipboard), Option+←·Option+→(word start·after word end, same as the shell and macOS. Ghostty sends them with its default keys. Option+b·f when Ghostty `macos-option-as-alt` is on. These are porchr-ui input box editing keys, so they are not bound here)
  - Indentation: `autoindent = true`, `shiftwidth = 2` (nvim autoindent·smarttab, LazyVim shiftwidth): `o` `O` and line breaks follow the indentation of the line above, and leaving a line with only indentation removes it. `cc` `S` keep the indentation
  **More nvim default actions:** Compared the same way (screen scrolling in porchr-ui `tests/vim/screen.txt`: window height 10, scrolloff 4)
  - Screen (input box·conversation pane): `Ctrl+e` `Ctrl+y` one line, `Ctrl+f` `Ctrl+b`(`PageDown` `PageUp` `Shift+↓↑`) one page, `zt` `zz` `zb`(`z<CR>` `z.` `z-` to the first char) `z+` `z^`, `H` `M` `L`. At the end it fills the window without blank lines (nvim scrolls down to blank lines below the end of the text. The cursor is on the same line as in nvim)
  - Jumps: `Ctrl+o` `Ctrl+i`(separate for the input box and the conversation pane. `Ctrl+i` works when the terminal tells it apart from Tab: Ghostty outside tmux etc. **Inside tmux it arrives as Tab and accepts ghost text.** To use it inside tmux too, add the Ctrl+i line in porchr-ui README "In tmux" to your tmux config), `g;` `g,` changes, `gi` last INSERT position, `` ]` `` `` [` `` `]'` `['` next·previous mark. Marks in the input box too: `m{a-z}` and the special marks `'[ '] '< '> '^ '. '( ') '{ '}` (after an operator too: `d'a`)
  - Search follow-ups: `gn` `gN`(`.` after `cgn` goes to the next match), `g*` `g#`(part of a word too), `gd` `gD`(the first occurrence before the cursor line), `/` `?` `n` `N` after an operator (`d/text<CR>`), `v` `V` after an operator (`dvj`)
  - Conversation pane folds (one block is one fold): `zo`(open one level, the reverse of `zc`) `zC` `zA` `zR` `zM` `zv` `zj` `zk` `[z` `]z`
  - Other: `R` replace (REPLACE, the `Insert` key switches with INSERT), INSERT `Ctrl+o`(one normal command), `U` undo line, `.` for a visual change (same extent), `[(` `[{` `])` `]}`, `]p` `[p`(match indentation), `ga` `g8` `g Ctrl+g`(notification), `gx`(open the URL·path under the cursor), `Del` while typing a count deletes the last digit. NFD Hangul made by Finder, combining marks, and ZWJ emoji are one character too
  - `Ctrl+l`(redraw) stays window movement; `g+` `g-` and INSERT `Ctrl+k`(digraphs) aren't there yet

  **Block visual:** `Ctrl+v` for V-BLOCK (`v` `V` `Ctrl+v` switch between each other). Selects a rectangle by screen column (tabs up to 8 columns, Hangul and emoji 2 columns). In the input box and the conversation pane (the conversation pane uses the rectangle as displayed, copy only)
  - Every visual key works on a block too: `d` `x` `c` `s` `y` `r` `~` `u` `U` `g?` `>` `<` `J` `gJ` `p` `P` `Ctrl+a` `Ctrl+x` `g Ctrl+a`, `$`(to the end of each line), `o`
  - Block only: `I` `A`(type before·after the block; when you leave, it goes on every selected line. `A` pads short lines to the end of the block, `$A` at the end of each line), `D` `C`(to end of line), `X` `Y`(delete·copy the block), `S` `R`(change the selected lines), `O`(the other corner on the same line)
  - `zy`(copy without trailing spaces on each line), `zp` `zP`(paste a block without trailing spaces). A block register is also taken by `p` `P` `gp` `gP` `]p` `[p` and INSERT `Ctrl+r "`. `p` of one-line text onto a block puts it on every selected line (same as nvim)
  - `Ctrl+v` after an operator: makes the next motion blockwise (`d<C-v>2j`). `.` repeats on a block with the same number of lines and columns
  - In visual, `j` onto a short line puts the cursor one column past the end of the line (same as nvim: it selects up to that line's line break)
  **Read-only conversation buffer:** The conversation pane has a character cursor. When you enter, it is on the bottom line (the remembered position if it is on screen), and while the cursor is on the bottom line it follows new text. It scrolls keeping 4 lines above and below the cursor
  **Search·turn jumps·marks·`$EDITOR`:** `ignorecase = true`, `smartcase = true` (LazyVim default). porchr-ui takes the search line keys (BS·Ctrl+W·Ctrl+U, ↑↓ previous searches, Hangul as is). Marks are per session and disappear when porchr-ui quits. `[[` `]]` do nothing in the input box (input box marks are cleared when you send)
- **Move lines with Cmd (Cmd+j·Cmd+k):** Cmd keys don't reach porchr-ui: Ghostty uses `super+k` (clear screen) and `super+j` (scroll to selection) by default, and tmux 3.5a only passes Ctrl·Alt·Shift. To use Cmd+j·Cmd+k for `<A-j>` `<A-k>` (input box line move, tree move), put these two lines in your Ghostty config so Cmd+j·Cmd+k send Alt+j·Alt+k (this replaces Ghostty's two default keys; LazyVim uses the same keys, so they move lines in nvim too). porchr doesn't change Ghostty's config
  ```
  keybind = super+j=text:\x1bj
  keybind = super+k=text:\x1bk
  ```
- **Completion (LazyVim blink.cmp `enter` preset):** The engine is porchr-ui; this plugin only binds keys. For slash commands a window opens at `/` (filtered by name·alias, the first row is preselected, a docs window on the right. A `/` in the middle of text is skills only: only those the model can use); choosing one inserts up to `/name ` and doesn't send (an argument hint shows dimmed in the input box). **`@` file paths**: a window opens at an `@` at the start of the text or after a space (the candidates are Claude Code's `@` candidates, the first row is preselected), and `Enter` inserts `@path ` (a folder inserts `@folder/` and shows what is inside). **Words** (input box > text sent in this session > conversation) show the rest of the first candidate as ghost text after the cursor from two characters on, and `Tab` accepts it. The word window opens only when you open it with `Ctrl+Space`·`Ctrl+N`, and nothing is preselected. **Prompt suggestions** (the next question claude guesses at turn end, core setting `[claude] prompt_suggestions`, on by default) show as ghost text in an empty input box and `Tab` inserts them (same as Claude Code). Keys that work only while the menu is open are bound with `{ win = "completion" }`. When there is nothing to do, they fall through to the original key (blink `fallback`: with no selected row, Enter sends). **NORMAL `Tab` inserts only the input box's prompt suggestion and puts the cursor on the last character. A NORMAL `Enter` right after sends it**

  | Key (INSERT) | Menu open | Menu closed |
  |---|---|---|
  | `Tab` | — | Accept ghost text (the rest of a word, the prompt suggestion in an empty input box). Without it, does nothing |
  | `Ctrl+Space` | Close | Open |
  | `Ctrl+N` `↓` / `Ctrl+P` `↑` | Next·previous item (inserts the selected text as a preview) | `Ctrl+N` opens, the others are the original keys |
  | `Enter` | Insert the selected item (with no selected row, send) | Send |
  | `Ctrl+Y` / `Ctrl+E` | Select and insert (with no selected row, the first row) / Close | — |
  | `Ctrl+F` `Ctrl+B` | Scroll the docs window down·up | — |
  | `Esc` | Close and go to NORMAL | Go to NORMAL |

  blink toggles the docs window with `Ctrl+Space` in an open menu, but here it closes the menu (the docs window opens by itself when you stay on a selected row for a moment). With the Korean input source on, `Ctrl+N`·`Ctrl+P` (Ctrl+ㅜ·ㅔ) also move between items (porchr-ui turns jamo typed with Ctrl into English keys). Inside tmux, the tmux config needs `set -s extended-keys on` and `set -as terminal-features ',xterm*:extkeys'` (porchr-ui README "In tmux"). Without them they arrive as `ㅜ`·`ㅔ` without Ctrl and are typed as letters. Then use `↓`·`↑`. Option `porchr.opt.completion = { ghost = true, auto_show = false, min_length = 2, docs = true }`: to turn off ghost words, `ghost = false`; to show the word window as you type, `auto_show = true`
- **Themes and icons:** This plugin doesn't set the theme or icons. porchr-ui's defaults are the `terminal` theme (follows the terminal colors) and `plain` icons. The built-in themes are `terminal`, `catppuccin-mocha`, `catppuccin-latte`, and theme files in `~/.config/porchr/themes/*.toml` can be picked too (the format is in the top comment of porchr-ui `src/theme.rs`, examples in porchr-ui `themes/`). Write the theme and icons you always use in the config file:

  ```toml
  [ui]
  theme = "catppuccin-mocha"
  icons = "nerd"   # in a terminal with a Nerd Font installed (the terminal decides the font)
  ```

  For a plugin to set defaults, use `porchr.opt.theme`·`porchr.opt.icons` (the config file comes first). `themes/*.toml` in the plugin folder are read as themes too
- **The plugin API can change until it is declared stable** (ADR-0007). The current API (plugin API 2) is in the top comment of porchr-ui `src/plugin.rs` (in Korean). If the API version porchr-ui knows differs from the manifest's `api`, porchr-ui doesn't load this plugin and shows a notification

## License

[Apache-2.0](LICENSE).

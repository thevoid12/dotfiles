# Neovim cheat sheet

Leader key is **Space** (`<leader>`). Config lives in `~/voidzone/dotfiles/nvim` (symlinked to `~/.config/nvim`).
Key maps are in `lua/void/core/keymaps.lua`. Plugins are listed in `lua/void/plugins-setup.lua`.

- [Modes](#modes)
- [Moving around](#moving-around)
- [Editing](#editing)
- [Saving and quitting](#saving-and-quitting)
- [Files and buffers](#files-and-buffers)
- [File tree](#file-tree)
- [Markdown links and images](#markdown-links-and-images)
- [Splits and tabs](#splits-and-tabs)
- [Search and replace](#search-and-replace)
- [Fuzzy finding (Telescope)](#fuzzy-finding-telescope)
- [Code intelligence (LSP)](#code-intelligence-lsp)
- [Jumping back and forward](#jumping-back-and-forward)
- [Git](#git)
- [Terminal and other tools](#terminal-and-other-tools)
- [Kitty keys](#kitty-keys)
- [Config quirks](#config-quirks)
- [Maintenance](#maintenance)

---

## Modes

| Mode | Enter with | Use for |
|---|---|---|
| Normal | `Esc` | Move and run commands (default mode) |
| Insert | `i` before cursor, `a` after, `o` new line below, `O` new line above | Typing text. `jk` leaves insert mode (custom) |
| Visual | `v` characters, `V` lines | Select text, then act on it |
| Command | `:` | Ex commands such as `:w`, `:q` |

Learn the basics: `nvim --clean +Tutor`, or `:Tutor`. Practice game: `:VimBeGood`.

## Moving around

| Keys | Action |
|---|---|
| `h` `j` `k` `l` | Left, down, up, right |
| `w` / `b` | Next / previous word |
| `0` or `` ` `` | Start of line |
| `$` or `-` | End of line. In visual mode `-` selects up to the last character, without the line break. `d-`, `c-`, `y-` work too |
| `gg` / `G` | Top / bottom of file |
| `Ctrl-d` / `Ctrl-u` | Half page down / up |
| `Ctrl-n` / `Ctrl-b` | Scroll down / up 10 lines (custom) |
| `[d` / `]d` | Previous / next diagnostic (error or warning) |

Cursor line stays centered because `scrolloff=999`.

## Editing

| Keys | Action |
|---|---|
| `dd` | Delete line |
| `yy` | Copy line |
| `p` | Paste |
| `x` | Delete character (without copying it) |
| `ciw` | Change the word under the cursor |
| `de` / `ce` | Delete / change to end of line (custom) |
| `u` | Undo |
| `r` | Redo (custom; normally `Ctrl-r`) |
| `Ctrl-z` | Undo (works in insert mode too). It no longer suspends nvim |
| `Ctrl-Shift-z` / `Ctrl-y` | Redo. `Ctrl-Shift-z` needs a terminal that sends it (kitty does); `Ctrl-y` is the fallback and replaces the normal scroll-up-a-line |
| `.` | Repeat last change |
| `J` / `K` in visual mode | Move selected lines down / up |
| `Space p` in visual mode | Paste over selection without losing your copy |
| `Space +` / `Space -` | Increment / decrement number |
| `gc` | Toggle comment (works on selection too) |
| `Ctrl-/` | Toggle comment on line or selection (like VS Code) |
| `Space u` | Undo tree (full history) |

`vim-surround`: `ysiw"` surrounds a word with quotes, `cs"'` changes `"` to `'`, `ds"` deletes the quotes.

## Saving and quitting

| Keys | Action |
|---|---|
| `Ctrl-s` | Format and save (normal and insert mode) |
| `:w` | Save |
| `:wa` | Save all buffers |
| `:q` | Quit (refuses if unsaved) |
| `:q!` | Quit without saving |
| `:wq` or `:x` | Save and quit |

The status line shows `file [+] line:col`. `[+]` means unsaved changes.
Nothing autosaves. To autosave when leaving insert mode, add to `options.lua`:
`vim.api.nvim_create_autocmd({ "InsertLeave", "FocusLost" }, { command = "silent! update" })`

## Files and buffers

Every open file is a buffer.

| Keys | Action |
|---|---|
| `Space Space` | Fuzzy find a file and open it |
| `Space fb` | List open buffers, pick one |
| `Ctrl-^` | Toggle between current and last file |
| `:ls` | List buffers |
| `:b name` | Jump to buffer by partial name |
| `:bd` | Close current buffer |
| `:e path/to/file` | Open or create a file (created on `:w`) |
| `:call mkdir("dir", "p")` | Create a folder |

Opened a file in a terminal's window and `:q` closes the whole pane? `:q` closes the window, not the file. Press `Ctrl-^` (or `:b#`) to switch back to the terminal buffer, then `i` to type in it again. Or run `:bd` in the file: the window stays and shows the terminal. Save first with `:w`, or use `:bd!` to discard changes. To avoid it, open files in a split (`:vs file` or `:sp file`) so `:q` only closes that split. If `:b#` finds nothing, the terminal buffer was wiped, so start a new one with `Space tt`.

## File tree

| Keys | Action |
|---|---|
| `Space e` | Toggle the tree (opens at startup) |
| `Space fr` | Open tree rooted at the current file's folder |
| `Space pr` | Open tree rooted at the folder nvim was started in |

Inside the tree:

| Keys | Action |
|---|---|
| `Enter` | Open file or folder |
| `a` | New file (`name`) or folder (`name/`) |
| `r` | Rename |
| `d` | Delete |
| `c` / `x` / `p` | Copy / cut / paste. `p` also pastes files or folders copied in a file manager (or an image copied from anywhere) into the folder under the cursor. Name clashes get `-copy` added; files cut in the file manager are moved |
| `gi` | Always paste the clipboard image into the folder under the cursor (or the file's folder). Asks for a name. Needs `wl-paste` (Wayland) |
| `go` | Open the file's folder (or the folder itself) in the system file manager |
| Right-click | Menu with **Open in File Manager** at the bottom (also works in normal file buffers) |
| `g?` | Show all tree keys |

Go between tree and editor with `Ctrl-h` and `Ctrl-l`.

## Markdown links and images

In a `.md` file, type `[text](` or `![alt](` and a list of files pops up. Keep typing to narrow it (fuzzy, so `img/lo` finds `assets/img/logo.png`).

| Typed | Shows |
|---|---|
| `![alt](` | Images only (png, jpg, gif, svg, webp), from the file's folder and all subfolders |
| `[text](` | Every file from the file's folder and subfolders |
| `![alt](../` | Same, starting from the parent folder |

Pick with `Ctrl-j` / `Ctrl-k`, confirm with `Enter`. `Ctrl-Space` reopens the list. Paths are relative to the markdown file. Source: `lua/void/plugins/cmp-mdpath.lua`.

## Splits and tabs

| Keys | Action |
|---|---|
| `Ctrl-h` `Ctrl-j` `Ctrl-k` `Ctrl-l` | Move between splits and the tree |
| `Ctrl-w h/j/k/l` | Same, standard vim way |
| `Space sv` | Split vertically |
| `Space sh` | Split horizontally |
| `Space se` | Make splits equal size |
| `Space sx` | Close current split |
| `Ctrl-Left` / `Ctrl-Right` | Make the current split narrower / wider (5 columns) |
| `Ctrl-Up` / `Ctrl-Down` | Make the current split taller / shorter (3 lines) |
| `:vsplit file` / `:split file` | Open a file in a new split. In the tree, `Ctrl-v` / `Ctrl-x` do the same |
| `Space to` | New tab |
| `Space tx` | Close tab |
| `Space tn` / `Space tp` | Next / previous tab |

## Search and replace

| Keys | Action |
|---|---|
| `/text` then `Enter` | Search forward (`?text` backward) |
| `n` / `N` | Next / previous match |
| `*` | Search word under cursor |
| `Esc` | Clear highlight |
| `:s/old/new/g` | Replace on current line |
| `:%s/old/new/g` | Replace in whole file |
| `:%s/old/new/gc` | Replace in whole file, ask each time (`y` yes, `n` skip, `a` all, `q` quit) |
| `:'<,'>s/old/new/g` | Replace inside visual selection (press `:` after selecting) |
| `Space s` | Replace word under cursor in file (type new text, `Enter`) |
| `/old` then `cgn`, then `.` | Change next match, repeat on the following ones, `n` to skip |

Project-wide (spectre):

| Keys | Action |
|---|---|
| `Space S` | Open spectre panel |
| `Space sw` | Search word under cursor in project |
| `Space sp` | Search in current file |

## Fuzzy finding (Telescope)

In the Telescope prompt: `Ctrl-j` / `Ctrl-k` move, `Ctrl-f` / `Ctrl-b` scroll preview, `Ctrl-s` send to quickfix, `Enter` open.

| Keys | Action |
|---|---|
| `Space Space` | Find files |
| `Space fs` | Search text in project (live grep) |
| `Space fc` | Search word under cursor |
| `Space fd` | Live grep inside a chosen directory |
| `Space pd` | Find files inside a chosen directory |
| `Space fg` | Find git-tracked files |
| `Space fb` | Open buffers |
| `Space fh` | Help tags |
| `Space sd` | Diagnostics list |
| `:Telescope keymaps` | List every keymap |

## Code intelligence (LSP)

Needs the language server running (`:checkhealth vim.lsp` to check). Servers enabled: ts_ls, html, graphql, rust_analyzer, gopls, clangd, groovyls.

| Keys | Action |
|---|---|
| `K` | Hover: docs and signature (works on Go builtins). Press twice to enter the popup, `q` closes |
| `Z` | Peek fold, or hover if no fold |
| `gd` | Go to definition |
| `gi` | Go to implementations |
| `gr` | List references (where it is used) |
| `Space ci` | Incoming calls (who calls this function) |
| `Space co` | Outgoing calls (what this function calls) |
| `Space ca` | Code actions |
| `Space rn` | Rename symbol |
| `Space E` | Show the error/warning message for the cursor line in a float (like hovering a red squiggle). Press twice to enter it and scroll or copy |
| `]d` / `[d` | Jump to next / previous error |
| `Space sd` | Telescope list of all errors in the project |
| `Space rs` | Restart LSP |
| `Space xx` | Trouble: diagnostics list |
| `Ctrl-s` | Format and save |

Completion popup: `Ctrl-j` / `Ctrl-k` choose, `Enter` accept, `Ctrl-Space` open, `Ctrl-e` close, `Ctrl-f` / `Ctrl-b` scroll docs.

Folds: `zR` open all, `zM` close all.

## Jumping back and forward

Every `gd`, search, and big jump is recorded in the jump list, like Ctrl-minus in VS Code.

| Keys | Action |
|---|---|
| `Ctrl-o` | Jump back |
| `Ctrl-i` (or `Tab`) | Jump forward |
| `:jumps` | Show the jump list |

Typical flow: `gd`, `gd`, `gd` into nested calls, then `Ctrl-o` repeatedly to walk back.

## Git

### See and navigate changes in a file (gitsigns)

Gutter marks: green added, blue changed, red deleted. Blame shows at the end of the current line.

| Keys | Action |
|---|---|
| `]h` / `[h` | Next / previous change in the file |
| `Space hp` | Preview the change under the cursor |
| `:Gitsigns stage_hunk` | Stage the change under the cursor |
| `:Gitsigns reset_hunk` | Discard the change (destructive) |
| `:Gitsigns blame_line` | Full blame for the line |

### Review all changes (CodeDiff, VS Code style)

| Keys | Action |
|---|---|
| `Space gd` | Open all changed files, side by side |
| `Space gq` | Close the diff tab (`q` also works inside) |
| `Space gl` | Commit history |
| `:CodeDiff main` | Compare against a branch |
| `:CodeDiff main HEAD` | Compare two revisions |
| `:CodeDiff file HEAD` | Compare current file with HEAD |
| `:CodeDiff history %` | History of current file |

Inside CodeDiff:

| Keys | Action |
|---|---|
| `Enter` | Open selected file's diff (in the left panel) |
| `]f` / `[f` | Next / previous file |
| `]c` / `[c` | Next / previous change in a file |
| `-` | Stage or unstage the file (toggle) |
| `S` / `U` | Stage all / unstage all |
| `Space hs` / `Space hu` | Stage / unstage the change under the cursor |
| `Space hr` | Discard the change (destructive) |
| `X` | Discard a file's changes (destructive) |
| `gS` | Flip current file between staged and unstaged view |
| `gs` / `gu` | Show or hide the Staged / Changes groups |
| `t` | Toggle side by side and inline |
| `gc` | Fold unchanged regions |
| `R` | Refresh |
| `g?` | Show all keys |

### Stage, commit, push (fugitive)

| Keys | Action |
|---|---|
| `Space gg` | Git status window (`:Git`) |
| `-` | Stage or unstage file under cursor |
| `=` | Expand inline diff |
| `s` / `u` | Stage / unstage |
| `cc` | Commit (write message, then `:wq`) |
| `ca` | Amend last commit |
| `pp` or `:Git push` | Push |
| `:Git push -u origin branch` | First push of a new branch |
| `:Git pull` | Pull |
| `:Git blame` | Blame every line |
| `Space gf` | Diff current file against the index, split view |
| `g?` | Show all status-window keys |

### Telescope git

| Keys | Action |
|---|---|
| `Space gs` | Changed files with diff preview |
| `Space gc` | All commits (`Enter` checks out) |
| `Space gfc` | Commits for current file |
| `Space gb` | Branches (`Enter` switches) |

### Other git tools

| Keys | Action |
|---|---|
| `Space gh` | Diffview history for current file |
| `Space lg` | Lazygit (needs `sudo dnf install lazygit`) |
| `Space gw` / `gwd` / `gwf` | Worktrees: list / delete / fetch |

## Terminal and other tools

| Keys | Action |
|---|---|
| `Space t` | Floating terminal. `Esc` leaves terminal mode |
| `Space tt` | Terminal in a split below, opened in the current file's directory |
| `Space tv` | Same, in a vertical split on the right |
| `Space tT` | Same, in a new tab |
| `Esc` | Leave terminal mode (mapped for all terminals, but reported not working in kitty; `Ctrl-\ Ctrl-n` always works) |
| `Space 1` | Second terminal |
| `Space n` | Node REPL in a terminal |
| `Space lg` | Lazygit |
| `Space md` | Toggle markdown preview in browser (in `.md` files). The preview URL is echoed if the browser does not open |
| `:MarkdownPreview` | Preview markdown in browser |

Markdown preview notes: previews stay open when you switch buffers, so run `Space md` in each `.md` file to read several at once (one browser tab each). Edits in nvim re-render live without saving. Edits made on disk by another tool (e.g. Claude Code) are picked up within about a second (autoread plus a `checktime` timer). The browser page is read-only; you cannot edit the file from it.

## Kitty keys

Kitty window keys use **Alt** so that Ctrl is free for nvim.

| Keys | Action |
|---|---|
| `Alt-e` | Split kitty vertically |
| `Alt-o` | Split kitty horizontally (also `Ctrl-Enter`) |
| `Alt-h` / `Alt-l` | Previous / next kitty window |
| `Alt-w` | Close kitty window |
| `Alt-x` | Zoom kitty window |
| `Ctrl+Shift+Right` / `Ctrl+Shift+Left` | Next / previous kitty tab |
| `Ctrl+Shift+T` | New tab in the current directory |
| `Ctrl+Shift+Q` | Close tab |
| `Ctrl+Shift+F5` | Reload kitty config (remote-control changes need a full restart) |

The background image (`bgd/01_background.jpg`) appears only while nvim runs. `lua/void/core/background.lua` switches it through kitty remote control. Brightness: `background_tint` in `kitty.conf`.

## Config quirks

- `Ctrl-s` formats then saves. It does not just format.
- `r` is redo, `x` deletes without copying, `-` jumps to end of line.
- The clipboard is shared with the system.
- `ai-helper` needs the `OPENAI_API_KEY` environment variable.
- `worktree` plugin has a tmux specific hook.
- Everforest is the only colorscheme (`init.lua`).
- Markdown files wrap long lines at word boundaries, and `j` / `k` move by screen line. Other files do not wrap (`:set wrap!` toggles it).
- Files changed on disk by another program (such as Claude Code in another window) reload automatically on focus, buffer enter, cursor idle, or within about a second (a background timer in `keymaps.lua` runs `checktime`). If the buffer has unsaved edits, nvim asks instead.
- `:qa!` quits everything, including terminals with running shells. It discards unsaved changes, so use `:wqa` to save first.
- The terminal title is `nvim - <folder>` (the folder nvim was started in), so several nvim windows are easy to tell apart. Set in `lua/void/core/options.lua`.
- Brackets and quotes close automatically (`nvim-autopairs`), but not when the cursor is right before a letter or other text.
- No TOC plugin is installed, so markdown tables of contents are written by hand.

## Maintenance

| Command | Action |
|---|---|
| `make -C ~/voidzone/dotfiles/nvim install` | Install everything (system packages, plugins, LSPs, formatters) |
| `:PackerSync` | Install, update, and remove plugins |
| `:PackerStatus` | Plugin status |
| `:CodeDiff install` | Re-download the CodeDiff library |
| `:checkhealth` | Check the setup |
| `:checkhealth vim.deprecated` | Find plugins using deprecated APIs |
| `:checkhealth vim.lsp` | Check language servers |
| `:LspRestart` | Restart language servers |

To add a plugin: add `use("author/repo")` to `plugins-setup.lua`, save (it syncs on save), then put its settings in `lua/void/plugins/<name>.lua` and `require` it from `init.lua`.

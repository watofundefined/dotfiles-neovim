# Neovim cheatsheet

Leader is `<Space>`. This file collects what is worth remembering about this config.

## File sidebar (`neo-tree`)

| Key              | What it does                                                           |
|------------------|------------------------------------------------------------------------|
| `<leader>ff`     | Open the sidebar if needed, reveal the current file and focus it       |
| `<leader>ts`     | Toggle the sidebar                                                     |
| `<leader><Esc>`  | Clear search highlight, close the sidebar and all other buffers        |

Inside the tree, `<Esc>` returns focus to the previous window (or the first regular one).

Press `?` inside the tree for its own mappings (add, delete, rename, copy, move...).

## Formatting

| Key / command        | What it does                                                       |
|----------------------|--------------------------------------------------------------------|
| `<leader>fm`, `:Rumdl` | Format the current markdown buffer with global `rumdl`           |
| `<C-A-f>`, `:Prettier` | Format the buffer with the project-local `prettier`              |

## Copy file paths

| Key             | What it does                                                    |
|-----------------|-----------------------------------------------------------------|
| `<leader>cff`   | Copy the current filename                                       |
| `<leader>cfa`   | Copy the full path of the current file                          |
| `<leader>cfr`   | Copy the path relative to the git root (no-op outside a repo)   |
| `<leader>cfg`   | Copy the GitHub URL of the current file (branch, or commit if detached) |
| `<leader>cfg` (visual) | Copy the GitHub URL with the selected lines (`#L5-L9`); markdown files get `?plain=1` |

## Git file history (`diffview`)

| Key           | What it does                                                         |
|---------------|----------------------------------------------------------------------|
| `<leader>gh`  | Open the history of the current file                                 |
| `<leader>gj`  | In the diff: jump to the next change (`]c`) of the shown entry       |
| `<leader>gk`  | In the diff: jump to the previous change (`[c`)                      |
| `<leader>gJ`  | Show the next history entry (next commit in the list)                |
| `<leader>gK`  | Show the previous history entry                                      |

Outside Diffview, `<leader>gj` / `<leader>gk` jump between git hunks (gitsigns).

## Live grep (`<leader>spp`)

| Key     | What it does                                                                 |
|---------|------------------------------------------------------------------------------|
| `<C-f>` | Fuzzy-filter the current results (matches `path:line:text`, so filenames work); preview stays |
| `<C-q>` | Send results to the quickfix list                                            |

## Notes plugin (`neoroam`)

Org-roam-style backlinks for Markdown notes. Design: [ADR-0001](docs/adr/0001-roam-style-backlinks.md).

A note is a Markdown file with an `id` in its frontmatter; notes link to each other with
`[text](id:<uuid>)`. Links survive renames and moves because they resolve by id.

```
---
id: 620b6220-a3b9-44b4-970e-b6d221fa1dca
title: Kirby CMS
created: 2024-12-08T17:11:05
---
```

### Keys and commands

| Key          | Command             | What it does                                         |
|--------------|---------------------|------------------------------------------------------|
| `<leader>nn` | `:NeoroamNew`       | Create a note (folder first, then title)             |
| `<leader>ni` | `:NeoroamInsert`    | Fuzzy-pick a note and insert a link to it at cursor  |
| `<leader>nf` | `:NeoroamFollow`    | Open the note linked under the cursor                |
| `<leader>nb` | `:NeoroamBacklinks` | Toggle the backlinks panel                           |

### Creating a note (`<leader>nn`)

1. If the notes root has sub-folders, choose one (or `(top level)`). A flat layout skips this.
2. Type the title. The file becomes `<folder>/YYYYMMDDHHMMSS-<slug>.md` with `id`, `title`
   and `created` filled in, and you land in insert mode below the frontmatter.

Cancel at any point: `<Esc>` or `<C-c>` in either prompt, or submit an empty title.
Nothing is created and an existing file is never overwritten.

### Inserting a link (`<leader>ni`)

Type to filter by title or path; `<CR>` inserts `[title](id:uuid)` after the cursor.
Notes without an `id` get one added first (the file is saved if its buffer had no unsaved
changes). `<Esc>` closes the picker.

### Following a link (`<leader>nf`)

Put the cursor anywhere on the link (a line may contain several) and press the key.
A duplicate id is reported, not guessed.

### Backlinks panel (`<leader>nb`)

Opens on the right and follows the note you are editing (refreshes when you switch buffers
or save). Notes that link to the current one are grouped by source, each with a short block
preview; links to the current note are bold and underlined.

In the panel: `<CR>` open the source at the link line, `r` refresh, `q` close.
Unsaved changes show up after the write.

### Options

```lua
vim.g.neoroam_notes_root = "Roam"        -- restrict to <git root>/Roam (default: whole repo)
require("neoroam").setup({
  preview_lines = 3,    -- max lines per backlink preview
  panel_width = 60,
  debounce_ms = 150,
})
```

Colors: `NeoroamHeading`, `NeoroamPath`, `NeoroamLink`, `NeoroamCurrentLink`.

### Tests

```
nvim --headless -u NONE -l lua/neoroam/tests/run.lua
```

## HTTP requests (`lua/httpyac`)

Runs the request under the cursor in a `.http` file with the `httpyac` CLI (`npm install -g httpyac`). The response opens in a right-hand split, titled with status, env and time; `q` closes it.

| Key / command | Action |
| --- | --- |
| `<leader>hr` / `:HttpRun` | Run the request under the cursor (unsaved edits included) |
| `<leader>he` / `:HttpEnv` | Pick the environment from `http-client(.private).env.json`; remembered per project |

Extracting to its own repo: copy `lua/httpyac/` and call `require("httpyac").setup()`. Tests: `nvim --headless -u NONE -l lua/httpyac/tests/run.lua`.

## Themes (`lua/watscheme.lua`)

| Command | What it does |
| --- | --- |
| `:WatScheme Day` | Switch to the Day theme (`rose-pine-dawn`) |
| `:WatScheme Night` | Switch to the Night theme (`tokyonight-storm`) |

The choice is saved in `stdpath("state")/watscheme` (`~/.local/state/nvim/watscheme`) and restored on the next start; with nothing saved it starts in Night. To change which theme is Day or Night, or a theme's bracket colors (`parens`: `Cursor` for the bracket under the cursor, `MatchParen` for its match), edit `M.themes` in `lua/watscheme.lua`.

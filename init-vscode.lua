-- Separate config for VSCode NeoVim

local vscode = require("vscode")
local keymap = vim.keymap.set

vim.opt.clipboard = "unnamedplus"

-- General settings
vim.opt.compatible = false
vim.opt.encoding = "utf-8"
vim.opt.fileencoding = "utf-8"

-- UI improvements
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.cursorline = true
vim.opt.showcmd = true
vim.opt.ruler = true
vim.opt.laststatus = 2
vim.opt.wildmenu = true
vim.opt.wildmode = "list:longest"
vim.opt.showmatch = true
vim.opt.matchtime = 2
vim.opt.scrolloff = 10
vim.opt.sidescrolloff = 5
vim.opt.wrap = true
vim.opt.linebreak = true
vim.opt.termguicolors = true
vim.cmd("syntax enable")

-- Indentation and tabs
vim.opt.expandtab = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.softtabstop = 4
vim.opt.autoindent = true
vim.opt.smartindent = true

-- Searching
vim.opt.incsearch = true
vim.opt.hlsearch = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.errorbells = false

-- Clipboard and mouse
vim.opt.mouse = "a"

-- Undo and backup
vim.opt.undofile = true
vim.opt.undodir = "~/.vim/undodir"
vim.opt.backup = true
vim.opt.backupdir = "~/.vim/backup"
vim.opt.swapfile = true
vim.opt.directory = "~/.vim/swap"

-- Key mappings
local keymap = vim.keymap.set

vim.g.mapleader = " "

keymap("n", " ", "<Nop>")
keymap("n", "<leader>w", "<Cmd>w<CR>")
keymap("n", "<leader>q", "<Cmd>q<CR>")
keymap("n", "<leader>x", "<Cmd>x<CR>")
keymap("n", "<leader>n", "<Cmd>set number! relativenumber!<CR>")

-- Copy and paste using the system clipboard
keymap("v", "<leader>y", '"+y')
keymap("n", "<leader>p", '"+p')

-- File type specific settings
vim.api.nvim_create_autocmd("FileType", {
  pattern = "python",
  callback = function()
    vim.opt_local.expandtab = true
    vim.opt_local.shiftwidth = 4
    vim.opt_local.tabstop = 4
  end,
})
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "javascript", "html", "css" },
  callback = function()
    vim.opt_local.expandtab = true
    vim.opt_local.shiftwidth = 2
    vim.opt_local.tabstop = 2
  end,
})

-- Status line
vim.opt.statusline = "%f [%{&filetype}] %y [%l/%L] [%p%%] [%{strftime('%H:%M')}]"

-- Buffers
keymap("n", "<leader>bk", "<Cmd>bd<CR>")
keymap("n", "<leader>bn", "<Cmd>enew<CR>")
keymap("n", "<leader>fs", "<Cmd>w<CR>")
keymap("n", "<leader>ff", "<Cmd>Vex 30<CR>")
keymap("n", "<leader><Esc>", "<Cmd>nohl<CR>")

local function copy_filename_only()
  vscode.call("copyFilePath")
  local filename = vim.fn.fnamemodify(vim.fn.getreg("+"), ":t")
  vim.fn.setreg("+", filename)
  vim.fn.setreg('"', filename)
end


-- Buffer commands
keymap("n", "<leader>bk", function() vscode.action("workbench.action.closeActiveEditor") end)
keymap("n", "<leader>bK", function() vscode.action("workbench.action.closeOtherEditors") end)

-- Splits
keymap("n", "<leader>wh", function()
    vscode.action("workbench.action.focusLeftGroup")
end, { desc = "Focus left split" })

keymap("n", "<leader>wj", function()
    vscode.action("workbench.action.focusBelowGroup")
end, { desc = "Focus split below" })

keymap("n", "<leader>wk", function()
    vscode.action("workbench.action.focusAboveGroup")
end, { desc = "Focus split above" })

keymap("n", "<leader>wl", function()
    vscode.action("workbench.action.focusRightGroup")
end, { desc = "Focus right split" })

keymap("n", "<leader>w=", function()
    vscode.action("workbench.action.evenEditorWidths")
end, { desc = "Equalize split sizes" })

keymap("n", "<leader>wv", function()
    vscode.call("workbench.action.splitEditorRight")
    vscode.action("workbench.action.evenEditorWidths")
end, { desc = "Split vertically" })

keymap("n", "<leader>ws", function()
    vscode.call("workbench.action.splitEditorDown")
    vscode.action("workbench.action.evenEditorWidths")
end, { desc = "Split horizontally" })

keymap("n", "<leader>w+", function()
    vscode.action("workbench.action.increaseViewWidth")
end, { desc = "Increase split width" })

keymap("n", "<leader>w-", function()
    vscode.action("workbench.action.decreaseViewWidth")
end, { desc = "Decrease split width" })

-- Refactor
keymap("n", "<leader>rr", function() vscode.action("editor.action.refactor") end)
keymap("n", "<leader>rn", function() vscode.action("editor.action.rename") end)

-- Toggle
keymap("n", "<leader>tz", function() vscode.action("workbench.action.toggleZenMode") end)

-- Git
keymap("n", "<leader>gp", function() vscode.action("git.pull") end)
keymap("n", "<leader>gbc", function() vscode.action("git.checkout") end)
keymap("n", "<leader>gbn", function() vscode.action("git.branch") end)

-- Code
keymap("n", "gr", function() vscode.action("editor.action.goToReferences") end)
keymap("n", "ge", function() vscode.action("editor.action.marker.next") end)
keymap("n", "gE", function() vscode.action("editor.action.marker.prev") end)
keymap("n", "gi", function() vscode.action("editor.action.goToImplementation") end)
keymap("n", "gd", function() vscode.action("editor.action.goToDeclaration") end)
keymap("n", "u", function() vscode.action("undo") end)
keymap("n", "<C-r>", function() vscode.action("redo") end)

-- Search
keymap("n", "<leader>sp", function() vscode.action("workbench.action.findInFiles") end)
keymap("n", "<leader>ff", function() vscode.action("workbench.files.action.focusFilesExplorer") end)
keymap("n", "<leader>o", function() vscode.action("workbench.action.quickOpen") end)
keymap("n", "<leader><leader>", function() vscode.action("workbench.action.quickOpen") end)

-- Misc
keymap("n", "<leader>pp", function() vscode.action("dotnet.openSolution") end)
keymap("n", "<leader>fs", function() vscode.action("saveAll") end)

-- Fold
keymap("n", "zc", function() vscode.action("editor.fold") end)
keymap("n", "zo", function() vscode.action("editor.unfold") end)

-- Copy
keymap("n", "<leader>cff", copy_filename_only)
keymap("n", "<leader>cfa", function() vscode.action("copyFilePath") end)
keymap("n", "<leader>cfr", function() vscode.action("copyRelativeFilePath") end)

-- In Diff view support focus left and right tab
local function focus_diff(command)
    vscode.eval_async([[
    const tab = vscode.window.tabGroups.activeTabGroup.activeTab;
    if (tab?.input instanceof vscode.TabInputTextDiff) {
        await vscode.commands.executeCommand(args);
    }
    ]], { args = command })
end
vim.keymap.set("n", "<leader>wh", function()
    focus_diff("workbench.action.focusFirstSideEditor")
end, { desc = "Focus diff left" })
vim.keymap.set("n", "<leader>wl", function()
    focus_diff("workbench.action.focusSecondSideEditor")
end, { desc = "Focus diff right" })


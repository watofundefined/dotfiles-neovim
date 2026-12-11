-- :WatScheme Day / :WatScheme Night switch to the Day or Night theme.
-- The last choice is saved under stdpath("state") and restored on the next start.
--
-- Each theme can override the bracket highlights in `parens` (highlight group -> attributes,
-- as for nvim_set_hl). Native matchparen.vim gives both brackets the `MatchParen` look, but the
-- bracket under the cursor sits under the terminal cursor block (`Cursor`), so the two can be
-- styled apart: a bright `Cursor` reads as "primary", a muted `MatchParen` doesn't compete with it.
-- Leave a group out to keep the theme's own colors.
local M = {}

local gold_cursor = { fg = "#262626", bg = "#ffd700" }

M.themes = {
  Day = {
    name = "rose-pine-dawn",
    parens = { Cursor = gold_cursor },
  },
  Night = {
    name = "tokyonight-storm",
    parens = { Cursor = gold_cursor, MatchParen = { fg = "#cccccc", bg = "#4a4a4a", bold = true } },
  },
}

local state_file = vim.fn.stdpath("state") .. "/watscheme"

local function saved_mode()
  local ok, lines = pcall(vim.fn.readfile, state_file)
  local mode = ok and lines[1] or nil
  return M.themes[mode] and mode or "Night"
end

local function apply(mode)
  local theme = M.themes[mode]
  vim.cmd.colorscheme(theme.name)
  for group, hl in pairs(theme.parens or {}) do
    vim.api.nvim_set_hl(0, group, hl)
  end
end

function M.setup()
  vim.api.nvim_create_user_command("WatScheme", function(cmd)
    local mode = cmd.args:sub(1, 1):upper() .. cmd.args:sub(2):lower()
    if not M.themes[mode] then
      vim.notify("WatScheme: expected Day or Night", vim.log.levels.ERROR)
      return
    end
    apply(mode)
    vim.fn.mkdir(vim.fn.fnamemodify(state_file, ":h"), "p")
    vim.fn.writefile({ mode }, state_file)
  end, { nargs = 1, complete = function() return { "Day", "Night" } end, desc = "Switch to the Day or Night theme" })

  -- Create the command first, so a theme that fails to load still leaves :WatScheme to switch away.
  local mode = saved_mode()
  local ok, err = pcall(apply, mode)
  if not ok then
    vim.notify("WatScheme: could not load the " .. mode .. " theme: " .. err, vim.log.levels.WARN)
  end
end

return M

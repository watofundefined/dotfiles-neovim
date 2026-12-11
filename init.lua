require("config.lazy")
require("options")
require("autocmds")
require("plugins")
require("lsp")
-- load plugins before keymaps
require("keymaps")

require("watscheme").setup() -- :WatScheme Day / Night
require("neoroam").setup({ notes_root = "Roam" })
require("httpyac").setup()

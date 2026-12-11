require("vim._core.ui2").enable({
  enable = true,
  -- msg = {
  --   target = "cmd",
  --   pager = { height = 0.5 },
  --   dialog = { height = 0.5 },
  --   cmd = { height = 0.5 },
  --   msg = { height = 0.5, timeout = 4500 },
  -- },
})

require("configs.options")
require("configs.keymaps")
require("configs.autocmd")

require("configs.lazy")

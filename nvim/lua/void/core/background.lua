-- Show a kitty background image only while this nvim window is focused.
-- Needs `allow_remote_control socket-only` + `listen_on` in kitty.conf.
-- The image belongs to the whole kitty OS window (all tabs), so we clear it
-- on focus loss and set it again on focus gain.
if not vim.env.KITTY_LISTEN_ON or vim.fn.executable("kitten") == 0 then
  return
end

local image = vim.fn.stdpath("config") .. "/bgd/01_background.jpg"

local function set_bg(path)
  vim.fn.jobstart({ "kitten", "@", "set-background-image", "--layout", "cscaled", path })
end

local function clear_bg()
  vim.fn.jobstart({ "kitten", "@", "set-background-image", "none" })
end

-- show right away (this file is required first in init.lua)
set_bg(image)

local group = vim.api.nvim_create_augroup("KittyBackground", { clear = true })

vim.api.nvim_create_autocmd({ "FocusGained", "VimResume" }, {
  group = group,
  callback = function() set_bg(image) end,
})

-- Clear only when focus moved to another kitty tab/split, not when leaving
-- kitty for another app (so screenshots etc. keep the image). If the kitty OS
-- window itself is still focused, we left for another tab/split.
-- cached: vim.env can't be read inside a fast (vim.system) callback
local wid = tonumber(vim.env.KITTY_WINDOW_ID)

local function left_for_other_kitty_window(ls_json)
  local ok, data = pcall(vim.json.decode, ls_json)
  if not ok or type(data) ~= "table" then
    return false
  end
  for _, os_win in ipairs(data) do
    for _, tab in ipairs(os_win.tabs or {}) do
      for _, win in ipairs(tab.windows or {}) do
        if win.id == wid then
          return os_win.is_focused == true
        end
      end
    end
  end
  return false
end

vim.api.nvim_create_autocmd("FocusLost", {
  group = group,
  callback = function()
    vim.system({ "kitten", "@", "ls" }, { text = true }, function(res)
      if res.code == 0 and left_for_other_kitty_window(res.stdout) then
        vim.schedule(clear_bg)
      end
    end)
  end,
})

-- synchronous on exit so it finishes before nvim goes away
vim.api.nvim_create_autocmd({ "VimLeave", "VimSuspend" }, {
  group = group,
  callback = function()
    vim.fn.system({ "kitten", "@", "set-background-image", "none" })
  end,
})

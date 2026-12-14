-- :OctoReview <number> <owner/repo>
-- Opens a PR in octo.nvim and goes straight into its review (starts a new
-- pending review, or resumes one that exists). Used by gh-dash's `R` keybinding.
-- `:Octo review` needs the PR buffer to be loaded, and octo loads it
-- asynchronously, so wait until the buffer has its PR data before starting.

---@type LazySpec
return {
  "pwntester/octo.nvim",
  init = function()
    vim.api.nvim_create_user_command("OctoReview", function(args)
      local number, repo = args.fargs[1], args.fargs[2]
      vim.cmd(("Octo %s %s"):format(number, repo))

      local timer = assert(vim.uv.new_timer())
      local deadline = vim.uv.now() + 20000
      timer:start(200, 200, vim.schedule_wrap(function()
        local buffer = require("octo.utils").get_current_buffer()
        if buffer and buffer:isPullRequest() and buffer.node then
          timer:close()
          vim.cmd "Octo review"
        elseif vim.uv.now() > deadline then
          timer:close()
          vim.notify("OctoReview: PR did not load in time; run :Octo review", vim.log.levels.WARN)
        end
      end))
    end, { nargs = "+", desc = "Open a PR in octo.nvim and start or resume its review" })
  end,
}

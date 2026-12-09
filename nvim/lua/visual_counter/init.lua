local M = {}

local function update()
	local mode = vim.fn.mode()
	if mode ~= "v" and mode ~= "V" and mode ~= "\22" then
		vim.w.visual_chars_text = ""
		return
	end

	local ok, lines = pcall(vim.fn.getregion, vim.fn.getpos("v"), vim.fn.getpos("."), { type = mode })
	if not ok or type(lines) ~= "table" then
		vim.w.visual_chars_text = ""
		return
	end

	local count = 0
	for _, line in ipairs(lines) do
		count = count + vim.fn.strchars(line, true)
	end

	vim.w.visual_chars_text = "Length: " .. tostring(count)
end

function M.setup()
	vim.api.nvim_create_autocmd({ "ModeChanged", "CursorMoved", "CursorMovedI" }, {
		group = vim.api.nvim_create_augroup("VisualCounter", { clear = true }),
		callback = update,
	})
end

return M

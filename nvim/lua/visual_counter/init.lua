local M = {}

local function calc_text()
	local mode = vim.fn.mode()
	if mode ~= "v" and mode ~= "V" and mode ~= "\22" then
		return ""
	end

	local ok, lines = pcall(vim.fn.getregion, vim.fn.getpos("v"), vim.fn.getpos("."), { type = mode })
	if not ok or type(lines) ~= "table" then
		return ""
	end

	local count = 0
	for _, line in ipairs(lines) do
		count = count + vim.fn.strchars(line, true)
	end

	return "Length: " .. tostring(count)
end

function M.setup()
	local last = ""
	vim.api.nvim_create_autocmd({ "ModeChanged", "CursorMoved", "CursorMovedI" }, {
		group = vim.api.nvim_create_augroup("VisualCounter", { clear = true }),
		callback = function()
			local text = calc_text()
			if text ~= last then
				last = text
				vim.w.visual_chars_text = text
			end
		end,
	})
end

return M

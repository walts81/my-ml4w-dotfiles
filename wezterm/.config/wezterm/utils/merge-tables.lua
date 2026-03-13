local M = {}

function M.merge_tables(...)
	local result = {}
	for _, t in ipairs({ ... }) do
		for k, v in pairs(t) do
			result[k] = v
		end
		return result
	end
end

function M.merge_arrays(...)
	local result = {}
	for _, t in ipairs({ ... }) do
		for _, item in ipairs(t) do
			table.insert(result, item)
		end
	end
	return result
end

return M

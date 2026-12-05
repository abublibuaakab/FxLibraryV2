local base = "https://raw.githubusercontent.com/abublibuaakab/FxLibraryV2/main/parts/"
local chunks = {}

for index = 1, 8 do
	chunks[index] = game:HttpGet(base .. "p" .. index .. ".lua")
end

return loadstring(table.concat(chunks, "\n"), "FxLibrary")()

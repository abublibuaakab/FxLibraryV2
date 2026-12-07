local base = "https://raw.githubusercontent.com/abublibuaakab/FxLibraryV2/main/parts/"
local names = {"p1", "p2", "p3", "p4", "p5", "p6", "p6x", "p6y", "p6w", "p6v", "p6z", "p7", "p8"}
local chunks = {}

for index, name in ipairs(names) do
	chunks[index] = game:HttpGet(base .. name .. ".lua")
end

return loadstring(table.concat(chunks, "\n"), "FxLibrary")()

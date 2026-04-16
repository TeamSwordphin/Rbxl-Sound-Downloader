--- Lua file to fetch the sound files
local MarketPlaceService = game:GetService("MarketplaceService")
local tbl = {}
local creatorName = "jwun"
local maximumRetries = 20

local function GetProductInfo(id, retries)
	local success, name = pcall(function()
		local asset = MarketPlaceService:GetProductInfo(tonumber(id))
		if asset then
			return asset.Creator.Name
		end
	end)

	if success then
		return name
	else
		if retries > maximumRetries then
			warn("Maximum retries exceeded for", id)
			return name
		else
			warn(
				string.format(
					"Error code returned %s for id %s. Retrying... (%s / %s)",
					name,
					id,
					retries,
					maximumRetries
				)
			)
			task.wait(1)
			return GetProductInfo(id, retries + 1)
		end
	end
end

for _, sound in ipairs(game.Selection:Get()[1]:GetDescendants()) do
	if sound:IsA("ModuleScript") then
		local module = require(sound)
		if module.SoundId then
			local id = string.gsub(module.SoundId, "rbxassetid://", "")

			if creatorName then
				local name = GetProductInfo(id, 0)
				if not name or name ~= creatorName then
					print(string.format("%s does not match required name of: %s", name, creatorName))
					continue
				end
			end

			table.insert(tbl, id)
			print(string.format("Inserted ID %s", id))
		end
	end
end

print(table.concat(tbl, ", "))

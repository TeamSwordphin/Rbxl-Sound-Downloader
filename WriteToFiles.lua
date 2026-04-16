local soundFolder = workspace
local soundFramework = game:GetService("Selection"):Get()[1]

function SerializeValue(data, depth)
	local ty = typeof(data)
	local indent = ("  "):rep(depth)

	local str
	if ty == "number" or ty == "boolean" or ty == "EnumItem" then
		str = tostring(data)
	elseif ty == "Color3" then
		str = string.format("Color3.new(%s)", tostring(data))
	elseif ty == "string" then
		str = string.format("%q", data)
	elseif ty == "table" and #data > 0 then
		-- array
		str = { "{" }

		for i = 1, #data do
			str[#str + 1] = string.format("%s  %s,", indent, SerializeValue(data[i], depth + 1))
		end

		str[#str + 1] = indent .. "}"
	elseif ty == "table" then
		-- dict
		str = { "{" }

		local ident = "^([%a_][%w_]*)$"
		local keys = {}
		for key, value in pairs(data) do
			keys[#keys + 1] = key
		end
		table.sort(keys)
		for i = 1, #keys do
			local key = keys[i]
			local value = data[key]
			local safeKey
			if typeof(key) == "string" and key:match(ident) then
				safeKey = key
			else
				safeKey = SerializeValue(key, depth + 1)
			end
			str[#str + 1] = string.format("%s  %s = %s,", indent, safeKey, SerializeValue(value, depth + 1))
		end

		str[#str + 1] = indent .. "}"
	else
		error("Unexpected type: " .. ty)
	end

	if typeof(str) == "table" then
		str = table.concat(str, "\n")
	end
	return str
end

function Serialize(data)
	return "return " .. SerializeValue(data, 0)
end

for _, soundScript in ipairs(soundFramework:GetDescendants()) do
	if not soundScript:IsA("ModuleScript") then
		continue
	end

	local module = require(soundScript)

	if module.SoundId then
		local moduleId = string.gsub(module.SoundId, "rbxassetid://", "") --- Cut the ID down to numbers only
		local soundFile = soundFolder:FindFirstChild(moduleId) --- Find the sound file with the same IDs

		--- If it exists, we need to write it to the new sound files
		if soundFile then
			module.SoundId = soundFile.SoundId
			soundScript.Source = Serialize(module)
			print(string.format("Wrote to %s (%s) with new id of %s", soundScript.Name, moduleId, soundFile.SoundId))
		end
	end
end

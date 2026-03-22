--------------------------------------------------
-- TOGGLE
--------------------------------------------------
if getgenv().ESP_AMMO then
	getgenv().ESP_AMMO = false

	local itemsFolder = workspace:FindFirstChild("Map")
	and workspace.Map:FindFirstChild("Util")
	and workspace.Map.Util:FindFirstChild("Items")

	if itemsFolder then
		for _, v in pairs(itemsFolder:GetDescendants()) do
			if v.Name == "ESP_AMMO" then
				v:Destroy()
			end
		end
	end

	return
end

getgenv().ESP_AMMO = true
--------------------------------------------------

repeat task.wait() until game:IsLoaded()

local itemsFolder = workspace:WaitForChild("Map")
	:WaitForChild("Util")
	:WaitForChild("Items")

--------------------------------------------------
-- REMOVE
--------------------------------------------------
local function removeESP(part)
	local esp = part:FindFirstChild("ESP_AMMO")
	if esp then
		esp:Destroy()
	end
end

--------------------------------------------------
-- CREATE
--------------------------------------------------
local function createESP(tool)

	if not getgenv().ESP_AMMO then return end
	
	-- 🔥 detectar cualquier Ammo
	if not string.find(tool.Name, "^Ammo") then return end

	local handle = tool:FindFirstChild("Handle")
	if not handle or not handle:IsA("BasePart") then return end

	if handle:FindFirstChild("ESP_AMMO") then return end

	local box = Instance.new("BoxHandleAdornment")
	box.Name = "ESP_AMMO"
	box.Adornee = handle
	box.AlwaysOnTop = true
	box.Size = handle.Size
	box.Color3 = Color3.fromRGB(170,175,175)
	box.Transparency = 0.3
	box.ZIndex = 10
	box.Parent = handle

	--------------------------------------------------
	-- 🔥 tamaño dinámico
	--------------------------------------------------
	handle:GetPropertyChangedSignal("Size"):Connect(function()
		if box and box.Parent then
			box.Size = handle.Size
		end
	end)

	--------------------------------------------------
	-- 🔥 auto eliminar si se mueve
	--------------------------------------------------
	tool.AncestryChanged:Connect(function()
		if not getgenv().ESP_AMMO then
			removeESP(handle)
			return
		end

		if tool.Parent ~= itemsFolder then
			removeESP(handle)
		end
	end)
end

--------------------------------------------------
-- UPDATE
--------------------------------------------------
local function update(tool)

	if not getgenv().ESP_AMMO then return end
	if not tool:IsA("Tool") then return end

	local handle = tool:FindFirstChild("Handle")
	if not handle then return end

	if tool.Parent == itemsFolder then
		createESP(tool)
	else
		removeESP(handle)
	end
end

--------------------------------------------------
-- EXISTENTES
--------------------------------------------------
for _, tool in pairs(itemsFolder:GetChildren()) do
	update(tool)
end

--------------------------------------------------
-- NUEVOS
--------------------------------------------------
itemsFolder.ChildAdded:Connect(function(tool)
	task.wait(0.2)
	update(tool)
end)

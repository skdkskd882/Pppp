local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

local CheatSettings = {
	MasterToggle = true,
	PlatformMode = "PC",
	Fly = false,
	FlySpeed = 1000000000,
	NoClip = false,
	RageBot = false,
	AutoCombat = false,
	KillAura = false,
	SkinChange = false,
	AvatarChange = false,
	ESP = false,
	BulletSpeedModify = false,
	BulletSpeed = 5000,
	WalkSpeedModify = false,
	WalkSpeed = 16,
	DetectionRadius = 100000
}

local function getClosestEnemy()
	local closestTarget = nil
	local maxDistance = CheatSettings.DetectionRadius

	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LocalPlayer and player.Team ~= LocalPlayer.Team then
			if player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character:FindFirstChild("Humanoid") then
				if player.Character.Humanoid.Health > 0 then
					local distance = (LocalPlayer.Character.HumanoidRootPart.Position - player.Character.HumanoidRootPart.Position).Magnitude
					if distance < maxDistance then
						maxDistance = distance
						closestTarget = player.Character
					end
				end
			end
		end
	end
	return closestTarget
end

RunService.Stepped:Connect(function()
	if not CheatSettings.MasterToggle then return end
	if not LocalPlayer.Character then return end

	if CheatSettings.NoClip then
		for _, part in ipairs(LocalPlayer.Character:GetChildren()) do
			if part:IsA("BasePart") then
				part.CanCollide = false
			end
		end
	end
end)

RunService.RenderStepped:Connect(function()
	if not CheatSettings.MasterToggle then return end
	local character = LocalPlayer.Character
	if not character or not character:FindFirstChild("HumanoidRootPart") then return end
	local root = character.HumanoidRootPart
	local humanoid = character:FindFirstChildOfClass("Humanoid")

	if humanoid then
		if CheatSettings.WalkSpeedModify then
			humanoid.WalkSpeed = CheatSettings.WalkSpeed
		end
	end

	if CheatSettings.Fly then
		root.Velocity = Vector3.new(0, 0, 0)
		local moveDir = Vector3.new(0,0,0)
		
		if CheatSettings.PlatformMode == "PC" then
			moveDir = humanoid and humanoid.MoveDirection or Vector3.new(0,0,0)
		elseif CheatSettings.PlatformMode == "Mobile" then
			local camera = workspace.CurrentCamera
			if camera and humanoid then
				local rawMove = humanoid.MoveDirection
				if rawMove.Magnitude > 0 then
					moveDir = rawMove
				else
					moveDir = camera.CFrame.LookVector
				end
			end
		end
		
		root.CFrame = root.CFrame + (moveDir * CheatSettings.FlySpeed * 0.1)
	end

	if CheatSettings.RageBot or CheatSettings.AutoCombat then
		local target = getClosestEnemy()
		if target and target:FindFirstChild("HumanoidRootPart") then
			if CheatSettings.PlatformMode == "PC" then
				root.CFrame = CFrame.new(root.Position, target.HumanoidRootPart.Position)
			elseif CheatSettings.PlatformMode == "Mobile" then
				local targetPos = target.HumanoidRootPart.Position
				root.CFrame = CFrame.new(root.Position, Vector3.new(targetPos.X, root.Position.Y, targetPos.Z))
			end
		end
	end

	if CheatSettings.KillAura then
		local target = getClosestEnemy()
		if target and target:FindFirstChild("Humanoid") then
			local distance = (root.Position - target.HumanoidRootPart.Position).Magnitude
			if distance < 20 then
				target.Humanoid:TakeDamage(100)
			end
		end
	end

	if CheatSettings.ESP then
		for _, player in ipairs(Players:GetPlayers()) do
			if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
				if not player.Character:FindFirstChild("ESPHighlight") then
					local highlight = Instance.new("Highlight")
					highlight.Name = "ESPHighlight"
					highlight.FillColor = Color3.fromRGB(255, 0, 0)
					highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
					highlight.Parent = player.Character
				end
			end
		end
	else
		for _, player in ipairs(Players:GetPlayers()) do
			if player.Character and player.Character:FindFirstChild("ESPHighlight") then
				player.Character.ESPHighlight:Destroy()
			end
		end
	end

	if CheatSettings.SkinChange or CheatSettings.AvatarChange then
		for _, part in ipairs(character:GetChildren()) do
			if part:IsA("CharacterMesh") or part:IsA("Shirt") or part:IsA("Pants") or part:IsA("Accessory") then
				part:Destroy()
			end
		end
		CheatSettings.SkinChange = false
		CheatSettings.AvatarChange = false
	end
end)

local function teleportToVoid()
	if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
		LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(0, -500, 0)
	end
end

local function modifyToolProjectiles(tool)
	if not CheatSettings.MasterToggle or not CheatSettings.BulletSpeedModify then return end
	if tool:IsA("Tool") then
		tool.DescendantAdded:Connect(function(descendant)
			if descendant:IsA("BasePart") or descendant:IsA("RocketPropulsion") or descendant:IsA("LinearVelocity") then
				if descendant:IsA("BasePart") then
					descendant.Velocity = descendant.Velocity.Unit * CheatSettings.BulletSpeed
				end
			end
		end)
	end
end

LocalPlayer.CharacterRemoving:Connect(function()
	if CheatSettings.ESP then
		for _, player in ipairs(Players:GetPlayers()) do
			if player.Character and player.Character:FindFirstChild("ESPHighlight") then
				player.Character.ESPHighlight:Destroy()
			end
		end
	end
end)

LocalPlayer.CharacterAdded:Connect(function(char)
	char.ChildAdded:Connect(modifyToolProjectiles)
end)

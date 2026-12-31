-- StarterPlayer > StarterPlayerScripts > LockOnFive (LocalScript)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local FREEZE_SECONDS = 2.5
local FLY_SPEED = 70 -- upward studs/s, untuned
local TP_DISTANCE = 25 -- bigger one-frame moves count as teleports, untuned

local player = Players.LocalPlayer
local currentRoot, lastPosition, groundCFrame, frozenCFrame
local frozenUntil = 0
local wasAnchored = false

print("Freeze: running")

RunService.PostSimulation:Connect(function(dt)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid or humanoid.Health <= 0 then
		return
	end

	if root ~= currentRoot then
		currentRoot, lastPosition, groundCFrame, frozenCFrame = root, root.Position, nil, nil
	end

	local moved = root.Position - lastPosition
	lastPosition = root.Position
	local teleported = moved.Magnitude > TP_DISTANCE

	if not frozenCFrame then
		if teleported then
			groundCFrame = nil
		elseif root.AssemblyLinearVelocity.Y > FLY_SPEED or moved.Y / math.max(dt, 1 / 240) > FLY_SPEED then
			local nearGround = groundCFrame and (root.Position - groundCFrame.Position).Magnitude <= TP_DISTANCE
			frozenCFrame = if nearGround then groundCFrame else root.CFrame
			frozenUntil = os.clock() + FREEZE_SECONDS
			wasAnchored = root.Anchored
			print("Freeze: caught you flying")
		elseif humanoid.FloorMaterial ~= Enum.Material.Air then
			groundCFrame = root.CFrame
		end
	end

	if not frozenCFrame then
		return
	end

	if teleported then
		frozenCFrame = root.CFrame
	end
	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero
	root.CFrame = frozenCFrame
	lastPosition = frozenCFrame.Position

	if os.clock() < frozenUntil then
		root.Anchored = true
	else
		root.Anchored = wasAnchored
		frozenCFrame = nil
	end
end)

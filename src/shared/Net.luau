--!nonstrict
-- One gateway for everything that crosses the network.
--   Net.Action  client -> server request, answered with (ok, result)
--   Net.Shot    client -> server, a shot
--   Net.Event   server -> client, named messages
--   Net.Fx      server -> client, unreliable cosmetic messages (other players' tracers)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Net = {}
local folder
if RunService:IsServer() then
	folder = ReplicatedStorage:FindFirstChild("Remotes")
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "Remotes"
		for name, class in pairs({ Action = "RemoteFunction", Shot = "RemoteEvent", Event = "RemoteEvent", Fx = "UnreliableRemoteEvent" }) do
			local remote = Instance.new(class)
			remote.Name = name
			remote.Parent = folder
		end
		folder.Parent = ReplicatedStorage
	end
else
	folder = ReplicatedStorage:WaitForChild("Remotes")
end
Net.Action = folder:WaitForChild("Action") :: RemoteFunction
Net.Shot = folder:WaitForChild("Shot") :: RemoteEvent
Net.Event = folder:WaitForChild("Event") :: RemoteEvent
Net.Fx = folder:WaitForChild("Fx") :: UnreliableRemoteEvent

return Net

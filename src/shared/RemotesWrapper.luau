local RemotesWrapper = {}

RemotesWrapper.__index = RemotesWrapper

-- | Services |

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

-- | Requires |

print("Fiz um monte de mudança, teste.com")
print("outra mudança de teste")

local Packet = require(ReplicatedStorage.Packages.Packet)
local PacketsInfo = require(ReplicatedStorage.Shared.PacketsInfo)

-- | Main Variables |

local RunType: string = RunService:IsServer() and "Server" or "Client"
local Objects = {}

-- | Types |

export type RemoteWrapper = { -- PacketInfo
	-- | Properties |

	Name: string,
	Packets: {},

	-- | Functions |

	Get: (RemoteWrapper, WrapperName: string) -> RemoteWrapper,
	Fire: (RemoteWrapper, RemoteName: string, ...any) -> (),
	FireClient: (RemoteWrapper, Player: Player, RemoteName: string, ...any) -> (),
	FireClientsInRadius: (RemoteWrapper, Player: Player, RemoteName: string, ...any) -> (),
}

-- | Server & Client Initialization |

function RemotesWrapper:Init(Main)
	warn(`{RunType} Initialized.`)

	-- | Packets |

	for PacketName: string, PacketInfo in pairs(PacketsInfo) do
		local newWrapper = RemotesWrapper.new(PacketName)

		for RemoteName: string, Remote in PacketInfo do
			local RemoteType: "Function" | "Event" = Remote.Type

			local Namespace = `{newWrapper.Name}/{RemoteName}`

			local RemoteData = Remote.Data
			local RemoteResponse = Remote.Response

			local newPacket = Packet(Namespace, table.unpack(RemoteData))

			newWrapper.Packets[Namespace] = newPacket

			-- | Remote Functions |

			if RemoteType == "Function" then
				newPacket:Response(table.unpack(RemoteResponse))

				assert(RunType ~= RemoteData.FiredBy, `Replicated error.`)
				--if RunType == RemoteData.FiredBy then continue end
				print(RunType, "Connecting Function and returning:", RemoteResponse)

				local ConnectionType = `On{RunType}Invoke`

				local RemoteRequire = require(script.PacketsInfo[PacketName][RemoteName])

				newPacket[ConnectionType] = function(...)
					return RemoteRequire(Main, ...)
				end

				continue
			end

			-- | Remote Events |
			assert(RunType ~= RemoteData.FiredBy, `Replicated error.`)
			--if RunType == RemoteData.FiredBy then continue end

			local ConnectionType = `On{RunType}Event`

			newPacket[ConnectionType]:Connect(function(...)
				local RemoteRequire = require(script.PacketsInfo[PacketName][RemoteName])

				RemoteRequire(Main, ...)
			end)

			print(`{RunType}: {Namespace}`)
			print(`{RunType} Objects`, Objects)
		end
	end
end

-- | Constructor |

-- O plano é criar varios packets para cada module de remotes do repstrg

function RemotesWrapper.new(PacketName: string)
	if Objects[PacketName] then
		warn(`Object already exists, returning {PacketName}.`)
		return Objects[PacketName]
	end

	local self = setmetatable({}, RemotesWrapper)
	self.Name = PacketName
	self.Packets = {}

	Objects[PacketName] = self

	print(Objects)

	return self
end

function RemotesWrapper:Get(WrapperName: string): RemoteWrapper
	assert(Objects[WrapperName], `The wrapper {WrapperName} doesn't exists.`)

	return Objects[WrapperName]
end

-- | Remote Functions |

function RemotesWrapper:Fire(RemoteName: string, ...)
	local Remote = self.Packets[`{self.Name}/{RemoteName}`]

	assert(Remote, `The remote {RemoteName} has not found.`)

	local Response = Remote:Fire(...)

	return Response
end

function RemotesWrapper:FireClient(Player: Player, RemoteName: string, ...)
	local Remote = self.Packets[`{self.Name}/{RemoteName}`]

	assert(Remote, `The remote {RemoteName} has not found.`)
	assert(RunType == "Server", "FireClinet can be only used on server.")

	local Response = Remote:FireClient(Player, ...)

	return Response
end

function RemotesWrapper:FireClientsInRadius(Player: Player, RemoteName: string, ...)
	local Remote = self.Packets[`{self.Name}/{RemoteName}`]

	assert(Remote, `The remote {RemoteName} has not found.`)
	assert(RunType == "Server", "FireClinet can be only used on server.")

	Remote:FireClient(Player, ...)
end

return RemotesWrapper

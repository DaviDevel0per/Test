-- | Services |

local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- | Requires |

local Packet = require(ReplicatedStorage.Packages.Packet)

-- | Remotes |

--[[
    S8         Minimum: -128             Maximum: 127
    S16        Minimum: -32768           Maximum: 32767
    S24        Minimum: -8388608         Maximum: 8388607
    S32        Minimum: -2147483648      Maximum: 2147483647

    U8         Minimum: 0                Maximum: 255
    U16        Minimum: 0                Maximum: 65535
    U24        Minimum: 0                Maximum: 16777215
    U32        Minimum: 0                Maximum: 4294967295

    F16        ±2048                     [65520]
    F24        ±262144                   [4294959104]
    F32        ±16777216                 [170141183460469231731687303715884105728]
    F64        ±9007199254740992         [huge]
]]

return {
	["CombatReplication"] = {
		["PunchRequest"] = {
			Type = "Event",
			FiredBy = "Client",
			Data = {},
		},

		["PunchAuthorized"] = {
			Type = "Event",
			FiredBy = "Server",
			Data = {
				Packet.NumberU8,
			},
		},

		["ClientGetHitted"] = {
			Type = "Event",
			FiredBy = "Server",
			Data = { Packet.Instance, { CurrentCombo = Packet.NumberU8 } },
		},

		["ClientHitSomeone"] = {
			Type = "Event",
			FiredBy = "Server",
			Data = { Packet.Instance },
		},

		["FunctionTest"] = {
			Type = "Function",
			FiredBy = "Client",
			Data = {
				Packet.String,
				Packet.String,
			},
			Response = {
				Packet.NumberU8,
			},
		},
	},

	["HitboxReplication"] = {
		["PunchHitbox"] = {
			Type = "Event",
			FiredBy = "Client",
			Data = {
				{ Packet.Instance },
			},
		},
	},
}

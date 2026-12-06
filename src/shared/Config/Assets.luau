--!strict
export type Layers = { rim: string?, body: string?, core: string?, glow: string? }
export type SfxEntry = { id: string, volume: number, cooldown: number, pitch: number? }

return {
	Audio = {
		Ambient = {
			-- Licensed Creator Store tracks from DistroKid.
			Ground = "rbxassetid://98578833790755", -- Ethereal Ambient Pads & Mellow Piano
			Upper = "rbxassetid://120171168442323", -- Ethereal Ambient Arpeggios & Soft Piano
			GroundVolume = 0.12,
			UpperVolume = 0.10,
			UpperFloorHeight = 130, -- In the gap between the ground and upper floors.
			ReducedVolumeScale = 0.5,
			FadeTime = 1.8,
		},
		Shake = {
			-- Spirit Whooshes Low End Airy Growls Fast Bys 7, Pro Sound Effects.
			SoundId = "rbxassetid://9125991236",
			MaxVolume = 0.12,
			Cooldown = 0.8,
		},
		-- Game sound effects. All are free licensed Creator Store clips from Pro Sound Effects
		-- (verified ProSoundEffects account). volume 0-1, cooldown = min seconds between plays.
		Sfx = {
			-- Electronic Tinkles Sharp Relay Falling Beeps 1
			pickup = { id = "rbxassetid://9125540237", volume = 0.14, cooldown = 0.06 },
			-- Magic Twirling Small High Pitch Spinning Chime 3
			rareShiny = { id = "rbxassetid://9125644661", volume = 0.45, cooldown = 0.2 },
			-- Magic Glows Soft Clusters Of Chiming Hits 1
			rareRadiant = { id = "rbxassetid://9116394545", volume = 0.6, cooldown = 0.2 },
			-- Magic Burst 5 (big beefy impact)
			rareMythic = { id = "rbxassetid://9116385087", volume = 0.8, cooldown = 0.2 },
			-- Candy Machine Coin Drops Insert Vending 7
			upgrade = { id = "rbxassetid://9113704271", volume = 0.3, cooldown = 0.08 },
			-- Magic Glow Short Pulsing Bursts 9
			treeBuy = { id = "rbxassetid://9116393976", volume = 0.45, cooldown = 0.1 },
			-- Computer Keyboard Beep 3
			rollTick = { id = "rbxassetid://9113880475", volume = 0.1, cooldown = 0.03 },
			-- Magic Glows Soft Clusters Of Chiming Hits 2
			rollReveal = { id = "rbxassetid://9116394876", volume = 0.45, cooldown = 0.15 },
			-- Rising Whoosh Hissing Build Up Ascending Swoosh 2
			rollBuild = { id = "rbxassetid://9125805579", volume = 0.7, cooldown = 0.5 },
			-- Magic Burst 1 (big beefy impact, glowing decay)
			rollBig = { id = "rbxassetid://9116384485", volume = 1, cooldown = 0.3 },
			-- Magic Glows Soft Clusters Of Chiming Hits 7 (6 s shimmer tail)
			rollBigTail = { id = "rbxassetid://9116395424", volume = 0.7, cooldown = 0.3 },
			-- Magic Glows Soft Clusters Of Chiming Hits 4
			runeRare = { id = "rbxassetid://9116395089", volume = 0.45, cooldown = 0.6 },
			-- Magical Exit Sparkling Pass Bys Clinking Chimes 6
			rebirth = { id = "rbxassetid://9125635426", volume = 0.75, cooldown = 0.5 },
			-- Magic Burst 3
			ascend = { id = "rbxassetid://9116384483", volume = 0.95, cooldown = 0.5 },
			-- Magic Glows Soft Clusters Of Chiming Hits 5
			ascendTail = { id = "rbxassetid://9116395085", volume = 0.6, cooldown = 0.5 },
			-- Magic Tone Falling Shimmer Flanged 3
			zone = { id = "rbxassetid://9116418035", volume = 0.7, cooldown = 0.5 },
			-- Computer Keyboard Beep 3 (played low and slow)
			deny = { id = "rbxassetid://9113880475", volume = 0.3, cooldown = 0.3, pitch = 0.55 },
			-- Magic Glows Soft Clusters Of Chiming Hits 3
			success = { id = "rbxassetid://9116394756", volume = 0.35, cooldown = 0.4 },
			-- Magic Zoom Up Sharp Tubular Whoosh Fast Hiss 8
			whoosh = { id = "rbxassetid://9125648149", volume = 0.4, cooldown = 0.3 },
		} :: { [string]: SfxEntry },
	},
	-- Use rbxassetid://<image ID> for each uploaded layer.
	Flipbooks = {
		wisp = { rim = nil, body = nil, core = nil, glow = nil } :: Layers,
		sparkle = { rim = nil, body = nil, core = nil, glow = nil } :: Layers,
		spiral = { rim = nil, body = nil, core = nil, glow = nil } :: Layers,
		orb = { rim = nil, body = nil, core = nil, glow = nil } :: Layers,
		shockwave = { rim = nil, body = nil, core = nil, glow = nil } :: Layers,
		crackle = { rim = nil, body = nil, core = nil, glow = nil } :: Layers,
		rune = { rim = nil, body = nil, core = nil, glow = nil } :: Layers,
		petal = { rim = nil, body = nil, core = nil, glow = nil } :: Layers,
		star = { rim = nil, body = nil, core = nil, glow = nil } :: Layers,
		smoke = { rim = nil, body = nil, core = nil, glow = nil } :: Layers,
	},
}

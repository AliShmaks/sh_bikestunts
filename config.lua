Config = {}

-- Speed settings
Config.KMH = true
Config.KMHspeed = 40
Config.MPHspeed = 20

-- Allowed motorcycle models
Config.Bikes = {
    'SANCHEZ',
    'HAKUCHOU2',
    'Bati'
}

-- Commands and keys
Config.Command = 'stunt'
Config.DefaultKey = 'J'

Config.CancelCommand = 'cancelstunt'
Config.CancelKey = 'X'

-- Security and synchronization
Config.Cooldown = 1500
Config.SyncDistance = 150.0

-- Animation settings
Config.AnimationDictionary = 'rcmextreme2atv'

Config.Animations = {
    'idle_a',
    'idle_b',
    'idle_c',
    'idle_d',
    'idle_e'
}

-- Loading and animation detection
Config.AnimLoadTimeout = 5000
Config.AnimStartTimeout = 1000
Config.AnimationCheckInterval = 100

Config = {}

Config.Permissions = {
  organizer = 'soccer.organizer',
  admin = 'soccer.admin'
}

Config.Defaults = {
  durationMinutes = 6,
  goalLimit = 5,
  goldenGoal = false,
  maxPlayers = 10,
  readyTimeoutSeconds = 30,
  kitLocked = true
}

Config.Ball = {
  model = `prop_beachball_02`,
  resetHeight = 30.0
}

Config.UI = {
  organizerCommand = 'soccer',
  playerJoinCommand = 'soccer_join',
  playerLeaveCommand = 'soccer_leave',
  playerHudKey = 'F7'
}

Config.Debug = false

Config.Stadiums = {
  {
    id = 'stadium_alpha',
    name = 'Alpha Arena',
    -- TODO: replace placeholder coordinates with your stadium positions
    center = vector3(0.0, 0.0, 72.0),
    ballSpawn = vector3(0.0, 0.0, 72.5),
    teamA = {
      spawns = {
        vector4(-10.0, -5.0, 72.0, 90.0),
        vector4(-12.0, 0.0, 72.0, 90.0)
      }
    },
    teamB = {
      spawns = {
        vector4(10.0, 5.0, 72.0, 270.0),
        vector4(12.0, 0.0, 72.0, 270.0)
      }
    },
    bench = {
      spawns = {
        vector4(0.0, -15.0, 72.0, 0.0)
      }
    },
    goalA = {
      center = vector3(-25.0, 0.0, 72.0),
      size = vector3(4.0, 8.0, 3.0),
      heading = 0.0
    },
    goalB = {
      center = vector3(25.0, 0.0, 72.0),
      size = vector3(4.0, 8.0, 3.0),
      heading = 180.0
    },
    fieldBoundary = {
      center = vector3(0.0, 0.0, 72.0),
      size = vector3(70.0, 45.0, 10.0),
      heading = 0.0
    }
  },
  {
    id = 'stadium_beta',
    name = 'Beta Grounds',
    center = vector3(2000.0, 3000.0, 45.0),
    ballSpawn = vector3(2000.0, 3000.0, 45.5),
    teamA = {
      spawns = {
        vector4(1985.0, 2990.0, 45.0, 90.0),
        vector4(1985.0, 3000.0, 45.0, 90.0)
      }
    },
    teamB = {
      spawns = {
        vector4(2015.0, 3010.0, 45.0, 270.0),
        vector4(2015.0, 3000.0, 45.0, 270.0)
      }
    },
    bench = {
      spawns = {
        vector4(2000.0, 2980.0, 45.0, 0.0)
      }
    },
    goalA = {
      center = vector3(1975.0, 3000.0, 45.0),
      size = vector3(4.0, 8.0, 3.0),
      heading = 0.0
    },
    goalB = {
      center = vector3(2025.0, 3000.0, 45.0),
      size = vector3(4.0, 8.0, 3.0),
      heading = 180.0
    },
    fieldBoundary = {
      center = vector3(2000.0, 3000.0, 45.0),
      size = vector3(70.0, 45.0, 10.0),
      heading = 0.0
    }
  }
}

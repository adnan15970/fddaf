# vRP Soccer Event

Production-ready FiveM soccer event resource built for **vRP** with modular Lua and advanced NUI for organizers and players.

## Features

- Organizer dashboard with match wizard, ready check, live controls, and timeline.
- Player NUI for readiness, role/kit selection, HUD, and post-match summary.
- Match isolation via routing buckets.
- Server-side validation for sensitive actions.
- Ball spawning/reset and goal/boundary detection.

## Installation

1. Copy `fivem-football` into your server resources folder.
2. Add permissions (vRP groups or ACE):
   - `soccer.organizer`
   - `soccer.admin`
3. Add `ensure fivem-football` to `server.cfg`.
4. Ensure vRP is running before this resource.

## Commands

- `/soccer` open Organizer UI (requires permission)
- `/soccer_join <id>` join a match by id
- `/soccer_leave` leave the current match
- `F7` toggle the player HUD

## Goal Detection & Zones

- Goal and boundary checks run on the client while the match is `RUNNING`.
- When the ball enters a goal box, the client notifies the server, and the server validates the match state and updates the score.
- When the ball leaves the field boundary, the ball is reset to the stadium ball spawn.

## Stadium Configuration

Edit `config.lua` to update stadium zones:

- `goalA` / `goalB` define box centers and sizes for scoring.
- `fieldBoundary` defines the playable area.
- `teamA.spawns`, `teamB.spawns`, and `bench.spawns` define spawn points.

### Add a Third Stadium

1. Duplicate a stadium entry in `Config.Stadiums`.
2. Update `id`, `name`, and all coordinates.
3. Restart the resource.

> TODO: Replace placeholder coordinates in `config.lua` with real stadium locations.

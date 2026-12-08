# SHARARAH Bike Stunts

A lightweight FiveM motorcycle stunt resource that lets players perform
random motorcycle stunts with animations synchronized to nearby players.

## Features

-   **J -- Perform Stunt:** Randomly selects and plays one configured
    stunt animation.
-   **X -- Cancel Stunt:** Stops the active stunt animation.
-   **Nearby Player Synchronization:** Nearby players can see stunt
    starts and cancellations.
-   **Motorcycle Whitelist:** Only motorcycles listed in the
    configuration can perform stunts.
-   **Minimum Speed Requirement:** Players must reach the configured
    speed before performing a stunt.
-   **Server-Side Validation:** Checks the requested animation, player
    health, driver seat, vehicle model, speed, and cooldown.
-   **Cooldown Protection:** Helps prevent repeated stunt requests.
-   **Animation Loading Management:** Loads and releases the animation
    dictionary.
-   **Routing Bucket Support:** Synchronizes players only within the
    same routing bucket.
-   **Distance-Based Synchronization:** Limits synchronization to
    players within the configured distance.

## Requirements

-   FiveM server
-   OneSync enabled
-   No framework dependency

## Installation

1.  Place the `sh_bikestunts` folder inside your server's `resources`
    directory.

2.  Make sure the resource includes:

    -   `fxmanifest.lua`
    -   `config.lua`
    -   `client.lua`
    -   `server.lua`

3.  Add this line to your `server.cfg`:

    ``` cfg
    ensure sh_bikestunts
    ```

4.  Restart the resource or server.

## Default Controls

  Key   Action
  ----- --------------------------
  J     Perform a random stunt
  X     Cancel the current stunt

Commands:

  Command          Action
  ---------------- --------------------------
  `/stunt`         Perform a random stunt
  `/cancelstunt`   Cancel the current stunt

## Configuration

All settings are managed through `config.lua`. You can add motorcycles
by editing `Config.Bikes`; you do not need to modify the client or
server scripts.

### Latest Default Configuration

``` lua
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
```

### Adding More Motorcycles

Add the vehicle's **spawn model name** to `Config.Bikes`.

Example:

``` lua
Config.Bikes = {
    'SANCHEZ',
    'HAKUCHOU2',
    'Bati',
    'BF400',
    'Manchez',
    'Enduro',
    'YourCustomBike'
}
```

Use the actual model name used by the vehicle resource, not its display
name. Custom motorcycles must already be installed on your server. The
example names are not a guarantee that those models are installed or
supported on your server.

### Speed Settings

-   `Config.KMH = true`: Use kilometers per hour.
-   `Config.KMH = false`: Use miles per hour.
-   `Config.KMHspeed = 40`: Minimum speed in KM/H.
-   `Config.MPHspeed = 20`: Minimum speed in MPH.

Only the threshold matching the selected unit is used.

### Commands and Keys

-   `Config.Command`: Command used to perform a stunt.
-   `Config.DefaultKey`: Default key mapped to the stunt command.
-   `Config.CancelCommand`: Command used to cancel a stunt.
-   `Config.CancelKey`: Default key mapped to the cancel command.

Players can change key mappings through FiveM's key-bind settings.

### Cooldown and Synchronization

-   `Config.Cooldown`: Minimum delay between accepted stunt requests, in
    milliseconds.
-   `Config.SyncDistance`: Maximum distance, in game units, for
    nearby-player synchronization.

### Animation Settings

-   `Config.AnimationDictionary`: Animation dictionary loaded by the
    resource.
-   `Config.Animations`: List of animation clip names. A random entry is
    selected for each stunt.

Only add animation names that exist in the configured animation
dictionary.

### Animation Loading and Detection

-   `Config.AnimLoadTimeout`: Maximum time to wait for the animation
    dictionary to load, in milliseconds.
-   `Config.AnimStartTimeout`: Maximum time to wait for the animation to
    register as playing, in milliseconds.
-   `Config.AnimationCheckInterval`: Interval between animation-state
    checks, in milliseconds.

## Server Validation

The server validates that:

-   The requested animation is in the configured animation list.
-   The player exists and is alive.
-   The player is driving the vehicle.
-   The vehicle model is in the configured motorcycle whitelist.
-   The vehicle meets the configured minimum speed.
-   The request respects the cooldown.

A basic request-spam check is also included.

## Notes

-   Only the driver can request a stunt.
-   The vehicle must be on the configured whitelist and meet the minimum
    speed.
-   Stunt synchronization is limited by `Config.SyncDistance` and
    routing bucket.
-   The resource uses animation flag `0` for the full-body stunt
    animations.
-   Vehicle steering, acceleration, braking, and unexpected speed
    changes should be tested in-game with your installed vehicles and
    other resources. This README does not claim those controls have been
    verified on every vehicle.

## Resource Information

-   **Resource:** SHARARAH Bike Stunts
-   **Author:** SHARARAH Scripts
-   **Version:** 1.0.0

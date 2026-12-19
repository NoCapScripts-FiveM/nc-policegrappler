# nc-policegrappler

🇬🇧 English | [🇪🇪 Eesti](README.et.md)

A police grappler for FiveM. A police driver fires a rope from the front or rear bumper of the cruiser, it hooks the nearest bumper of a vehicle in front of or behind them, and the target is slowly brought to a stop. Works on multiple frameworks through a built-in bridge.

## Features

- Fire from the **front** or **rear** bumper of the police vehicle
- Automatically picks the closest bumper (front or rear) of the target
- Target is slowed down gradually until it reaches a minimum speed
- Rope breaks automatically when the vehicles get too far apart
- Server-side checks (job, driver seat, distance)
- Multi-framework bridge: **nc-base, ESX, QBCore, Qbox, standalone (ACE)**
- Framework-native notifications or ox_lib notifications

## Requirements

- [ox_lib](https://github.com/overextended/ox_lib) (keybinds and notifications)
- One of: `nc-base`, `es_extended`, `qb-core`, `qbx_core`, or none (standalone with ACE permissions)

## Installation

1. Put the `nc-policegrappler` folder into your `resources` directory.
2. Add it to `server.cfg` **after** ox_lib and your framework:
   ```cfg
   ensure ox_lib
   ensure nc-base        # or es_extended / qb-core / qbx_core
   ensure nc-policegrappler
   ```
3. Adjust `config.lua` to your needs.

## Controls

Default keys are set in `Cfg.Keys` in `config.lua`. Players can rebind them in the FiveM keybind settings (Settings → Key Bindings → FiveM).

| Key | Action |
| --- | --- |
| `G` | Fire the front grappler |
| `H` | Fire the rear grappler |
| `X` | Release the rope |

You must be the **driver** of an emergency-class vehicle (class 18) and have access (see below).

## Configuration (`config.lua`)

### Bridge

| Option | Default | Description |
| --- | --- | --- |
| `Cfg.Framework` | `'auto'` | `'auto'`, `'nc'`, `'esx'`, `'qb'`, `'qbx'` or `'standalone'`. Auto detection order: nc-base, qbx_core, qb-core, es_extended, standalone |
| `Cfg.Notify` | `'framework'` | `'framework'` uses the framework's own notifications, `'ox'` uses ox_lib |
| `Cfg.AcePermission` | `'nc_grappler.use'` | ACE permission that grants access on any framework (the only way in standalone) |

### Keys

| Option | Default | Description |
| --- | --- | --- |
| `Cfg.Keys.front` | `'G'` | Fire the front grappler |
| `Cfg.Keys.rear` | `'H'` | Fire the rear grappler |
| `Cfg.Keys.release` | `'X'` | Release the rope |
| `Cfg.KeyMapper` | `'keyboard'` | Input mapper (`'keyboard'`, `'MOUSE_BUTTON'`, `'PAD_ANALOGBUTTON'`, ...) |

> FiveM stores keybinds per player. Changing the default in the config only affects players who have not bound the key yet. Existing players rebind in their own settings.

### Grappler

| Option | Default | Description |
| --- | --- | --- |
| `Cfg.Jobs` | `police`, `sheriff` | Jobs allowed to use the grappler |
| `Cfg.RequireEmergencyClass` | `true` | Only emergency-class vehicles (class 18) |
| `Cfg.MaxDistance` | `12.0` | Maximum reach of the rope |
| `Cfg.MinDot` | `0.80` | Aim cone (1.0 = perfectly straight) |
| `Cfg.BreakDistance` | `18.0` | Rope breaks beyond this distance |
| `Cfg.RopeSlack` | `1.5` | Extra rope length |
| `Cfg.Decel` | `6.0` | Speed lost per second by the target (m/s) |
| `Cfg.MinSpeed` | `2.0` | Minimum speed the target is slowed down to |

## Frameworks

| Framework | Job lookup | Notifications |
| --- | --- | --- |
| nc-base | `Core.GetPlayerFromId(src).job.name` | `NC.UI.ShowNotification` |
| ESX | `ESX.GetPlayerFromId(src).job.name` | `esx:showNotification` |
| QBCore | `QBCore.Functions.GetPlayer(src).PlayerData.job.name` | `QBCore:Notify` |
| Qbox | `exports.qbx_core:GetPlayer(src).PlayerData.job.name` | ox_lib |
| Standalone | ACE permission only | ox_lib |

### ACE example (standalone or extra admin access)

```cfg
add_ace group.admin nc_grappler.use allow
add_principal identifier.license:xxxxxxxx group.admin
```

### Adding another framework

Only two files need changes:

- `bridge/server.lua`: add a getter, a branch in `Bridge.GetJob`
- `bridge/client.lua`: add a branch in `Bridge.Notify`

## Structure

```
nc-policegrappler/
├── fxmanifest.lua
├── config.lua
├── bridge/
│   ├── client.lua     # notifications per framework
│   └── server.lua     # framework detection, job check, access
├── client/
│   └── client.lua     # targeting, keybinds, rope, slowdown
└── server/
    └── server.lua     # validation and syncing to all clients
```

## Events

| Event | Side | Description |
| --- | --- | --- |
| `nc_grappler:attach` | client → server | Request to attach (`policeNet`, `targetNet`, `policeSide`, `targetSide`) |
| `nc_grappler:release` | client → server | Release request (`policeNet`, optional `reason`; `'distance'` shows the "out of range" message) |
| `nc_grappler:sync` | server → all clients | Builds the rope locally on every client |
| `nc_grappler:unsync` | server → all clients | Removes the rope |
| `nc_grappler:notify` | server → client | Shows a notification through the bridge |

## Known limitations

- Ropes are created locally on each client. A player who streams in **after** the grapple was fired will not see the rope. A state bag on the police vehicle can be used to rebuild it on stream-in.
- Some custom vehicles have no `bumper_f` / `bumper_r` bone. The script then falls back to the model dimensions.
- The slowdown is applied by the client that owns the target vehicle.
- If the police driver disconnects while attached, the rope stays until the resource restarts.

## Troubleshooting

- **"Framework could not be loaded" in the server console:** start the framework before this resource, or set `Cfg.Framework` manually.
- **No access although the job is correct:** check that the job name matches `Cfg.Jobs` exactly (case-sensitive).
- **Notifications missing:** set `Cfg.Notify = 'ox'` to use ox_lib instead.



## ISSUES


- [LEAVE ISSUE](https://github.com/NoCapScripts-FiveM/nc-policegrappler/issues)

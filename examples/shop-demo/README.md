# Shop demo

A small shop built with the UI kit that shows the security split: the client asks, the server decides.

**Status:** not yet run in Studio. Coins are not saved (no DataStore).

## Place the files

| File | Where | Type |
|---|---|---|
| `skills/roblox-ui/assets/kit/*.luau` | `ReplicatedStorage.UIKit` (a Folder) | ModuleScript each |
| `ShopConfig.luau` | `ReplicatedStorage.Shared` (a Folder) | ModuleScript named `ShopConfig` |
| `ShopServer.server.luau` | `ServerScriptService` | Script |
| `ShopClient.client.luau` | `StarterPlayer.StarterPlayerScripts` | LocalScript |

## What to look at

- The client sends an item id and nothing else.
- The server checks type, rate, existence, ownership and balance with no yield between check and spend.
- Buttons show the shortfall ("Need 150") instead of failing silently.
- It uses the greybox theme. Replace it with your game's theme.

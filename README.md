# Geo Battle

An Android-first nation warfare strategy game built with Godot 4. The native app is the primary product; the old desktop-style browser prototype has been retired.

## Current direction

The game is being rebuilt around the core loop of nation warfare, with original code, visuals, balancing and presentation:

- Choose a nation and represent its flag in the World War arena.
- Online turn-based battles for up to six real players.
- Select enemy commanders and use rifle, sniper or artillery attacks.
- Shield and medkit support actions.
- Nation identity, military upgrades, commander progression and battle history.
- Nation diplomacy, global rankings and deeper progression are planned next.

## Native Android project

1. Install Godot 4.4 or later.
2. Clone this repository and import project.godot.
3. Run the main scene. The current UI is portrait-first and touch-oriented.
4. Android APK export presets and release signing still need to be configured.

## Online server

The multiplayer server uses Cloudflare Workers + Durable Objects. It supports private room codes, 2–6 connected players, host-started matches, server-validated turn ownership, attacks, shields, medkits and eliminations.

The native Android client now connects to the deployed Worker directly using Godot's WebSocketPeer. The browser dashboard has been removed from the project preview.

Worker endpoint: wss://geo-battle-multiplayer.lunarphantom101.workers.dev/room/ROOMCODE

## Honest current limitations

- The nation selector now includes 195 countries with generated national flags; six nations currently have distinct gameplay doctrines and the rest use the standard doctrine.
- Native online room connection and battle UI are implemented but still need testing on physical Android devices.
- Global accounts, persistent online profiles, diplomacy, ranked matchmaking, chat and worldwide leaderboards are not implemented yet.
- No signed release APK is published yet.

## Development

Game source, tests, CI and Android work remain in GitHub. Cloudflare is used only for real-time multiplayer. The browser Pages URL is now a project landing page, not the game itself.

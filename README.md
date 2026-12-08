# Geo Battle

An original nation-warfare strategy game built with **Godot 4**.

## Current build

Playable local prototype with two core modes:
- Dark military command interface and six selectable nations
- Hex-grid Territory Wars preview with adjacent neutral/rival tile capture and simulated rival expansion
- Stylized tactical world map
- Territory campaign screen with six strategic regions
- Capital ownership assigned to the selected nation
- Attack / capture flow for unclaimed regions
- Six-commander turn-based battle-royale practice match with selectable opponents, three weapon slots, ammunition, shields, medkits, elimination rewards and local AI
- Basic enemy counterattack AI, defend action, victory and defeat states
- Resource rewards when a territory is captured, with a nation-specific bonus for Brazil
- Six nation doctrines with combat and deployment bonuses
- Campaign missions with three territory-control milestones and one-time claimable supply rewards, saved locally
- Armory screen with three weapon-system and field-armour upgrade levels
- Permanent upgrades purchased with campaign resources and saved locally
- Local save for nation, battle record, resources and territory ownership
- GitHub Actions Godot headless import and launch validation

## Run

1. Install Godot 4.4 or later.
2. Clone this repository.
3. Import the folder containing `project.godot`.
4. Press **F6** to run the main scene, or **F5** to run the project.

## GitHub-only build

The project is designed to stay inside this GitHub repository and GitHub Pages. The browser version saves progress locally in the player's browser and includes local practice AI, weapon unlocks, commander progression, and territory capture. No external database account, API key, or paid service is required.

**Important platform limit:** GitHub Pages serves static files; it cannot run a persistent multiplayer game server or WebSocket matchmaking service. Therefore a GitHub-only deployment can provide the single-player/offline experience, but not real-time matches between different players. The project will not pretend that simulated bots are online users.

## Current limitations

Battle Royale combat is still local practice AI. Online room presence and hex tile claims use Supabase when configured, but this is not yet real-time player-vs-player combat. The Godot Android build is not yet connected to this browser backend. There are no global ranked seasons, anti-cheat service, alliances, ads, purchases, or signed Android release build yet.

## Roadmap

1. Playable foundation and combat
2. Territory ownership, conquest, resources and nation progression
3. Secure online multiplayer, accounts, matchmaking, private rooms, alliances and leaderboards
4. Achievements, replays, statistics, deeper diplomacy and balance
5. Ethical monetization and analytics
6. Android optimization, device testing and release builds

## License

Original project code is released under the MIT License. Third-party assets and services, if added later, will retain their own licenses and attributions.

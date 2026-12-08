# Battle of Nations

An original nation-warfare strategy game built with **Godot 4**.

## Current build

Phase 1 foundation prototype:
- Dark military command interface
- Nation selection (six fictionalized gameplay presets using real-world nation names and flags)
- Stylized tactical world map visualization
- Local commander profile save (selected nation, wins and losses)
- Turn-based local battle loop
- Three weapon classes with limited ammunition
- Basic enemy counterattack and win/loss tracking

## Run

1. Install Godot 4.4 or later.
2. Clone this repository.
3. Import the folder containing `project.godot`.
4. Press **F6** to run the main scene, or **F5** to run the project.

## Current limitations

This is an early local prototype. The world map is currently schematic and does not represent real country borders or live ownership. Territory ownership, online multiplayer, authentication, matchmaking, server-authoritative combat, ads, purchases, and Android export are not implemented yet. No online or monetization feature is claimed as functional.

A GitHub Actions workflow runs Godot headless import/parse and main-scene launch checks on pushes and pull requests.

## Roadmap

1. Playable foundation and combat
2. Territory ownership, conquest, resources, nation progression
3. Secure online multiplayer, accounts, matchmaking, private rooms, alliances and leaderboards
4. Missions, upgrades, achievements, replays, statistics and balance
5. Ethical monetization and analytics
6. Android optimization, device testing and release builds

## License

Original project code is released under the MIT License. Third-party assets and services, if added later, will retain their own licenses and attributions.

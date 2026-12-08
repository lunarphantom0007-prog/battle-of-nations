# Battle of Nations

An original nation-warfare strategy game built with **Godot 4**.

## Current build

Playable local campaign prototype:
- Dark military command interface and six selectable nations
- Stylized tactical world map
- Territory campaign screen with six strategic regions
- Capital ownership assigned to the selected nation
- Attack / capture flow for unclaimed regions
- Turn-based local combat with three weapon classes and ammunition limits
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

## Current limitations

This is still an early offline prototype. The map is schematic, not a geographically accurate political map. Combat is turn-based UI combat rather than real-time troop simulation. Territory ownership and upgrades are local to the device; there is no online synchronization, accounts, matchmaking, server-authoritative combat, alliances, ads, purchases, or Android export build yet.

## Roadmap

1. Playable foundation and combat
2. Territory ownership, conquest, resources and nation progression
3. Secure online multiplayer, accounts, matchmaking, private rooms, alliances and leaderboards
4. Achievements, replays, statistics, deeper diplomacy and balance
5. Ethical monetization and analytics
6. Android optimization, device testing and release builds

## License

Original project code is released under the MIT License. Third-party assets and services, if added later, will retain their own licenses and attributions.

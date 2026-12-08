# Geo Battle

An original nation-warfare strategy game built with **Godot 4**, with a browser preview hosted on GitHub Pages.

## Current build

- Six selectable nations and nation doctrines
- Six-commander local practice battle with AI opponents
- Weapon unlocks, ammunition, shields, medkits, commander XP and progression
- Hex-grid Territory Wars with local capture and simulated rival expansion
- Local campaign save and browser preview progress
- **Online Multiplayer (new):** private room codes, 2–6 real players, live WebSocket room state, server-authoritative turn order, attacks, shields, medkits and eliminations
- GitHub Actions workflows for Godot validation, Pages preview and multiplayer server deployment

## Run the game

1. Install Godot 4.4 or later.
2. Clone this repository.
3. Import the folder containing `project.godot`.
4. Press **F6** to run the main scene, or **F5** to run the project.

The browser preview is available through GitHub Pages:
https://lunarphantom0007-prog.github.io/battle-of-nations/

## Enable online multiplayer (free tier)

The game code, server code and deployment workflow are stored in this GitHub repository. GitHub Pages itself is static hosting, so the real-time room server runs on **Cloudflare Workers + SQLite-backed Durable Objects**. Cloudflare currently offers a free Workers plan and Durable Objects have included free-tier quotas; operations can stop working if free limits are exceeded. Check the official limits and pricing before public launch:
- https://developers.cloudflare.com/workers/platform/limits/
- https://developers.cloudflare.com/workers/platform/pricing/

One-time setup required:

1. Create a free Cloudflare account and open **Workers & Pages**.
2. In Cloudflare, create an API token with permission to deploy Workers and copy your Account ID.
3. In this GitHub repository, open **Settings → Secrets and variables → Actions**.
4. Add repository secrets named exactly:
   - `CLOUDFLARE_API_TOKEN`
   - `CLOUDFLARE_ACCOUNT_ID`
5. Push a change under `server/` (or manually run **Deploy multiplayer server** in the Actions tab).
6. After the workflow succeeds, Cloudflare will show a Worker URL similar to `https://geo-battle-multiplayer.<your-subdomain>.workers.dev`.
7. Open the GitHub Pages game, select **Online Multiplayer**, paste that Worker URL, save it, then create a room. Share the room code with friends.

No database SQL, Supabase project, API key in the browser, or paid subscription is required for the initial free-tier setup. Never put the Cloudflare API token in game code or commit it to the repository.

## Online multiplayer scope and limitations

- Private room codes; up to six real connected players per room.
- The server validates turn ownership, target, weapon ammunition and support actions.
- A room needs at least two real players before the host can start.
- This is an early prototype: no user accounts, persistent profiles, ranked matchmaking, anti-cheat, reconnect recovery, global leaderboards, chat moderation or cross-device save yet.
- The online browser mode is separate from the native Godot battle scene; Android integration and device testing are still pending.
- Free-tier quotas are not unlimited and can be exhausted; check Cloudflare usage before sharing widely.

## License

Original project code is released under the MIT License. Third-party assets and services, if added later, retain their own licenses and attributions.

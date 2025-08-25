# Roblox Dungeon Crawler

This repository hosts a party based dungeon crawler game built for Roblox. It is
designed around fast paced co‑op combat with an isometric camera and WASD
movement. The codebase uses the [Knit](https://github.com/Sleitnick/Knit)
framework and follows a Rojo workflow.

### Core Features

- Up to four players team up to clear procedurally staged dungeons.
- Choose from base classes like **Warrior**, **Ranger** or **Mage** and upgrade
  skills as you progress.
- Collect **vestiges** that grant bonuses and synergise with your play style.
- Evolve your class when certain abilities reach their maximum level.
- Projectile abilities leverage **FastCastRedux** for accurate bullet physics.
- User interfaces are constructed with **Roact**, a React-like library for Roblox.
- Animations are driven by **Flipper**, a lightweight physics-based animation library.
- Combat interactions use a flexible **CombatFramework** for dynamic hitboxes.
- Enemies navigate using **SimplePath** pathfinding.
- Networking utilities are provided through **RemotesAPI** for typed remote calls.

## Setup

1. Install [Rojo](https://rojo.space/) and NodeJS.
2. Clone this repository and open a terminal in the project root.
3. Run `rojo serve default.project.json` to sync the `src/` folder into Roblox Studio.
4. Press Play in Studio to test locally. The server scripts under
   `ServerScriptService/` and client controllers in
   `StarterPlayerScripts/` will load automatically through Knit.

## Usage

Play testing is done directly in Studio after syncing with Rojo. The `src/` folder mirrors the structure of the game place. Services and client controllers load automatically through Knit.

## Project Structure

- `src/` – Source tree synchronized to Roblox Studio.
  - `ServerScriptService/Services/` – Core server-side logic like `PartyService` and `DungeonService`.
  - `StarterPlayer/StarterPlayerScripts/` – Client controllers for camera, movement and UI.
  - `ReplicatedStorage/Modules/` – Shared modules such as ability data, vestige definitions and class stats.
  - `ReplicatedStorage/Roact/` – The bundled [Roact](https://github.com/Roblox/roact) library for building UIs.

## Contributing

Feel free to open issues or pull requests if you would like to help with development.

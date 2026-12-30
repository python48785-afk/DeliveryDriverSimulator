# Delivery Driver Simulator

A complete, offline-ready 3D low-poly Android delivery driving simulator built with **Godot 4.3+** and **GDScript**, targeting **landscape orientation** and **30–60 FPS** on mobile devices.

## Features Implemented

- **Main Menu**: Rotating 3D preview of your currently selected vehicle, player level & coin balance, and working navigation to Play, Garage, Upgrades, Missions, Profile, and Settings.
- **3D Low-Poly City**: Procedural road grid, intersections, sidewalks, lane markings, residential buildings, colored pickup canopies (restaurants, supermarkets, shopping center), traffic lights, streetlights, trees, and AI traffic vehicles.
- **Driving System**: `CharacterBody3D` arcade physics with keyboard (`WASD`/Arrows, `Space` handbrake, `C` camera, `Esc` pause) and mobile touch controls (`◄`, `►`, `GAS`, `BRAKE`, `R`/`D` reverse toggle), visual suspension pitch/roll, rotating/steering wheels, collision dampening, speedometer, and battery drain/recharge.
- **Delivery Loop & Navigation**: Order offers with ID, package type, pickup/drop-off names, distance, reward, and countdown timer; accept/reject modal; pulsing 3D pickup/drop-off beacons; 2D mini-map with route line and player arrow; on-time bonuses, XP, player levels, and customer ratings.
- **Garage & Upgrades**: 4 unlockable vehicles (City Hatch free, Compact Van, Cargo EV, Turbo Courier), 6 upgradeable stats (Motor Power, Battery Capacity, Braking, Steering, Tires, Delivery Storage), and paint color customization.
- **Missions & Economy**: Starting balance of 500 coins, Short/Medium/Long/Priority deliveries, and 6 progressive mission types tracked automatically.
- **Local Save System**: Automatic JSON persistence to `user://save_data.json` (level, money, XP, rating, owned vehicles, selected vehicle, upgrades, paints, mission progress, settings).
- **Localization**: English (`en`) active by default with Arabic (`ar`) string table built in (toggleable in Settings).

## Project Structure

- `scenes/` — `main_menu.tscn`, `game.tscn`, `garage.tscn`, `upgrades.tscn`, `missions.tscn`, `profile.tscn`, `settings.tscn`
- `scripts/` — `game_controller.gd`, `follow_camera.gd`, `ai_traffic_car.gd`
- `vehicles/` — `player_car.gd`, `player_car.tscn`, `vehicle_catalog.gd`
- `city/` — `city_builder.gd`, `city_data.gd`, `delivery_zone.gd`
- `ui/` — `main_menu.gd`, `hud.gd`, `minimap.gd`, `garage_ui.gd`, `upgrades_ui.gd`, `missions_ui.gd`, `profile_ui.gd`, `settings_ui.gd`
- `missions/` — `delivery_order.gd`, `mission_catalog.gd`
- `systems/` — `game_state.gd`, `save_manager.gd`, `delivery_manager.gd`, `localization.gd`
- `assets/` — `icon.svg`
- `audio/` — placeholder directory for engine/UI SFX and BGM
- `saves/` — placeholder directory (runtime saves use `user://save_data.json`)

## How to Run & Export for Android

1. Install **Godot 4.3+** (Standard edition).
2. Open Godot Project Manager, click **Import**, and select `project.godot` inside this folder.
3. Press **F5** to play on desktop (mouse emulates touch, keyboard `WASD` / Arrows / `C` / `Esc` also work).
4. To export an Android APK:
   - Install **Android Export Templates** (`Editor → Manage Export Templates`).
   - Configure **Android SDK** & **JDK 17** in `Editor → Editor Settings → Export → Android`.
   - Open `Project → Export`, select the preconfigured **Android** preset (`arm64-v8a`, landscape, immersive mode, offline), and click **Export Project** to build `build/DeliveryDriverSimulator.apk`.

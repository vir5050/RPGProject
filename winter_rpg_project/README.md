# Winter RPG Game

A winter-themed RPG game built with Godot 4.5.1.

## Features

- **Winter Theme**: Snow effects, winter weather, cold environment
- **RPG Elements**: Character progression, inventory system, quests
- **Dynamic Weather**: Changing weather conditions affecting gameplay
- **Quest System**: NPCs offering quests to the player
- **Inventory Management**: Collect and manage items

## Controls

- Arrow Keys/WASD: Move character
- E: Interact with NPCs

## Project Structure

- `scenes/`: Contains all scene files (.tscn)
- `scripts/`: Contains all GDScript files (.gd)
- `assets/`: Contains textures, sounds, and other assets
- `sprites/`: Contains sprite resources

## Scripts Overview

- `Player.gd`: Main player character controller with RPG mechanics
- `GameWorld.gd`: Main game world manager
- `WinterEffects.gd`: Handles snow and winter visual effects
- `WeatherSystem.gd`: Manages dynamic weather conditions
- `Inventory.gd`: Class definition for inventory system
- `QuestSystem.gd`: Implements quest functionality
- `WinterNPC.gd`: NPC with dialogue and quest-giving capabilities
- `UIScript.gd`: User interface management

## How to Run

1. Open the project in Godot 4.5.1+
2. Set the main scene to `res://scenes/Game.tscn`
3. Run the project

## Development Notes

This is a basic framework for a winter RPG. Additional features could include:
- Combat system
- More complex quest mechanics
- Save/load functionality
- More detailed graphics and animations
- Sound effects and music
- More sophisticated weather effects
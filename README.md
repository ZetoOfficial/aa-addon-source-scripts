# Game Scripts Repository

This repository contains Lua scripting files for the ArcheRage. The scripts provide comprehensive game mechanics, AI behavior, multiplayer functionality, and various gameplay systems.

## Overview

This is a collection of game scripts that handle:

- **Game Rules & Balancing**: Single-player and multiplayer game modes with damage calculations and death limits
- **AI System**: Advanced AI behaviors, combat classes, formations, and pathfinding
- **Entity Management**: Various game entities including actors, vehicles, weapons, and environmental objects
- **Network & Multiplayer**: Server configuration, entity scheduling, and multiplayer game rules
- **UI System**: User interface components and global UI management
- **Physics & Gameplay**: Physics interactions, save/load systems, and gameplay tweaks

## Repository Structure

### Core Scripts

- `main.lua` - Main initialization script that loads core systems
- `common.lua` - Common utility functions and global variables
- `balancing.lua` - Game balance settings including death limits for different levels
- `tweaks.lua` - Debug and development tweaks for game testing

### Key Directories

#### `/entities/`

Game entity definitions organized by type:

- `actor/` - Player and NPC character scripts
- `vehicles/` - Vehicle-related entities
- `ai/` - AI-specific entities
- `weapons/` - Weapon systems
- `environment/` - Environmental objects and triggers

#### `/gamerules/`

Game mode implementations:

- `singleplayer.lua` - Single-player game rules and mechanics
- `mmo.lua` - Multiplayer/MMO game rules

#### `/ai/`

Artificial Intelligence system:

- `aiconfig.lua` - AI configuration and combat classes
- `behaviors/` - AI behavior patterns
- `goalpipes/` - AI goal and decision-making systems
- `formations/` - AI group formations and tactics
- `characters/` - AI character-specific behaviors

#### `/network/`

Multiplayer and networking:

- `cvars.txt` - Console variables for network settings
- `scheduler.xml` - Entity scheduling for network optimization
- `statsconfig.xml` - Statistics and tracking configuration

#### `/utils/`

Utility scripts and helper functions

#### `/globalui/` and `/commonui/`

User interface components and global UI management

#### `/flownodes/`

Visual scripting nodes for game logic

## Game Features

### Combat System

- Detailed damage calculations for different body parts
- Armor and protection systems (helmet, kevlar)
- Player vs AI and AI vs AI damage balancing
- Multiple weapon and vehicle combat classes

### AI System

- Advanced AI with multiple combat classes (Infantry, Tank, Helicopter, etc.)
- Formation-based group tactics
- Pathfinding and navigation systems
- Behavior trees and goal-oriented decision making

### Multiplayer Support

- Dedicated server configuration
- Entity synchronization
- Network optimization and compression
- Statistics tracking

### Level Progression

- Death limit system for different game levels
- Save/load functionality
- Checkpoint and spawn point management

## Development Tools

### Debug Features

- AI debug visualization
- Physics helper display
- Time scale manipulation
- Entity path drawing
- Performance statistics tracking

### Tweaks System

- Real-time parameter adjustment
- Save/load tweak configurations
- Development-friendly debugging tools

## Technical Details

- **Language**: Lua
- **Engine**: Likely CryEngine or similar
- **Architecture**: Entity-Component-System (ECS) pattern
- **Networking**: Client-server architecture with entity synchronization

## Usage

This repository is designed for game developers working on:

- Game balance adjustments
- AI behavior modifications
- Multiplayer server configuration
- Debug and development tools
- Game mechanics implementation

## Contributing

When modifying scripts:

1. Test changes in both single-player and multiplayer modes
2. Verify AI behavior remains balanced
3. Check network performance impact
4. Update relevant documentation

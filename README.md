# 🎮 Dungeon Crawler Carl

> *A turn-based dungeon crawler inspired by Matt Dinniman's "Dungeon Crawler Carl" book series*

[![Godot Version](https://img.shields.io/badge/godot-4.x-blue.svg)](https://godotengine.org/)
[![License](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/platform-Windows%20%7C%20Linux%20%7C%20macOS-lightgrey.svg)](#)

Dive into the twisted cosmic horror of the dungeon system where Carl fights alone against impossible odds. Experience the isolation, dark humor, and human determination that makes the Dungeon Crawler Carl universe so compelling.

## 🌟 Features

- **Story-Driven Gameplay**: Experience Carl's solo journey through the cosmic horror
- **18 Unique Floors**: Each with distinct themes, enemies, and challenges
- **Advanced AI Commentary**: Six unique AI Overlord personalities with dynamic responses
- **Rich Narrative Systems**: Faction reputation, story progression, and character development
- **New Game Plus**: Extended replayability with carry-over progression
- **Multiple Difficulty Modes**: From Tourist to Apocalypse difficulty
- **Enhanced Audio System**: Dynamic music, voice lines, and atmospheric sounds
- **Modern UI/UX**: Responsive interface with multiple themes
- **Comprehensive Modding Support**: JSON-based data-driven design

## 🎯 Quick Start

### Prerequisites

**Godot 4.x Installation:**
- **Official download:** [godotengine.org/download](https://godotengine.org/download)
- **Snap:** `sudo snap install godot4 --classic`
- **Flatpak:** `flatpak install flathub org.godotengine.Godot`
- **Community PPA (Ubuntu/Debian):** `sudo add-apt-repository ppa:godot-engine/ppa && sudo apt install godot4`

### Running the Game

1. **Clone the repository**
   ```bash
   git clone https://github.com/username/Dungeon-Crawler-Carl.git
   cd Dungeon-Crawler-Carl
   ```

2. **Open in Godot**
   - Launch Godot 4.x
   - Click "Import" and select the project folder
   - Ensure Main scene is set to `scenes/Main.tscn`
   - Press ▶ (F5) to run

3. **Command Line (Optional)**
   ```bash
   godot --headless --path . 
   ```

## 🏗️ Project Structure

```
Dungeon-Crawler-Carl/
├── 📂 data/                    # Game content & configuration
│   ├── config.json            # Core game settings
│   ├── enemies.json           # Enemy definitions
│   ├── bosses.json            # Boss encounters
│   ├── items.json             # Weapons, armor & consumables
│   └── floors.json            # Floor layouts & progression
├── 📂 scripts/                # Core game logic
│   ├── Combat.gd              # Turn-based combat system
│   ├── Dungeon.gd             # Main game controller
│   ├── Player.gd              # Player movement & stats
│   └── [38+ other systems]    # See documentation for full list
├── 📂 scenes/                 # Godot scene files
│   ├── Main.tscn              # Entry point & main menu
│   ├── DungeonRoot.tscn       # Primary gameplay scene
│   └── ui/                    # User interface components
├── 📂 audio/                  # Sound effects & music
├── 📂 mods/                   # User modifications
└── 📂 docs/                   # Comprehensive documentation
```

## 📚 Documentation

### Quick References
- [**📖 Features Overview**](docs/FEATURES_OVERVIEW.md) - Complete feature overview
- [**🎮 Gameplay Guide**](docs/GAMEPLAY_GUIDE.md) - How to play and game mechanics *(Coming Soon)*
- [**🛠️ Development Setup**](docs/DEVELOPMENT_SETUP.md) - Setup for developers *(Coming Soon)*
- [**🎨 Interface Design**](docs/INTERFACE_DESIGN.md) - UI/UX enhancements and design

### Detailed Documentation
- [**🗺️ Development Roadmap**](docs/DEVELOPMENT_ROADMAP.md) - Development roadmap to v1.0
- [**📜 Story Systems**](docs/STORY_SYSTEMS.md) - Narrative features and lore
- [**🔧 Technical Architecture**](docs/TECHNICAL_ARCHITECTURE.md) - System integration and interactions
- [**🆕 Replayability Features**](docs/REPLAYABILITY_FEATURES.md) - New Game Plus and replay mechanics
- [**🧪 Quality Assurance**](docs/QUALITY_ASSURANCE.md) - Testing status and validation
- [**📄 Migration Guide**](docs/MIGRATION_GUIDE.md) - JSON format migration documentation

## 🎮 Core Gameplay

### Combat System
- **Turn-based battles** with tactical decision making
- **Special abilities** like freeze, double strike, lifesteal, poison, and burn
- **Equipment effects** that actually matter in combat
- **Boss encounters** with unique mechanics and rewards

### Progression Systems  
- **18 floors** of increasing difficulty and complexity
- **Character development** through leveling and equipment
- **Faction relationships** affecting story and rewards
- **AI Overlord interactions** with dynamic commentary

### Story Integration
- **Carl's journey** from confused survivor to transformed hero
- **Moral choices** with long-term consequences
- **Rich lore system** revealing the cosmic horror backdrop
- **Multiple endings** based on choices and faction relationships

## 🔧 Configuration

### Pixel Art Settings
- **Texture Filtering:** Nearest
- **Snap 2D transforms to pixel:** Enabled
- **Import settings:** Optimized for pixel-perfect rendering

### Performance Settings
- Automatic performance optimization
- Adaptive quality scaling
- Configurable FPS targets

## 🎨 Customization & Modding

The game features extensive modding support through JSON data files:

- **Override core settings** by placing files in `/mods/`
- **Add new enemies, items, and floors** through data definitions
- **Modify AI behavior** and combat balance
- **Custom themes and UI modifications**

See [Modding Guide](docs/MODDING_GUIDE.md) for detailed instructions.

## 🤝 Contributing

We welcome contributions! Please see our [Contributing Guidelines](CONTRIBUTING.md) for details.

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Run tests and validation
5. Submit a pull request

## 🐛 Issues & Support

- **Bug reports:** [GitHub Issues](https://github.com/username/Dungeon-Crawler-Carl/issues)
- **Feature requests:** [Discussions](https://github.com/username/Dungeon-Crawler-Carl/discussions)
- **Community:** [Discord Server](#) (Coming soon)

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- **Matt Dinniman** - Author of the Dungeon Crawler Carl book series that inspired this project
- **Godot Engine** - The amazing open-source game engine
- **Community Contributors** - Everyone who has helped make this project better

---

⭐ **Enjoying the game?** Star this repository and share it with fellow dungeon crawlers!

🎯 **Ready to dive in?** Check out the [Gameplay Guide](GAMEPLAY_GUIDE.md) to get started!

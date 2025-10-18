# Game Save Backup Script

A simple bash script to automatically backup your game save files to a Git repository with timestamped commits.

## Features

- 📦 **Batch Backup** - Backup multiple games at once using a JSON configuration file
- 🕐 **Automatic Timestamping** - Each backup is committed with a timestamp
- 🔄 **Git Integration** - Automatically commits and pushes to your remote repository
- ⚠️ **Error Handling** - Graceful handling of missing folders or errors
- 📋 **Progress Feedback** - Clear visual feedback for each game being backed up

## Prerequisites

- Git (with a configured remote repository)
- `jq` - Command-line JSON processor

### Installing jq

**Ubuntu/Debian:**
```bash
sudo apt-get install jq
```

**macOS:**
```bash
brew install jq
```

**Arch Linux:**
```bash
sudo pacman -S jq
```

## Setup

1. **Clone or download this repository**

2. **Create a `games.json` configuration file** in the same directory as the script:

```json
[
  { "name": "Witcher 3", "location": "/home/lucas/Games/Witcher 3/Saves/" },
  { "name": "Skyrim", "location": "/home/lucas/.steam/steam/steamapps/compatdata/72850/pfx/drive_c/users/steamuser/My Documents/My Games/Skyrim/Saves/" },
  { "name": "Minecraft", "location": "/home/lucas/.minecraft/saves/" }
]
```

3. **Make the script executable:**

```bash
chmod +x backup_saves.sh
```

4. **Initialize a Git repository** (if not already done):

```bash
git init
git remote add origin <your-repository-url>
```

## Usage

### Basic Usage

Run the script with the default `games.json` configuration:

```bash
./backup_saves.sh
```

### Custom Configuration File

Specify a different configuration file:

```bash
./backup_saves.sh my_custom_games.json
```

## Configuration Format

The JSON configuration file should contain an array of game objects with the following fields:

| Field | Type | Description |
|-------|------|-------------|
| `name` | string | The game name (used as folder name in `saves/`) |
| `location` | string | Full path to the game's save folder |

**Example:**
```json
[
  {
    "name": "Game Name",
    "location": "/full/path/to/save/folder/"
  }
]
```

## How It Works

1. Reads the game configurations from the JSON file
2. For each game:
   - Checks if the source folder exists
   - Creates a target directory in `saves/GAME_NAME/`
   - Copies all files from the source to the target
3. Stages all changes with `git add`
4. Creates a commit with message: `save files "YYYY-MM-DD HH:MM:SS"`
5. Pushes the commit to the remote repository

## Output Example

```
Reading games from 'games.json'...
Found 3 game(s) to backup

Processing: Witcher 3
  Source: /home/lucas/Games/Witcher 3/Saves/
  Target: saves/Witcher 3
  Copying files...
  ✓ Files copied successfully

Processing: Skyrim
  Source: /home/lucas/Games/Skyrim/Saves/
  Target: saves/Skyrim
  ⚠ Warning: Source folder does not exist, skipping...

Processing: Minecraft
  Source: /home/lucas/.minecraft/saves/
  Target: saves/Minecraft
  Copying files...
  ✓ Files copied successfully

Adding files to git...
Creating commit...
Pushing to remote...

✓ Backup completed successfully!
Timestamp: 2025-10-19 15:30:45
```

## Automation

You can automate backups using cron:

```bash
# Edit crontab
crontab -e

# Add a line to run every day at 2 AM
0 2 * * * cd /path/to/backup/script && ./backup_saves.sh
```

## Troubleshooting

### "jq is not installed"
Install jq using your package manager (see Prerequisites section).

### "Config file not found"
Make sure `games.json` exists in the same directory as the script, or provide the full path to your config file.

### "Source folder does not exist"
Verify the paths in your `games.json` are correct. The script will skip games with invalid paths.

### "Failed to push to remote"
- Ensure your Git remote is properly configured
- Check your internet connection
- Verify you have push permissions to the repository

## Directory Structure

```
.
├── backup_saves.sh      # The backup script
├── games.json           # Your game configuration
├── saves/               # Created automatically
│   ├── Witcher 3/      # Game save backups
│   ├── Minecraft/
│   └── ...
└── README.md           # This file
```

## License

This project is free to use and modify as needed.

## Contributing

Feel free to submit issues or pull requests if you have improvements or find bugs!
#!/bin/bash

# Configuration
CONFIG_FILE="${1:-games.json}"
SAVES_DIR="saves"

# Check if config file exists
if [ ! -f "$CONFIG_FILE" ]; then
    echo "Error: Config file '$CONFIG_FILE' not found"
    echo "Usage: $0 [config_file.json]"
    echo "Default config file: games.json"
    exit 1
fi

# Check if jq is installed
if ! command -v jq &> /dev/null; then
    echo "Error: jq is not installed. Please install it first:"
    echo "  Ubuntu/Debian: sudo apt-get install jq"
    echo "  macOS: brew install jq"
    exit 1
fi

# Generate timestamp
DATE_TIME=$(date +"%Y-%m-%d %H:%M:%S")

# Read games from JSON and process each one
echo "Reading games from '$CONFIG_FILE'..."
games_count=$(jq 'length' "$CONFIG_FILE")
echo "Found $games_count game(s) to backup"
echo ""

# Track if any changes were made
changes_made=false

# Process each game
jq -c '.[]' "$CONFIG_FILE" | while read -r game; do
    GAME_NAME=$(echo "$game" | jq -r '.name')
    SOURCE_FOLDER=$(echo "$game" | jq -r '.location')
    TARGET_DIR="$SAVES_DIR/$GAME_NAME"
    
    echo "Processing: $GAME_NAME"
    echo "  Source: $SOURCE_FOLDER"
    echo "  Target: $TARGET_DIR"
    
    # Check if source folder exists
    if [ ! -d "$SOURCE_FOLDER" ]; then
        echo "  ⚠ Warning: Source folder does not exist, skipping..."
        echo ""
        continue
    fi
    
    # Create target directory if it doesn't exist
    mkdir -p "$TARGET_DIR"
    
    # Copy files
    echo "  Copying files..."
    cp -r "$SOURCE_FOLDER/"* "$TARGET_DIR/" 2>/dev/null
    
    if [ $? -eq 0 ]; then
        echo "  ✓ Files copied successfully"
        changes_made=true
    else
        echo "  ⚠ Warning: Failed to copy files or folder is empty"
    fi
    
    echo ""
done

# Git operations
echo "Adding files to git..."
git add "$SAVES_DIR"

if [ $? -ne 0 ]; then
    echo "Error: Failed to add files to git"
    exit 1
fi

# Check if there are changes to commit
if git diff --cached --quiet; then
    echo "No changes to commit"
    exit 0
fi

echo "Creating commit..."
git commit -m "save files $DATE_TIME"

if [ $? -ne 0 ]; then
    echo "Error: Failed to create commit"
    exit 1
fi

echo "Pushing to remote..."
git push

if [ $? -ne 0 ]; then
    echo "Error: Failed to push to remote"
    exit 1
fi

echo ""
echo "✓ Backup completed successfully!"
echo "Timestamp: $DATE_TIME"
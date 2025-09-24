#!/usr/bin/env bash

REPO_DIR="./public_feed"
REPO_URL="https://github.com/openphish/public_feed"

FILE_PATH="feed.txt"
OUT_DIR="./data"

# make output directory
mkdir -p "$OUT_DIR"

# clone repository if it doesn't exist in specified directory
if [ ! -d "$REPO_DIR" ]; then
    git clone "$REPO_URL" "$REPO_DIR"
fi
cd "$REPO_DIR"

# loop through SHA of each commit
# use pipeline in case git log returns multiple space-separated words
git log --pretty=format:"%H" | while IFS= read -r sha; do
    # ci: strict ISO 8601-like format
    # ct: UNIX timestamp
    timestamp=$(git show -s --format=%ct "$sha")
    # save it one level above as we entered into the scraped repo
    out=".$OUT_DIR/${timestamp}.txt"
    
    # save file content at that commit
    if git show "${sha}:${FILE_PATH}" > "$out" 2>/dev/null; then
        echo "Saved $out ($(date -d @"$timestamp"))"
    else
        echo "Warning: $FILE_PATH not present at commit: $sha"
    fi

done
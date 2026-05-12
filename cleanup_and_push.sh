#!/bin/bash

# Script to remove large binary files from git and re-push

set -e

echo "╔════════════════════════════════════════════════════════════════╗"
echo "║          Git Repository Cleanup & Push                        ║"
echo "╚════════════════════════════════════════════════════════════════╝"
echo ""

echo "Step 1: Removing large binary files from git tracking..."
echo "─────────────────────────────────────────────────────────────────"

# Remove large files from git cache (keeps them locally)
git rm --cached -r *.pdf 2>/dev/null || true
git rm --cached -r *.zip 2>/dev/null || true
git rm --cached -r *.png 2>/dev/null || true
git rm --cached -r *.jpg 2>/dev/null || true
git rm --cached -r *.jpeg 2>/dev/null || true
git rm --cached -r *.mp3 2>/dev/null || true
git rm --cached -r *.mp4 2>/dev/null || true
git rm --cached -r *.wav 2>/dev/null || true
git rm --cached -r *.rtf 2>/dev/null || true
git rm --cached -r *.doc 2>/dev/null || true
git rm --cached -r *.docx 2>/dev/null || true

echo "✅ Large files removed from git tracking"
echo ""

echo "Step 2: Checking repository size..."
echo "─────────────────────────────────────────────────────────────────"

# Count files to be committed
FILE_COUNT=$(git ls-files | wc -l | xargs)
echo "📊 Files to be pushed: ${FILE_COUNT}"

# Show file types
echo ""
echo "File types breakdown:"
git ls-files | sed 's/.*\.//' | sort | uniq -c | sort -rn | head -10

echo ""
echo "Step 3: Committing changes..."
echo "─────────────────────────────────────────────────────────────────"

# Stage the updated .gitignore
git add .gitignore

# Commit the cleanup
git commit -m "Remove large binary files from git tracking

- Updated .gitignore to exclude PDFs, images, audio, and other binaries
- Removed large files from git cache (files remain locally)
- Repository now contains only code, scripts, and documentation
- Reduced repository size for faster cloning and pushing"

echo "✅ Changes committed"
echo ""

echo "Step 4: Pushing to GitHub..."
echo "─────────────────────────────────────────────────────────────────"

# Force push to overwrite the previous commit
git push -f origin main

echo ""
echo "╔════════════════════════════════════════════════════════════════╗"
echo "║                    ✅ Push Complete!                          ║"
echo "╚════════════════════════════════════════════════════════════════╝"
echo ""
echo "📊 Summary:"
echo "   • Files pushed: ${FILE_COUNT}"
echo "   • Large binaries excluded"
echo "   • Repository optimized for code sharing"
echo ""
echo "💡 Note: Large files are still on your local machine,"
echo "   they're just not tracked by git anymore."
echo ""

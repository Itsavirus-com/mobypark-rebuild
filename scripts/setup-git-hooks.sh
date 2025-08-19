#!/bin/bash

# Setup Git hooks for Mobypark development

set -e

echo "Setting up Git hooks..."

# Create .git/hooks directory if it doesn't exist
mkdir -p .git/hooks

# Copy pre-commit hook
cp scripts/git-hooks/pre-commit .git/hooks/pre-commit
chmod +x .git/hooks/pre-commit

echo "✅ Git hooks installed successfully!"
echo ""
echo "The following hooks are now active:"
echo "  - pre-commit: Runs code quality checks before commits"
echo ""
echo "To bypass hooks (not recommended), use:"
echo "  git commit --no-verify"
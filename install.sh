#!/usr/bin/env bash
set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

REPO_URL="https://github.com/t-code4change/claude-strapi-skills"
REPO_DIR="/tmp/claude-strapi-skills-install"
SKILL_DIR=".claude/skills"

echo ""
echo -e "${BOLD}${BLUE}╔══════════════════════════════════════════════════╗${NC}"
echo -e "${BOLD}${BLUE}║     Claude Strapi Skills Installer v1.0           ║${NC}"
echo -e "${BOLD}${BLUE}╚══════════════════════════════════════════════════╝${NC}"
echo ""

# Check for git
if ! command -v git &>/dev/null; then
  echo -e "${RED}✗ git is required but not installed.${NC}"
  exit 1
fi

# Check for package.json or src/index.ts (Strapi project)
if [ ! -f "package.json" ] && [ ! -f "src/index.ts" ]; then
  echo -e "${YELLOW}⚠ No package.json or src/index.ts found in current directory.${NC}"
  echo -e "${YELLOW}  Are you in a Strapi project? Continuing anyway...${NC}"
  echo ""
fi

echo -e "${CYAN}→ Cloning skill repository...${NC}"
rm -rf "$REPO_DIR"
git clone --depth 1 "$REPO_URL" "$REPO_DIR" --quiet
echo -e "${GREEN}✓ Repository cloned${NC}"

# Create .claude/skills if needed
mkdir -p "$SKILL_DIR"

echo ""
echo -e "${CYAN}→ Installing skills...${NC}"

SKILLS=("strapi-core")

for skill in "${SKILLS[@]}"; do
  if [ -d "$REPO_DIR/$skill" ]; then
    cp -r "$REPO_DIR/$skill" "$SKILL_DIR/"
    echo -e "${GREEN}  ✓ $skill${NC}"
  fi
done

# Cleanup
rm -rf "$REPO_DIR"

echo ""
echo -e "${BOLD}${GREEN}✅ Installation complete!${NC}"
echo ""
echo -e "${BOLD}Available skills:${NC}"
echo -e "  ${YELLOW}/strapi-core${NC} — Content types, relations, i18n, SEO, storage, Docker"
echo ""
echo -e "${BOLD}Usage in Claude Code:${NC}"
echo -e "  ${CYAN}/strapi-core create a Product collection type with SEO + i18n${NC}"
echo -e "  ${CYAN}/strapi-core setup R2 storage${NC}"
echo -e "  ${CYAN}/strapi-core create docker-compose with Traefik + PostgreSQL${NC}"
echo ""

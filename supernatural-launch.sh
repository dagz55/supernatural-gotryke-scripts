#!/bin/bash
# 🚀 SUPERNATURAL LAUNCH SCRIPT - THE BIG RED BUTTON!

set -e
set -u

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m'

clear
echo -e "${CYAN}"
cat << "EOF"
   _____ _    _ _____  ______ _____  _   _       _______ _    _ _____            _      
  / ____| |  | |  __ \|  ____|  __ \| \ | |   /\|__   __| |  | |  __ \     /\   | |     
 | (___ | |  | | |__) | |__  | |__) |  \| |  /  \  | |  | |  | | |__) |   /  \  | |     
  ███████  ██    ██ ██████  █████   ██████  ██ ██  ██ ███████    ██    ██    ██ ██████  ███████ ██      
       ██  ██    ██ ██      ██      ██   ██ ██  ██ ██ ██   ██    ██    ██    ██ ██   ██ ██   ██ ██      
  ██████    ██████  ██      ███████ ██   ██ ██   ████ ██   ██    ██     ██████  ██   ██ ██   ██ ███████ 

    🔥 FIREBASE + SMS MFA IN 7 HOURS! 🔥
EOF
echo -e "${NC}"

PROJECT_ROOT="$(pwd)"
START_TIME=$(date +%s)

echo -e "${GREEN}🚀 MISSION PARAMETERS:${NC}"
echo -e "   📁 Project Root: $PROJECT_ROOT"
echo -e "   ⏰ Start Time: $(date)"
echo -e "   🎯 Target: Complete in 7 hours"
echo ""

# Pre-flight checks
echo -e "${YELLOW}🔍 Running pre-flight checks...${NC}"
command -v tmux >/dev/null 2>&1 || { echo -e "${RED}❌ tmux required!${NC}" >&2; exit 1; }
command -v npm >/dev/null 2>&1 || { echo -e "${RED}❌ npm required!${NC}" >&2; exit 1; }
echo -e "${GREEN}✅ All dependencies satisfied!${NC}"

# Kill existing sessions
tmux kill-session -t supernatural 2>/dev/null || true

# Create supernatural tmux environment
echo -e "${BLUE}🏗️  Creating Supernatural Environment...${NC}"

tmux new-session -d -s supernatural -n "🧠-ORCHESTRATOR" -c "$PROJECT_ROOT"

agents=("👤-PASSENGER" "🚗-TRIDER" "📡-DISPATCHER" "🔥-FIREBASE" "🔐-AUTH" "💾-DATABASE" "⚡-INTEGRATION" "✅-TESTING" "🚀-DEPLOY")

for i in "${!agents[@]}"; do
    tmux new-window -t supernatural:$((i+1)) -n "${agents[$i]}" -c "$PROJECT_ROOT"
    echo -e "   ✅ Created: ${agents[$i]}"
done

# Setup shared memory
mkdir -p /tmp/supernatural-gotryke
echo "{}" > /tmp/supernatural-gotryke/shared-state.json
echo "$START_TIME" > /tmp/supernatural-gotryke/start_time.txt

# Launch orchestrator
tmux send-keys -t supernatural:0 "npm run orchestrator:supernatural" Enter

echo ""
echo -e "${GREEN}✅ SUPERNATURAL ENVIRONMENT READY!${NC}"
echo -e "${YELLOW}📺 Attach with: ${CYAN}tmux attach -t supernatural${NC}"
echo ""

# Auto-attach
if [[ $- == *i* ]]; then
    tmux attach -t supernatural
fi

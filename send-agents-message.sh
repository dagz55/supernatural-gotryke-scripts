#!/bin/bash

# >> SUPERNATURAL AGENTS BROADCAST MESSENGER
# Send messages to multiple specialized Claude agents across sessions
# Usage: send-agents-message.sh <message> [options]

set -e

# Colors for enhanced output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m'

# Agent configurations matching supernatural-restore-launch.sh
declare -A AGENT_SESSIONS=(
    ["supernatural"]="supernatural:0"
    ["firebase"]="supernatural:1"
    ["auth"]="supernatural:2"
    ["passenger"]="supernatural:3"
    ["trider"]="supernatural:4"
    ["dispatcher"]="supernatural:5"
    ["database"]="supernatural:6"
    ["integration"]="supernatural:7"
    ["testing"]="supernatural:8"
    ["deployment"]="supernatural:9"
)

declare -A DEV_SESSIONS=(
    ["kombai-dev"]="dev-kombai-project:0"
    ["main-dev"]="dev-testbed:0"
    ["src-dev"]="dev-src:0"
    ["orchestrator"]="orchestrator-mgmt:0"
)

declare -A AGENT_ROLES=(
    ["supernatural"]="*BRAIN*-SUPERNATURAL-HQ"
    ["firebase"]="*FIRE*-FIREBASE-SPECIALIST"
    ["auth"]="*LOCK*-AUTH-SECURITY-EXPERT"
    ["passenger"]="*USER*-PASSENGER-AGENT"
    ["trider"]="*CAR*-TRIDER-AGENT"
    ["dispatcher"]="*SAT*-DISPATCHER-AGENT"
    ["database"]="*DISK*-DATABASE-ARCHITECT"
    ["integration"]="*ZAP*-INTEGRATION-SPECIALIST"
    ["testing"]="[OK]-TESTING-COMMANDER"
    ["deployment"]=">>-DEPLOYMENT-GENERAL"
    ["kombai-dev"]="*CODE*-KOMBAI-DEVELOPER"
    ["main-dev"]="*TOOL*-MAIN-DEVELOPER"
    ["src-dev"]="*GEAR*-SRC-DEVELOPER"
    ["orchestrator"]="*LIST*-ORCHESTRATOR-PM"
)

# Priority agent groups for different message types
declare -A AGENT_GROUPS=(
    ["security"]="supernatural firebase auth"
    ["frontend"]="passenger trider kombai-dev"
    ["backend"]="database integration src-dev"
    ["ops"]="deployment testing main-dev orchestrator"
    ["all"]="supernatural firebase auth passenger trider dispatcher database integration testing deployment"
    ["dev"]="kombai-dev main-dev src-dev orchestrator"
    ["core"]="supernatural firebase auth passenger trider"
)

# Function to show usage
show_usage() {
    echo -e "${CYAN}>> SUPERNATURAL AGENTS BROADCAST MESSENGER${NC}"
    echo ""
    echo "Usage: $0 <message> [options]"
    echo ""
    echo "Options:"
    echo "  --group <group>      Send to predefined agent group"
    echo "  --agents <list>      Send to specific agents (comma-separated)"
    echo "  --exclude <list>     Exclude specific agents (comma-separated)"
    echo "  --urgent             Mark as urgent mission update"
    echo "  --priority           Send to priority agents only (supernatural, firebase, auth)"
    echo "  --dev-only           Send to development sessions only"
    echo "  --supernatural-only  Send to supernatural agents only"
    echo "  --dry-run            Show what would be sent without actually sending"
    echo "  --help               Show this help message"
    echo ""
    echo -e "${YELLOW}Available Groups:${NC}"
    for group in "${!AGENT_GROUPS[@]}"; do
        echo "  $group: ${AGENT_GROUPS[$group]}"
    done
    echo ""
    echo -e "${YELLOW}Available Agents:${NC}"
    echo "  Supernatural Agents:"
    for agent in "${!AGENT_SESSIONS[@]}"; do
        echo "    $agent (${AGENT_SESSIONS[$agent]}) - ${AGENT_ROLES[$agent]}"
    done
    echo "  Development Agents:"
    for agent in "${!DEV_SESSIONS[@]}"; do
        echo "    $agent (${DEV_SESSIONS[$agent]}) - ${AGENT_ROLES[$agent]}"
    done
    echo ""
    echo -e "${GREEN}Examples:${NC}"
    echo "  $0 'Begin Firebase MFA implementation phase 2'"
    echo "  $0 'Security vulnerability detected!' --urgent --group security"
    echo "  $0 'Review authentication flows' --agents firebase,auth,passenger"
    echo "  $0 'Deploy to staging environment' --group ops --urgent"
    echo "  $0 'Code review needed for passenger dashboard' --dev-only"
}

# Function to check if session/window exists
window_exists() {
    local session_window="$1"
    local session="${session_window%:*}"
    local window="${session_window#*:}"
    
    tmux has-session -t "$session" 2>/dev/null && \
    tmux list-windows -t "$session" 2>/dev/null | grep -q "^$window:"
}

# Function to send message to single agent using enhanced messenger
send_to_agent() {
    local agent="$1"
    local session_window="$2"
    local message="$3"
    local urgent="$4"
    local dry_run="$5"
    
    if [ "$dry_run" = "true" ]; then
        echo -e "${BLUE}[DRY-RUN]${NC} Would send to ${AGENT_ROLES[$agent]:-$agent} at $session_window"
        return 0
    fi
    
    if ! window_exists "$session_window"; then
        echo -e "${YELLOW}*WARN*  Skipping $agent - session $session_window not found${NC}"
        return 1
    fi
    
    # Use the enhanced send-claude-message.sh if available
    local messenger="/Users/robertsuarez/testbed/Tmux-Orchestrator/send-claude-message.sh"
    if [ -f "$messenger" ] && [ -x "$messenger" ]; then
        local urgent_flag=""
        if [ "$urgent" = "true" ]; then
            urgent_flag="--urgent"
        fi
        
        echo -e "${PURPLE}*SAT* Broadcasting to ${AGENT_ROLES[$agent]:-$agent}...${NC}"
        bash "$messenger" "$session_window" "$message" --role "$agent" $urgent_flag
    else
        # Fallback to direct tmux commands
        echo -e "${BLUE}*MAIL* Sending to ${AGENT_ROLES[$agent]:-$agent} at $session_window${NC}"
        
        local prefix=""
        if [ "$urgent" = "true" ]; then
            prefix="*ALERT* URGENT BROADCAST *ALERT*\n"
        else
            prefix="*LOUD* Mission Broadcast [$(date '+%H:%M:%S')]\n"
        fi
        
        tmux send-keys -t "$session_window" "${prefix}*TARGET* AGENT DIRECTIVE: $message"
        sleep 0.5
        tmux send-keys -t "$session_window" Enter
        
        echo -e "${GREEN}[OK] Delivered to ${AGENT_ROLES[$agent]:-$agent}${NC}"
    fi
}

# Parse arguments
if [ $# -eq 0 ]; then
    show_usage
    exit 1
fi

MESSAGE="$1"
shift

GROUP=""
AGENTS_LIST=""
EXCLUDE_LIST=""
URGENT="false"
PRIORITY="false"
DEV_ONLY="false"
SUPERNATURAL_ONLY="false"
DRY_RUN="false"

while [ $# -gt 0 ]; do
    case "$1" in
        --group)
            GROUP="$2"
            shift 2
            ;;
        --agents)
            AGENTS_LIST="$2"
            shift 2
            ;;
        --exclude)
            EXCLUDE_LIST="$2"
            shift 2
            ;;
        --urgent)
            URGENT="true"
            shift
            ;;
        --priority)
            PRIORITY="true"
            shift
            ;;
        --dev-only)
            DEV_ONLY="true"
            shift
            ;;
        --supernatural-only)
            SUPERNATURAL_ONLY="true"
            shift
            ;;
        --dry-run)
            DRY_RUN="true"
            shift
            ;;
        --help|-h)
            show_usage
            exit 0
            ;;
        *)
            echo -e "${RED}[X] Unknown option: $1${NC}"
            exit 1
            ;;
    esac
done

if [ -z "$MESSAGE" ]; then
    echo -e "${RED}[X] Error: No message provided${NC}"
    exit 1
fi

# Build target agent list
TARGET_AGENTS=()

if [ "$PRIORITY" = "true" ]; then
    TARGET_AGENTS=("supernatural" "firebase" "auth")
elif [ -n "$GROUP" ]; then
    if [[ -v AGENT_GROUPS["$GROUP"] ]]; then
        read -ra TARGET_AGENTS <<< "${AGENT_GROUPS[$GROUP]}"
    else
        echo -e "${RED}[X] Unknown group: $GROUP${NC}"
        exit 1
    fi
elif [ -n "$AGENTS_LIST" ]; then
    IFS=',' read -ra TARGET_AGENTS <<< "$AGENTS_LIST"
elif [ "$DEV_ONLY" = "true" ]; then
    TARGET_AGENTS=("${!DEV_SESSIONS[@]}")
elif [ "$SUPERNATURAL_ONLY" = "true" ]; then
    TARGET_AGENTS=("${!AGENT_SESSIONS[@]}")
else
    # Default: send to all agents
    TARGET_AGENTS=("${!AGENT_SESSIONS[@]}" "${!DEV_SESSIONS[@]}")
fi

# Remove excluded agents
if [ -n "$EXCLUDE_LIST" ]; then
    IFS=',' read -ra EXCLUDE_AGENTS <<< "$EXCLUDE_LIST"
    for exclude in "${EXCLUDE_AGENTS[@]}"; do
        TARGET_AGENTS=(${TARGET_AGENTS[@]/$exclude})
    done
fi

# Display broadcast information
echo -e "${CYAN}>> SUPERNATURAL AGENT BROADCAST INITIATED${NC}"
echo ""
echo -e "${YELLOW}*MAIL* Message:${NC} $MESSAGE"
echo -e "${YELLOW}*TARGET* Target Agents:${NC} ${TARGET_AGENTS[*]}"
if [ "$URGENT" = "true" ]; then
    echo -e "${RED}*ALERT* Priority: URGENT${NC}"
fi
if [ "$DRY_RUN" = "true" ]; then
    echo -e "${BLUE} Mode: DRY RUN${NC}"
fi
echo ""

# Create shared memory log
SUPERNATURAL_DIR="/tmp/supernatural-gotryke"
if [ -d "$SUPERNATURAL_DIR" ]; then
    echo "{\"timestamp\":\"$(date -Iseconds)\",\"type\":\"broadcast\",\"message\":\"$MESSAGE\",\"targets\":[\"${TARGET_AGENTS[*]}\"],\"urgent\":$URGENT}" >> "$SUPERNATURAL_DIR/broadcast-log.json"
fi

# Send to all target agents
SUCCESS_COUNT=0
FAILED_COUNT=0

for agent in "${TARGET_AGENTS[@]}"; do
    if [ -z "$agent" ]; then
        continue
    fi
    
    # Determine session window
    session_window=""
    if [[ -v AGENT_SESSIONS["$agent"] ]]; then
        session_window="${AGENT_SESSIONS[$agent]}"
    elif [[ -v DEV_SESSIONS["$agent"] ]]; then
        session_window="${DEV_SESSIONS[$agent]}"
    else
        echo -e "${RED}[X] Unknown agent: $agent${NC}"
        ((FAILED_COUNT++))
        continue
    fi
    
    if send_to_agent "$agent" "$session_window" "$MESSAGE" "$URGENT" "$DRY_RUN"; then
        ((SUCCESS_COUNT++))
    else
        ((FAILED_COUNT++))
    fi
    
    # Brief delay between broadcasts
    sleep 0.3
done

echo ""
echo -e "${GREEN}*CHART* BROADCAST COMPLETE${NC}"
echo -e "${GREEN}[OK] Successful deliveries: $SUCCESS_COUNT${NC}"
if [ $FAILED_COUNT -gt 0 ]; then
    echo -e "${YELLOW}*WARN*  Failed deliveries: $FAILED_COUNT${NC}"
fi

# Log broadcast summary
if [ -d "$SUPERNATURAL_DIR/logs" ]; then
    echo "[$(date -Iseconds)] BROADCAST SUCCESS: $SUCCESS_COUNT/$((SUCCESS_COUNT + FAILED_COUNT)) - MESSAGE: $MESSAGE" >> "$SUPERNATURAL_DIR/logs/broadcast-summary.log"
fi

if [ $FAILED_COUNT -eq 0 ] && [ $SUCCESS_COUNT -gt 0 ]; then
    echo -e "${PURPLE}*STAR* Mission broadcast successful! All agents notified.${NC}"
    exit 0
else
    echo -e "${YELLOW}*WARN*  Broadcast completed with some issues. Check agent availability.${NC}"
    exit 1
fi

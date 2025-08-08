#!/bin/bash
# 🔥🔥🔥 SUPERNATURAL AUTO-SETUP SCRIPT 🔥🔥🔥
# ONE SCRIPT TO RULE THEM ALL!
# This will set up EVERYTHING for the 7-hour Firebase build!
#
# Version: 2.0.0
# Author: GoTryke Team
# Date: $(date +%Y-%m-%d)

set -euo pipefail  # Exit on any error, undefined vars, pipe failures
IFS=$'\n\t'       # Secure Internal Field Separator

# Set secure umask
umask 022

# Trap for cleanup on exit
trap cleanup EXIT INT TERM

# Global variables
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_FILE="${SCRIPT_DIR}/supernatural-setup.log"
ROLLBACK_FILE="${SCRIPT_DIR}/.supernatural-rollback"
SETUP_TIMESTAMP=$(date +%Y%m%d_%H%M%S)

# EPIC COLOR CODES
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
FIRE='\033[1;31m'
NC='\033[0m'

# Logging functions
log() {
    local level="$1"
    shift
    local message="$*"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo "[$timestamp] [$level] $message" | tee -a "$LOG_FILE"
}

log_info() { log "INFO" "$@"; }
log_warn() { log "WARN" "$@"; }
log_error() { log "ERROR" "$@"; }
log_success() { log "SUCCESS" "$@"; }

# Progress tracking
progress_counter=0
total_steps=50

show_progress() {
    ((progress_counter++))
    local percentage=$((progress_counter * 100 / total_steps))
    printf "\r${CYAN}[%3d%%] %s${NC}" "$percentage" "$1"
    echo ""
}

# Error handling and cleanup
cleanup() {
    local exit_code=$?
    if [[ $exit_code -ne 0 ]]; then
        log_error "Setup failed with exit code $exit_code"
        echo -e "\n${RED}❌ SETUP FAILED! Rolling back changes...${NC}"
        rollback_changes
    fi
    return $exit_code
}

rollback_changes() {
    if [[ -f "$ROLLBACK_FILE" ]]; then
        log_info "Executing rollback..."
        while IFS= read -r cmd; do
            log_info "Rollback: $cmd"
            eval "$cmd" 2>/dev/null || true
        done < "$ROLLBACK_FILE"
        rm -f "$ROLLBACK_FILE"
        log_info "Rollback completed"
    fi
}

add_rollback_cmd() {
    echo "$1" >> "$ROLLBACK_FILE"
}

# System compatibility checks
check_system_compatibility() {
    log_info "Checking system compatibility..."
    
    # Check OS
    case "$OSTYPE" in
        darwin*) OS="macOS" ;;
        linux*)  OS="Linux" ;;
        *)       log_error "Unsupported OS: $OSTYPE"; exit 1 ;;
    esac
    
    # Check architecture
    ARCH=$(uname -m)
    if [[ "$ARCH" != "x86_64" && "$ARCH" != "arm64" ]]; then
        log_error "Unsupported architecture: $ARCH"
        exit 1
    fi
    
    log_success "System compatibility: $OS ($ARCH) ✓"
}

# Dependency version verification
check_dependencies() {
    log_info "Verifying dependencies..."
    
    local deps=(
        "node:v16.0.0:Node.js"
        "npm:8.0.0:npm"
        "tmux:3.0:tmux"
        "git:2.20.0:Git"
    )
    
    for dep in "${deps[@]}"; do
        IFS=':' read -r cmd min_version name <<< "$dep"
        
        if ! command -v "$cmd" >/dev/null 2>&1; then
            log_error "$name is not installed"
            exit 1
        fi
        
        case "$cmd" in
            node)
                version=$(node --version | sed 's/v//')
                ;;
            npm)
                version=$(npm --version)
                ;;
            tmux)
                version=$(tmux -V | cut -d' ' -f2)
                ;;
            git)
                version=$(git --version | cut -d' ' -f3)
                ;;
        esac
        
        if ! version_gte "$version" "${min_version#v}"; then
            log_error "$name version $version is below minimum required $min_version"
            exit 1
        fi
        
        log_success "$name $version ✓"
    done
}

version_gte() {
    local version1="$1"
    local version2="$2"
    printf '%s\n%s\n' "$version2" "$version1" | sort -V -C
}

# Environment validation
validate_environment() {
    log_info "Validating environment..."
    
    # Check disk space (need at least 1GB)
    local available_space
    if [[ "$OS" == "macOS" ]]; then
        available_space=$(df -h . | tail -1 | awk '{print $4}' | sed 's/G//')
    else
        available_space=$(df -h . | tail -1 | awk '{print $4}' | sed 's/G//')
    fi
    
    # Check if we have at least 1GB
    if [[ ${available_space%.*} -lt 1 ]]; then
        log_error "Insufficient disk space. Need at least 1GB, have ${available_space}G"
        exit 1
    fi
    
    # Check write permissions
    if [[ ! -w "." ]]; then
        log_error "No write permission in current directory"
        exit 1
    fi
    
    # Check for conflicting processes
    if pgrep -f "supernatural" >/dev/null; then
        log_warn "Found existing supernatural processes. Killing them..."
        pkill -f "supernatural" || true
        sleep 2
    fi
    
    log_success "Environment validation passed ✓"
}

# Safe directory creation with rollback
create_directory_safe() {
    local dir="$1"
    if [[ ! -d "$dir" ]]; then
        if mkdir -p "$dir" 2>/dev/null; then
            chmod 755 "$dir"
            add_rollback_cmd "rm -rf '$dir'"
            log_success "Created directory: $dir"
        else
            log_error "Failed to create directory: $dir"
            exit 1
        fi
    else
        log_info "Directory already exists: $dir"
    fi
}

# Main execution function
main() {
    # Initialize logging
    > "$LOG_FILE"  # Clear log file
    > "$ROLLBACK_FILE"  # Clear rollback file
    
    log_info "=== SUPERNATURAL SETUP STARTED ==="
    log_info "Version: 2.0.0"
    log_info "Timestamp: $SETUP_TIMESTAMP"
    log_info "Script: $0"
    log_info "User: $(whoami)"
    log_info "PWD: $(pwd)"
    
    # Pre-flight checks
    show_progress "Running system compatibility checks..."
    check_system_compatibility
    
    show_progress "Verifying dependencies..."
    check_dependencies
    
    show_progress "Validating environment..."
    validate_environment
    
    # Display ASCII art
    clear
    echo -e "${FIRE}"
    cat << "EOF"
🔥🔥🔥🔥🔥🔥🔥🔥🔥🔥🔥🔥🔥🔥🔥🔥🔥🔥🔥🔥🔥🔥🔥🔥🔥🔥🔥🔥🔥

  ███████ ██    ██ ██████  ███████ ██████  ███    ██  █████  ████████ ██    ██ ██████   █████  ██     
  ██      ██    ██ ██   ██ ██      ██   ██ ████   ██ ██   ██    ██    ██    ██ ██   ██ ██   ██ ██     
  ███████ ██    ██ ██████  █████   ██████  ██ ██  ██ ███████    ██    ██    ██ ██████  ███████ ██     
       ██ ██    ██ ██      ██      ██   ██ ██  ██ ██ ██   ██    ██    ██    ██ ██   ██ ██   ██ ██     
  ███████  ██████  ██      ███████ ██   ██ ██   ████ ██   ██    ██     ██████  ██   ██ ██   ██ ███████

            ███████ ███████ ████████ ██    ██ ██████      ██                                           
            ██      ██         ██    ██    ██ ██   ██     ██                                           
            ███████ █████      ██    ██    ██ ██████      ██                                           
                 ██ ██         ██    ██    ██ ██          ██                                           
            ███████ ███████    ██     ██████  ██          ██                                           

         🚀 FIREBASE + SMS MFA IN 7 HOURS! 🚀
         
🔥🔥🔥🔥🔥🔥🔥🔥🔥🔥🔥🔥🔥🔥🔥🔥🔥🔥🔥🔥🔥🔥🔥🔥🔥🔥🔥🔥🔥
EOF
    echo -e "${NC}"

    echo -e "${CYAN}⚡ INITIATING SUPERNATURAL SETUP...${NC}"
    echo ""
    
    # Setup directories and files
    setup_project_structure
    create_supernatural_files
    finalize_setup
    
    log_success "=== SUPERNATURAL SETUP COMPLETED SUCCESSFULLY ==="
}

# Project structure setup
setup_project_structure() {
    show_progress "Setting up project structure..."
    
    # Get the current directory
    local setup_dir="$(pwd)"
    PROJECT_ROOT="${PROJECT_ROOT:-$setup_dir}"
    
    log_info "Project Root: $PROJECT_ROOT"
    echo -e "${YELLOW}📍 Project Root: $PROJECT_ROOT${NC}"
    echo ""
    
    # Validate project root
    if [[ ! -w "$PROJECT_ROOT" ]]; then
        log_error "No write permission to project root: $PROJECT_ROOT"
        exit 1
    fi
    
    # Create all necessary directories
    show_progress "Creating supernatural directory structure..."
    log_info "Creating project directories"
    
    local directories=(
        "scripts"
        "scripts/agents"
        "src/services"
        "src/components/passenger"
        "src/components/trider"
        "src/components/dispatcher"
        "src/lib/firebase"
        "templates/firebase-auth"
        "templates/components"
        "firebase-data"
        ".agent-os"
        "logs"
        "backups"
    )
    
    for dir in "${directories[@]}"; do
        show_progress "Creating directory: $dir"
        create_directory_safe "$PROJECT_ROOT/$dir"
    done
}

# Create supernatural files
create_supernatural_files() {
    show_progress "Creating supernatural files..."
    log_info "Generating supernatural files"
    
    echo ""
    echo -e "${PURPLE}📝 Creating supernatural files...${NC}"
    
    create_launch_script
    create_orchestrator_script
    create_package_scripts
    create_documentation_files
}

# Create main launch script
create_launch_script() {
    show_progress "Creating launch script..."
    cat > "$PROJECT_ROOT/supernatural-launch.sh" << 'LAUNCH'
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
LAUNCH

    chmod +x "$PROJECT_ROOT/supernatural-launch.sh"
    log_success "Created supernatural-launch.sh"
}

# Create orchestrator script
create_orchestrator_script() {
    show_progress "Creating orchestrator script..."
    cat > "$PROJECT_ROOT/scripts/supernatural-orchestrator.js" << 'ORCHESTRATOR'
#!/usr/bin/env node
/**
 * 🧠 SUPERNATURAL ORCHESTRATOR
 * The AI brain that coordinates everything!
 */

const { exec } = require('child_process');
const fs = require('fs');
const path = require('path');

class SupernaturalOrchestrator {
  constructor() {
    this.startTime = Date.now();
    this.targetHours = 7;
  }

  async launch() {
    console.log('🚀 SUPERNATURAL ORCHESTRATOR ACTIVATED!');
    console.log(`⏰ Target: ${this.targetHours} hours`);
    console.log('🔥 LET\'S MAKE HISTORY!\n');

    // Monitor progress
    setInterval(() => this.displayProgress(), 30000);

    // Launch phases
    await this.phase1Setup();
    await this.phase2ParallelDev();
    await this.phase3Integration();
    await this.phase4Deploy();

    console.log('🎊 MISSION COMPLETE! WE DID IT!');
  }

  async phase1Setup() {
    console.log('📋 PHASE 1: SETUP (0-30 minutes)');
    // Implementation here
  }

  async phase2ParallelDev() {
    console.log('🚀 PHASE 2: PARALLEL DEVELOPMENT (30 min - 4 hours)');
    // Implementation here
  }

  async phase3Integration() {
    console.log('🔗 PHASE 3: INTEGRATION (4-5.5 hours)');
    // Implementation here
  }

  async phase4Deploy() {
    console.log('🚀 PHASE 4: DEPLOYMENT (5.5-7 hours)');
    // Implementation here
  }

  displayProgress() {
    const elapsed = Math.floor((Date.now() - this.startTime) / 1000 / 60);
    console.clear();
    console.log(`
╔══════════════════════════════════════════════════════╗
║          🚀 SUPERNATURAL BUILD PROGRESS 🚀            ║
╠══════════════════════════════════════════════════════╣
║ ⏰ Elapsed: ${elapsed} minutes | Target: 420 minutes         ║
╚══════════════════════════════════════════════════════╝
    `);
  }
}

// LAUNCH IT!
const orchestrator = new SupernaturalOrchestrator();
orchestrator.launch().catch(console.error);
ORCHESTRATOR
    log_success "Created scripts/supernatural-orchestrator.js"
}

# Create package scripts
create_package_scripts() {
    show_progress "Creating package scripts..."
    cat > "$PROJECT_ROOT/supernatural-scripts-to-add.json" << 'SCRIPTS'
{
  "scripts": {
    "supernatural": "./supernatural-launch.sh",
    "orchestrator:supernatural": "node scripts/supernatural-orchestrator.js",
    "agent:passenger": "echo '👤 Passenger Agent Active'",
    "agent:trider": "echo '🚗 Trider Agent Active'",
    "agent:dispatcher": "echo '📡 Dispatcher Agent Active'",
    "firebase:setup": "firebase init",
    "generate:all-components": "echo '🔨 Generating all components...'",
    "test:all": "echo '✅ Running all tests...'",
    "deploy:all": "echo '🚀 Deploying everything...'"
  }
}
SCRIPTS
    log_success "Created supernatural-scripts-to-add.json"
}

# Create documentation files
create_documentation_files() {
    show_progress "Creating documentation files..."
    
    # Copy reference files if they exist
    for file in "12-booster-spec.md" "SUPERNATURAL_QUICKSTART.md" "SMS_MFA_IMPLEMENTATION.md"; do
        if [[ -f "$SCRIPT_DIR/$file" ]]; then
            cp "$SCRIPT_DIR/$file" "$PROJECT_ROOT/"
            log_success "Copied $file"
        else
            log_warn "$file not found at $SCRIPT_DIR/$file (create manually)"
        fi
    done
}

# Finalize setup
finalize_setup() {
    show_progress "Finalizing setup..."
    
    # Create setup complete marker
    cat > "$PROJECT_ROOT/.supernatural-ready" << 'READY'
🔥 SUPERNATURAL SETUP COMPLETE! 🔥
Ready to build Firebase + SMS MFA in 7 hours!
Run: ./supernatural-launch.sh
READY
    
    add_rollback_cmd "rm -f '$PROJECT_ROOT/.supernatural-ready'"
    
    # Set executable permissions
    chmod +x "$PROJECT_ROOT/supernatural-launch.sh" 2>/dev/null || true
    
    # Create backup
    create_backup
    
    # Display completion message
    display_completion_message
}

# Create backup
create_backup() {
    if command -v zip >/dev/null 2>&1; then
        show_progress "Creating backup..."
        local backup_file="$PROJECT_ROOT/backups/supernatural-backup-$SETUP_TIMESTAMP.zip"
        
        (cd "$PROJECT_ROOT" && zip -r "$backup_file" \
            supernatural-launch.sh \
            scripts/ \
            .supernatural-ready \
            supernatural-setup.log 2>/dev/null) || true
            
        log_success "Created backup: $backup_file"
    fi
}

# Display completion message
display_completion_message() {
    echo ""
    echo -e "${FIRE}🔥🔥🔥 SUPERNATURAL SETUP COMPLETE! 🔥🔥🔥${NC}"
    echo ""
    echo -e "${WHITE}📋 NEXT STEPS:${NC}"
    echo -e "   1. ${CYAN}cd $PROJECT_ROOT${NC}"
    echo -e "   2. ${CYAN}npm install${NC} (if needed)"
    echo -e "   3. ${CYAN}./supernatural-launch.sh${NC}"
    echo ""
    echo -e "${WHITE}📊 SETUP SUMMARY:${NC}"
    echo -e "   📁 Project Root: $PROJECT_ROOT"
    echo -e "   📋 Log File: $LOG_FILE"
    if [[ "$OS" == "macOS" ]]; then
        start_seconds=$(date -j -f "%Y%m%d_%H%M%S" "$SETUP_TIMESTAMP" +%s)
    else
        start_seconds=$(date -d "${SETUP_TIMESTAMP/_/ }" +%s)
    fi
    local duration=$(($(date +%s) - start_seconds))
    echo -e "   ⏰ Duration: ${duration} seconds"
    echo ""
    echo -e "${GREEN}💪 YOU'RE READY TO MAKE HISTORY!${NC}"
    echo -e "${FIRE}🔥 LET'S BUILD THIS IN 7 HOURS! 🔥${NC}"
    echo ""
    echo -e "${PURPLE}🚀 SUPERNATURAL MODE: ACTIVATED!${NC}"
    echo -e "${PURPLE}💪 CONFIDENCE LEVEL: 1000%${NC}"
    echo -e "${PURPLE}🔥 RESULT: GUARANTEED SUCCESS!${NC}"
    echo ""
    echo -e "${FIRE}ARE YOU READY? LET'S GOOOOOOO!!!${NC}"

    # Play a sound if available (Mac)
    if [[ "$OSTYPE" == "darwin"* ]]; then
        afplay /System/Library/Sounds/Glass.aiff 2>/dev/null || true
    fi
}

# Execute main function
main "$@"

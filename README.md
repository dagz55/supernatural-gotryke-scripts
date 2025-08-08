# Supernatural GoTryke Development Scripts

A collection of automation scripts for rapid development of Firebase + SMS MFA implementation in the GoTryke project.

## Scripts Overview

### 🚀 `supernatural-launch.sh`
**Main launch script - The Big Red Button!**

Creates a complete tmux-based development environment with multiple agent windows for parallel development.

**Features:**
- Creates tmux session named "supernatural" 
- Sets up 9 specialized agent windows:
  - 🧠 ORCHESTRATOR - Main coordination
  - 👤 PASSENGER - Passenger features
  - 🚗 TRIDER - Driver features  
  - 📡 DISPATCHER - Dispatch system
  - 🔥 FIREBASE - Firebase setup
  - 🔐 AUTH - Authentication
  - 💾 DATABASE - Database operations
  - ⚡ INTEGRATION - System integration
  - ✅ TESTING - Test execution
  - 🚀 DEPLOY - Deployment
- Sets up shared memory in `/tmp/supernatural-gotryke/`
- Auto-attaches to tmux session

**Usage:**
```bash
./supernatural-launch.sh
```

**Requirements:**
- tmux 3.0+
- npm 8.0+
- Node.js 16.0+

---

### 🎯 `setup-coordinator.sh`
**Coordinator agent setup script**

Enhances the orchestrator window with broadcasting capabilities for inter-agent communication.

**Features:**
- Configures centralized messaging coordination
- Sets up group broadcast processing
- Defines agent groups (security, frontend, backend, ops, dev, core, all)
- Enables urgent message handling
- Uses `send-agents-message.sh` for message distribution

**Agent Groups:**
- **security**: firebase, auth
- **frontend**: passenger, trider, kombai-dev
- **backend**: database, integration, src-dev  
- **ops**: deployment, testing, main-dev, orchestrator
- **core**: firebase, auth, passenger, trider
- **dev**: kombai-dev, main-dev, src-dev, orchestrator
- **all**: All agents

**Usage:**
```bash
./setup-coordinator.sh
```

**Prerequisites:**
- Supernatural tmux session must be running
- Run after `supernatural-launch.sh`

---

### ⚡ `SUPERNATURAL_ONE_CLICK_SETUP.sh`
**Complete automated setup script**

Comprehensive setup script that creates the entire project structure and configuration files.

**Features:**
- System compatibility checks (macOS/Linux, x86_64/arm64)
- Dependency version verification
- Environment validation (disk space, permissions)
- Safe directory creation with rollback capability
- Project structure generation
- File creation with error handling
- Backup creation
- Detailed logging

**Created Structure:**
```
project-root/
├── scripts/
│   ├── agents/
│   └── supernatural-orchestrator.js
├── src/
│   ├── services/
│   ├── components/
│   │   ├── passenger/
│   │   ├── trider/
│   │   └── dispatcher/
│   └── lib/firebase/
├── templates/
│   ├── firebase-auth/
│   └── components/
├── firebase-data/
├── .agent-os/
├── logs/
├── backups/
└── supernatural-launch.sh
```

**Safety Features:**
- Automatic rollback on failure
- Progress tracking (50 steps)
- Comprehensive error handling
- Backup creation
- Detailed logging

**Usage:**
```bash
./SUPERNATURAL_ONE_CLICK_SETUP.sh
```

---

### 📝 `CLAUDE.md`
**Project memory and configuration**

Simple configuration file for maintaining context and solutions across sessions.

**Content:**
- Solution memory for recurring scenarios
- Project-specific instructions
- Development workflow guidelines

---

## Quick Start

1. **Run the complete setup:**
   ```bash
   ./SUPERNATURAL_ONE_CLICK_SETUP.sh
   ```

2. **Launch the development environment:**
   ```bash
   ./supernatural-launch.sh
   ```

3. **Setup coordinator (optional):**
   ```bash
   ./setup-coordinator.sh
   ```

4. **Attach to tmux session:**
   ```bash
   tmux attach -t supernatural
   ```

## Target Goal

**Build Firebase + SMS MFA implementation in 7 hours** through:
- Parallel development across multiple agents
- Automated coordination and communication
- Rapid iteration and testing cycles
- Streamlined deployment process

## Requirements

- **OS**: macOS or Linux
- **Architecture**: x86_64 or arm64
- **Node.js**: 16.0.0+
- **npm**: 8.0.0+
- **tmux**: 3.0+
- **Git**: 2.20.0+
- **Disk Space**: 1GB+ available
- **Permissions**: Write access to project directory

## Troubleshooting

- **Tmux session conflicts**: Scripts automatically kill existing "supernatural" sessions
- **Permission errors**: Ensure write access to project directory
- **Dependency issues**: Check version requirements with `node --version`, `npm --version`, etc.
- **Setup failures**: Check logs in `supernatural-setup.log` for detailed error information

## Log Files

- `supernatural-setup.log` - Complete setup process log
- `/tmp/supernatural-gotryke/` - Shared state and timing information
- `backups/` - Automatic backups created during setup
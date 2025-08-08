#!/bin/bash

# Setup Coordinator Agent Script
# Brief the supernatural orchestrator with enhanced broadcasting capabilities

COORDINATOR_SESSION="supernatural:0"

echo "Setting up coordinator agent with broadcasting capabilities..."

# Check if supernatural session exists
if ! tmux has-session -t supernatural 2>/dev/null; then
    echo "Supernatural session not found. Please run supernatural-restore-launch.sh first."
    exit 1
fi

# Brief the coordinator with broadcasting capabilities
tmux send-keys -t "$COORDINATOR_SESSION" "

COORDINATOR ENHANCEMENT ACTIVATED!

You are now the centralized messaging coordinator for all agent communications. When you receive COORDINATOR DIRECTIVE messages, follow these protocols:

1. **Group Broadcast Processing**:
   - When you receive: 'COORDINATOR DIRECTIVE: Please relay this message to all [GROUP] group agents: [MESSAGE]'
   - Use the send-agents-message.sh script to broadcast to the specified group
   - Example: ./send-agents-message.sh 'Your message here' --group security

2. **Custom Agent Broadcast Processing**:
   - When you receive: 'COORDINATOR DIRECTIVE: Please relay this message to these specific agents [AGENT LIST]: [MESSAGE]'
   - Use the send-agents-message.sh script with specific agents
   - Example: ./send-agents-message.sh 'Your message here' --agents firebase,auth,passenger

3. **Available Groups**:
   - security: supernatural firebase auth
   - frontend: passenger trider kombai-dev  
   - backend: database integration src-dev
   - ops: deployment testing main-dev orchestrator
   - all: supernatural firebase auth passenger trider dispatcher database integration testing deployment
   - dev: kombai-dev main-dev src-dev orchestrator
   - core: supernatural firebase auth passenger trider

4. **Urgent Messages**:
   - If message contains 'URGENT', add --urgent flag to the command
   
5. **Execution Steps**:
   - Acknowledge the directive
   - Execute the appropriate broadcast command
   - Confirm completion and report any issues

Your broadcasting system is now active and ready for coordinated agent communication!
" Enter

echo "Coordinator agent has been briefed with broadcasting capabilities."
echo "The coordinator can now handle group and custom broadcasts efficiently."
#!/bin/bash

# LUMA Web Client Stop Script
# This script stops the Next.js application and cleans up

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
APP_NAME="LUMA Web Client"
PID_FILE="app.pid"
LOG_FILE="app.log"

echo -e "${BLUE}🛑 Stopping $APP_NAME...${NC}"

# Check if PID file exists
if [ ! -f "$PID_FILE" ]; then
    echo -e "${YELLOW}⚠️  No PID file found. $APP_NAME may not be running.${NC}"
    
    # Try to find the process by port 3000 (default Next.js port)
    PORT_PID=$(lsof -ti:3000 2>/dev/null)
    if [ -n "$PORT_PID" ]; then
        echo -e "${YELLOW}🔍 Found process using port 3000: $PORT_PID${NC}"
        read -p "Do you want to stop this process? (y/N): " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            echo -e "${BLUE}🔄 Stopping process $PORT_PID...${NC}"
            kill -TERM $PORT_PID
            sleep 2
            
            # Check if process is still running
            if ps -p $PORT_PID > /dev/null 2>&1; then
                echo -e "${YELLOW}⚠️  Process still running, force killing...${NC}"
                kill -KILL $PORT_PID
            fi
            
            echo -e "${GREEN}✅ Process stopped successfully!${NC}"
        else
            echo -e "${YELLOW}❌ Operation cancelled.${NC}"
            exit 0
        fi
    else
        echo -e "${YELLOW}ℹ️  No running process found on port 3000.${NC}"
    fi
    exit 0
fi

# Read PID from file
PID=$(cat "$PID_FILE")

# Check if process is running
if ! ps -p $PID > /dev/null 2>&1; then
    echo -e "${YELLOW}⚠️  Process with PID $PID is not running.${NC}"
    echo -e "${BLUE}🧹 Cleaning up stale PID file...${NC}"
    rm -f "$PID_FILE"
    exit 0
fi

# Get process info
PROCESS_INFO=$(ps -p $PID -o pid,ppid,cmd --no-headers 2>/dev/null)
echo -e "${BLUE}📋 Process info: $PROCESS_INFO${NC}"

# Stop the process gracefully
echo -e "${BLUE}🔄 Sending TERM signal to PID $PID...${NC}"
kill -TERM $PID

# Wait for graceful shutdown
echo -e "${BLUE}⏳ Waiting for graceful shutdown...${NC}"
for i in {1..10}; do
    if ! ps -p $PID > /dev/null 2>&1; then
        echo -e "${GREEN}✅ $APP_NAME stopped gracefully!${NC}"
        rm -f "$PID_FILE"
        exit 0
    fi
    sleep 1
done

# Force kill if still running
echo -e "${YELLOW}⚠️  Process still running, force killing...${NC}"
kill -KILL $PID

# Final check
sleep 1
if ! ps -p $PID > /dev/null 2>&1; then
    echo -e "${GREEN}✅ $APP_NAME stopped successfully!${NC}"
    rm -f "$PID_FILE"
else
    echo -e "${RED}❌ Failed to stop process $PID${NC}"
    echo -e "${YELLOW}📄 You may need to manually kill the process${NC}"
    exit 1
fi

# Show log file location
if [ -f "$LOG_FILE" ]; then
    echo -e "${BLUE}📄 Log file available at: $LOG_FILE${NC}"
    echo -e "${YELLOW}💡 Use 'tail -f $LOG_FILE' to monitor logs in real-time${NC}"
fi 
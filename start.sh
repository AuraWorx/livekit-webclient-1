#!/bin/bash

# LUMA Web Client Start Script
# This script starts the Next.js application in the background and logs output to app.log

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
PORT=${PORT:-3000}

echo -e "${BLUE}🚀 Starting $APP_NAME...${NC}"

# Check if app is already running
if [ -f "$PID_FILE" ]; then
    PID=$(cat "$PID_FILE")
    if ps -p $PID > /dev/null 2>&1; then
        echo -e "${YELLOW}⚠️  $APP_NAME is already running with PID: $PID${NC}"
        echo -e "${BLUE}📍 Access the app at: http://localhost:$PORT${NC}"
        exit 1
    else
        echo -e "${YELLOW}🧹 Cleaning up stale PID file...${NC}"
        rm -f "$PID_FILE"
    fi
fi

# Check if pnpm is installed
if ! command -v pnpm &> /dev/null; then
    echo -e "${RED}❌ pnpm is not installed. Please install pnpm first.${NC}"
    exit 1
fi

# Check if node_modules exists, if not install dependencies
if [ ! -d "node_modules" ]; then
    echo -e "${YELLOW}📦 Installing dependencies...${NC}"
    pnpm install
    if [ $? -ne 0 ]; then
        echo -e "${RED}❌ Failed to install dependencies${NC}"
        exit 1
    fi
fi

# Create log file if it doesn't exist
touch "$LOG_FILE"

# Start the application in background
echo -e "${BLUE}🔄 Starting development server on port $PORT...${NC}"
echo "$(date): Starting $APP_NAME on port $PORT" >> "$LOG_FILE"

# Start the app with pnpm dev and redirect output to log file
nohup pnpm dev --port $PORT >> "$LOG_FILE" 2>&1 &
PID=$!

# Save PID to file
echo $PID > "$PID_FILE"

# Wait a moment for the app to start
sleep 3

# Check if the process is still running
if ps -p $PID > /dev/null 2>&1; then
    echo -e "${GREEN}✅ $APP_NAME started successfully!${NC}"
    echo -e "${BLUE}📍 Access the app at: http://localhost:$PORT${NC}"
    echo -e "${BLUE}📋 Process ID: $PID${NC}"
    echo -e "${BLUE}📄 Log file: $LOG_FILE${NC}"
    echo -e "${YELLOW}💡 Use './stop.sh' to stop the application${NC}"
    
    # Show last few lines of log
    echo -e "${BLUE}📝 Recent log output:${NC}"
    tail -n 5 "$LOG_FILE"
else
    echo -e "${RED}❌ Failed to start $APP_NAME${NC}"
    echo -e "${YELLOW}📄 Check the log file for details: $LOG_FILE${NC}"
    rm -f "$PID_FILE"
    exit 1
fi 
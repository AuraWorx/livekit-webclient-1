#!/bin/bash

# LUMA Web Client Status Script
# This script checks the status of the Next.js application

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

echo -e "${BLUE}📊 $APP_NAME Status Check${NC}"
echo "=================================="

# Check PID file
if [ -f "$PID_FILE" ]; then
    PID=$(cat "$PID_FILE")
    echo -e "${BLUE}📋 PID File: $PID_FILE (PID: $PID)${NC}"
    
    # Check if process is running
    if ps -p $PID > /dev/null 2>&1; then
        echo -e "${GREEN}✅ Status: RUNNING${NC}"
        
        # Get process details
        PROCESS_INFO=$(ps -p $PID -o pid,ppid,etime,pcpu,pmem,cmd --no-headers 2>/dev/null)
        echo -e "${BLUE}📊 Process Details:${NC}"
        echo "   $PROCESS_INFO"
        
        # Check if port is listening
        if lsof -i:$PORT > /dev/null 2>&1; then
            echo -e "${GREEN}🌐 Port $PORT: LISTENING${NC}"
            echo -e "${BLUE}📍 Access URL: http://localhost:$PORT${NC}"
        else
            echo -e "${YELLOW}⚠️  Port $PORT: NOT LISTENING${NC}"
        fi
        
        # Show recent log entries
        if [ -f "$LOG_FILE" ]; then
            echo -e "${BLUE}📄 Recent Log Entries:${NC}"
            tail -n 3 "$LOG_FILE" | sed 's/^/   /'
        fi
        
    else
        echo -e "${RED}❌ Status: NOT RUNNING (stale PID file)${NC}"
        echo -e "${YELLOW}🧹 Consider running './stop.sh' to clean up${NC}"
    fi
else
    echo -e "${YELLOW}⚠️  No PID file found${NC}"
    
    # Check if any process is using port 3000
    PORT_PID=$(lsof -ti:$PORT 2>/dev/null)
    if [ -n "$PORT_PID" ]; then
        echo -e "${YELLOW}🔍 Found process using port $PORT: $PORT_PID${NC}"
        echo -e "${BLUE}📍 Access URL: http://localhost:$PORT${NC}"
    else
        echo -e "${RED}❌ Status: NOT RUNNING${NC}"
        echo -e "${BLUE}💡 Use './start.sh' to start the application${NC}"
    fi
fi

echo ""
echo -e "${BLUE}📋 Available Commands:${NC}"
echo "   ./start.sh  - Start the application"
echo "   ./stop.sh   - Stop the application"
echo "   ./status.sh - Check application status"
echo "   tail -f $LOG_FILE - Monitor logs in real-time" 
#!/bin/bash

# Test Environment Setup Script for LUMA Web Client
# This script helps set up the environment for running tests

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}🔧 Setting up test environment for LUMA Web Client...${NC}"

# Check if .env.local exists
if [ -f ".env.local" ]; then
    echo -e "${GREEN}✅ Found .env.local file${NC}"
    
    # Source the environment variables
    set -a
    source .env.local
    set +a
    
    echo -e "${BLUE}📋 Loaded environment variables from .env.local${NC}"
else
    echo -e "${YELLOW}⚠️  No .env.local file found${NC}"
    echo -e "${BLUE}💡 Creating .env.local.example for reference...${NC}"
    
    # Create example environment file
    cat > .env.local.example << EOF
# Test Environment Variables
# Copy this file to .env.local and fill in your values

# OpenAI Configuration
OPENAI_API_KEY=your_openai_api_key_here

# Backend API Configuration
API_BASE_URL=https://lumabackend-dev.auraworx.com/api/v1
API_KEY=your_backend_api_key_here

# Database Configuration (if needed)
DATABASE_URL=your_database_url_here

# Other Configuration
NODE_ENV=test
EOF
    
    echo -e "${YELLOW}⚠️  Please create .env.local with your test environment variables${NC}"
    echo -e "${BLUE}📄 See .env.local.example for required variables${NC}"
fi

# Check required environment variables
echo -e "${BLUE}🔍 Checking required environment variables...${NC}"

REQUIRED_VARS=("OPENAI_API_KEY")
MISSING_VARS=()

for var in "${REQUIRED_VARS[@]}"; do
    if [ -z "${!var}" ]; then
        MISSING_VARS+=("$var")
        echo -e "${RED}❌ Missing: $var${NC}"
    else
        echo -e "${GREEN}✅ Found: $var${NC}"
    fi
done

if [ ${#MISSING_VARS[@]} -gt 0 ]; then
    echo -e "${RED}❌ Missing required environment variables: ${MISSING_VARS[*]}${NC}"
    echo -e "${YELLOW}💡 Please set these variables in .env.local${NC}"
    exit 1
fi

# Install Python dependencies if needed
if [ -f "requirements.txt" ]; then
    echo -e "${BLUE}📦 Installing Python dependencies...${NC}"
    pip install -r requirements.txt
fi

# Install Node.js dependencies if needed
if [ -f "package.json" ]; then
    echo -e "${BLUE}📦 Installing Node.js dependencies...${NC}"
    pnpm install
fi

echo -e "${GREEN}✅ Test environment setup complete!${NC}"
echo -e "${BLUE}💡 You can now run tests with: pytest tests/ -v${NC}"
echo -e "${BLUE}💡 Or run specific tests: pytest tests/test_memory_agent.py -v${NC}" 
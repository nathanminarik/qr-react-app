#!/bin/bash

# QR Code Generator - Start All Services Script
# Starts frontend, API, and email microservice in parallel

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Print banner
echo -e "${BLUE}"
echo "╔════════════════════════════════════════╗"
echo "║   QR Code Generator - Start All        ║"
echo "║   Services (Frontend, API, Email)      ║"
echo "╚════════════════════════════════════════╝"
echo -e "${NC}"

# Check prerequisites
echo -e "${YELLOW}Checking prerequisites...${NC}"

if ! command -v node &> /dev/null; then
    echo -e "${RED}✗ Node.js is not installed${NC}"
    exit 1
fi

if ! command -v python3 &> /dev/null; then
    echo -e "${RED}✗ Python 3 is not installed${NC}"
    exit 1
fi

echo -e "${GREEN}✓ Node.js and Python 3 found${NC}"

# Cleanup function
cleanup() {
    echo -e "\n${YELLOW}Shutting down all services...${NC}"
    kill $FRONTEND_PID $API_PID $EMAIL_PID 2>/dev/null || true
    echo -e "${GREEN}✓ All services stopped${NC}"
    exit 0
}

# Trap SIGINT and SIGTERM to cleanup
trap cleanup SIGINT SIGTERM

# Start Email Microservice
echo -e "\n${BLUE}Starting Email Microservice (port 5001)...${NC}"
cd "$(dirname "$0")/microservices/email-service"

# Check if .env file exists
if [ ! -f .env ]; then
    if [ -f .env.example ]; then
        echo -e "${YELLOW}⚠ .env file not found in email-service directory${NC}"
        echo -e "${YELLOW}  Creating .env from .env.example...${NC}"
        cp .env.example .env
        echo -e "${YELLOW}  ⚠ Please edit .env with your SMTP credentials${NC}"
    else
        echo -e "${RED}✗ .env.example not found${NC}"
        exit 1
    fi
fi

# Check if venv exists, if not create it
if [ ! -d venv ]; then
    echo -e "${YELLOW}Creating Python virtual environment...${NC}"
    python3 -m venv venv
fi

source venv/bin/activate
pip install -q -r requirements.txt 2>/dev/null || true

python app.py > /tmp/qrcode-email-service.log 2>&1 &
EMAIL_PID=$!
echo -e "${GREEN}✓ Email Microservice started (PID: $EMAIL_PID)${NC}"

# Wait for email service to start
sleep 2

# Start Flask API
echo -e "\n${BLUE}Starting Flask API (port 5000)...${NC}"
cd "$(dirname "$0")/api"

# Check if venv exists, if not create it
if [ ! -d venv ]; then
    echo -e "${YELLOW}Creating Python virtual environment...${NC}"
    python3 -m venv venv
fi

source venv/bin/activate
pip install -q -r requirements.txt 2>/dev/null || true

python app.py > /tmp/qrcode-api.log 2>&1 &
API_PID=$!
echo -e "${GREEN}✓ Flask API started (PID: $API_PID)${NC}"

# Wait for API to start
sleep 2

# Start React Frontend
echo -e "\n${BLUE}Starting React Frontend (port 3000)...${NC}"
cd "$(dirname "$0")/web"

# Check if node_modules exists
if [ ! -d node_modules ]; then
    echo -e "${YELLOW}Installing Node dependencies...${NC}"
    npm install > /tmp/qrcode-web.log 2>&1 || {
        echo -e "${RED}✗ Failed to install npm dependencies${NC}"
        echo -e "${YELLOW}Check /tmp/qrcode-web.log for details${NC}"
        kill $EMAIL_PID $API_PID
        exit 1
    }
fi

npm start > /tmp/qrcode-web.log 2>&1 &
FRONTEND_PID=$!
echo -e "${GREEN}✓ React Frontend started (PID: $FRONTEND_PID)${NC}"

# Print status
echo -e "\n${GREEN}═══════════════════════════════════════${NC}"
echo -e "${GREEN}All services started successfully!${NC}"
echo -e "${GREEN}═══════════════════════════════════════${NC}"

echo -e "\n${BLUE}Service URLs:${NC}"
echo -e "  Frontend:  ${GREEN}http://localhost:3000${NC}"
echo -e "  API:       ${GREEN}http://localhost:5000${NC}"
echo -e "  Email Svc: ${GREEN}http://localhost:5001${NC}"

echo -e "\n${BLUE}Log files:${NC}"
echo -e "  Frontend:  ${YELLOW}/tmp/qrcode-web.log${NC}"
echo -e "  API:       ${YELLOW}/tmp/qrcode-api.log${NC}"
echo -e "  Email Svc: ${YELLOW}/tmp/qrcode-email-service.log${NC}"

echo -e "\n${YELLOW}Press Ctrl+C to stop all services${NC}\n"

# Keep script running
wait

#!/bin/bash

# API Testing Script
# Make sure your Rails server is running: rails server

BASE_URL="http://localhost:3000"

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}Task Management API Test Script${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

# Get token from user
echo "Enter your authentication token (or press Enter to get from admin user):"
read -r TOKEN

if [ -z "$TOKEN" ]; then
  echo "Getting token for admin@example.com..."
  TOKEN=$(rails runner "puts User.find_by(email: 'admin@example.com')&.authentication_token")
  if [ -z "$TOKEN" ]; then
    echo -e "${RED}Error: Could not get token. Make sure you have run: rails db:seed${NC}"
    exit 1
  fi
  echo -e "${GREEN}Using token: ${TOKEN:0:20}...${NC}"
fi

echo ""
echo -e "${BLUE}Testing API Endpoints...${NC}"
echo ""

# Test 1: Get all tasks
echo -e "${GREEN}1. GET /api/v1/tasks${NC}"
response=$(curl -s -w "\nHTTP_CODE:%{http_code}" -X GET "$BASE_URL/api/v1/tasks" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json")
http_code=$(echo "$response" | grep "HTTP_CODE" | cut -d: -f2)
body=$(echo "$response" | sed '/HTTP_CODE/d')
if [ "$http_code" = "200" ]; then
  echo -e "${GREEN}✓ Success (200)${NC}"
  echo "$body" | jq '.success, .data | length' 2>/dev/null || echo "$body" | head -5
else
  echo -e "${RED}✗ Failed ($http_code)${NC}"
  echo "$body" | head -3
fi
echo ""

# Test 2: Get dashboard
echo -e "${GREEN}2. GET /api/v1/tasks/dashboard${NC}"
response=$(curl -s -w "\nHTTP_CODE:%{http_code}" -X GET "$BASE_URL/api/v1/tasks/dashboard" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json")
http_code=$(echo "$response" | grep "HTTP_CODE" | cut -d: -f2)
body=$(echo "$response" | sed '/HTTP_CODE/d')
if [ "$http_code" = "200" ]; then
  echo -e "${GREEN}✓ Success (200)${NC}"
  echo "$body" | jq '.data.total, .data.overdue_count' 2>/dev/null || echo "$body" | head -5
else
  echo -e "${RED}✗ Failed ($http_code)${NC}"
  echo "$body" | head -3
fi
echo ""

# Test 3: Create a task
echo -e "${GREEN}3. POST /api/v1/tasks${NC}"
response=$(curl -s -w "\nHTTP_CODE:%{http_code}" -X POST "$BASE_URL/api/v1/tasks" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "task": {
      "title": "Test Task from Script",
      "description": "This is a test task created by the API test script",
      "priority": "high",
      "status": "pending"
    }
  }')
http_code=$(echo "$response" | grep "HTTP_CODE" | cut -d: -f2)
body=$(echo "$response" | sed '/HTTP_CODE/d')
if [ "$http_code" = "201" ]; then
  echo -e "${GREEN}✓ Success (201)${NC}"
  task_id=$(echo "$body" | jq -r '.data.id' 2>/dev/null)
  echo "Created task ID: $task_id"
else
  echo -e "${RED}✗ Failed ($http_code)${NC}"
  echo "$body" | head -3
fi
echo ""

# Test 4: Get overdue tasks
echo -e "${GREEN}4. GET /api/v1/tasks/overdue${NC}"
response=$(curl -s -w "\nHTTP_CODE:%{http_code}" -X GET "$BASE_URL/api/v1/tasks/overdue" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json")
http_code=$(echo "$response" | grep "HTTP_CODE" | cut -d: -f2)
body=$(echo "$response" | sed '/HTTP_CODE/d')
if [ "$http_code" = "200" ]; then
  echo -e "${GREEN}✓ Success (200)${NC}"
  count=$(echo "$body" | jq '.data | length' 2>/dev/null)
  echo "Overdue tasks: $count"
else
  echo -e "${RED}✗ Failed ($http_code)${NC}"
  echo "$body" | head -3
fi
echo ""

echo -e "${BLUE}========================================${NC}"
echo -e "${GREEN}Testing Complete!${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""
echo "For more examples, see: API_TESTING_GUIDE.md"


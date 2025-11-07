# API Testing Guide

This guide shows you how to test the Task Management API endpoints.

## Prerequisites

1. Start the Rails server:
```bash
rails server
# or
rails s
```

The API will be available at `http://localhost:3000`

2. Get your authentication token (see below)

## Authentication

The API supports token-based authentication. You can get your token in two ways:

### Method 1: Using Rails Console

```bash
rails console
```

Then in the console:
```ruby
user = User.find_by(email: 'admin@example.com')
token = user.authentication_token
puts token
```

### Method 2: Generate New Token

```ruby
user = User.find_by(email: 'admin@example.com')
token = user.generate_authentication_token!
puts token
```

## Testing with cURL

### 1. Get Authentication Token

First, get your token using Rails console (see above).

### 2. Set Your Token

Replace `YOUR_TOKEN_HERE` with your actual token in all examples below.

### 3. Test Endpoints

#### Get All Tasks
```bash
curl -X GET "http://localhost:3000/api/v1/tasks" \
  -H "Authorization: Bearer YOUR_TOKEN_HERE" \
  -H "Content-Type: application/json"
```

#### Get Single Task
```bash
curl -X GET "http://localhost:3000/api/v1/tasks/1" \
  -H "Authorization: Bearer YOUR_TOKEN_HERE" \
  -H "Content-Type: application/json"
```

#### Create a Task
```bash
curl -X POST "http://localhost:3000/api/v1/tasks" \
  -H "Authorization: Bearer YOUR_TOKEN_HERE" \
  -H "Content-Type: application/json" \
  -d '{
    "task": {
      "title": "New Task from API",
      "description": "This is a test task",
      "priority": "high",
      "status": "pending",
      "due_date": "2025-12-31T23:59:59Z"
    }
  }'
```

#### Update a Task
```bash
curl -X PUT "http://localhost:3000/api/v1/tasks/1" \
  -H "Authorization: Bearer YOUR_TOKEN_HERE" \
  -H "Content-Type: application/json" \
  -d '{
    "task": {
      "title": "Updated Task Title",
      "description": "Updated description"
    }
  }'
```

#### Delete a Task (Admin only)
```bash
curl -X DELETE "http://localhost:3000/api/v1/tasks/1" \
  -H "Authorization: Bearer YOUR_TOKEN_HERE" \
  -H "Content-Type: application/json"
```

#### Assign a Task (Manager/Admin only)
```bash
curl -X POST "http://localhost:3000/api/v1/tasks/1/assign" \
  -H "Authorization: Bearer YOUR_TOKEN_HERE" \
  -H "Content-Type: application/json" \
  -d '{
    "assignee_id": 2
  }'
```

#### Complete a Task
```bash
curl -X POST "http://localhost:3000/api/v1/tasks/1/complete" \
  -H "Authorization: Bearer YOUR_TOKEN_HERE" \
  -H "Content-Type: application/json"
```

#### Get Dashboard Statistics
```bash
curl -X GET "http://localhost:3000/api/v1/tasks/dashboard" \
  -H "Authorization: Bearer YOUR_TOKEN_HERE" \
  -H "Content-Type: application/json"
```

#### Get Overdue Tasks
```bash
curl -X GET "http://localhost:3000/api/v1/tasks/overdue" \
  -H "Authorization: Bearer YOUR_TOKEN_HERE" \
  -H "Content-Type: application/json"
```

#### Filter Tasks by Status
```bash
curl -X GET "http://localhost:3000/api/v1/tasks?status=pending" \
  -H "Authorization: Bearer YOUR_TOKEN_HERE" \
  -H "Content-Type: application/json"
```

#### Filter Tasks by Priority
```bash
curl -X GET "http://localhost:3000/api/v1/tasks?priority=high" \
  -H "Authorization: Bearer YOUR_TOKEN_HERE" \
  -H "Content-Type: application/json"
```

#### Get Tasks with Pagination
```bash
curl -X GET "http://localhost:3000/api/v1/tasks?page=1&per_page=10" \
  -H "Authorization: Bearer YOUR_TOKEN_HERE" \
  -H "Content-Type: application/json"
```

### Comments Endpoints

#### Get Comments for a Task
```bash
curl -X GET "http://localhost:3000/api/v1/tasks/1/comments" \
  -H "Authorization: Bearer YOUR_TOKEN_HERE" \
  -H "Content-Type: application/json"
```

#### Create a Comment
```bash
curl -X POST "http://localhost:3000/api/v1/tasks/1/comments" \
  -H "Authorization: Bearer YOUR_TOKEN_HERE" \
  -H "Content-Type: application/json" \
  -d '{
    "comment": {
      "content": "This is a comment on the task"
    }
  }'
```

#### Delete a Comment
```bash
curl -X DELETE "http://localhost:3000/api/v1/tasks/1/comments/1" \
  -H "Authorization: Bearer YOUR_TOKEN_HERE" \
  -H "Content-Type: application/json"
```

## Testing with Postman

1. **Create a new Collection** called "Task Management API"

2. **Set Collection Variables:**
   - `base_url`: `http://localhost:3000`
   - `token`: Your authentication token

3. **Set Authorization:**
   - Go to Collection Settings → Authorization
   - Type: Bearer Token
   - Token: `{{token}}`

4. **Create Requests:**
   - Method: GET, POST, PUT, DELETE
   - URL: `{{base_url}}/api/v1/tasks`
   - Headers: `Content-Type: application/json`

## Testing with HTTPie

If you have HTTPie installed:

```bash
# Install HTTPie: pip install httpie

# Get tasks
http GET http://localhost:3000/api/v1/tasks "Authorization:Bearer YOUR_TOKEN_HERE"

# Create task
http POST http://localhost:3000/api/v1/tasks "Authorization:Bearer YOUR_TOKEN_HERE" \
  task:='{"title":"New Task","description":"Description","priority":"high"}'
```

## Testing with Ruby (using Net::HTTP)

```ruby
require 'net/http'
require 'json'
require 'uri'

uri = URI('http://localhost:3000/api/v1/tasks')
http = Net::HTTP.new(uri.host, uri.port)

request = Net::HTTP::Get.new(uri)
request['Authorization'] = 'Bearer YOUR_TOKEN_HERE'
request['Content-Type'] = 'application/json'

response = http.request(request)
puts JSON.pretty_generate(JSON.parse(response.body))
```

## Sample User Credentials

From the seed data:
- **Admin**: `admin@example.com` / `password123`
- **Manager**: `manager@example.com` / `password123`
- **Member**: `member@example.com` / `password123`

## Quick Test Script

Save this as `test_api.sh`:

```bash
#!/bin/bash

# Get token from Rails console first
TOKEN="YOUR_TOKEN_HERE"
BASE_URL="http://localhost:3000"

echo "Testing API endpoints..."
echo ""

echo "1. Getting all tasks..."
curl -s -X GET "$BASE_URL/api/v1/tasks" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" | jq '.'

echo ""
echo "2. Getting dashboard..."
curl -s -X GET "$BASE_URL/api/v1/tasks/dashboard" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" | jq '.'

echo ""
echo "3. Creating a task..."
curl -s -X POST "$BASE_URL/api/v1/tasks" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "task": {
      "title": "Test Task",
      "description": "Test Description",
      "priority": "medium"
    }
  }' | jq '.'
```

Make it executable: `chmod +x test_api.sh`
Run it: `./test_api.sh`

## Response Format

### Success Response
```json
{
  "success": true,
  "data": { ... },
  "meta": { ... }
}
```

### Error Response
```json
{
  "success": false,
  "error": {
    "message": "Error message",
    "errors": ["Error details"]
  }
}
```

## Common Status Codes

- `200 OK` - Successful GET, PUT, DELETE
- `201 Created` - Successful POST
- `400 Bad Request` - Invalid request
- `401 Unauthorized` - Missing or invalid token
- `403 Forbidden` - Not authorized for this action
- `404 Not Found` - Resource not found
- `422 Unprocessable Entity` - Validation errors


#!/bin/bash
# Quick start script for local development

set -e

echo "🚀 Starting Diplomacy AI Spectator Platform (Local)"
echo ""

# Check if games folder exists
if [ ! -d "games" ]; then
    echo "❌ Error: games/ folder not found!"
    echo "   Copy your games data: cp -r /path/to/games ./games"
    exit 1
fi

# Check database
if ! psql -lqt | cut -d \| -f 1 | grep -qw diplomacy_ai; then
    echo "❌ Error: diplomacy_ai database not found!"
    echo "   Run: createdb diplomacy_ai"
    echo "   Then: psql -d diplomacy_ai -f database/schema.sql"
    exit 1
fi

# Start backend in background
echo "🔧 Starting backend..."
cd backend
if [ ! -f ".env" ]; then
    echo "DATABASE_URL=postgresql://$(whoami)@localhost/diplomacy_ai" > .env
    echo "CORS_ORIGINS=http://localhost:5173" >> .env
fi

python3 main.py &
BACKEND_PID=$!
cd ..

echo "✅ Backend started (PID: $BACKEND_PID)"

# Wait for backend
sleep 2

# Start frontend
echo "🎨 Starting frontend..."
cd frontend
npm run dev &
FRONTEND_PID=$!
cd ..

echo "✅ Frontend started (PID: $FRONTEND_PID)"
echo ""
echo "🎉 Platform running!"
echo "   Frontend: http://localhost:5173"
echo "   Backend:  http://localhost:8000"
echo ""
echo "Press Ctrl+C to stop"

# Trap Ctrl+C
trap "echo ''; echo '🛑 Stopping...'; kill $BACKEND_PID $FRONTEND_PID 2>/dev/null; exit" INT

# Wait
wait

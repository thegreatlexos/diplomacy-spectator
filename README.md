# Diplomacy AI Spectator Platform

Terminal-aesthetic web platform for viewing AI-played Diplomacy games with interactive timelines, tactical metrics, and event replay.

## Features

- 🎮 **Turn-by-turn game viewer** with map visualizations
- 📊 **Enhanced metrics display** - tactical scores, invalid orders, bounces, supports
- ⚡ **Event timeline** - key moments with instant replay
- 📈 **SC snapshots** - view power balance at any year
- 💬 **Press messages** - diplomatic communications (press games)
- 🤖 **AI-generated summaries** - per-turn strategic analysis
- 🎨 **Terminal aesthetic** - retro green-on-black styling

## Architecture

**Backend:** FastAPI (Python 3.12+)
**Frontend:** SvelteKit + Vite
**Database:** PostgreSQL
**Games Data:** 25 AI games (~500MB-1GB)

## Local Development

### Prerequisites

- Python 3.12+ with [uv](https://github.com/astral-sh/uv) package manager
- Node.js 18+
- PostgreSQL 14+

### Setup

1. **Clone repository**
```bash
git clone https://github.com/yourusername/diplomacy-spectator.git
cd diplomacy-spectator
```

2. **Set up games data** (not in git - copy separately)
```bash
# Copy games folder from your source
cp -r /path/to/games ./games
```

3. **Database setup**
```bash
# Create database
createdb diplomacy_ai

# Load schema
psql -d diplomacy_ai -f database/schema.sql

# Load game data
cd database
python3 load_games.py --games-dir ../games --db-url "postgresql://user@localhost/diplomacy_ai"

# Generate events
python3 generate_events.py --db-url "postgresql://user@localhost/diplomacy_ai"
```

4. **Backend**
```bash
cd backend

# Setup with uv
uv venv
uv pip install fastapi 'uvicorn[standard]' psycopg2-binary python-dotenv pydantic ruff

# Create .env
echo "DATABASE_URL=postgresql://user@localhost/diplomacy_ai" > .env
echo "CORS_ORIGINS=http://localhost:5173" >> .env

# Run
source .venv/bin/activate  # or: .venv\Scripts\activate on Windows
python main.py
# Backend runs on http://localhost:8000
```

**Code quality checks:**
```bash
# Lint
uv run ruff check .

# Format
uv run ruff format .
```

5. **Frontend**
```bash
cd frontend
npm install
npm run dev
# Frontend runs on http://localhost:5173
```

**Code quality checks:**
```bash
# Type check
npm run check

# Lint
npm run lint

# Format
npm run format
```

## VPS Deployment

See [DEPLOYMENT.md](DEPLOYMENT.md) for complete VPS deployment guide.

**Quick overview:**

1. Clone repo on VPS
2. rsync games folder separately: `rsync -avz games/ vps:/var/www/diplomacy-spectator/games/`
3. Set up PostgreSQL and load data
4. Build frontend: `npm run build`
5. Configure Nginx (serve frontend + proxy `/api` to backend)
6. Run backend as systemd service

## Project Structure

```
diplomacy-spectator/
├── backend/              # FastAPI server
│   ├── main.py          # API routes
│   ├── requirements.txt
│   └── .env.example
├── database/            # Schema and data loaders
│   ├── schema.sql       # PostgreSQL tables
│   ├── load_games.py    # Load games into DB
│   └── generate_events.py # Create timeline events
├── frontend/            # SvelteKit app
│   ├── src/
│   │   ├── routes/     # Pages
│   │   ├── lib/        # Components & utilities
│   │   └── app.html    # HTML template
│   └── package.json
└── games/              # Game data (gitignored, rsync separately)
    └── [game_id]/
        ├── visualizations/  # Turn images
        ├── orders/          # Move orders
        ├── press/           # Messages
        ├── summaries/       # AI analysis
        └── SCORING_REPORT.md


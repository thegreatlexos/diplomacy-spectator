# Backend Setup

FastAPI backend for Diplomacy AI platform with PostgreSQL connection pooling.

## Requirements

- Python 3.12+
- PostgreSQL 14+
- [uv](https://github.com/astral-sh/uv) package manager

## Setup

### 1. Install dependencies with uv

```bash
cd backend

# Create virtual environment and install dependencies
uv venv
uv sync
```

### 2. Configure environment

```bash
# Create .env file
cat > .env << EOF
DATABASE_URL=postgresql://user@localhost/diplomacy_ai
CORS_ORIGINS=http://localhost:5173
EOF
```

### 3. Run

```bash
# Activate virtual environment
source .venv/bin/activate  # or: .venv\Scripts\activate on Windows

# Run server
python main.py
```

Server runs on http://localhost:8000

## Development

### Linting and formatting

```bash
# Check code
uv run ruff check .

# Format code
uv run ruff format .

# Fix auto-fixable issues
uv run ruff check --fix .
```

### Database Connection Pooling

The backend uses `psycopg2.pool.SimpleConnectionPool` with:
- **Min connections:** 2
- **Max connections:** 10

Connections are managed via lifespan context (FastAPI startup/shutdown).

All route handlers use `try/finally` to ensure connections return to pool.

# Code Quality Improvements

## Summary

Added Python tooling (uv/ruff), TypeScript tooling (ESLint/Prettier/svelte-check), and database connection pooling to the Diplomacy AI Spectator platform.

## Changes Made

### Backend (Python)

**1. uv package manager + ruff linting**
- Added `backend/pyproject.toml` with ruff configuration
- Replaced pip with uv for dependency management
- Configured ruff for:
  - Line length: 100
  - Target: Python 3.12+
  - Linters: pycodestyle, pyflakes, isort, pep8-naming, pyupgrade, flake8-bugbear, comprehensions, datetimez, simplify
  - Formatting: double quotes, space indentation

**2. Database connection pooling**
- Replaced per-request `psycopg2.connect()` with `psycopg2.pool.SimpleConnectionPool`
- Pool config: 2-10 connections
- Lifecycle managed via FastAPI `lifespan` context
- All routes wrapped with `try/finally` to return connections to pool
- Prevents connection exhaustion under load

**3. Type annotations**
- Updated to Python 3.12 union syntax: `str | None` instead of `Optional[str]`
- Updated response models: `list[Game]` instead of `List[Game]`
- Removed unused imports

**Files changed:**
- `backend/main.py` — pool implementation, all routes updated
- `backend/pyproject.toml` — new file
- `backend/README.md` — new setup guide

### Frontend (TypeScript)

**1. TypeScript configuration**
- Added `frontend/tsconfig.json` with strict mode
- Enabled: `noUnusedLocals`, `noUnusedParameters`, `noFallthroughCasesInSwitch`, `noUncheckedIndexedAccess`
- Configured SvelteKit path aliases

**2. ESLint setup**
- Added `frontend/.eslintrc.cjs` with TypeScript + Svelte support
- Plugins: `@typescript-eslint`, `eslint-plugin-svelte`
- Rules: warn on `any`, error on unused vars (with `_` prefix ignore)

**3. Prettier formatting**
- Added `frontend/.prettierrc` with Svelte plugin
- Style: single quotes, 100 char line length, trailing commas

**4. npm scripts**
- `npm run check` — TypeScript type checking
- `npm run check:watch` — watch mode
- `npm run lint` — ESLint
- `npm run format` — Prettier

**Files changed:**
- `frontend/tsconfig.json` — new file
- `frontend/.eslintrc.cjs` — new file
- `frontend/.prettierrc` — new file
- `frontend/.eslintignore` — new file
- `frontend/package.json` — added scripts + dev dependencies
- `frontend/src/lib/gameUtils.ts` — fixed unused parameter warning
- `frontend/README.md` — new setup guide

### Documentation

**Updated:**
- `README.md` — added uv setup, code quality check commands
- `DEPLOYMENT.md` — updated backend setup to use uv + venv path in systemd service

## Testing

**Backend:**
```bash
cd backend
uv venv
uv pip install fastapi 'uvicorn[standard]' psycopg2-binary python-dotenv pydantic ruff
source .venv/bin/activate

# Passes all checks
ruff check main.py        # ✓ All checks passed
ruff format main.py       # ✓ Formatted
python -m py_compile main.py  # ✓ Syntax OK
```

**Frontend:**
```bash
cd frontend
npm install

# Type check & lint
npm run check   # (needs database for full check)
npm run lint    # ✓ 7 warnings (all `any` type warnings, non-blocking)
```

## Benefits

1. **Code consistency** — ruff + prettier enforce style automatically
2. **Type safety** — TypeScript strict mode catches errors at compile time
3. **Performance** — connection pooling prevents connection exhaustion (was creating new connection per request)
4. **Standards compliance** — matches your Python (uv/ruff) and TypeScript (strict, lint) standards
5. **Pre-commit ready** — `ruff check` and `npm run check && npm run lint` can run in CI/git hooks

## Breaking Changes

None. All changes are additive or internal refactoring. API contracts unchanged.

## Migration Notes

**For existing deployments:**
1. Install uv on VPS
2. Run `uv venv && uv pip install ...` in backend directory
3. Update systemd service to use `.venv/bin/python` (see DEPLOYMENT.md)
4. Restart backend service

**For local development:**
- Backend: use `uv pip install` instead of `pip install`
- Frontend: run `npm run check` before committing

## Future Improvements (Not Implemented)

- Health check endpoint (`/health`)
- Structured logging (JSON logs)
- Metrics endpoint (`/metrics`)
- CI/CD pipeline (GitHub Actions)
- Pre-commit hooks automation
- API request/response logging
- Database query performance monitoring

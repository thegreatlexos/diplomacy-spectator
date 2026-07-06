# Frontend Setup

SvelteKit frontend for Diplomacy AI platform with TypeScript, ESLint, and Prettier.

## Requirements

- Node.js 18+
- npm 9+

## Setup

```bash
cd frontend

# Install dependencies
npm install
```

## Development

### Run dev server

```bash
npm run dev
```

Frontend runs on http://localhost:5173

### Type checking

```bash
# Check types
npm run check

# Watch mode
npm run check:watch
```

### Linting

```bash
# Lint code
npm run lint
```

### Formatting

```bash
# Format code
npm run format
```

## Build

```bash
# Production build
npm run build

# Preview production build
npm run preview
```

Build output goes to `build/` directory.

## Pre-commit checks

Before committing, run:

```bash
npm run check  # Type check
npm run lint   # Lint check
```

Fix type errors and lint issues before pushing.

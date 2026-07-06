<script>
  import { onMount } from 'svelte';
  import { fetchGames, fetchGameModels } from '$lib/api';
  import { generateGameTitle, generateGameDescription, getGameHighlight } from '$lib/gameUtils';

  let games = [];
  let gamesWithDetails = [];
  let loading = true;
  let filter = 'all'; // all, gunboat, press
  let sortBy = 'recent'; // recent, name, duration

  onMount(async () => {
    try {
      games = await fetchGames();

      // Load models for each game to generate better titles
      gamesWithDetails = await Promise.all(
        games.map(async (game) => {
          try {
            const models = await fetchGameModels(game.game_id);
            return {
              ...game,
              displayTitle: generateGameTitle(game, models),
              description: generateGameDescription(game, models),
              highlight: getGameHighlight(game, models)
            };
          } catch (e) {
            return {
              ...game,
              displayTitle: generateGameTitle(game),
              description: generateGameDescription(game),
              highlight: null
            };
          }
        })
      );

      loading = false;
    } catch (error) {
      console.error('Failed to load games:', error);
      loading = false;
    }
  });

  $: filteredGames = gamesWithDetails
    .filter(game => {
      if (filter === 'gunboat') return game.mode === 'gunboat';
      if (filter === 'press') return game.mode === 'press';
      return true;
    })
    .sort((a, b) => {
      if (sortBy === 'recent') return b.game_id.localeCompare(a.game_id);
      if (sortBy === 'name') return a.displayTitle.localeCompare(b.displayTitle);
      return 0;
    });

  function toHex(num) {
    return '0x' + num.toString(16).toUpperCase();
  }
</script>

<svelte:head>
  <title>All Games // DIPLOMACY_AI_LAB</title>
</svelte:head>

<div class="games-page">
  <!-- Header -->
  <header class="header">
    <div class="header-content">
      <div class="logo">
        <a href="/" class="terminal-prompt glow-green">DIPLOMACY_AI_LAB</a>
        <span class="version">v2.0.1</span>
      </div>
      <nav class="nav">
        <a href="/games" class="active">GAMES</a>
        <a href="/about">ABOUT</a>
        <a href="https://alexandergroot.substack.com/p/i-taught-ai-to-play-diplomacy-it" target="_blank" rel="noopener">RESEARCH</a>
        <a href="https://github.com/thegreatlexos/diplomacy" target="_blank" rel="noopener">GITHUB</a>
      </nav>
    </div>
  </header>

  <main class="main">
    <div class="page-header">
      <h1 class="terminal-prompt glow-cyan">GAME ARCHIVE</h1>
      <p class="page-subtitle">
        Browse <span class="hex-value">{toHex(games.length)}</span> ({games.length} decimal) completed simulations
      </p>
    </div>

    <!-- Filters -->
    <div class="filters system-panel">
      <div class="filter-group">
        <span class="filter-label terminal-text">FILTER:</span>
        <button
          class="filter-btn"
          class:active={filter === 'all'}
          on:click={() => filter = 'all'}
        >
          ALL
        </button>
        <button
          class="filter-btn"
          class:active={filter === 'gunboat'}
          on:click={() => filter = 'gunboat'}
        >
          GUNBOAT
        </button>
        <button
          class="filter-btn"
          class:active={filter === 'press'}
          on:click={() => filter = 'press'}
        >
          PRESS
        </button>
      </div>

      <div class="filter-group">
        <span class="filter-label terminal-text">SORT:</span>
        <button
          class="filter-btn"
          class:active={sortBy === 'recent'}
          on:click={() => sortBy = 'recent'}
        >
          RECENT
        </button>
        <button
          class="filter-btn"
          class:active={sortBy === 'name'}
          on:click={() => sortBy = 'name'}
        >
          NAME
        </button>
      </div>
    </div>

    <!-- Games grid -->
    {#if loading}
      <div class="loading terminal-text glow-green">
        > LOADING GAME DATA<span class="cursor-blink"></span>
      </div>
    {:else if filteredGames.length === 0}
      <div class="no-games terminal-text">
        > NO GAMES FOUND
      </div>
    {:else}
      <div class="games-grid">
        {#each filteredGames as game}
          <a href="/games/{game.game_id}" class="game-card system-panel">
            <div class="game-header">
              <div class="game-title-display glow-cyan">{game.displayTitle}</div>
              <div class="game-badges">
                <span class="badge badge-{game.mode}">{game.mode.toUpperCase()}</span>
              </div>
            </div>

            <div class="game-description">
              {game.description}
            </div>

            {#if game.highlight}
              <div class="game-highlight glow-amber">
                ★ {game.highlight}
              </div>
            {/if}

            <div class="game-meta">
              <div class="meta-row">
                <span class="label">VICTOR:</span>
                <span class="value hex-value">{game.winner}</span>
              </div>
              <div class="meta-row">
                <span class="label">DURATION:</span>
                <span class="value">{game.end_year - game.start_year + 1} years</span>
              </div>
            </div>

            <div class="game-view-cta">
              <span class="terminal-text glow-green">> VIEW_REPLAY</span>
            </div>
          </a>
        {/each}
      </div>
    {/if}
  </main>
</div>

<style>
  .games-page {
    min-height: 100vh;
    background: var(--bg-primary);
  }

  /* Header - same as landing */
  .header {
    position: fixed;
    top: 0;
    left: 0;
    right: 0;
    background: var(--bg-secondary);
    border-bottom: 1px solid var(--border-color);
    z-index: 1000;
    backdrop-filter: blur(10px);
  }

  .header-content {
    max-width: 1400px;
    margin: 0 auto;
    padding: 16px 24px;
    display: flex;
    justify-content: space-between;
    align-items: center;
  }

  .logo {
    display: flex;
    align-items: center;
    gap: 12px;
    font-size: 18px;
    font-weight: 700;
  }

  .logo a {
    text-decoration: none;
  }

  .version {
    color: var(--text-dim);
    font-size: 12px;
  }

  .nav {
    display: flex;
    gap: 32px;
  }

  .nav a {
    font-size: 13px;
    font-weight: 500;
    transition: all 0.2s;
  }

  .nav a.active {
    color: var(--accent-green);
  }

  /* Main content */
  .main {
    padding: 100px 24px 60px;
    max-width: 1400px;
    margin: 0 auto;
  }

  .page-header {
    margin-bottom: 40px;
  }

  .page-header h1 {
    font-size: 48px;
    font-weight: 700;
    margin-bottom: 12px;
  }

  .page-subtitle {
    font-size: 16px;
    color: var(--text-secondary);
  }

  /* Filters */
  .filters {
    padding: 20px 24px;
    margin-bottom: 40px;
    display: flex;
    justify-content: space-between;
    align-items: center;
    flex-wrap: wrap;
    gap: 24px;
  }

  .filter-group {
    display: flex;
    align-items: center;
    gap: 12px;
  }

  .filter-label {
    font-size: 12px;
  }

  .filter-btn {
    padding: 8px 16px;
    background: transparent;
    border: 1px solid var(--border-color);
    color: var(--text-secondary);
    font-size: 11px;
    cursor: pointer;
    transition: all 0.2s;
    text-transform: uppercase;
    font-family: var(--font-mono);
  }

  .filter-btn:hover {
    border-color: var(--accent-green);
    color: var(--accent-green);
  }

  .filter-btn.active {
    background: var(--accent-green);
    color: var(--bg-primary);
    border-color: var(--accent-green);
  }

  /* Games grid */
  .games-grid {
    display: grid;
    grid-template-columns: repeat(auto-fill, minmax(350px, 1fr));
    gap: 20px;
  }

  .game-card {
    display: block;
    padding: 20px;
    transition: all 0.3s;
  }

  .game-card:hover {
    transform: translateY(-4px);
  }

  .game-header {
    margin-bottom: 16px;
  }

  .game-title-display {
    font-size: 16px;
    font-weight: 700;
    margin-bottom: 12px;
  }

  .game-description {
    font-size: 12px;
    color: var(--text-secondary);
    line-height: 1.6;
    margin-bottom: 12px;
  }

  .game-highlight {
    font-size: 11px;
    font-weight: 600;
    padding: 6px 10px;
    background: rgba(255, 191, 0, 0.1);
    border: 1px solid var(--accent-amber);
    margin-bottom: 12px;
    display: inline-block;
  }

  .game-badges {
    display: flex;
    gap: 8px;
    flex-wrap: wrap;
  }

  .badge {
    padding: 4px 8px;
    font-size: 10px;
    font-weight: 700;
    border-radius: 2px;
    text-transform: uppercase;
  }

  .badge-gunboat {
    background: var(--accent-amber);
    color: var(--bg-primary);
  }

  .badge-press {
    background: var(--accent-cyan);
    color: var(--bg-primary);
  }

  .badge-platform {
    background: var(--text-dim);
    color: var(--bg-primary);
  }

  .game-meta {
    margin-bottom: 16px;
  }

  .meta-row {
    display: flex;
    justify-content: space-between;
    font-size: 11px;
    margin-bottom: 6px;
  }

  .meta-row .label {
    color: var(--text-dim);
  }

  .meta-row .value {
    color: var(--text-primary);
    font-weight: 500;
  }

  .game-view-cta {
    padding-top: 16px;
    border-top: 1px solid var(--border-color);
  }

  .loading,
  .no-games {
    text-align: center;
    padding: 60px 20px;
    font-size: 18px;
  }

  @media (max-width: 768px) {
    .games-grid {
      grid-template-columns: 1fr;
    }

    .filters {
      flex-direction: column;
      align-items: stretch;
    }

    .filter-group {
      justify-content: center;
    }
  }
</style>

# The Director

> *"You're not surviving. You're broadcasting."*

A Project Zomboid **B41** mod that gives the zombie apocalypse a showrunner.
The Director watches your save like a producer watches ratings — and when
you've been safe too long, it sends a taunting *production note* over an
on-screen transmission, then makes the note come true with a directed horde.

See **[DESIGN.md](DESIGN.md)** for the full concept and the viral strategy.

## Status

**v0.2 — not yet tested in-game.** The Lua is written against the B41 API but
three calls need a verification pass on a real install, all flagged with
`VERIFY` comments in the source:
- `addZombiesInOutfit` spawn signature (`TheDirector_Beats.lua`)
- `addSound` worldsound signature for the lure beat (`TheDirector_Beats.lua`)
- `getStats():getNumVisibleZombies()` as the threat read (`TheDirector_Core.lua`)

## What works (by design)

- **Tension engine** — rises while you're safe (no visible zombies, no recent
  kills), drains while you're in danger. Turtling bores the Director.
- **Beat variety** — at peak tension the Director fires one of: a directed
  **horde**, a sound **lure** (drags nearby zombies to you), a lone **guest**
  spawned at your back, or a **false lull** (forced quiet, then a guaranteed
  hard strike). More beats unlock in later Acts.
- **The Season arc** — survival is a season of TV in three escalating Acts that
  widen the parameters over in-game weeks, building to a one-time **finale**.
  A persistent **ratings** stat (player ModData) tracks the content you produce.
- **Cold-dread voice** — clinical, surveillance-horror taunts; pure antagonist,
  never helps. Banks organized by category for easy iteration.
- **Transmission overlay + on-air HUD** — cinematic typewriter banner and a
  blinking REC/ratings indicator. Pure ISUI, no art.
- **Sandbox options** — master toggle, four intensity tiers (Mellow →
  Sweeps Week), taunt/horde/HUD toggles, horde size.

## Install (local testing)

1. Copy the `TheDirector/` folder into:
   - Windows: `%USERPROFILE%\Zomboid\mods\`
   - Linux: `~/Zomboid/mods/`
2. Launch PZ → **Mods** → enable **The Director**.
3. Start a sandbox game. Tune under **Sandbox Options → The Director**.
4. To test fast: set Intensity to *Sweeps Week*, find a safe spot, and wait.

## Repo layout

```
TheDirector/
  mod.info
  media/
    sandbox-options.txt
    lua/
      shared/Translate/EN/Sandbox_EN.txt
      client/TheDirector/
        TheDirector_Content.lua        towns, time helpers, taunt banks
        TheDirector_Transmission.lua   the on-screen transmission overlay
        TheDirector_Hud.lua            blinking REC / ratings indicator
        TheDirector_Beats.lua          beat registry (horde/lure/guest/lull/finale)
        TheDirector_Season.lua         Acts + ratings (persistent ModData)
        TheDirector_Core.lua           tension engine, beat selection, finale
DESIGN.md                              concept, strategy, roadmap
```

## Workshop packaging (later)

Steam Workshop expects a wrapper: a top-level folder containing `preview.png`,
`workshop.txt`, and `Contents/mods/TheDirector/`. We'll add that when we're
ready to publish — for now the repo holds the mod itself.

## Roadmap

- v0.2 — beat variety (power cuts, "guest star" tough zombie, fake lulls),
  context-aware taunts.
- v0.3 — "Season" arc with escalating acts and a finale; a visible ratings stat.
- v0.4 — multiplayer (server-authoritative Director) + B42 port.

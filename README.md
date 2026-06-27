# The Director

> *"You're not surviving. You're broadcasting."*

A Project Zomboid **B41** mod that gives the zombie apocalypse a showrunner.
The Director watches your save like a producer watches ratings — and when
you've been safe too long, it sends a taunting *production note* over an
on-screen transmission, then makes the note come true with a directed horde.

See **[DESIGN.md](DESIGN.md)** for the full concept and the viral strategy.

## Status

**v0.1 skeleton — not yet tested in-game.** The Lua is written against the
B41 API but a few calls (zombie spawning, the "visible zombies" threat read)
need a verification pass on a real install. They're flagged with `VERIFY`
comments in the source.

## What works (by design)

- **Tension engine** — rises while you're safe (no visible zombies, no recent
  kills), drains while you're in danger. Turtling bores the Director.
- **Beats** — when tension peaks, a transmission taunt fires, then a horde
  spawns just off-screen and arrives.
- **Transmission overlay** — cinematic typewriter banner, pure ISUI, no art.
- **Sandbox options** — master toggle, four intensity tiers (Mellow →
  Sweeps Week), taunt/horde toggles, horde size.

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
        TheDirector_Content.lua        towns + taunt bank (the writing)
        TheDirector_Transmission.lua   the on-screen overlay
        TheDirector_Core.lua           tension engine + beat firing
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

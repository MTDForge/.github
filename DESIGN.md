# The Director — Design Doc

> *"You're not surviving. You're broadcasting."*

A Project Zomboid (B41) mod that gives the apocalypse a showrunner.

---

## The one-sentence hook

The Knox Event is a TV show, and you're the star who doesn't know they're on
air. **The Director** watches your save like a producer watches ratings. When
you've been safe too long, it sends a *production note* over an on-screen
transmission — then makes the note come true.

## Why this goes viral (the actual strategy)

Viral PZ mods don't win on features; they win on **shareable moments + a hook
legible from a thumbnail**. The all-time breakouts (Superb Survivors, Bandits)
went viral because they manufacture emergent drama solo players can't otherwise
get. We're copying the *mechanism*, not the content:

1. **Manufactured clip moments.** Every Director "beat" is a mini-story: a
   taunt that references your real deeds, a beat of dread, then the payoff
   (the horde). That's a 15-second clip with setup and punchline built in.
2. **A hook you can put in a title.** "This mod talks to you and then tries to
   kill you" / "The zombie apocalypse has a producer and he hates my ratings."
3. **Streamer-shaped.** Streamers perform for an audience. A mod that treats
   them as *unknowing on-air talent* is tailor-made for them to react to. The
   meta-joke is the marketing.
4. **Zero art dependency.** Pure Lua + text overlay. We ship fast, iterate on
   the *writing* (the viral payload) instead of waiting on a 3D artist.

## Core loop

```
        ┌─────────────────────────────────────────────┐
        │  TENSION rises while you're SAFE             │
        │  (no visible zombies, no recent kills,       │
        │   well-fed = "the audience is bored")        │
        └───────────────────────┬─────────────────────┘
                                 │ crosses threshold
                                 ▼
        ┌─────────────────────────────────────────────┐
        │  BEAT fires:                                 │
        │   1. TRANSMISSION (a taunt, your real stats) │
        │   2. DIRECTED HORDE (spawned off-screen,     │
        │      routed at you)                          │
        └───────────────────────┬─────────────────────┘
                                 │ tension drains while
                                 ▼  you fight = "good TV"
                          (loop repeats)
```

The genius of "tension rises while safe" is that it **punishes turtling**, the
single most boring playstyle, and rewards the dramatic risk-taking that makes
good clips. The mod's incentives and the virality incentives are the same.

## The Director's voice (the soul — needs your hand)

Production/ratings register. Cold, amused, never cartoonish. Examples:

- *"Day {days} and {town}'s still standing? The audience is drifting. Let's fix that."*
- *"{kills} confirmed kills. Reruns don't get renewed. Give them a finale."*
- *"You've been off-camera too long. Smile — you're live."*
- *"Test audiences found Act Two 'slow.' I'm sending notes. The notes have teeth."*
- *"Cut to commercial. When we're back: everything you love, on fire."*

Tokens available to lines: `{days}`, `{kills}`, `{town}`.

## Scope ladder

- **v0.1 (this skeleton):** Tension engine, directed-horde beat, transmission
  overlay, sandbox intensity options. SP-first.
- **v0.2:** Beat variety (not just hordes — power cuts, "guest star" lone tough
  zombie, fake-safety lulls). Taunt context awareness (low health, night,
  first death of a friend in MP).
- **v0.3:** "Season" arc — escalating act structure over in-game weeks, a
  finale event. A persistent "ratings" stat the Director reacts to.
- **v0.4:** MP support (Director as authoritative server logic), B42 port.

## Open creative decisions (yours to drive)

1. **Name & tagline.** "The Director" is the working title. Alternatives:
   *Prime Time*, *On Air*, *Sweeps*, *Ratings*.
2. **Tone dial.** Pure dread vs. dark comedy vs. 50/50. This sets the writing.
3. **Does the Director ever *help*?** A producer protecting their star (a supply
   drop before a big beat) adds whiplash and makes it less one-note.

## Known engineering risks (must verify in-game)

- `addZombiesInOutfit` spawn signature — the #1 thing to test on a real install.
- `getStats():getNumVisibleZombies()` as the "threat" signal — confirm it
  reflects what we want.
- Town coordinate lookup is approximate; refine against real B41 map cells.

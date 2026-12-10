# dev-system-evolution

A NetLogo model: a simple animation of a development system on one local machine evolving into a finished system as pipeline integrations ship.

## The world

Four environments, left to right:

- **AI SHELL** (blue) — where integrations are born
- **DEV SERVER** (green)
- **MASTER** (yellow) — the gate: integrations wait here while they are tested
- **SUB ENV** (red) — the last stop before shipping out the right edge

Little white dots are pipeline integrations. Each one is born in the AI shell, travels to the dev server, waits at the master env for testing, moves into the sub env, and ships out the right edge. Every shipped integration earns money.

The lines between environments are paths: the more integrations flow across a path, the thicker it gets.

## How the system evolves

The system matures as integrations ship:

- **scaffolding** — under 10 shipped
- **wiring** — under 30
- **gated** — under 60
- **finished** — 60+ shipped

When it reaches finished, the paths turn green.

## How to use it

Open `dev-system-evolution.nlogo` in [NetLogo Web](https://www.netlogoweb.org/launch#https://raw.githubusercontent.com/MrCraftyHNM/dev-system-evolution/main/dev-system-evolution.nlogo) (or in desktop NetLogo). Press **setup**, then **go**.

- **release-rate** — how often new integrations arrive. Turn it up and watch the master env jam.
- **gate-strictness** — how many ticks an integration waits at the master env for testing. Turn it up and the queue at the master grows; turn it to 0 and everything flies through untested.
- **value-per-integration** — dollars earned per shipped integration.

The money monitor is the point: a system that can swallow frequent releases without jamming is a system that keeps earning.

## Verified run (2026-12-10)

Built and run in NetLogo Web: 952 ticks, 254 integrations shipped, $2,540 earned, system reached **finished**, 14 still in flight.

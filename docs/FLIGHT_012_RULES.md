# Above All flight 0.12.0

## Survival

Free Flight, Assist, local boss trials and their Flight Lab rehearsals start with three hidden lives. Training keeps its existing lesson rules. Ranked and verified online raids keep their server-issued rules.

Existing invulnerability and pickup Shield resolve before a base life can be lost. The first two unprotected hits grant 90 ticks (1.5 seconds) of grace. Ignored hits do not renew grace, and normal waves never restore base lives. Depleting the last life uses the existing lethal-hit branches for Crossbreed, Capybara, or the one-use practice rescue when eligible. Crossbreed and Capybara still share the first rescue. An authorized reward revive restores three base lives and retains spent bonus protections. The separate practice rescue retains its previous single-hit protection and leaves base lives empty.

A successful boss defeat restores missing base lives immediately. If another committed hit is resolved later in the same tick, that hit sees the restored lives. The boss defeat does not reset Shield, grace, or any consumed rescue. The HUD shows live score and coins. A brief edge vignette accompanies each life loss, and a green aura accompanies restoration. Shake lasts up to 13 ticks and only offsets the gameplay drawing. The HUD, touch-relative steering and collision coordinates remain fixed. Reduced motion retains the edge and healing cues.

## Boss targeting

- Target samples are 12 simulation ticks old. Positional tracking usually lasts 48 boss updates and moves at most 2.4 logical pixels per update on the first encounter, rising to 4.0 by the ninth. Acceleration is capped at 0.34 logical pixels per update squared. Existing slow effects still affect the boss update rate.
- Normal volleys aim at the delayed sample. The existing wind projectile also uses it. Its horizontal velocity changes by at most four logical pixels per second per normal-rate update toward its capped horizontal target.
- The lock lasts 30–39 boss updates in standard play, or up to 44 with Assist. Committed collision geometry stays fixed through impact. Existing physical motion along the committed paths continues. The signature recovery window uses the original 50–67 tick values without subtracting the old layered-fire shortcut. Early encounters add 16 ticks of scheduling space, tapering to four.
- The lock check evaluates existing projectiles, active meteors, already-locked meteor warnings, signature geometry and steering restrictions. A later layered volley must leave the reserved escape path open. Unsafe candidates can be deferred or dropped by the existing scheduling gate. Barrage still deliberately locks the Guardian and grants no immunity.

The earlier [power-up rules](FLIGHT_011_RULES.md) still apply. Boss HP, rotation, attack identity, phase requirements, prices and Ricochet values retain their prior definitions.

## Replay and run records

Local replays carry `flight-0.12.0`. Their checked results include base lives, grace, last restoration tick and limited-protection state. The verifier routes archived rules through their existing behavior. Online issuance and verification remain on `flight-0.9.2`.

Completed and revived finishes use the established settlement flow. Interrupted flights return directly to Home. Their history includes the checkpointed ruleset and defeated-boss count when present. Older checkpoints load without those fields. A hard interruption can still lose coins earned after the latest durable checkpoint, normally up to 12 ticks.

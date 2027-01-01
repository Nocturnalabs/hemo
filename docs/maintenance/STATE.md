# State

- Cycle: 6 (2027-01-02, mode FEATURE: IDEA-003; no audit)
- Version: 0.10.0

## Areas

| Area | Last audit | Notes |
|---|---|---|
| `engine/vein` export, batches, ratios, command line | Cycle 1 | |
| `engine/skin` drawing, clips, pictures | Cycle 1 | Shapes with NaN, infinite and huge sizes do no harm |
| `engine/voice` sound, subtitles, text | Cycle 1 | |
| `engine/eye` studio | Cycle 1 | The page has no automatic tests |
| `engine/heart`, `engine/muscle` | Cycle 1 | Read only; nothing found |
| `engine/bone` characters, `engine/bone/speech.blood` | Cycle 4 | 1500 characters with random looks and poses did no harm |
| `engine/lung` cameras, worlds, rooms, weather | Cycle 4 | 500 random worlds and cameras did no harm |
| `.claude/skills`, `docker`, `studio.ps1` | Never | |

## Commands

- `blood check --all-errors`, `blood test --engine native`, `blood lint`
- `blood build <film>.main -o out/<film>.exe`, then `out/<film>.exe -o out/<film>.mp4`
- `docker build --target test .` before every push: Linux has an older FFmpeg, which behaves differently. GitHub runs the same on every push to `main`.

## Baseline

- Start of cycle 1 (`dc648be`): 87 tests passed, 25 lint notes.
- End of cycle 1: 91 tests passed, the same 25 lint notes, all seven films byte-identical.
- End of cycle 2: 93 tests passed on Windows and Linux, the same 25 lint notes, all seven films byte-identical.
- End of cycle 3: 94 tests passed on Windows and Linux, the same 25 lint notes, all seven films byte-identical.
- End of cycle 4: 97 tests passed on Windows and Linux, the same 25 lint notes, all seven films byte-identical.
- End of cycle 5: 99 tests passed on Windows and Linux, the same 25 lint notes, all seven films byte-identical.
- End of cycle 6: 101 tests passed on Windows and Linux, the same 25 lint notes, all seven films byte-identical.

## Next

- Decide on BUG-013.
- Audit `.claude/skills`, `docker` and `studio.ps1`.

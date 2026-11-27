# RX 7600 baseline

Our working fork is based on [Belobug/VIctory-Belobug-AMD](https://github.com/Belobug/VIctory-Belobug-AMD),
branch `a-publier`, commit `4eb6cfdf9e61cb112f1f811344ec0dd309eddd6c`,
checked on 2026-11-27. The development PC has a Ryzen 7 5800XT,
Radeon RX 7600 with 8 GB VRAM, and 32 GiB RAM.
Local gameplay performance has not been measured yet.
`a-publier` is the upstream default branch. Its head is dated 2026-11-26;
`main` is dated 2026-11-25 and has diverged, so it is not an interchangeable
update source. Track `upstream/a-publier` when integrating later fixes.

## Base selection

Belobug is the selected development base. Its recent merged fixes include:

- PR #324: prevent AMD compiler crashes when shader size queries are reused.
- PR #354: keep descriptor synchronization parts disjoint.
- PR #351: diagnose directly indexed heap and root-signature refusal.
- PR #348: distinguish local VRAM usage, OS budget and dedicated capacity.
- PR #343: validate memory during stack unwinding.
- PR #295: optional PC-style keyboard and mouse input.

These are present in the selected commit; none is claimed as our own work.
Preserve upstream history, license, credits and an easy upstream comparison path.

Public reports from other forks were also considered. They do not establish a
universal performance ranking: hardware, scenes, draw counts and settings differ.
Belobug reports about 22 FPS on a 24 GB RX 7900 XTX and recommends 64 GB system RAM;
that number does not predict this PC's performance. Dark VIctory's single-machine
RX 6600 result is a useful reference, but is not our working base. Vilocity's higher
reported frame rates were measured on an RTX 5080 and Ryzen 9 9950X3D.

## Initial profile

- Optimized diagnostic build, pinned Rust toolchain.
- Series S console profile, original presentation path, ray tracing off.
- No external FidelityFX SDK or frame generation required.
- Upstream's automatic VRAM limits, including its 512 MiB buffer-copy budget
  on adapter budgets at or below 12 GiB; no extra texture staging override.
- Upstream's normal launcher switches, plus its PC-style keyboard/mouse option.
- Renderer port experiments remain upstream opt-in switches, pending an actual
  baseline and correctness comparison on the 8 GB card.
- The existing upstream Series X default is retained when its launcher is used
  directly; `-ConsoleProfile series-s` is now an explicit supported option.

These are starting values, not measured improvements. Do not publish FPS claims
until a repeatable local run exists. Keep game files, shader caches, saves,
captures and raw logs outside the repository. Local paths are ignored by Git.

## Commands

```powershell
.\scripts\rx7600.ps1 -Mode Build
.\scripts\rx7600.ps1 -Mode Check -Exe 'D:\your-game-folder\game_scarlett_master.exe'
.\scripts\rx7600.ps1 -Mode Prepare -Exe 'D:\your-game-folder\game_scarlett_master.exe'
.\scripts\rx7600.ps1 -Mode Play -Exe 'D:\your-game-folder\game_scarlett_master.exe'
```

Copy `victory.example.toml` to the ignored `victory.toml` and set external paths.
On the development PC, the ignored `Start-RX7600.ps1` wrapper supplies those paths:
`-Mode Check`, `-Mode Prepare`, or `-Mode Play`. Add `-Safe` for upstream's diagnostic
comparison profile, or `-Plan` to print settings without building or executing.

The launch preflight requires at least 8 GiB of currently available RAM and
24 GiB of commit headroom. This is a launch guard, not a claim that these amounts
guarantee successful gameplay. It does not resize the Windows page file or close
applications automatically.

## First measurement

Check the executable and configuration, prepare shaders, then compare ordinary
and Safe runs in the same scene. Record commit, driver, console profile, actual
render size, cold/warm caches, frame-time median and p95, draw count, dropped draws,
RAM/commit and VRAM peaks, and session duration and outcome. Keep raw logs outside
the repository; commit only a numerical summary. Change one renderer setting at
a time and confirm image correctness before accepting a speed gain.

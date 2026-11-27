# Development scope

This fork targets an RX 7600 with 8 GB VRAM and 32 GiB system RAM.
Read `docs/rx7600-baseline.md` and `docs/asset-policy.md` before changes.

- Keep game files, derived assets, caches, captures, saves and raw run logs outside
  this repository. Local machine paths belong in ignored configuration.
- Retain the upstream history, license and credits.
- Keep performance experiments behind a switch. Compare the same scene and
  correctness before making any new setting the default.
- Start from Series S without ray tracing or frame generation. Preserve an
  upstream comparison path and support `-Safe` for diagnosis.
- Prefer a small, measured change to importing a collection of untested patches.
- Validate changes with the relevant Rust tests, a diagnostic build, PowerShell
  parsing and launcher checks when affected, and `cargo xtask policy`.
- Install the existing commit hook with `cargo xtask install-hooks`.

# Surge Arena (P3 MMO)

A native MMO server written in Pascal using the [`p3`](https://github.com/MrLuis/p3) LLVM-backed Pascal compiler, implementing the frozen v1 core contract (`docs/CORE.md`, `docs/PROTOCOL.md`) plus **Surge Arena** gameplay extensions (`0xA1–0xA5`).

## Game Overview
* **Surge & Charges:** `USE` (`Space` / `T`) rolls core outcomes, awards Surge Score, and builds up to 5 **Charges** while upgrading your aura tier (`flags` bits `0–2`).
* **Shockwave (`Q` / Left-Click):** Spend 1 Charge to fire an 80-unit shockwave (`0xA2`), tagging nearby players/bots for bonus Surge Score and broadcasting a visible pulse ring.
* **Proximity Chat (`Enter`):** Chat (`0xA1`) with players within 150 units, rendered as floating bubbles and in the chat log.
* **Live Top-5 Leaderboard (`0xA5`):** Broadcast every 2 seconds.

## Stack & Optimizations
* **Language:** Object Pascal (`--mode=objfpc -O3`) compiled to native machine code via `p3` + LLVM.
* **UDP Transport:** 16 dedicated per-port IO threads (`poll` + `recvfrom` / Linux `recvmmsg`), stateless cookie handshake, and `sendmmsg` batching on Linux.
* **Socket buffers:** 32 MB send / 16 MB receive per port. `setup.sh` (run as root after `ops/tune-linux.sh`, sysctl only) raises `net.core.wmem_max` / `rmem_max` to 64 MB so the kernel grants them; the startup line logs the sizes actually granted.
* **Parallel Fan-Out:** Multi-worker visibility & datagram packing across CPU cores over a 50×50-unit intrusive spatial grid (`200×200` cells) with stamp-based `O(1)` visibility tracking.
* **Formal verification (development only):** `verify.sh` runs `p3 verify` (with z3 or cvc5) over the sources. The routines with `requires`/`ensures` contracts are proved for every input: the late-tick skip's token bucket (stays in range, each skip paid for, never two in a row), the slot allocator (free list in bounds, valid slot handed out), the grid liveness check and the session-map lookup (indices in range), and the USE roll (no overflow, valid outcome and reward). Needs p3 0.1.5-rc.2 or later, the version `install.sh` installs. Contracts are off in the release build, so the machine code is unchanged.
* **Late-tick skip (off by default):** with `P3MMO_SKIP_LATE_MS=<ms>`, a tick that *starts* at least that late is still simulated but not sent, so every player misses that one `TICK_END` and the loop is back on the 50 ms schedule instead of sending a burst of late ticks. Reliable frames (USE results, chat, hotspot) stay queued and go out with the next tick. Capped at 0.3% of ticks (token bucket), never two ticks in a row. Pending the rules question in challenge issue #21.

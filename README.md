# AHB3-Lite Memory Slave — UVM Verification Project

A complete UVM-based Design Verification environment for the [`ahb3lite_memory`](https://github.com/RoaLogic/ahb3lite_memory) IP (RoaLogic), built from scratch: custom driver, monitor, scoreboard, coverage model, and a directed + randomized test suite. Two real RTL/testbench bugs were found, root-caused via waveform analysis, and fixed during the course of this work.

---

## 1. DUT Under Test

- **RTL:** `ahb3lite_sram1rw.sv` (RoaLogic `ahb3lite_memory`), instantiating a generic inferred single-port RAM (`rl_ram_1r1w` / `rl_ram_1r1w_generic`)
- **Protocol:** AMBA AHB-Lite
- **Parameters used:** `HADDR_SIZE = 32`, `HDATA_SIZE = 32`, `MEM_DEPTH = 1024` words (4 KB total, address range `0x000`–`0xFFC`)
- **Technology:** `GENERIC` (simulation-only inferred memory, no vendor primitive)

---

## 2. Tools

- Simulator: **Questa/ModelSim 10.7c**
- Methodology: **UVM 1.2**
- Coverage: Questa functional coverage (`covergroup`/`coverpoint`/`cross`), merged via `vcover merge -testassociated`, viewed as HTML (`vcover report -html`)

---

## 3. Folder Structure

```
ahb3lite_memory-master/
├── rtl/verilog/
│   └── ahb3lite_sram1rw.sv          # DUT top (AHB-Lite wrapper + RAM instantiation)
├── tb/
│   ├── ahb_if.sv                    # AHB-Lite virtual interface, incl. reset-pulse helper task
│   └── tb.sv                        # Testbench top: clock/reset gen, DUT + interface binding
├── uvm/
│   ├── agent/
│   │   ├── ahb_driver.sv            # Pipelined address/data-phase driver
│   │   └── ahb_monitor.sv           # Pipelined address/data-phase monitor
│   ├── configuration/               # Agent/env config objects
│   ├── env/
│   │   ├── ahb_scoreboard.sv        # Per-beat expected-vs-actual data/address checker
│   │   └── ahb_coverage.sv          # Functional coverage model (uvm_subscriber)
│   ├── seq/
│   │   ├── ahb_seq_item.sv          # Transaction: hburst/hsize/haddr/wdata_q/busy_q/build_beats()
│   │   ├── ahb_base_seq.sv
│   │   ├── ahb_incr_seq.sv, ahb_incr4_seq.sv, ahb_incr16_seq.sv
│   │   ├── ahb_wrap4_seq.sv, ahb_wrap16_seq.sv, ahb_wrap16_align_seq.sv
│   │   ├── ahb_single_seq.sv
│   │   ├── ahb_cross_boundary_seq.sv
│   │   ├── ahb_raw_hazard_seq.sv
│   │   ├── ahb_busy_seq.sv
│   │   ├── ahb_boundary_seq.sv
│   │   ├── ahb_back_to_back_seq.sv
│   │   ├── ahb_reset_seq.sv, ahb_reset_read_seq.sv
│   │   ├── ahb_hresp_check_seq.sv
│   │   ├── ahb_incr_short_seq.sv
│   │   ├── ahb_random_regression_seq.sv
│   │   └── ahb_unaligned_word_seq.sv
│   └── tests/                       # One ahb_<name>_test per sequence above
├── sim/
│   └── run.do                       # Compile + elaborate + single-test run script
├── coverage_runs/                   # Per-test .ucdb, merged_final.ucdb, HTML report
└── run_regression.py                # Python regression runner (compile once, run all tests,
                                      # retry on known DPI-load failure, merge coverage,
                                      # report uncovered bins)
```

---

## 4. Verification Architecture

**Pipelined driver/monitor, matching the DUT's 1-cycle address/data-phase overlap.** Both `ahb_driver` and `ahb_monitor` run two parallel threads (`fork...join`):

- **Address-phase thread:** drives (or samples) `HADDR`/`HTRANS`/`HWRITE`/etc. one beat ahead, handing each completed beat to the data-phase thread via a depth-1 `mailbox` the instant its own address phase finishes.
- **Data-phase thread:** waits for the beat via the mailbox, drives `HWDATA` (writes) or samples/masks `HRDATA` (reads) on the next `HREADY`-qualified clock edge, and pushes results into `wdata_q` / `rdata_q` / `hresp_q`.

**Byte-lane handling:** for `HSIZE < word`, both driver and monitor shift/mask data into the correct lane based on `HADDR[1:0]` (or `[1]` for halfword) — required because AHB-Lite slaves always present the *full* word on `HRDATA`/`HWDATA`; byte selection is a master-side responsibility.

**WRAP address generation:** `ahb_seq_item::gen_wrap_addrs()` computes the wrap window from `HSIZE`/burst length and increments/wraps independently of whether the start address is window-aligned (AHB allows an unaligned WRAP start; only the window itself must be aligned).

**Scoreboard:** per-beat expected-vs-actual check on address and (masked) data, using an independently-generated reference — not the driver's own log — so driver-side bugs can't self-mask as false passes.

---

## 5. RTL/Testbench Bugs Found

### Bug 1 — WRAP-burst address look-ahead off-by-one (RTL)
**File:** `ahb3lite_sram1rw.sv`
**Symptom:** WRAP4 read returned another beat's data instead of its own, only on the first beat of certain unaligned bursts; masked-data mismatch confirmed via scoreboard, not just a waveform artifact.
**Root cause:** `raddr` was computed as `nxt_adr` (the *next* beat's pre-computed address) once past the 2nd beat of any burst (`!was_ahb_noseq && !ahb_noseq`), instead of the current `HADDR`. From beat 3 onward, every read/write silently targeted one beat ahead of where it should have.
**Evidence:** Cycle-by-cycle trace of `raddr`/`waddr`/`we`/`nxt_adr` against a WRAP4 write burst showed slot `0x0ee` (word-aligned "true home" of beat 3) never written at all — beat 3's data landed in beat 4's slot instead, and beat 4's data wrapped into beat 1's slot. Two of four beats' errors happened to self-cancel on read-back (each slot ended up holding *some* valid-looking data, just the wrong one, coincidentally matching a *different* beat's value written to that same slot) — only the beat without a compensating error surfaced as a scoreboard mismatch.
**Fix:** `assign raddr = HADDR[MEM_ABITS_LSB +: MEM_ABITS];` — removed the look-ahead entirely; `HADDR` already reflects the correct address every cycle, for every beat.
**Verified:** WRAP4 (byte/halfword/word, aligned + unaligned start), WRAP16 (aligned + unaligned start), full INCR regression, 2× randomized regression (358 beats combined) — all 0 errors post-fix.

### Bug 2 — Unlabeled `disable fork` killing sibling processes (Testbench, monitor)
**File:** `ahb_monitor.sv`
**Symptom:** After adding reset-detection to the monitor, *every* transaction in a test — including ones with no relation to reset — silently failed to publish to the scoreboard (`0 beats checked`).
**Root cause:** An unlabeled `disable fork` inside a per-loop-iteration reset race killed **all** live descendant processes of the enclosing task, not just the two branches of that specific race — including unrelated `fork...join_none`-spawned `close_txn()` calls still pending from earlier loop iterations.
**Fix:** Named every such fork block (`fork : reset_race_ap ... disable reset_race_ap;`) so `disable` scopes only to its own branches.
**Verified:** Re-ran `ahb_reset_read_test` — legitimate transactions correctly publish again; only the genuinely reset-interrupted transaction is (correctly) dropped.

### Minor findings
- **`bit busy_q[$]` truncation:** 1-bit queue element silently truncated multi-cycle BUSY counts (`2 → 0`). Fixed by widening to `int busy_q[$]`.
- **Reset-pulse task race:** `assert_reset_pulse()` starting mid-clock-cycle with a blocking assignment caused an off-by-one on the number of low cycles actually held. Fixed with an edge-aligned `@(posedge HCLK)` start and nonblocking (`<=`) assignments.
- **`data_phase_thread`/`data_phase_monitor` had no reset awareness:** a beat already handed off before a mid-burst reset would complete anyway. Fixed by racing the data-phase completion wait against `@(negedge HRESETn)` in both driver and monitor, discarding in-flight beats on reset.
- **Unaligned word-transfer byte drop (RTL, `gen_be()`):** `full_be[BE_SIZE-1:0] << haddr_masked` truncates the shifted-out top bit, silently dropping byte-lane-0's write-enable for a word-size transfer at a non-word-aligned address. Reproduced only by deliberately bypassing the sequence item's own alignment constraint (`rand_mode(0)`) — confirms the testbench's normal randomization cannot generate this AHB-illegal input on its own. Documented, not fixed (low severity, spec-illegal input).

---

## 6. Test List & Motivation

| Test | Motivation |
|---|---|
| `ahb_incr_test` | Baseline INCR burst (random 4–10 beats), all 3 `HSIZE` values — establishes byte-lane masking and pipelined driver/monitor handoff are correct. |
| `ahb_incr4_test`, `ahb_incr16_test` | Fixed-length INCR variants — confirms `build_beats()`'s beat-count logic and burst-close conditions for known-length bursts. |
| `ahb_wrap4_test`, `ahb_wrap16_test` | WRAP burst correctness, including unaligned-start wrap-around — **found Bug 1**. |
| `ahb_wrap16_align_test` | Directed aligned + unaligned WRAP16 start, closing the last open `cx_wrap_align` coverage bins. |
| `ahb_single_test` | Single-beat transfer, simplest case, isolates address/data-phase handoff from burst-length logic. |
| `ahb_cross_boundary_test` | Deliberately mid-word start so a burst straddles a word boundary — confirms byte-masking survives a boundary crossing. |
| `ahb_raw_hazard_test` | Same-address write-then-immediate-read (and a negative different-address case) — targets the RTL's `contention`/`use_local_dout` bypass path directly instead of hoping random stimulus hits it. |
| `ahb_busy_test` | HTRANS=BUSY wait-state insertion mid-burst — found and fixed 3 separate driver bugs in the process (bit-truncation, `put()` ordering, spurious duplicate SEQ on the bus). |
| `ahb_boundary_test` | First/last valid memory address, and an INCR4 burst landing exactly on the last word — memory-range edge behavior. |
| `ahb_back_to_back_test` | Two different burst types (WRAP4 → INCR4) with zero idle gap between them — stresses pipeline/state-leakage at a burst-type transition, the same class of boundary that produced Bug 1. |
| `ahb_reset_test` | Mid-*write*-burst reset, verifying clean abort and recovery. |
| `ahb_reset_read_test` | Mid-*read*-burst reset (different code path: `rdata_q`, not `wdata_q`) — **found Bug 2**. |
| `ahb_hresp_check_test` | Sweeps all burst types/sizes to close `HRESP=OKAY` coverage; confirmed `HRESP=ERROR` is architecturally unreachable (`assign HRESP = HRESP_OKAY;` hardcoded in RTL) and marked as `ignore_bins` rather than chased indefinitely. |
| `ahb_incr_short_test` | Directed `incr_len=1` and `incr_len=2` — the default random seq (`$urandom_range(4,10)`) could never reach the `short_burst` coverage bin. |
| `ahb_random_regression_test` (×2 seeds) | Untargeted, high-volume randomized mix of all 6 burst types/sizes/addresses — catches interactions no directed test specifically targets. 358 beats combined, 0 errors, no new failures. |
| `ahb_unaligned_word_test` | Deliberately AHB-illegal input (word transfer, unaligned address) via `rand_mode(0)` bypass — found and root-caused the `gen_be()` shift-truncation byte drop; also confirmed the sequence item's own constraints prevent this input under normal randomization. |

Every burst type × size combination (SINGLE / INCR / INCR4 / INCR8 / INCR16 / WRAP4 / WRAP8 / WRAP16 × byte / halfword / word) was exercised, along with INCR8/WRAP8 run independently.

---

## 7. Coverage Results

Final merged coverage (all directed tests + 2 randomized regression seeds, `vcover merge -testassociated`):

| Metric | Result |
|---|---|
| **Total coverage** | **94.20% hits / 97.50% weighted** |
| Covergroup bins | 64 / 68 hit (94.11%) |
| Assertions | 1 / 1 (100%) |

**Coverage model included:**
- `cp_hburst` — all 6 burst types
- `cp_hsize` — byte/halfword/word
- `cp_hwrite` — read/write
- `cp_align` — WRAP aligned vs. unaligned start (`iff` WRAP4/WRAP16 only)
- `cp_incr_len` — short (1–2) / medium (3–8) / long (9–16) beat counts
- `cp_hresp_err` / `cp_hresp_err_func` — OKAY path fully covered; ERROR path `ignore_bins`'d with RTL-sourced justification (hardcoded `HRESP_OKAY`, no error-detection logic exists in this DUT)
- `cx_burst_size`, `cx_burst_dir`, `cx_wrap_align` — cross-coverage of burst type against size/direction/alignment

The remaining open bins are minor residual gaps (not chased further at this stage) — the coverage model itself was actively debugged during this project (an unmerged single-test report can show a coverpoint as "0%" purely because that isolated run never exercised it, which was initially mistaken for a coverage-model bug before being traced to a merge/reporting artifact).

---

## 8. Regression Automation

`run_regression.py` (Python 3, run from Cygwin):
1. Compiles the full design once (`vlib` / `vlog` × RTL, interface, UVM env — matching `sim/run.do`'s compile section)
2. Runs every test in the suite via `vsim -c ... -sv_lib <uvm_dpi> ... +UVM_TESTNAME=<test> -do "coverage save -onexit <test>.ucdb; run -all; quit"`, retrying up to 3× on a known Questa DPI-shared-library load failure (Windows Application Control intermittently blocking Questa's auto-compiled temp DLL) before aborting with a clear error
3. Merges all `.ucdb` files with `vcover merge -testassociated` (preserves per-test bin attribution)
4. Generates a text report, an HTML report (`coverage_runs/coverage_html_report/index.html`), and a per-test attribution report
5. Parses the text report and prints every non-`ignore_bin` bin with zero hits, so gaps are visible without manually reading the full report

---

## 9. Key Takeaways

- Found and fixed a genuine RTL bug (WRAP address look-ahead off-by-one) that was silent for 2 of 4 affected beats due to coincidental self-cancellation — only surfaced because a test specifically probed a beat without a compensating error.
- Found and fixed a classic `disable fork` scoping bug in the testbench itself, discovered only because a reset-recovery test exposed it — a good example of a test validating more than its stated purpose.
- Deliberately explored an AHB-illegal input (unaligned word transfer) to characterize a specific, traceable RTL side-effect (shift-truncation byte drop in `gen_be()`) rather than treating "illegal input" as out of scope.
- Made and documented explicit scope decisions: RAL was evaluated and consciously skipped for this DUT (a flat memory has no real register map to model), and `HRESP=ERROR` coverage was justified as architecturally unreachable rather than chased.

# Independent review: preparation accepted, native result pending

Status: PREPARED. The campaign was RUNNING when this checkpoint was assembled.

The independent reviewer read continuity.py, infrastructure.py,
run_continuity.py and both focused test modules. The command
python3 -B -m unittest -v test_continuity.py test_driver.py completed with
29 passing tests (23 monitor, 6 driver), zero failures or errors. These were
controlled Python observations and temporary host files, not native execution.

## Material findings resolved before launch

1. The original F1-to-F2 renderer resets displayed_tick while Board and video
   clocks remain monotonic. The monitor now permits only that narrow reset and
   still requires qualified, advancing F2 presentation.
2. Presentation evidence crosses the first observed Board tick for each phase,
   credits and the restarted F1. Advancing an older queued frame alone cannot
   qualify the later scene; equality with the current Board tick is unnecessary.
3. Repeated periodic F9 images use unique after-image F5 names even without a
   new milestone. Primary evidence survives owned auxiliary-file pruning.
4. The preflight binds ELF, CUE and every referenced disc BIN to the ordinary
   build receipt, in addition to exact R06 source and overlay identities.
5. The inherited backend's fixed 3665-second quit is removed by an explicit
   reversible host-only derivation. Python owns the bounded four-hour timeout.

## Accepted preparation contract

Fresh title must be observed advancing; all seven phases must be presented in
order; original credits and scene 0x78 must be presented; FINISHED requires the
original mode/selector/ordinal reset. New-game acceptance requires SELECT, a
genuine guest tick reset, phase-one PLAY reaching 300 ticks and presentation.
Transient STARTING need not be caught by the sampler. Game over, skipped phases,
diagnostic starts, unauthorized resets and incomplete routes are rejected.

The CLI has no state-load or continuation option, the load key is unbound, and
the run uses a new emulator home and one process. The exact reader and key ACK
transport are inherited. Sound is enabled; no full audio recording is produced.
The reviewer did not modify product sources or control the running emulator.

Verdict: no material preparation blocker remained at handoff. Approval of this
harness does not establish campaign success, full visual/audio equivalence or
physical Saturn operation. The final result remains pending.

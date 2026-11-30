"""Qualify a cold seven-stage route and an ordinary menu restart.

Consumes NativeReader dictionaries only; it neither emits inputs nor accesses
the emulator. Each phase and the original credits scene need two qualified
observations with an advancing displayed_tick that reaches the first observed
Board tick for that scene. This is a conservative presentation bound, not an
equality between Board and display. Sparse sampling is incomplete evidence.
"""


class ContinuityError(ValueError):
    pass


class ContinuityMonitor:
    SELECTORS = (8, 12, 16, 20, 0, 4, 24)

    def __init__(self):
        self.state = "TITLE"
        self.title_clock = None
        self.title_verified = False
        self.last_clock = self.last_tick = self.last_displayed = None
        self.phases = []
        self.active_phase = None
        self.phase_anchor = None
        self.phase_source_tick = None
        self.credits_anchor = None
        self.credits_source_tick = None
        self.credits_start_source_tick = None
        self.credits_start_displayed = None
        self.credits_started = False
        self.credits_seen = False
        self.finished_seen = False
        self.restart_reset = False
        self.restart_anchor = None
        self.restart_source_tick = None
        self.restart_starting_seen = False
        self.completed = False
        self.failed = False
        self.milestones = []

    def _fail(self, message):
        self.failed = True
        self.completed = False
        raise ContinuityError(message)

    def _event(self, name, row, **extra):
        event = dict(milestone=name, video_clock=row["video_clock"],
                     board_ticks=row["board_ticks"], displayed_tick=row["displayed_tick"], **extra)
        self.milestones.append(event)
        return [dict(event)]

    def _presented(self, row, phase):
        if row["displayed_tick"] <= 0 or row.get("bank_hidden") or row.get("incomplete_bank"):
            return False
        if phase >= 3 and (row.get("asset_phase") != phase or row.get("resident_phase") != phase):
            return False
        return True

    def _active(self, row, phase):
        scene = row.get("completed_scene", {})
        return (self._presented(row, phase) and
                (scene.get("mode"), scene.get("selector"), scene.get("ordinal4")) ==
                (8, self.SELECTORS[phase - 1], 4 * (phase - 1)))

    def observe(self, row):
        if self.failed:
            self._fail("Continuity evidence already failed")
        if not row.get("application_state_valid") or not row.get("code_loaded"):
            if self.state == "TITLE" and not self.title_verified:
                return []
            self._fail("Invalid or unloaded observation after the fresh title")
        for field in ("screen", "video_clock", "board_ticks", "displayed_tick", "game_phase"):
            if not isinstance(row.get(field), int) or row[field] < 0:
                self._fail("Missing or invalid observation field: " + field)
        if row.get("demo") or row.get("paused") or row.get("diagnostic_panel"):
            self._fail("Demo, pause, or diagnostics are outside this ordinary route")
        screen, clock, tick = row["screen"], row["video_clock"], row["board_ticks"]
        displayed, phase = row["displayed_tick"], row["game_phase"]
        if self.last_clock is not None and clock < self.last_clock:
            self._fail("Video clock reset")
        restart_window = self.state == "RESTART_STARTING" and screen in (3, 4)
        if self.last_tick is not None and tick < self.last_tick:
            if not restart_window:
                self._fail("Guest tick reset outside the requested menu restart")
            self.restart_reset = True
        # Original main.c calls video_reset at F1 -> F2; render.c resets the
        # displayed tag, while the Board tick and video clock keep advancing.
        phase_two_renderer_reset = (self.state == "PLAY" and phase == 2 and
                                    self.active_phase == 1 and self.phases == [1] and displayed == 0)
        if (screen == 4 and self.last_displayed is not None and displayed < self.last_displayed and
                not restart_window and not phase_two_renderer_reset):
            self._fail("Displayed snapshot tick reset")
        self.last_clock, self.last_tick = clock, tick
        if screen == 4 or restart_window:
            self.last_displayed = displayed
        if screen == 6:
            self._fail("Native disc or resource error")

        if self.state == "TITLE":
            if screen == 0:
                if tick or row.get("resources") or row.get("setup_time"):
                    self._fail("Title is not a fresh boot")
                if clock and row.get("age"):
                    if self.title_clock is None:
                        self.title_clock = clock
                    elif clock > self.title_clock and not self.title_verified:
                        self.title_verified = True
                        return self._event("fresh_title", row)
                return []
            if screen != 1 or not self.title_verified:
                self._fail("Route did not begin with an advancing fresh title and SELECT")
            self.state = "STARTING"
            return self._event("selection", row)

        if self.state == "STARTING":
            if screen in (1, 3):
                return []
            if screen != 4:
                self._fail("Unexpected screen before first PLAY")
            self.state = "PLAY"

        if self.state == "FINISHED":
            if screen != 5:
                self._fail("Menu restart was not requested")
            return []

        if self.state == "RESTART_SELECT":
            if screen == 5:
                return []
            if screen != 1:
                self._fail("Restart did not pass through SELECT")
            self.state = "RESTART_STARTING"
            return self._event("restart_selection", row)

        if self.state == "RESTART_STARTING":
            if screen == 1:
                return []
            if screen == 3:
                if not self.restart_starting_seen:
                    self.restart_starting_seen = True
                    return self._event("restart_starting", row)
                return []
            if screen != 4 or phase != 1:
                self._fail("Restart did not reach phase-one PLAY")
            self.state = "RESTART_PLAY"

        if self.state in ("RESTART_PLAY", "COMPLETE"):
            if screen != 4 or phase != 1:
                self._fail("Restart left phase-one PLAY")
            if self._active(row, 1):
                if self.restart_anchor is None:
                    self.restart_anchor = displayed
                    self.restart_source_tick = tick
                elif (displayed > self.restart_anchor and displayed >= self.restart_source_tick and
                      tick >= 300 and self.restart_reset and not self.completed):
                    self.completed = True
                    self.state = "COMPLETE"
                    return self._event("restart_phase_one", row, phase=1,
                                       first_observed_board_tick=self.restart_source_tick)
            return []

        if self.state != "PLAY":
            self._fail("Unexpected monitor state")
        if screen == 5:
            scene = row.get("original_scene", {})
            if (self.phases != [1, 2, 3, 4, 5, 6, 7] or not self.credits_seen or phase != 7 or
                    not row.get("confirmed_clear") or
                    (scene.get("mode"), scene.get("selector"), scene.get("ordinal4")) != (0, 0, 0)):
                self._fail("FINISHED lacks all phases, presented credits, clear, or original scene reset")
            self.finished_seen = True
            self.state = "FINISHED"
            return self._event("finished", row)
        if screen != 4:
            self._fail("Gameplay left PLAY without qualified FINISHED")
        if phase not in range(1, 8) or phase > len(self.phases) + 1:
            self._fail("Phase skipped before previous phase was presented and advanced")
        if self.active_phase is not None and phase < self.active_phase:
            self._fail("Phase moved backwards")

        scene = row.get("completed_scene", {})
        if (self.phases == [1, 2, 3, 4, 5, 6, 7] and phase == 7 and row.get("confirmed_clear") and
                self._presented(row, 7) and
                (scene.get("mode"), scene.get("selector"), scene.get("ordinal4")) == (0x14, 24, 28)):
            events = []
            if self.credits_start_source_tick is None:
                self.credits_start_source_tick = tick
                self.credits_start_displayed = displayed
            elif (not self.credits_started and displayed > self.credits_start_displayed and
                  displayed >= self.credits_start_source_tick):
                self.credits_started = True
                events += self._event("credits_started", row, phase=7,
                                      first_observed_board_tick=self.credits_start_source_tick)
            if scene.get("phase_key") == 0x78:
                if self.credits_anchor is None:
                    self.credits_anchor = displayed
                    self.credits_source_tick = tick
                elif (displayed > self.credits_anchor and displayed >= self.credits_source_tick and
                      not self.credits_seen):
                    self.credits_seen = True
                    events += self._event("presented_credits", row, phase=7,
                                          first_observed_board_tick=self.credits_source_tick)
            return events
        if self._active(row, phase):
            if phase != self.active_phase:
                self.active_phase, self.phase_anchor = phase, displayed
                self.phase_source_tick = tick
            elif (displayed > self.phase_anchor and displayed >= self.phase_source_tick and
                  phase not in self.phases):
                self.phases.append(phase)
                return self._event("active_phase", row, phase=phase,
                                   first_observed_board_tick=self.phase_source_tick)
        return []

    def begin_restart(self):
        if self.failed or self.state != "FINISHED" or not self.finished_seen:
            self._fail("Restart requires a valid observed FINISHED")
        self.state = "RESTART_SELECT"

    def summary(self):
        return dict(completed=self.completed and not self.failed, state=self.state,
                    failed=self.failed, title_verified=self.title_verified,
                    observed_stages=list(self.phases), credits_started=self.credits_started,
                    credits_seen=self.credits_seen,
                    finished_seen=self.finished_seen, restart_reset=self.restart_reset,
                    restart_starting_seen=self.restart_starting_seen,
                    milestones=[dict(event) for event in self.milestones])

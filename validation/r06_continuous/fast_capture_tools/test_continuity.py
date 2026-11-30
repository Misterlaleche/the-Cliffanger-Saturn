"""Independent observation-only route fixtures; no emulator, inputs, or game writes.

Scene values are literal original-game values, not imported from the monitor.
The sampled live Board is deliberately ahead of the displayed snapshot.
"""
import copy
import unittest

from continuity import ContinuityError, ContinuityMonitor


SCENES = ((1, 8, 0), (2, 12, 4), (3, 16, 8), (4, 20, 12),
          (5, 0, 16), (6, 4, 20), (7, 24, 24))


def row(screen=0, clock=10, tick=0, displayed=0, phase=1):
    """NativeReader-shaped fixture, including optional diagnostic metadata."""
    return {
        "file": "fixture.mcs", "sha256": "0" * 64,
        "application_state_valid": True, "code_loaded": True,
        "screen": screen, "screen_name": ("TITLE", "SELECT", "OPTIONS", "STARTING", "PLAY", "FINISHED", "ERROR_SCREEN")[screen],
        "age": clock, "video_clock": clock, "board_ticks": tick,
        "displayed_tick": displayed, "game_phase": phase,
        "resources": int(screen in (4, 5)), "setup_time": 120 if screen in (4, 5) else 0,
        "paused": 0, "demo": 0, "diagnostic_panel": 0,
        "confirmed_clear": 0, "losing": 0, "track_started": 1,
        "working_logic": 0, "presented_states": displayed, "omitted_states": 0,
        "misses": 0, "active_track": 2, "timing": 0, "cursor": 0,
        "player_x": 100, "player_y": 100, "extra_credits_a": 0,
        "extra_credits_b": 0, "board_pad": 0xffff, "board_system": 0xfff7,
        "bank_hidden": 0, "resident_phase": phase, "resident_section": 0,
        "asset_phase": phase, "incomplete_bank": 0, "victim_slot": 0,
        "rom_cache_slots": 4, "rom_extra": 0,
        "logic_timer_invalid": 0, "logic_timer_wraps": 0, "logic_clock_valid": 1,
        "logic_elapsed_frt": 0, "logic_field_span": 1,
        "original_scene": {"mode": 0, "selector": 0, "ordinal4": 0,
                           "script": 0, "f5_key": 0, "f67_key": 0, "ending_scene": 0},
        "completed_scene": {"mode": 0, "selector": 0, "ordinal4": 0,
                            "script": 0, "phase_key": 0},
        "__jo_cd_play_end_fad": 0, "__jo_cd_play_next_fad": 0,
        "__jo_cd_stream_owner": 0, "jo_audio_cd_words": [0] * 5,
        "cdb": {"CurPosInfo.status": 3, "CurPosInfo.tno": 2, "status_name": "play"},
    }


def active(phase, clock=None, tick=None, displayed=None):
    _, selector, ordinal = SCENES[phase - 1]
    tick = phase * 1000 if tick is None else tick
    result = row(4, phase * 2000 if clock is None else clock,
                 tick, tick - 3 if displayed is None else displayed, phase)
    result["completed_scene"].update(mode=8, selector=selector, ordinal4=ordinal)
    # Reading Board and renderer at different boundaries is normal.
    result["original_scene"].update(mode=0x0c, selector=selector, ordinal4=ordinal)
    return result


def boot(monitor):
    for sample in (row(), row(clock=12), row(1, 14), row(3, 16)):
        monitor.observe(sample)


def through_stages(monitor, count=7):
    boot(monitor)
    for phase in range(1, count + 1):
        monitor.observe(active(phase))
        monitor.observe(active(phase, clock=phase * 2000 + 2,
                               tick=phase * 1000 + 2, displayed=phase * 1000))


def credits(clock=16000, tick=8000, displayed=7997):
    result = row(4, clock, tick, displayed, 7)
    result["confirmed_clear"] = 1
    result["completed_scene"].update(mode=0x14, selector=24, ordinal4=28, phase_key=0x78)
    result["original_scene"].update(mode=0x14, selector=24, ordinal4=28, ending_scene=0x78)
    return result


def finish(monitor):
    through_stages(monitor)
    monitor.observe(credits())
    monitor.observe(credits(16002, 8002, 8000))
    result = row(5, 17000, 8500, 8498, 7)
    result["confirmed_clear"] = 1
    result["completed_scene"].update(mode=0x14, selector=24, ordinal4=28, phase_key=0x78)
    monitor.observe(result)
    return result


class ContinuityTests(unittest.TestCase):
    def test_credits_presentation_must_cross_first_observed_scene_tick(self):
        monitor = ContinuityMonitor()
        through_stages(monitor)
        monitor.observe(credits())
        monitor.observe(credits(16002, 8002, 7999))
        self.assertFalse(monitor.summary()["credits_seen"])

    def test_phase_presentation_must_cross_first_observed_scene_tick(self):
        monitor = ContinuityMonitor()
        boot(monitor)
        monitor.observe(active(1))
        monitor.observe(active(1, 2002, 1002, 999))
        self.assertEqual(monitor.summary()["observed_stages"], [])

    def test_restart_presentation_must_cross_first_observed_scene_tick(self):
        monitor = ContinuityMonitor()
        finish(monitor)
        monitor.begin_restart()
        monitor.observe(row(1, 17002, 8500, 8498, 7))
        monitor.observe(active(1, 17200, 299, 295))
        monitor.observe(active(1, 17202, 300, 297))
        self.assertFalse(monitor.summary()["completed"])

    def test_phase_two_renderer_reset_is_not_a_guest_reset(self):
        monitor = ContinuityMonitor()
        through_stages(monitor, 1)
        # main.c enters phase 2 then video_reset clears only displayed_tick.
        try:
            monitor.observe(active(2, clock=3000, tick=1100, displayed=0))
        except ContinuityError as error:
            self.fail("Legitimate phase-two renderer reset rejected: " + str(error))
        self.assertEqual(monitor.summary()["observed_stages"], [1])
        monitor.observe(active(2))
        events = monitor.observe(active(2, clock=4002, tick=2002, displayed=2000))
        self.assertTrue(events)
        self.assertEqual(monitor.summary()["observed_stages"], [1, 2])

    def test_credits_started_milestone_precedes_terminal_scene_evidence(self):
        monitor = ContinuityMonitor()
        through_stages(monitor)
        sample = credits()
        sample["completed_scene"]["phase_key"] = 0x76
        events = monitor.observe(sample)
        self.assertEqual(events, [])
        self.assertFalse(monitor.summary()["completed"])
        self.assertFalse(monitor.summary()["credits_seen"])
        sample = copy.deepcopy(sample)
        sample.update(video_clock=16002, board_ticks=8002, displayed_tick=8000)
        sample["completed_scene"]["phase_key"] = 0x77
        events = monitor.observe(sample)
        self.assertEqual([event["milestone"] for event in events], ["credits_started"])
        self.assertFalse(monitor.summary()["credits_seen"])
        sample = copy.deepcopy(sample)
        sample.update(video_clock=16004, board_ticks=8004, displayed_tick=8002)
        self.assertEqual(monitor.observe(sample), [])

    def test_full_route_needs_new_phase_one_to_300_ticks(self):
        monitor = ContinuityMonitor()
        finish(monitor)
        self.assertFalse(monitor.summary()["completed"])
        monitor.begin_restart()
        monitor.observe(row(1, 17002, 8500, 8498, 7))
        monitor.observe(row(3, 17004, 0, 0, 1))
        monitor.observe(active(1, 17200, 299, 295))
        self.assertFalse(monitor.summary()["completed"])
        events = monitor.observe(active(1, 17202, 300, 299))
        self.assertIsInstance(events, list)
        self.assertTrue(events)
        self.assertTrue(monitor.summary()["completed"])

    def test_restart_can_skip_sampling_transient_starting(self):
        monitor = ContinuityMonitor()
        finish(monitor)
        monitor.begin_restart()
        monitor.observe(row(1, 17002, 8500, 8498, 7))
        monitor.observe(active(1, 17200, 300, 297))
        monitor.observe(active(1, 17202, 302, 300))
        self.assertTrue(monitor.summary()["completed"])

    def test_fresh_title_requires_two_advancing_observations(self):
        for samples in ((row(),), (row(), row())):
            with self.subTest(samples=len(samples)):
                monitor = ContinuityMonitor()
                for sample in samples:
                    monitor.observe(sample)
                with self.assertRaises(ContinuityError):
                    monitor.observe(row(1, 14))

    def test_invalid_preboot_is_ignored_but_invalid_play_fails(self):
        monitor = ContinuityMonitor()
        self.assertEqual(monitor.observe({"application_state_valid": False, "code_loaded": False}), [])
        through_stages(monitor, 1)
        invalid = active(1, 2004, 1004, 1001)
        invalid["code_loaded"] = False
        with self.assertRaises(ContinuityError):
            monitor.observe(invalid)

    def test_diagnostic_phase_five_start_is_rejected(self):
        with self.assertRaises(ContinuityError):
            ContinuityMonitor().observe(active(5))

    def test_skipped_phase_is_rejected(self):
        monitor = ContinuityMonitor()
        through_stages(monitor, 1)
        with self.assertRaises(ContinuityError):
            monitor.observe(active(3))

    def test_gameover_title_is_not_completion(self):
        monitor = ContinuityMonitor()
        through_stages(monitor, 1)
        with self.assertRaises(ContinuityError):
            monitor.observe(row(0, 3000, 1100, 1097))
        self.assertFalse(monitor.summary()["completed"])

    def test_clock_or_guest_tick_cannot_reset_during_route(self):
        for field in ("video_clock", "board_ticks", "displayed_tick"):
            with self.subTest(field=field):
                monitor = ContinuityMonitor()
                through_stages(monitor, 1)
                sample = active(1, 2004, 1004, 1001)
                sample[field] = 0
                with self.assertRaises(ContinuityError):
                    monitor.observe(sample)

    def test_restart_request_cannot_authorize_a_video_clock_reset(self):
        monitor = ContinuityMonitor()
        finish(monitor)
        monitor.begin_restart()
        with self.assertRaises(ContinuityError):
            monitor.observe(row(1, 1, 8500, 8498, 7))

    def test_finished_without_presented_credits_is_rejected(self):
        monitor = ContinuityMonitor()
        through_stages(monitor)
        sample = row(5, 17000, 8500, 8498, 7)
        sample["confirmed_clear"] = 1
        with self.assertRaises(ContinuityError):
            monitor.observe(sample)

    def test_live_board_credits_do_not_count_as_presented_credits(self):
        monitor = ContinuityMonitor()
        through_stages(monitor)
        sample = credits()
        sample["completed_scene"].update(mode=8, ordinal4=24, phase_key=0x70)
        monitor.observe(sample)
        sample = copy.deepcopy(sample)
        sample.update(video_clock=16002, board_ticks=8002, displayed_tick=7999)
        monitor.observe(sample)
        terminal = row(5, 17000, 8500, 8498, 7)
        terminal["confirmed_clear"] = 1
        with self.assertRaises(ContinuityError):
            monitor.observe(terminal)

    def test_credits_must_advance_the_displayed_snapshot(self):
        monitor = ContinuityMonitor()
        through_stages(monitor)
        monitor.observe(credits())
        monitor.observe(credits(16002, 8002, 7997))
        terminal = row(5, 17000, 8500, 8498, 7)
        terminal["confirmed_clear"] = 1
        with self.assertRaises(ContinuityError):
            monitor.observe(terminal)

    def test_each_phase_requires_presented_advancement(self):
        monitor = ContinuityMonitor()
        boot(monitor)
        monitor.observe(active(1))
        monitor.observe(active(1, 2002, 1002, 997))
        with self.assertRaises(ContinuityError):
            monitor.observe(active(2))

    def test_late_stage_assets_must_match_but_early_stages_need_no_bank(self):
        monitor = ContinuityMonitor()
        boot(monitor)
        first = active(1)
        first.update(asset_phase=0, resident_phase=0)
        monitor.observe(first)
        second = active(1, 2002, 1002, 1000)
        second.update(asset_phase=0, resident_phase=0)
        self.assertTrue(monitor.observe(second))
        monitor.observe(active(2))
        monitor.observe(active(2, 4002, 2002, 2000))
        bad = active(3)
        bad["resident_phase"] = 2
        monitor.observe(bad)
        bad = active(3, 6002, 3002, 2999)
        bad["asset_phase"] = 2
        monitor.observe(bad)
        with self.assertRaises(ContinuityError):
            monitor.observe(active(4))

    def test_finished_requires_original_scene_reset(self):
        monitor = ContinuityMonitor()
        through_stages(monitor)
        monitor.observe(credits())
        monitor.observe(credits(16002, 8002, 8000))
        terminal = row(5, 17000, 8500, 8498, 7)
        terminal["confirmed_clear"] = 1
        terminal["original_scene"]["ordinal4"] = 28
        with self.assertRaises(ContinuityError):
            monitor.observe(terminal)

    def test_restart_before_finished_is_rejected(self):
        monitor = ContinuityMonitor()
        through_stages(monitor)
        with self.assertRaises(ContinuityError):
            monitor.begin_restart()

    def test_restart_requires_selection_menu(self):
        monitor = ContinuityMonitor()
        finish(monitor)
        monitor.begin_restart()
        with self.assertRaises(ContinuityError):
            monitor.observe(active(1, 17200, 300, 297))

    def test_monitor_does_not_mutate_observations(self):
        monitor = ContinuityMonitor()
        samples = [row(), row(clock=12), row(1, 14), row(3, 16), active(1)]
        original = copy.deepcopy(samples)
        for sample in samples:
            self.assertIsInstance(monitor.observe(sample), list)
        self.assertEqual(samples, original)


if __name__ == "__main__":
    unittest.main()

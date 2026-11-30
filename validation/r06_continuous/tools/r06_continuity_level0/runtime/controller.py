"""Drive an ordinary seven-stage route from native, read-only F5 observations."""


class ProtocolError(ValueError):
    pass


class Controller:
    def __init__(self,stop_phase=None,stop_tick=None,diagnostic=False,continuation=None):
        self.continuation=continuation
        self.phase='CONTINUE_WAIT' if continuation else 'TITLE'
        self.pending={};self.held=set();self.events=[];self.next_id=1000000000
        self.title_clock=self.select_clock=self.coin_anchor=None
        self.last_clock=self.last_tick=None
        self.coin_pulses=0;self.coin_down=False;self.next_coin_tick=220
        self.first_terminal=None;self.restart_terminal=None
        self.progression=[];self.stages=[]
        self.stop_phase=stop_phase;self.stop_tick=stop_tick
        self.bounded_terminal=None;self.diagnostic=diagnostic
        self.attack_edges=self.jump_edges=0

    def at_limit(self,stage,tick):
        return ((self.stop_tick is not None or self.stop_phase is not None) and
                (self.stop_phase is None or stage==self.stop_phase) and
                (self.stop_tick is None or tick>=self.stop_tick))

    def captured_target(self,row):
        phase=row['game_phase']
        if not self.at_limit(phase,row['board_ticks']):return False
        if phase in (3,4,5,6,7):
            if row.get('asset_phase',phase)!=phase or row.get('resident_phase',phase)!=phase:return False
            if row.get('bank_hidden') or row.get('incomplete_bank') or not row.get('displayed_tick',1):return False
        return True

    @property
    def terminal_ready(self):
        return self.phase in ('FINISHED','RESTARTED','CAPTURED') and not self.pending and not self.held

    def ack(self,event_id,event_type,scan):
        event=self.pending.get(event_id)
        if event is None or (event['type'],event['scan'])!=(event_type,scan):
            raise ProtocolError('Unknown or mismatched ordinary-key delivery')
        del self.pending[event_id]
        if event_type==768:self.held.add(scan)
        else:self.held.discard(scan)

    def emit(self,row,edges,reason):
        result=[]
        for kind,scan in edges:
            if scan not in (40,43,89,90,93):raise ProtocolError('Forbidden gameplay key')
            event=dict(id=self.next_id,type=kind,scan=scan,reason=reason,
                       trigger_board_ticks=row['board_ticks'],trigger_video_clock=row['video_clock'],
                       trigger_screen=row['screen'],trigger_game_phase=row.get('game_phase'),
                       trigger_f5_file=row.get('file'),trigger_f5_sha256=row.get('sha256'))
            self.next_id+=1;self.pending[event['id']]=event;self.events.append(event);result.append(event)
        return result

    def restart(self,row):
        if not self.terminal_ready or self.phase!='FINISHED':
            raise ProtocolError('Restart requires captured FINISHED with released keys')
        self.phase='RESTART_SELECT';self.select_clock=None
        return self.emit(row,[(768,40)],'Ordinary START from captured phase-7 completion screen')

    def observe(self,row):
        if not row.get('application_state_valid') or not row.get('code_loaded'):
            if self.phase not in ('TITLE','CONTINUE_WAIT'):raise ProtocolError('Lost valid loaded game state')
            return []
        screen,clock,tick=row['screen'],row['video_clock'],row['board_ticks']
        game_phase=row.get('game_phase')
        if self.phase=='CONTINUE_WAIT':
            source=self.continuation
            if screen!=4 or game_phase!=source['game_phase'] or tick<source['board_ticks']:return []
            if tick-source['board_ticks']>300 or clock<source['video_clock']:
                raise ProtocolError('Loaded state does not match the verified continuation point')
            self.stages.append(game_phase);self.progression.append((screen,game_phase))
            self.phase='HOLD';self.next_coin_tick=tick+10
            self.last_clock,self.last_tick=clock,tick
            return self.emit(row,[(768,40),(768,43)],'Ordinary START and TAB after verified F7 continuation')
        if row.get('demo') or row.get('paused') or row.get('diagnostic_panel'):
            raise ProtocolError('Demo, pause, or diagnostic screen outside ordinary route')
        if self.last_clock is not None and clock<self.last_clock:
            raise ProtocolError('Video clock reset unexpectedly')
        if self.last_tick is not None and tick<self.last_tick and self.phase not in ('RESTART_STARTING','RESTART_PLAY'):
            raise ProtocolError('Game tick reset without the requested menu restart')
        self.last_clock,self.last_tick=clock,tick
        if self.diagnostic and not self.stages and screen!=6:
            # Diagnostic media boots its own scene. PLAY may be published
            # during installation with the old phase ID and both planes hidden.
            if (screen!=4 or game_phase not in (3,4,5,6,7) or row.get('asset_phase')!=game_phase or
                row.get('resident_phase')!=game_phase or row.get('bank_hidden')!=0 or
                not row.get('displayed_tick')):return []
        pair=(screen,game_phase)
        if not self.progression or tuple(self.progression[-1])!=pair:self.progression.append(pair)
        if screen==6:raise ProtocolError('Native game reported disc loading error')
        if screen==4 and not self.phase.startswith('RESTART'):
            if not self.stages or game_phase!=self.stages[-1]:
                expected=self.stages[-1]+1 if self.stages else 1
                if game_phase not in (1,2,3,4,5,6,7) or (game_phase!=expected and (self.stages or not self.diagnostic)):
                    raise ProtocolError(f'Unexpected stage transition {self.stages} -> {game_phase}')
                self.stages.append(game_phase)
        if self.pending:return []
        if self.diagnostic and self.phase=='TITLE' and screen==4:
            self.phase='HOLD';self.next_coin_tick=tick+10
            return self.emit(row,[(768,40),(768,43)],'Ordinary START and TAB on separately initialized diagnostic disc')
        if self.phase=='TITLE':
            if self.diagnostic and screen in (1,3):return []
            if screen!=0 or (not self.diagnostic and (tick or row.get('resources') or row.get('setup_time'))):
                raise ProtocolError('Boot did not begin at a fresh title')
            if not clock or not row.get('age'):return []
            if self.title_clock is None:self.title_clock=clock
            elif clock>self.title_clock:
                self.phase='SELECT'
                return self.emit(row,[(768,40)],'START after observed advancing fresh title')
        elif self.phase in ('SELECT','RESTART_SELECT') and screen==1:
            self.phase='SELECT_RELEASED' if self.phase=='SELECT' else 'RESTART_SELECT_RELEASED'
            self.select_clock=None
            return self.emit(row,[(769,40)],'Release START after observed selection menu')
        elif self.phase in ('SELECT_RELEASED','RESTART_SELECT_RELEASED'):
            if screen!=1:raise ProtocolError('Selection menu changed before ordinary second START')
            if self.select_clock is None:self.select_clock=clock
            elif clock-self.select_clock>=2:
                self.phase='STARTING' if self.phase=='SELECT_RELEASED' else 'RESTART_STARTING'
                return self.emit(row,[(768,40)],'Second START after observed released selection frames')
        elif self.phase in ('STARTING','RESTART_STARTING') and screen in (3,4):
            self.phase='PLAY' if self.phase=='STARTING' else 'RESTART_PLAY'
            return self.emit(row,[(768,89),(768,90)],'Ordinary attack and jump during native startup')
        elif self.phase=='PLAY' and screen==4:
            self.phase='HOLD'
            return self.emit(row,[(768,43)],'Hold ordinary TAB fast-forward; cadence remains measured in emulated clocks')
        if self.phase=='HOLD':
            if screen not in (4,5):raise ProtocolError('Gameplay left PLAY without phase-7 completion')
            if screen==4 and self.captured_target(row):
                self.bounded_terminal=dict(row);self.phase='CAPTURED'
                return self.emit(row,[(769,key) for key in sorted(self.held)],
                                 'Release ordinary keys at requested phase/tick capture boundary; no completion claim')
            if game_phase==7 and row.get('confirmed_clear') and screen==4:
                self.phase='ENDING'
                edges=[(769,key) for key in (40,89,90,93) if key in self.held]
                return self.emit(row,edges,'Release gameplay keys only after original phase-7 clear command')
            if screen==5:
                if game_phase!=7 or not row.get('confirmed_clear') or not self.stages or self.stages[-1]!=7:
                    raise ProtocolError('FINISHED lacks phase-7 PLAY and clearance')
                self.first_terminal=dict(row);self.phase='FINISHED'
                return self.emit(row,[(769,key) for key in sorted(self.held)],'Release ordinary keys at confirmed phase-7 FINISHED')

            edges=[]
            if game_phase in (2,3,4,5,6,7):
                for key,down in ((89,tick%12<6),(90,tick%105<5)):
                    if down!=(key in self.held):
                        edges.append((768 if down else 769,key))
                        if key==89:self.attack_edges+=1
                        else:self.jump_edges+=1
            if self.coin_anchor is not None:
                if tick-self.coin_anchor>=5:
                    self.coin_anchor=None;self.coin_down=False;self.coin_pulses+=1
                    self.next_coin_tick=tick+144
                    edges.append((769,93))
            elif self.coin_down:
                self.coin_anchor=tick
            elif tick>=self.next_coin_tick:
                self.coin_down=True
                edges.append((768,93))
            return self.emit(row,edges,'Ordinary gameplay edges from observed attack, jump and credit intervals')
        elif self.phase=='ENDING' and screen==5:
            if not self.stages or self.stages[-1]!=7 or game_phase!=7 or not row.get('confirmed_clear'):
                raise ProtocolError('Completion lacks original phase-7 confirmation')
            self.first_terminal=dict(row);self.phase='FINISHED'
            return self.emit(row,[(769,key) for key in sorted(self.held)],'Release fast-forward at original phase-7 completion screen')
        elif self.phase=='FINISHED' and tick!=self.first_terminal['board_ticks']:
            raise ProtocolError('Game advanced while waiting at phase-7 completion')
        elif self.phase=='RESTART_PLAY' and screen==4 and tick>=300:
            if game_phase!=1:raise ProtocolError('Menu restart did not restore phase 1')
            self.restart_terminal=dict(row);self.phase='RESTARTED'
            return self.emit(row,[(769,key) for key in sorted(self.held)],'Release controls after verified fresh phase-1 restart')
        return []

    def summary(self):
        return dict(phase=self.phase,coin_pulses=self.coin_pulses,progression=self.progression,
                    pending=list(self.pending),held=sorted(self.held),terminal_ready=self.terminal_ready,
                    observed_stages=self.stages,first_terminal=self.first_terminal,
                    restart_terminal=self.restart_terminal,restart_verified=self.restart_terminal is not None,
                    stop_phase=self.stop_phase,stop_tick=self.stop_tick,bounded_terminal=self.bounded_terminal,
                    attack_edges=self.attack_edges,jump_edges=self.jump_edges,
                    diagnostic_initialization=self.diagnostic,events=self.events)

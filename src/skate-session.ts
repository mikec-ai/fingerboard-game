import { MAX_TRACE_TICKS, NEUTRAL_INPUT, TICK_RATE } from './contracts.ts';
import type { BoardEvent, BoardInput, BoardSnapshot, Stance, Trick } from './contracts.ts';
import { DEFAULT_LINE_PACE_SCALE, LINE_PRESETS, lineComplete, linePush, lineSpawn, lineSteer } from './line-route.ts';
import type { LineRoute, ViewDirection } from './line-route.ts';
import { BoardSimulation, DEFAULT_BOARD_TUNE, SPAWN, TUNE_ID } from './simulation.ts';
import type { BoardSetup, ResetPosition, TuneId } from './simulation.ts';

export type SkateMode = 'flatground' | 'line' | 'practice' | 'challenge';

const CHALLENGE_TICKS = 30 * TICK_RATE;
const BANK_DELAY_TICKS = Math.round(TICK_RATE * 0.24);
const TRICK_POINTS: Record<Trick, number> = {
  Ollie: 100, Nollie: 100, Kickflip: 220, Heelflip: 220, '360 Flip': 440, 'Switch 360 Flip': 440, '50–50': 290,
  'Switch Ollie': 100, 'Switch Nollie': 100, 'Switch Kickflip': 220, 'Switch Heelflip': 220,
};

interface TraceIdentity {
  build: string;
  setup: string;
}

function newTrace(
  identity: TraceIdentity,
  tune: TuneId,
  mode: SkateMode,
  spawn: Readonly<ResetPosition>,
  boardSetup: Readonly<BoardSetup>,
  route?: LineRoute,
  direction?: ViewDirection,
  paceScale?: number,
) {
  return {
    schema: 1,
    build: identity.build,
    tune,
    boardTune: DEFAULT_BOARD_TUNE,
    boardSetup,
    scene: 'offcut-bench',
    setup: identity.setup,
    tickRate: TICK_RATE,
    mode,
    spawn,
    route,
    direction,
    paceScale,
    inputs: [] as Readonly<BoardInput>[],
    events: [] as BoardEvent[],
    frameTiming: { frames: 0, longestMs: 0, over25Ms: 0 },
    speedChanges: [] as Array<{ tick: number; speed: number }>,
    truncated: false,
  };
}

type RunTrace = ReturnType<typeof newTrace>;
type DirectIntent = Omit<BoardInput, 'push'>;

interface SessionStep {
  started: boolean;
  events: readonly BoardEvent[];
  completion?: 'line' | 'challenge';
}

const IDLE_STEP: Readonly<SessionStep> = { started: false, events: [] };

export class SkateSession {
  readonly tune: TuneId;
  private readonly identity: TraceIdentity;
  private readonly linePaceScale: number;
  private board = new BoardSimulation();
  private modeValue: SkateMode = 'flatground';
  private routeValue = LINE_PRESETS[0];
  private directionValue: ViewDirection;
  private stance: Stance = 'regular';
  private switchActive = false;
  private readonly flatgroundPace: number;
  private currentValue = this.board.snapshot();
  private previousValue = this.currentValue;
  private scoreValue = 0;
  private pendingScore = 0;
  private bankAt = 0;
  private runStarted = false;
  private awaitingRetryValue = false;
  private finishedValue = false;
  private challengeElapsed = 0;
  private trace: RunTrace;
  private lastTrace: RunTrace | undefined;

  constructor(
    identity: TraceIdentity,
    direction: ViewDirection,
    options: { linePaceScale?: number; flatgroundPace?: number; tune?: TuneId } = {},
  ) {
    this.identity = identity;
    this.directionValue = direction;
    this.linePaceScale = options.linePaceScale ?? DEFAULT_LINE_PACE_SCALE;
    this.flatgroundPace = options.flatgroundPace ?? 0.044;
    this.tune = options.tune ?? TUNE_ID;
    this.trace = this.spawn();
  }

  get mode() { return this.modeValue; }
  get route() { return this.routeValue; }
  get direction() { return this.directionValue; }
  get directControl() { return this.mode === 'flatground' || this.mode === 'line'; }
  get current(): Readonly<BoardSnapshot> { return this.currentValue; }
  get previous(): Readonly<BoardSnapshot> { return this.previousValue; }
  get score() { return this.scoreValue; }
  get awaitingRetry() { return this.awaitingRetryValue; }
  get finished() { return this.finishedValue; }
  get challengeTicksLeft() {
    return Math.max(0, CHALLENGE_TICKS - this.challengeElapsed - this.currentValue.tick);
  }
  get exportableTrace(): Readonly<RunTrace> | undefined {
    return this.trace.inputs.length ? this.trace : this.lastTrace;
  }

  selectLine(route: LineRoute, direction: ViewDirection) {
    this.routeValue = route;
    this.directionValue = direction;
    this.reset('line');
  }

  setStance(stance: Stance, switchActive: boolean) {
    this.stance = stance;
    this.switchActive = switchActive;
    this.directionValue = (stance === 'goofy') !== switchActive ? 'left' : 'right';
    this.reset('flatground');
  }

  reset(mode = this.mode) {
    this.modeValue = mode;
    this.replaceTrace();
    this.scoreValue = 0;
    this.runStarted = false;
    this.finishedValue = false;
    this.challengeElapsed = 0;
  }

  retry() {
    if (this.mode === 'challenge' && this.awaitingRetry && !this.finished) {
      // A challenge retry uses a fresh spawn and trace, with score and time carried over.
      this.challengeElapsed += this.current.tick;
      this.replaceTrace();
      return 'restaged';
    }
    this.reset();
    return 'reset';
  }

  recordFrame(elapsed: number, speed: number) {
    if (!this.runStarted || this.finished) return;
    const timing = this.trace.frameTiming;
    timing.frames++;
    timing.longestMs = Math.max(timing.longestMs, Math.round(elapsed * 1000));
    if (elapsed > 0.025) timing.over25Ms++;
    const last = this.trace.speedChanges.at(-1);
    if (last?.speed !== speed && this.current.tick < MAX_TRACE_TICKS) {
      if (last?.tick === this.current.tick) last.speed = speed;
      else this.trace.speedChanges.push({ tick: this.current.tick, speed });
    }
  }

  step(keyboard: Readonly<BoardInput>, fingers: Readonly<DirectIntent>, wantsStart: boolean): Readonly<SessionStep> {
    if (this.finished) return IDLE_STEP;
    const started = !this.runStarted &&
      (wantsStart || keyboard.push > 0 || keyboard.pop > 0 || keyboard.load > 0);
    this.runStarted ||= started;
    if (!this.runStarted) return IDLE_STEP;

    const input = this.awaitingRetry ? NEUTRAL_INPUT : this.inputForTick(keyboard, fingers);
    this.previousValue = this.currentValue;
    const events = this.board.step(input);
    this.currentValue = this.board.snapshot();
    if (this.trace.inputs.length < MAX_TRACE_TICKS) {
      this.trace.inputs.push(input);
      this.trace.events.push(...events);
    } else {
      this.trace.truncated = true;
    }
    this.scoreEvents(events);

    if (this.mode === 'challenge' && this.challengeTicksLeft === 0) {
      this.finishedValue = true;
      return { started, events, completion: 'challenge' };
    }
    if (this.mode === 'line' && lineComplete(this.route, this.current)) {
      this.finishedValue = true;
      this.bankPoints();
      return { started, events, completion: 'line' };
    }
    return { started, events };
  }

  private inputForTick(keyboard: Readonly<BoardInput>, fingers: Readonly<DirectIntent>): Readonly<BoardInput> {
    if (!this.directControl) return keyboard;
    const lean = fingers.steer || keyboard.steer;
    const push = this.mode === 'line'
      ? linePush(this.route, this.current.speed, this.linePaceScale)
      : this.flatgroundPace > 0
        ? Math.max(0, 0.22 / 1.85 + (this.flatgroundPace - this.current.speed) * 2.5)
        : 0;
    return {
      push,
      steer: this.mode === 'line' ? lineSteer(this.route, this.current, lean) : lean,
      load: fingers.load,
      pop: fingers.pop || keyboard.pop,
      ...(fingers.popEnd ? { popEnd: fingers.popEnd } : {}),
      ...(fingers.contact ? { contact: fingers.contact } : {}),
      ...(fingers.scoop ? { scoop: fingers.scoop } : {}),
      ...(fingers.scoopContact ? { scoopContact: fingers.scoopContact } : {}),
      ...(fingers.guide ? { guide: fingers.guide } : {}),
      flick: fingers.flick || keyboard.flick,
      ...(fingers.flickContact ? { flickContact: fingers.flickContact } : {}),
      catch: fingers.catch || keyboard.catch,
      ...(fingers.catchContact ? { catchContact: fingers.catchContact } : {}),
    };
  }

  private scoreEvents(events: readonly BoardEvent[]) {
    for (const event of events) {
      if (event.type === 'land' && event.trick) {
        this.pendingScore += TRICK_POINTS[event.trick];
        this.bankAt = this.current.tick + BANK_DELAY_TICKS;
      } else if (event.type === 'bail') {
        this.pendingScore = 0;
        this.bankAt = 0;
        this.awaitingRetryValue = true;
      }
    }
    if (this.bankAt && this.current.tick >= this.bankAt && this.current.phase === 'rolling') {
      this.bankPoints();
    }
  }

  private bankPoints() {
    this.scoreValue += this.pendingScore;
    this.pendingScore = 0;
    this.bankAt = 0;
  }

  private replaceTrace() {
    if (this.trace.inputs.length) this.lastTrace = this.trace;
    this.trace = this.spawn();
    this.pendingScore = 0;
    this.bankAt = 0;
    this.awaitingRetryValue = false;
  }

  private spawn() {
    const route = this.mode === 'line' ? this.route : undefined;
    const flatground = this.mode === 'flatground';
    const position = route ? lineSpawn(route) : flatground ? { ...SPAWN, x: 0 } : SPAWN;
    const setup: BoardSetup = {
      surface: flatground ? 'flatground' : 'bench', stance: this.stance, switch: this.switchActive,
    };
    this.board = new BoardSimulation(position, DEFAULT_BOARD_TUNE, setup, this.tune);
    this.currentValue = this.board.snapshot();
    this.previousValue = this.currentValue;
    return newTrace(
      this.identity, this.tune, this.mode, position, setup, route,
      this.directControl ? this.direction : undefined, route ? this.linePaceScale : undefined,
    );
  }
}

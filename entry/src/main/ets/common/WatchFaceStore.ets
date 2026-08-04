/*
 * WatchFaceStore.ets
 * Persistence for the Watch-Face Setup Wizard (Stage model, API 24).
 * Uses @ohos.data.preferences (the modern replacement for the legacy FA
 * @system.storage). Values are stored as native ValueType (number/boolean),
 * so there is no JSON round-trip and no 128-byte cap.
 */
import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';

const STORE_NAME: string = 'wf_store';

/** Plain, serializable model of everything the wizard persists. */
export interface WatchFaceConfig {
  dialIndex: number;
  colorIndex: number;
  secondaryIndex: number;
  date: boolean;
  steps: boolean;
  hr: boolean;
  batt: boolean;
}

/** Factory for the default configuration (ArkTS has no object spread, so this
 *  is the single place that builds a fresh, independent config object). */
export function defaultConfig(): WatchFaceConfig {
  return {
    dialIndex: 0,
    colorIndex: 0,
    secondaryIndex: 0,
    date: true,
    steps: true,
    hr: false,
    batt: true
  };
}

export class WatchFaceStore {
  private pref: preferences.Preferences | null = null;

  /** Open (or create) the preferences file. Call once from aboutToAppear. */
  init(context: common.Context): void {
    try {
      this.pref = preferences.getPreferencesSync(context, { name: STORE_NAME });
    } catch (e) {
      // Degrade gracefully to in-memory defaults if the store cannot open.
      this.pref = null;
    }
  }

  /** True once a config has been saved at least once (returning user). */
  hasSaved(): boolean {
    const p = this.pref;
    if (p === null) {
      return false;
    }
    try {
      return p.hasSync('dialIndex');
    } catch (e) {
      return false;
    }
  }

  /** Read the persisted config, falling back to defaults per key. */
  load(): WatchFaceConfig {
    const p = this.pref;
    if (p === null) {
      return defaultConfig();
    }
    try {
      return {
        dialIndex: p.getSync('dialIndex', 0) as number,
        colorIndex: p.getSync('colorIndex', 0) as number,
        secondaryIndex: p.getSync('secondaryIndex', 0) as number,
        date: p.getSync('date', true) as boolean,
        steps: p.getSync('steps', true) as boolean,
        hr: p.getSync('hr', false) as boolean,
        batt: p.getSync('batt', true) as boolean
      };
    } catch (e) {
      return defaultConfig();
    }
  }

  /** Persist the config and flush to disk so it survives app restart. */
  async save(cfg: WatchFaceConfig): Promise<void> {
    const p = this.pref;
    if (p === null) {
      return;
    }
    try {
      p.putSync('dialIndex', cfg.dialIndex);
      p.putSync('colorIndex', cfg.colorIndex);
      p.putSync('secondaryIndex', cfg.secondaryIndex);
      p.putSync('date', cfg.date);
      p.putSync('steps', cfg.steps);
      p.putSync('hr', cfg.hr);
      p.putSync('batt', cfg.batt);
      await p.flush();
    } catch (e) {
      // Persist failure is non-fatal — keep running with in-memory state.
    }
  }
}

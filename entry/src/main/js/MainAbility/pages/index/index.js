const storage = require('@system.storage');

const STORAGE_KEY = 'wf_cfg';

export default {
  data: {
    stepIndex: 0,
    hasSaved: false,
    hydrated: false,
    statusMsg: 'Configure your watch face',

    label0: { prevLabel: '', nextLabel: 'NEXT', status: 'normal' },
    label1: { prevLabel: 'BACK', nextLabel: 'NEXT', status: 'normal' },
    label2: { prevLabel: 'BACK', nextLabel: 'DONE', status: 'normal' },

    dials: [
      { k: 'classic', n: 'Classic' },
      { k: 'minimal', n: 'Minimal' },
      { k: 'digital', n: 'Digital' },
      { k: 'chrono', n: 'Chrono' }
    ],
    dialDescs: [
      'Analog hands with full hour indices.',
      'Bare face — hands only, no clutter.',
      'Large digital time readout.',
      'Analog with active chronograph sub-dials.'
    ],
    colors: [
      { n: 'Midnight', v: '#0A0E27' },
      { n: 'Graphite', v: '#2B2F36' },
      { n: 'Emerald', v: '#0F5132' },
      { n: 'Amber', v: '#8A4B08' },
      { n: 'Crimson', v: '#7F1D1D' }
    ],
    secondaries: [
      { n: 'None', v: 'none' },
      { n: 'Date', v: 'date' },
      { n: 'Steps', v: 'steps' },
      { n: 'Heart Rate', v: 'hr' },
      { n: 'Battery', v: 'batt' }
    ],

    dialIndex: 0,
    colorIndex: 0,
    secondaryIndex: 0,
    date: true,
    steps: true,
    hr: false,
    batt: true,

    curDialName: 'Classic',
    curDialDesc: 'Analog hands with full hour indices.',
    curColorName: 'Midnight',
    curColorVal: '#0A0E27',
    curSecName: 'None',
    compSummary: '',
    dateCls: 'tgl on', dateTxt: 'ON',
    stepsCls: 'tgl on', stepsTxt: 'ON',
    hrCls: 'tgl off', hrTxt: 'OFF',
    battCls: 'tgl on', battTxt: 'ON'
  },

  onInit() {
    this.loadConfig();
  },
  onShow() {
    if (!this.hydrated) {
      this.loadConfig();
    }
  },

  clampIdx(i, len) {
    if (typeof i === 'number' && i >= 0 && i < len) {
      return i;
    }
    return 0;
  },

  serialize() {
    const o = {
      v: 1,
      d: this.dialIndex,
      c: this.colorIndex,
      s: this.secondaryIndex,
      cx: [this.date ? 1 : 0, this.steps ? 1 : 0, this.hr ? 1 : 0, this.batt ? 1 : 0]
    };
    return JSON.stringify(o);
  },

  applySerialized(val) {
    try {
      const o = JSON.parse(val || '{}');
      if (o && typeof o.d === 'number') {
        this.dialIndex = this.clampIdx(o.d, this.dials.length);
        this.colorIndex = this.clampIdx(o.c, this.colors.length);
        this.secondaryIndex = this.clampIdx(o.s, this.secondaries.length);
        const cx = o.cx || [];
        this.date = cx[0] === 1;
        this.steps = cx[1] === 1;
        this.hr = cx[2] === 1;
        this.batt = cx[3] === 1;
        this.hasSaved = true;
        this.statusMsg = 'Loaded saved watch face';
      }
    } catch (e) {
      this.hasSaved = false;
      this.statusMsg = 'Using defaults';
    }
    this.hydrated = true;
    this.syncDerived();
    this.applyStep0Button();
  },

  loadConfig() {
    const self = this;
    try {
      storage.get({
        key: STORAGE_KEY,
        default: '{}',
        success: function (val) {
          self.applySerialized(val);
        },
        fail: function (data, code) {
          self.hydrated = true;
          self.statusMsg = `Load failed (${code})`;
          self.syncDerived();
        }
      });
    } catch (e) {
      this.hydrated = true;
      this.syncDerived();
    }
  },

  saveConfig() {
    const self = this;
    const payload = this.serialize();
    if (payload.length >= 128) {
      this.statusMsg = 'Config too large to persist';
      return;
    }
    try {
      storage.set({
        key: STORAGE_KEY,
        value: payload,
        success: function () {
          self.hasSaved = true;
        },
        fail: function (data, code) {
          self.statusMsg = `Load failed (${code})`;
        }
      });
    } catch (e) {
      this.statusMsg = 'Storage unavailable';
    }
  },

  syncDerived() {
    const d = this.dials[this.dialIndex] || this.dials[0];
    const c = this.colors[this.colorIndex] || this.colors[0];
    const s = this.secondaries[this.secondaryIndex] || this.secondaries[0];

    this.curDialName = d.n;
    this.curDialDesc = this.dialDescs[this.dialIndex] || '';
    this.curColorName = c.n;
    this.curColorVal = c.v;
    this.curSecName = s.n;

    this.dateCls = this.date ? 'tgl on' : 'tgl off';
    this.dateTxt = this.date ? 'ON' : 'OFF';
    this.stepsCls = this.steps ? 'tgl on' : 'tgl off';
    this.stepsTxt = this.steps ? 'ON' : 'OFF';
    this.hrCls = this.hr ? 'tgl on' : 'tgl off';
    this.hrTxt = this.hr ? 'ON' : 'OFF';
    this.battCls = this.batt ? 'tgl on' : 'tgl off';
    this.battTxt = this.batt ? 'ON' : 'OFF';

    const parts = [];
    if (this.date) { parts.push('Date'); }
    if (this.steps) { parts.push('Steps'); }
    if (this.hr) { parts.push('HR'); }
    if (this.batt) { parts.push('Batt'); }
    if (s.v !== 'none') { parts.push(`+${s.n}`); }
    this.compSummary = parts.length ? parts.join('  ') : 'No complications';
  },

  onDialChange(e) {
    const i = parseInt(e.newValue, 10);
    if (!isNaN(i)) {
      this.dialIndex = this.clampIdx(i, this.dials.length);
      this.syncDerived();
    }
  },
  onColorChange(e) {
    const i = parseInt(e.newValue, 10);
    if (!isNaN(i)) {
      this.colorIndex = this.clampIdx(i, this.colors.length);
      this.syncDerived();
      this.statusMsg = `Applied ${this.curColorName}`;
    }
  },
  onSecondaryChange(e) {
    const i = parseInt(e.newValue, 10);
    if (!isNaN(i)) {
      this.secondaryIndex = this.clampIdx(i, this.secondaries.length);
      this.syncDerived();
    }
  },

  toggleDate() { this.date = !this.date; this.syncDerived(); },
  toggleSteps() { this.steps = !this.steps; this.syncDerived(); },
  toggleHr() { this.hr = !this.hr; this.syncDerived(); },
  toggleBatt() { this.batt = !this.batt; this.syncDerived(); },

  onNext(e) {
    this.syncDerived();
    if (e.index === 0 && (this.dialIndex < 0 || this.dialIndex >= this.dials.length)) {
      this.statusMsg = 'Select a dial first';
      return { pendingIndex: e.index };
    }
    this.statusMsg = '';
    return { pendingIndex: e.pendingIndex };
  },

  onBack(e) {
    this.statusMsg = '';
    return { pendingIndex: e.pendingIndex };
  },

  onChange(e) {
    this.stepIndex = e.index;
    this.syncDerived();
  },

  onFinish() {
    this.syncDerived();
    this.saveConfig();
    this.statusMsg = 'Watch face applied';
  },

  onSkip() {
    this.syncDerived();
    this.saveConfig();
    this.stepIndex = null;
    this.stepIndex = 2;
    const el = this.$element('wizard');
    if (el && el.setNextButtonStatus) {
      el.setNextButtonStatus({ status: 'normal', label: 'DONE' });
    }
    this.statusMsg = 'Setup skipped — saved face applied';
  },

  applyStep0Button() {
    if (this.stepIndex !== 0) { return; }
    const el = this.$element('wizard');
    if (el && el.setNextButtonStatus) {
      if (this.hasSaved) {
        el.setNextButtonStatus({ status: 'skip', label: 'SKIP' });
      } else {
        el.setNextButtonStatus({ status: 'normal', label: 'NEXT' });
      }
    }
  },
  onStep0Appear() {
    this.syncDerived();
    this.applyStep0Button();
  },
  onStep1Appear() {
    this.syncDerived();
    const el = this.$element('wizard');
    if (el && el.setNextButtonStatus) {
      el.setNextButtonStatus({ status: 'normal', label: 'NEXT' });
    }
  },
  onStep2Appear() {
    this.syncDerived();
  },

  onSave() {
    this.syncDerived();
    this.saveConfig();
    this.statusMsg = 'Saved';
  },

  onReset() {
    this.dialIndex = 0;
    this.colorIndex = 0;
    this.secondaryIndex = 0;
    this.date = true;
    this.steps = true;
    this.hr = false;
    this.batt = true;
    this.syncDerived();

    this.stepIndex = null;
    this.stepIndex = 0;

    const el = this.$element('wizard');
    if (el && el.setNextButtonStatus) {
      el.setNextButtonStatus({ status: 'normal', label: 'NEXT' });
    }

    this.saveConfig();
    this.statusMsg = 'Reset to defaults';
  },

  onPreview() {
    this.syncDerived();
    this.stepIndex = null;
    this.stepIndex = 2;

    const el = this.$element('wizard');
    if (el && el.setNextButtonStatus) {
      el.setNextButtonStatus({ status: 'normal', label: 'DONE' });
    }
    this.statusMsg = 'Live preview';
  }
};
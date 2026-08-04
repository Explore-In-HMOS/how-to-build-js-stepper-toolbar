import { common } from '@kit.AbilityKit';
import { display } from '@kit.ArkUI';
import { PreviewCard } from '../components/PreviewCard';
import { WatchFaceConfig, WatchFaceStore, defaultConfig } from '../common/WatchFaceStore';
import { ScreenMetrics, readScreenMetrics, defaultMetrics } from '../common/ScreenMetrics';

interface ToggleArgs {
  label: string;
  on: boolean;
  onTap: () => void;
}

const DIALS: string[] = ['Classic', 'Minimal', 'Digital', 'Chrono'];
const DIAL_DESCS: string[] = [
  'Analog hands with full hour indices.',
  'Bare face — hands only.',
  'Large digital time readout.',
  'Analog with chronograph sub-dials.'
];
const COLOR_NAMES: string[] = ['Midnight', 'Graphite', 'Emerald', 'Amber', 'Crimson'];
const COLOR_VALS: string[] = ['#0A0E27', '#2B2F36', '#0F5132', '#8A4B08', '#7F1D1D'];
const SECONDARIES: string[] = ['None', 'Date', 'Steps', 'Heart Rate', 'Battery'];

@Entry
@Component
struct Index {
  @State currentIndex: number = 0;
  @State metrics: ScreenMetrics = defaultMetrics();

  // selected state (single source of truth)
  @State dialIndex: number = 0;
  @State colorIndex: number = 0;
  @State secondaryIndex: number = 0;
  @State date: boolean = true;
  @State steps: boolean = true;
  @State hr: boolean = false;
  @State batt: boolean = true;

  private store: WatchFaceStore = new WatchFaceStore();

  private dialOptions: SelectOption[] = [
    { value: 'Classic' }, { value: 'Minimal' }, { value: 'Digital' }, { value: 'Chrono' }
  ];
  private secondaryOptions: SelectOption[] = [
    { value: 'None' }, { value: 'Date' }, { value: 'Steps' }, { value: 'Heart Rate' }, { value: 'Battery' }
  ];
  private colorOptions: SelectOption[] = [
    { value: 'Midnight' }, { value: 'Graphite' }, { value: 'Emerald' }, { value: 'Amber' }, { value: 'Crimson' }
  ];

  aboutToAppear(): void {
    const ctx: common.Context | undefined = this.getUIContext().getHostContext();
    if (ctx !== undefined) {
      this.store.init(ctx as common.UIAbilityContext);
    }
    const c: WatchFaceConfig = this.store.load();
    this.dialIndex = c.dialIndex;
    this.colorIndex = c.colorIndex;
    this.secondaryIndex = c.secondaryIndex;
    this.date = c.date;
    this.steps = c.steps;
    this.hr = c.hr;
    this.batt = c.batt;

    this.metrics = readScreenMetrics();
    try {
      display.on('change', (id: number) => {
        this.metrics = readScreenMetrics();
      });
    } catch (e) {
      // best-effort
    }
  }

  aboutToDisappear(): void {
    try {
      display.off('change');
    } catch (e) {
      // ignore
    }
  }

  private curColorVal(): string {
    return COLOR_VALS[this.colorIndex];
  }

  private curColorName(): string {
    return COLOR_NAMES[this.colorIndex];
  }

  private snapshot(): WatchFaceConfig {
    return {
      dialIndex: this.dialIndex,
      colorIndex: this.colorIndex,
      secondaryIndex: this.secondaryIndex,
      date: this.date,
      steps: this.steps,
      hr: this.hr,
      batt: this.batt
    };
  }

  private persist(): void {
    this.store.save(this.snapshot());
  }

  private toast(msg: string): void {
    try {
      this.getUIContext().getPromptAction().showToast({ message: msg, duration: 1500 });
    } catch (e) {
      // ignore
    }
  }

  private resetAll(): void {
    const d: WatchFaceConfig = defaultConfig();
    this.dialIndex = d.dialIndex;
    this.colorIndex = d.colorIndex;
    this.secondaryIndex = d.secondaryIndex;
    this.date = d.date;
    this.steps = d.steps;
    this.hr = d.hr;
    this.batt = d.batt;
    this.currentIndex = 0;
    this.persist();
    this.toast('Reset to defaults');
  }

  private stepPadding(): Padding {

    return {
      left: this.metrics.safeInset,
      right: this.metrics.safeInset,
      top: 8,
      bottom: 14
    };
  }

  @Builder
  swatchBuilder() {
    Text(this.curColorName())
      .fontSize(12)
      .fontWeight(FontWeight.Bold)
      .fontColor(Color.White)
      .maxLines(1)
      .textOverflow({ overflow: TextOverflow.Ellipsis })
      .padding({ left: 12, right: 12, top: 4, bottom: 4 })
      .borderRadius(12)
      .border({ width: 1, color: Color.White })
      .backgroundColor(this.curColorVal())
  }

  @Builder
  header(title: string) {
    Text(title)
      .fontSize(20)
      .fontWeight(FontWeight.Bold)
      .fontColor(Color.White)
      .maxLines(1)
      .textOverflow({ overflow: TextOverflow.Ellipsis })
      .width('100%')
      .textAlign(TextAlign.Center)
      .margin({ bottom: 4 })
  }

  @Builder
  fieldLabel(text: string) {
    Text(text)
      .fontSize(15)
      .fontColor('#8A97AE')
      .width('100%')
      .textAlign(TextAlign.Center)
      .margin({ top: 6, bottom: 4 })
  }

  @Builder
  toggleRow(args: ToggleArgs) {
    Row() {
      Text(args.label)
        .fontSize(16)
        .fontColor('#E6F0FF')
        .layoutWeight(1)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })

      Text(args.on ? 'ON' : 'OFF')
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor(args.on ? '#05070F' : '#8A97AE')
        .backgroundColor(args.on ? '#4ADE80' : '#20263A')
        .borderRadius(13)
        .padding({ left: 13, right: 13, top: 4, bottom: 4 })
    }
    .width('100%')
    .padding({ top: 8, bottom: 8 })
    .justifyContent(FlexAlign.SpaceBetween)
    .alignItems(VerticalAlign.Center)
    .onClick(args.onTap)
  }

  build() {
    Column() {
      Stepper({ index: this.currentIndex }) {

      StepperItem() {
        Scroll() {
          Column() {
            this.header('Choose Dial')
            Divider().strokeWidth(1).color('#2A3350').margin({ top: 6, bottom: 10 })

            Select(this.dialOptions)
              .selected(this.dialIndex)
              .value(DIALS[this.dialIndex])
              .font({ size: 16 })
              .fontColor('#E6F0FF')
              .optionWidth(200)
              .optionHeight(200)
              .menuAlign(MenuAlignType.CENTER)
              .width('100%')
              .onSelect((index: number) => {
                this.dialIndex = index;
                this.persist();
              })

            this.fieldLabel(DIAL_DESCS[this.dialIndex])

            Text('Reset to defaults')
              .fontSize(13)
              .fontColor('#6C7A99')
              .margin({ top: 18 })
              .padding({ top: 6, bottom: 6, left: 14, right: 14 })
              .onClick(() => { this.resetAll(); })
          }
          .width('100%')
          .padding(this.stepPadding())
        }
        .scrollBar(BarState.Auto)
        .edgeEffect(EdgeEffect.Spring)
        .width('100%')
        .height('100%')
      }
      .prevLabel('')
      .nextLabel('Next')

      StepperItem() {
        Scroll() {
          Column() {
            this.header('Complications')
            Divider().strokeWidth(1).color('#2A3350').margin({ top: 6, bottom: 6 })

            this.toggleRow({ label: 'Date', on: this.date, onTap: () => { this.date = !this.date; this.persist(); } })
            this.toggleRow({ label: 'Steps', on: this.steps, onTap: () => { this.steps = !this.steps; this.persist(); } })
            this.toggleRow({ label: 'Heart Rate', on: this.hr, onTap: () => { this.hr = !this.hr; this.persist(); } })
            this.toggleRow({ label: 'Battery', on: this.batt, onTap: () => { this.batt = !this.batt; this.persist(); } })

            Divider().strokeWidth(1).color('#2A3350').margin({ top: 6, bottom: 6 })
            this.fieldLabel('Secondary slot')
            Select(this.secondaryOptions)
              .selected(this.secondaryIndex)
              .value(SECONDARIES[this.secondaryIndex])
              .font({ size: 16 })
              .fontColor('#E6F0FF')
              .optionWidth(200)
              .optionHeight(200)
              .menuAlign(MenuAlignType.CENTER)
              .width('100%')
              .onSelect((index: number) => {
                this.secondaryIndex = index;
                this.persist();
              })
          }
          .width('100%')
          .padding(this.stepPadding())
        }
        .scrollBar(BarState.Auto)
        .edgeEffect(EdgeEffect.Spring)
        .width('100%')
        .height('100%')
      }
      .prevLabel('Back')
      .nextLabel('Next')

      StepperItem() {
        Scroll() {
          Column() {
            this.header('Color')
            Divider().strokeWidth(1).color('#2A3350').margin({ top: 6, bottom: 10 })

            Select(this.colorOptions)
              .selected(this.colorIndex)
              .value(COLOR_NAMES[this.colorIndex])
              .font({ size: 16 })
              .fontColor('#E6F0FF')
              .optionWidth(200)
              .optionHeight(200)
              .menuAlign(MenuAlignType.CENTER)
              .width('100%')
              .onSelect((index: number) => {
                this.colorIndex = index;
                this.persist();
              })

            PreviewCard({
              dialName: DIALS[this.dialIndex],
              faceColor: this.curColorVal(),
              faceSize: this.metrics.previewSize,
              swatch: () => { this.swatchBuilder() }
            })
              .margin({ top: 14 })
          }
          .width('100%')
          .padding(this.stepPadding())
        }
        .scrollBar(BarState.Auto)
        .edgeEffect(EdgeEffect.Spring)
        .width('100%')
        .height('100%')
      }
      .prevLabel('Back')
      .nextLabel('Done')
      }
      .layoutWeight(1)
      .width('100%')
      .onChange((prevIndex: number, index: number) => {
        this.currentIndex = index;
      })
      .onFinish(() => {
        this.persist();
        this.toast('Watch face saved');
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#05070F')
    .padding({
      top: this.metrics.isRound ? this.metrics.safeInset : 8,
      bottom: this.metrics.isRound ? this.metrics.safeInset : 8
    })
  }
}

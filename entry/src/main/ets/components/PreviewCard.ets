/*
 * PreviewCard.ets
 * Custom component = the ArkTS equivalent of a JS-UI custom component with a
 * <slot>. Data arrives via @Prop; the color swatch is INJECTED by the parent
 * through @BuilderParam `swatch` (the <slot> replacement). Kept intentionally
 * minimal so it reads clearly on a small round watch face.
 */
@Component
export struct PreviewCard {
  @Prop dialName: string;
  @Prop faceColor: string;
  @Prop faceSize: number;   // face diameter in vp, computed from the real display
  @BuilderParam swatch: () => void;

  build() {
    Column() {
      Text('10:08')
        .fontSize(28)
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.White)

      Text(this.dialName)
        .fontSize(13)
        .fontColor('#C9D4E5')
        .margin({ top: 2 })
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .constraintSize({ maxWidth: '86%' })

      // Injected slot content (the color swatch) renders here.
      Column() {
        this.swatch()
      }
      .margin({ top: 8 })
    }
    .width(this.faceSize)
    .height(this.faceSize)
    .borderRadius(this.faceSize / 2)
    .border({ width: 2, color: Color.White })
    .backgroundColor(this.faceColor)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .padding(10)
  }
}

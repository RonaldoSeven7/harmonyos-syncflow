import { router } from '@kit.ArkUI';

@Entry
@Component
struct ReportPage {
  @State content: string = '';

  build() {
    Column() {
      Row() {
        Text('< 返回')
          .fontSize(16)
          .onClick(() => router.back())
        Text('写日报')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .margin({ left: 16 })
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#FFFFFF')

      Column() {
        TextArea({ placeholder: '请输入今日工作总结...' })
          .height(200)
          .onChange((value: string) => this.content = value)
          .margin({ bottom: 16 })
          .backgroundColor('#FFFFFF')

        Button('提交日报')
          .width('100%')
          .onClick(() => {
            router.back();
          })
      }
      .padding(16)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F1F3F5')
  }
}

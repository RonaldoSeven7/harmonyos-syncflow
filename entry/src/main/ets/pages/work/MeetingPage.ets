import router from '@ohos.router';
import promptAction from '@ohos.promptAction';

@Entry
@Component
struct MeetingPage {
  build() {
    Column() {
      Row() {
        Text('< 返回')
          .fontSize(16)
          .onClick(() => router.back())
        Text('会议预定')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .margin({ left: 16 })
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#FFFFFF')

      List() {
        ForEach(['会议室A (10人)', '会议室B (20人)', '大会议室 (50人)'], (item: string) => {
          ListItem() {
            Row() {
              Column() {
                Text(item)
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                Text('设备：投影仪、白板、VR全景')
                  .fontSize(12)
                  .fontColor('#999999')
                  .margin({ top: 4 })
              }
              Blank()
              Button('预定')
                .height(32)
                .fontSize(14)
                .backgroundColor('#2A5CAA')
                .onClick(() => {
                  promptAction.showToast({ message: '预订成功！已同步至日历' });
                })
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#FFFFFF')
            .borderRadius(8)
            .margin({ bottom: 8 })
          }
        })
      }
      .padding(16)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F1F3F5')
  }
}

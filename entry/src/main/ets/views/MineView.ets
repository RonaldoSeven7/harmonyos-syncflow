import { router } from '@kit.ArkUI';
import { AuthService } from '../services/AuthService';

@Component
export struct MineView {
  @State username: string = '演示访客';

  aboutToAppear(): void {
    const user = AuthService.getCurrentDemoUser();
    if (user && user.username) {
      this.username = user.username;
    }
  }

  build() {
    Column() {
      Column() {
        Row() {
          Row()
            .width(72)
            .height(72)
            .borderRadius(36)
            .backgroundColor('#FFFFFF')
            .margin({ right: 16 })

          Column() {
            Text(this.username)
              .fontSize(22)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')
              .margin({ bottom: 6 })
            Text('v0.1.0-alpha 本地演示模式')
              .fontSize(12)
              .fontColor('#EEFFFFFF')
              .backgroundColor('#33FFFFFF')
              .padding({ left: 8, right: 8, top: 3, bottom: 3 })
              .borderRadius(6)
          }
          .alignItems(HorizontalAlign.Start)
        }
        .width('100%')
        .padding({ top: 56, bottom: 36, left: 24, right: 24 })
      }
      .width('100%')
      .linearGradient({
        angle: 180,
        colors: [[0x007DFF, 0.0], [0x4A90FF, 1.0]]
      })

      Column() {
        this.MenuItem('我的收藏（原型占位）')
        this.MenuItem('浏览历史（原型占位）')
        this.MenuItem('系统设置（原型占位）')
      }
      .width('100%')
      .padding(16)
      .margin({ top: -18 })
      .backgroundColor('#FFFFFF')
      .borderRadius({ topLeft: 24, topRight: 24 })

      Blank()

      Button('退出演示模式')
        .width('90%')
        .height(48)
        .backgroundColor('#FF4040')
        .fontColor('#FFFFFF')
        .fontSize(16)
        .margin({ bottom: 24 })
        .onClick(() => {
          AuthService.clearDemoSession();
          router.replaceUrl({ url: 'pages/Auth' });
        })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F1F3F5')
  }

  @Builder MenuItem(title: string) {
    Row() {
      Text(title)
        .fontSize(15)
        .fontColor('#333333')
      Blank()
      Text('>')
        .fontSize(15)
        .fontColor('#CCCCCC')
    }
    .width('100%')
    .height(54)
    .border({ width: { bottom: 1 }, color: '#F1F3F5' })
    .alignItems(VerticalAlign.Center)
  }
}

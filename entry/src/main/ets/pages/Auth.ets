import router from '@ohos.router';
import { AuthService } from '../services/AuthService';

/**
 * SyncFlow v0.1.0-alpha 演示入口页面
 * 无真实密码校验与后端认证，仅用于本地界面与基础能力体验。
 */
@Entry
@Component
struct Auth {
  @State nickname: string = '演示访客';
  @State message: string = '';
  @State isLoading: boolean = false;

  aboutToAppear(): void {
    try {
      AuthService.init(getContext(this));
    } catch (e) {
      console.error('AuthService demo init failed:', JSON.stringify(e));
    }
  }

  private async enterDemoMode(): Promise<void> {
    if (this.isLoading) {
      return;
    }
    if (this.nickname.trim().length === 0) {
      this.message = '请输入演示昵称';
      return;
    }

    this.isLoading = true;
    this.message = '';
    try {
      const result = await AuthService.enterDemo(this.nickname);
      if (result.code === 200) {
        router.replaceUrl({ url: 'pages/MainPage' });
      } else {
        this.message = result.message;
      }
    } catch (err) {
      this.message = '进入演示模式失败';
      console.error('enterDemoMode error:', JSON.stringify(err));
    } finally {
      this.isLoading = false;
    }
  }

  private async enterProviderDemo(provider: 'wechat' | 'qq' | 'weibo'): Promise<void> {
    if (this.isLoading) {
      return;
    }
    this.isLoading = true;
    this.message = '';
    try {
      const result = await AuthService.enterProviderDemo(provider);
      if (result.code === 200) {
        router.replaceUrl({ url: 'pages/MainPage' });
      }
    } finally {
      this.isLoading = false;
    }
  }

  build() {
    Stack() {
      Column() {
        Column() {
          Text('SyncFlow')
            .fontSize(26)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
            .padding({ left: 16, right: 16, top: 10, bottom: 10 })
            .borderRadius(14)
            .backgroundColor('#2A5CAA')
            .margin({ bottom: 12 })

          Text('v0.1.0-alpha 个人与团队效能工作台原型')
            .fontSize(14)
            .fontColor('#666666')
        }
        .margin({ top: 72, bottom: 28 })

        Column() {
          // 显式演示模式提示横幅
          Column() {
            Text('当前为本地演示模式（无真实密码与后端认证）')
              .fontSize(13)
              .fontWeight(FontWeight.Medium)
              .fontColor('#8A5A00')
            Text('不采集、不保存任何密码或鉴权令牌，仅用于原型页面体验。')
              .fontSize(12)
              .fontColor('#8A5A00')
              .margin({ top: 4 })
          }
          .width('100%')
          .padding(12)
          .backgroundColor('#FFF7E6')
          .border({ width: 1, color: '#FFD591' })
          .borderRadius(10)
          .alignItems(HorizontalAlign.Start)
          .margin({ bottom: 20 })

          Text('演示昵称')
            .fontSize(14)
            .fontColor('#333333')
            .width('100%')
            .margin({ bottom: 8 })

          TextInput({ placeholder: '输入演示昵称（如：演示访客）', text: this.nickname })
            .height(48)
            .borderRadius(12)
            .padding({ left: 16, right: 16 })
            .backgroundColor('#F5F6FA')
            .onChange((val: string) => {
              this.nickname = val;
            })
            .margin({ bottom: 20 })

          if (this.message) {
            Text(this.message)
              .fontSize(13)
              .fontColor('#FF4040')
              .width('100%')
              .margin({ bottom: 12 })
          }

          Button('进入演示工作台')
            .width('100%')
            .height(48)
            .backgroundColor('#2A5CAA')
            .borderRadius(24)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .enabled(!this.isLoading)
            .onClick(() => {
              this.enterDemoMode();
            })
        }
        .width('90%')
        .padding(24)
        .backgroundColor('#FFFFFF')
        .borderRadius(20)
        .shadow({ radius: 24, color: '#12000000', offsetY: 8 })

        Blank()

        Column() {
          Text('模拟快捷访客入口（无真实 OAuth）')
            .fontSize(12)
            .fontColor('#999999')
            .margin({ bottom: 14 })

          Row({ space: 28 }) {
            this.DemoBadge('微信', '#07C160', () => { this.enterProviderDemo('wechat'); })
            this.DemoBadge('QQ', '#12B7F5', () => { this.enterProviderDemo('qq'); })
            this.DemoBadge('微博', '#E6162D', () => { this.enterProviderDemo('weibo'); })
          }
        }
        .margin({ bottom: 40 })
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F5F7FA')

      if (this.isLoading) {
        Column() {
          LoadingProgress()
            .width(48)
            .height(48)
            .color('#FFFFFF')
          Text('正在进入演示模式...')
            .fontSize(14)
            .fontColor('#FFFFFF')
            .margin({ top: 12 })
        }
        .width('100%')
        .height('100%')
        .backgroundColor('#66000000')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      }
    }
    .width('100%')
    .height('100%')
  }

  @Builder DemoBadge(label: string, color: string, action: () => void) {
    Column() {
      Text(label.substring(0, 1))
        .fontSize(18)
        .fontColor('#FFFFFF')
        .width(44)
        .height(44)
        .borderRadius(22)
        .backgroundColor(color)
        .textAlign(TextAlign.Center)
        .margin({ bottom: 6 })
      Text(label)
        .fontSize(12)
        .fontColor('#999999')
    }
    .onClick(action)
  }
}

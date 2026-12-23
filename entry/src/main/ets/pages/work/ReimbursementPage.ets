import router from '@ohos.router';
import promptAction from '@ohos.promptAction';

@Entry
@Component
struct ReimbursementPage {
  @State imageSrc: string = '';

  build() {
    Column() {
      Row() {
        Text('< 返回')
          .fontSize(16)
          .onClick(() => router.back())
        Text('智能报销')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .margin({ left: 16 })
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#FFFFFF')

      Column() {
        // 拍照区域
        Column() {
          if (this.imageSrc) {
             Text('✅ 已识别发票信息')
               .fontSize(16)
               .fontColor('#00B578')
               .margin({ bottom: 8 })
             Text('金额：¥ 1,280.00')
               .fontSize(20)
               .fontWeight(FontWeight.Bold)
          } else {
            Text('📷')
              .fontSize(48)
              .margin({ bottom: 8 })
            Text('点击拍摄发票')
              .fontSize(14)
              .fontColor('#666666')
          }
        }
        .width('100%')
        .height(200)
        .backgroundColor('#FFFFFF')
        .justifyContent(FlexAlign.Center)
        .borderRadius(8)
        .borderStyle(BorderStyle.Dashed)
        .borderWidth(1)
        .borderColor('#CCCCCC')
        .margin({ bottom: 16 })
        .onClick(() => {
          // 模拟拍照/OCR识别
          promptAction.showToast({ message: '正在识别发票...' });
          setTimeout(() => {
            this.imageSrc = 'mock_url';
            promptAction.showToast({ message: '识别成功' });
          }, 1500);
        })

        Button('手动填写')
          .width('100%')
          .backgroundColor('#FFFFFF')
          .fontColor('#333333')
          .margin({ bottom: 16 })
        
        Button('提交报销单')
          .width('100%')
          .backgroundColor('#2A5CAA')
          .type(ButtonType.Capsule)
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

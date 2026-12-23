import { WorkService, AttendanceRecord } from '../../services/WorkService';
import router from '@ohos.router';

@Entry
@Component
struct AttendancePage {
  @State currentTime: string = '';
  @State location: string = '正在定位...';
  @State records: AttendanceRecord[] = [];
  @State isClocking: boolean = false;
  @State showFaceMock: boolean = false;

  aboutToAppear() {
    this.updateTime();
    setInterval(() => this.updateTime(), 1000);
    // 模拟定位
    setTimeout(() => {
      this.location = 'SyncFlow 演示办公区（模拟定位）';
    }, 1500);
  }

  updateTime(): void {
    const now = new Date();
    this.currentTime = now.toLocaleTimeString();
  }

  async handleClockIn() {
    if (this.isClocking) return;
    
    // 模拟人脸识别过程
    this.showFaceMock = true;
    setTimeout(async () => {
      this.showFaceMock = false;
      this.isClocking = true;
      try {
        const record = await WorkService.clockIn(this.location);
        this.records.unshift(record);
      } finally {
        this.isClocking = false;
      }
    }, 2000);
  }

  build() {
    Stack() {
      Column() {
        // 顶部导航
        Row() {
          Text('< 返回')
            .fontSize(16)
            .onClick(() => router.back())
          Text('考勤打卡')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .margin({ left: 16 })
        }
        .width('100%')
        .padding(16)
        .backgroundColor('#FFFFFF')

        // 打卡圆盘
        Column() {
          Text(this.currentTime)
            .fontSize(32)
            .fontWeight(FontWeight.Bold)
            .margin({ bottom: 8 })
          
          Row() {
            Text('📍 ')
            Text(this.location)
              .fontSize(14)
              .fontColor('#666666')
          }
          .margin({ bottom: 32 })
          
          Button('人脸打卡')
            .width(160)
            .height(160)
            .borderRadius(80)
            .backgroundColor('#2A5CAA')
            .fontSize(24)
            .shadow({ radius: 10, color: '#402A5CAA', offsetY: 4 })
            .onClick(() => this.handleClockIn())
            .opacity(this.isClocking ? 0.7 : 1)
        }
        .width('100%')
        .height(400)
        .justifyContent(FlexAlign.Center)
        .backgroundColor('#FFFFFF')
        .margin({ top: 16, bottom: 16 })
        .borderRadius(16)

        // 记录列表
        List() {
          ForEach(this.records, (item: AttendanceRecord) => {
            ListItem() {
              Row() {
                Column() {
                  Text(item.type === 'check_in' ? '上班打卡' : '下班打卡')
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                  Text(item.time)
                    .fontSize(14)
                    .fontColor('#999999')
                    .margin({ top: 4 })
                }
                
                Blank()
                Text(item.location)
                  .fontSize(12)
                  .fontColor('#666666')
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
        .layoutWeight(1)
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F1F3F5')

      // 人脸识别模拟遮罩
      if (this.showFaceMock) {
        Column() {
          Text('😐')
            .fontSize(80)
            .margin({ bottom: 20 })
          Text('正在进行人脸识别...')
            .fontSize(18)
            .fontColor(Color.White)
        }
        .width('100%')
        .height('100%')
        .backgroundColor('#CC000000')
        .justifyContent(FlexAlign.Center)
        .zIndex(999)
      }
    }
  }
}

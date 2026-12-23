import router from '@ohos.router';

@Component
export struct WorkView {
  private commonApps: Array<AppItem> = [
    { name: '考勤打卡', icon: '⏰', url: 'pages/work/AttendancePage', color: '#007DFF' },
    { name: '审批', icon: '✓', url: 'pages/work/ApprovalPage', color: '#FFB800' },
    { name: '日报', icon: '📝', url: 'pages/work/ReportPage', color: '#00B578' },
    { name: '会议', icon: '📅', url: 'pages/work/MeetingPage', color: '#722ED1' },
    { name: '智能报销', icon: '💰', url: 'pages/work/ReimbursementPage', color: '#FA541C' },
    { name: '云盘', icon: '☁️', url: '', color: '#1890FF' },
    { name: '通讯录', icon: '📖', url: '', color: '#FA8C16' },
    { name: '更多', icon: '⋯', url: '', color: '#999999' },
  ];

  build() {
    Column() {
      // 顶部
      Row() {
        Text('工作台')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#2A5CAA')
        
        Blank()
        
        // 组织切换模拟
        Row() {
          Text('SyncFlow 演示组织')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .margin({ right: 4 })
          Text('▼')
            .fontSize(10)
        }
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16, bottom: 16 })
      .backgroundColor('#FFFFFF')

      Scroll() {
        Column() {
          // 常用应用卡片
          Column() {
            Text('常用应用')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .margin({ bottom: 12 })
            
            Grid() {
              ForEach(this.commonApps, (item: AppItem) => {
                GridItem() {
                  Column() {
                    Text(item.icon)
                      .fontSize(28)
                      .width(48)
                      .height(48)
                      .borderRadius(12)
                      .backgroundColor(item.color + '15') // 浅色背景
                      .textAlign(TextAlign.Center)
                      .margin({ bottom: 8 })
                    
                    Text(item.name)
                      .fontSize(12)
                      .fontColor('#333333')
                  }
                  .width('100%')
                  .height(80)
                  .justifyContent(FlexAlign.Center)
                  .onClick(() => {
                    if (item.url) {
                      router.pushUrl({ url: item.url });
                    }
                  })
                }
              })
            }
            .columnsTemplate('1fr 1fr 1fr 1fr')
            .rowsGap(16)
            .height(180) // 2行高度
          }
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .margin({ top: 12, left: 12, right: 12 })
          .shadow({ radius: 4, color: '#05000000', offsetY: 2 })

          // 待办事项卡片 (Mock)
          Column() {
            Row() {
              Text('待办事项')
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
              Blank()
              Text('3')
                .fontSize(12)
                .fontColor(Color.White)
                .backgroundColor('#FF4D4F')
                .borderRadius(8)
                .padding({ left: 6, right: 6 })
            }
            .width('100%')
            .margin({ bottom: 12 })

            this.TodoItem('待审批：采购申请单', '10:30', '#FFB800')
            this.TodoItem('会议提醒：项目周会', '14:00', '#722ED1')
            this.TodoItem('待填写：Q3绩效考核', '截止今日', '#FA541C')
          }
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .margin(12)
          .shadow({ radius: 4, color: '#05000000', offsetY: 2 })

          // 数据概览 (Mock)
          Column() {
            Text('数据概览')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .margin({ bottom: 12 })
            
            Row() {
              this.DataCard('本月考勤', '全勤', '#00B578')
              Blank()
              this.DataCard('待报销', '¥ 1,280', '#FA541C')
            }
            .width('100%')
          }
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .margin({ left: 12, right: 12, bottom: 20 })
          .shadow({ radius: 4, color: '#05000000', offsetY: 2 })
        }
      }
      .layoutWeight(1)
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F1F3F5')
  }

  @Builder TodoItem(title: string, time: string, color: string) {
    Row() {
      Row()
        .width(4)
        .height(16)
        .backgroundColor(color)
        .borderRadius(2)
        .margin({ right: 12 })
      
      Text(title)
        .fontSize(14)
        .fontColor('#333')
      
      Blank()
      
      Text(time)
        .fontSize(12)
        .fontColor('#999')
    }
    .width('100%')
    .height(44)
    .border({ width: { bottom: 1 }, color: '#F5F5F5' })
  }

  @Builder DataCard(title: string, value: string, color: string) {
    Column() {
      Text(title)
        .fontSize(12)
        .fontColor('#666')
        .margin({ bottom: 8 })
      Text(value)
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor(color)
    }
    .width('48%')
    .padding(16)
    .backgroundColor('#F9FAFB')
    .borderRadius(8)
  }
}

interface AppItem {
  name: string;
  icon: string;
  url: string;
  color: string;
}

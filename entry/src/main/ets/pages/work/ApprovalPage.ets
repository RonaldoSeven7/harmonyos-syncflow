import { WorkService, ApprovalItem } from '../../services/WorkService';
import { router } from '@kit.ArkUI';

@Entry
@Component
struct ApprovalPage {
  @State list: ApprovalItem[] = [];

  async aboutToAppear() {
    this.list = await WorkService.getApprovalList();
  }

  build() {
    Column() {
      // 顶部导航
      Row() {
        Text('< 返回')
          .fontSize(16)
          .onClick(() => router.back())
        Text('审批中心')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .margin({ left: 16 })
        Blank()
        Text('+ 发起')
          .fontSize(16)
          .fontColor('#007DFF')
          .onClick(() => {
             // 模拟发起
             WorkService.submitApproval('新的申请', 'leave').then(() => {
               this.list.unshift({
                 id: Date.now().toString(),
                 title: '新的申请',
                 type: 'leave',
                 status: 'pending',
                 date: new Date().toLocaleDateString()
               })
             })
          })
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#FFFFFF')

      List() {
        ForEach(this.list, (item: ApprovalItem) => {
          ListItem() {
            Row() {
              // 图标
              Text(item.type.substring(0, 1).toUpperCase())
                .width(40)
                .height(40)
                .borderRadius(20)
                .backgroundColor(this.getColorByType(item.type))
                .fontColor('#FFFFFF')
                .textAlign(TextAlign.Center)
                .margin({ right: 12 })

              Column() {
                Text(item.title)
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                Text(item.date)
                  .fontSize(12)
                  .fontColor('#999999')
                  .margin({ top: 4 })
              }
              .alignItems(HorizontalAlign.Start)

              Blank()

              Text(this.getStatusText(item.status))
                .fontSize(14)
                .fontColor(this.getStatusColor(item.status))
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
  }

  getColorByType(type: string) {
    switch (type) {
      case 'leave': return '#FFB800';
      case 'reimbursement': return '#007DFF';
      default: return '#00B578';
    }
  }

  getStatusText(status: string) {
    switch (status) {
      case 'pending': return '审批中';
      case 'approved': return '已通过';
      case 'rejected': return '已拒绝';
      default: return status;
    }
  }

  getStatusColor(status: string) {
    switch (status) {
      case 'pending': return '#FFB800';
      case 'approved': return '#00B578';
      case 'rejected': return '#FF4040';
      default: return '#999999';
    }
  }
}

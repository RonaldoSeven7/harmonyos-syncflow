import { HomeView } from '../views/HomeView';
import { WorkView } from '../views/WorkView';
import { MineView } from '../views/MineView';

@Entry
@Component
struct MainPage {
  @State currentIndex: number = 0;
  private controller: TabsController = new TabsController();

  // 自定义 TabBar 构建函数
  @Builder TabBuilder(title: string, targetIndex: number, selectedIcon: ResourceStr | string, normalIcon: ResourceStr | string) {
    Column() {
      // 这里简单用 Emoji 代替图标
      Text(targetIndex === 0 ? '🏠' : (targetIndex === 1 ? '💼' : '👤')) 
        .fontSize(24)
        .margin({ bottom: 4 })
        
      Text(title)
        .fontColor(this.currentIndex === targetIndex ? '#007DFF' : '#999999')
        .fontSize(12)
        .fontWeight(this.currentIndex === targetIndex ? FontWeight.Medium : FontWeight.Normal)
    }
    .width('100%')
    .height(50)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .onClick(() => {
      this.currentIndex = targetIndex;
      this.controller.changeIndex(targetIndex);
    })
  }

  build() {
    Column() {
      Tabs({ barPosition: BarPosition.End, controller: this.controller }) {
        TabContent() {
          HomeView()
        }
        .tabBar(this.TabBuilder('消息', 0, '', ''))

        TabContent() {
          WorkView()
        }
        .tabBar(this.TabBuilder('工作台', 1, '', ''))

        TabContent() {
          MineView()
        }
        .tabBar(this.TabBuilder('我的', 2, '', ''))
      }
      .vertical(false)
      .barMode(BarMode.Fixed)
      .barWidth('100%')
      .barHeight(60)
      .animationDuration(200)
      .onChange((index: number) => {
        this.currentIndex = index;
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFFFFF')
  }
}

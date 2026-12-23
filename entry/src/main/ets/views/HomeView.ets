import { NewsService, NewsItem } from '../services/NewsService';
import router from '@ohos.router';

@Component
export struct HomeView {
  @State bannerList: NewsItem[] = [];
  @State recommendedList: NewsItem[] = [];
  @State dailyHotList: NewsItem[] = [];
  @State isLoading: boolean = false;

  aboutToAppear() {
    this.loadData();
  }

  async loadData() {
    this.isLoading = true;
    try {
      // 并行加载数据
      const results = await Promise.all([
        NewsService.getBannerNews(),
        NewsService.getRecommendedNews(),
        NewsService.getDailyHot()
      ]);
      const bannerRes = results[0];
      const recommendRes = results[1];
      const hotRes = results[2];
      if (bannerRes.code === 200 && bannerRes.data) {
        this.bannerList = bannerRes.data;
      }
      if (recommendRes.code === 200 && recommendRes.data) {
        this.recommendedList = recommendRes.data;
      }
      if (hotRes.code === 200 && hotRes.data) {
        this.dailyHotList = hotRes.data;
      }

    } catch (e) {
      console.error('Failed to load home data', e);
    } finally {
      this.isLoading = false;
    }
  }

  build() {
    Column() {
      // 顶部标题栏
      Row() {
        Text('SyncFlow 资讯（演示）')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#2A5CAA')
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#FFFFFF')

      List({ space: 12 }) {
        // 1. 轮播图
        ListItem() {
          Swiper() {
            ForEach(this.bannerList, (item: NewsItem) => {
              Stack({ alignContent: Alignment.BottomStart }) {
                // 模拟图片背景
                Row()
                  .width('100%')
                  .height('100%')
                  .backgroundColor(item.imageUrl)
                  .borderRadius(16)

                // 标题遮罩
                Column() {
                  Text(item.title)
                    .fontSize(16)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(Color.White)
                    .maxLines(2)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                }
                .width('100%')
                .padding(12)
                .backgroundColor('#80000000') // 半透明黑
                .borderRadius({ bottomLeft: 16, bottomRight: 16 })
              }
              .width('100%')
              .height(180)
            })
          }
          .autoPlay(true)
          .interval(5000) // 5秒自动切换
          .indicator(true)
          .width('100%')
          .height(180)
        }

        // 2. 专业服务入口 (Grid)
        ListItem() {
          Grid() {
            ForEach(['科技动态', '生活妙招', '美食地图', '旅行攻略'], (item: string, index: number) => {
              GridItem() {
                Column() {
                  Text(item.substring(0, 1))
                    .fontSize(20)
                    .fontColor(Color.White)
                    .width(40)
                    .height(40)
                    .borderRadius(20)
                    .backgroundColor(this.getServiceColor(index))
                    .textAlign(TextAlign.Center)
                    .margin({ bottom: 8 })

                  Text(item)
                    .fontSize(12)
                    .fontColor('#333')
                }
              }
            })
          }
          .columnsTemplate('1fr 1fr 1fr 1fr')
          .height(80)
          .width('100%')
          .backgroundColor(Color.White)
          .borderRadius(12)
          .padding(12)
        }

        // 3. 推荐新闻 (卡片式 + 悬浮动效模拟)
        ListItem() {
          Text('推荐新闻')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .margin({ top: 8, bottom: 8 })
        }

        ForEach(this.recommendedList, (item: NewsItem) => {
          ListItem() {
            Column() {
              Text(item.title)
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .margin({ bottom: 8 })
                .maxLines(2)
                .textOverflow({ overflow: TextOverflow.Ellipsis })

              Text(item.summary)
                .fontSize(12)
                .fontColor('#666')
                .maxLines(2)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .margin({ bottom: 8 })

              Row() {
                Text(item.source)
                  .fontSize(10)
                  .fontColor('#2A5CAA')
                  .backgroundColor('#E6F0FF')
                  .padding({
                    left: 4,
                    right: 4,
                    top: 2,
                    bottom: 2
                  })
                  .borderRadius(4)

                Blank()

                Text(`${item.views}阅读 · ${item.date}`)
                  .fontSize(10)
                  .fontColor('#999')
              }
              .width('100%')
            }
            .width('100%')
            .padding(12)
            .backgroundColor('#FFFFFF')
            .borderRadius(12)
            .shadow({ radius: 4, color: '#10000000', offsetY: 2 }) // 基础阴影
            // 实际 hover 动效在移动端更多体现为点击态，这里保持静态美观
          }
        })

        // 4. 每日精选 (移除热门商品)
        ListItem() {
          Text('每日精选 (百度热点)')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .margin({ top: 16, bottom: 8 })
        }

        ForEach(this.dailyHotList, (item: NewsItem, index: number) => {
          ListItem() {
            Row() {
              Text(`${index + 1}`)
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .fontColor(index < 3 ? '#FF4040' : '#999')
                .width(30)
                .textAlign(TextAlign.Center)

              Column() {
                Text(item.title)
                  .fontSize(15)
                  .fontWeight(FontWeight.Medium)
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })

                Row({ space: 8 }) {
                  ForEach(item.tags || [], (tag: string) => {
                    Text(tag)
                      .fontSize(10)
                      .fontColor('#FF6700')
                      .border({ width: 1, color: '#FF6700' })
                      .borderRadius(4)
                      .padding({ left: 4, right: 4 })
                  })
                  Text(`${item.views} 热度`)
                    .fontSize(10)
                    .fontColor('#999')
                }
                .margin({ top: 4 })
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)

              // 收藏按钮
              Text('★')
                .fontSize(20)
                .fontColor('#DDD') // 默认未收藏
                .onClick(() => {
                  // 模拟收藏逻辑
                })
            }
            .width('100%')
            .padding(12)
            .backgroundColor('#FFFFFF')
            .borderRadius(8)
            .margin({ bottom: 4 })
          }
        })
      }
      .width('100%')
      .layoutWeight(1)
      .padding({ left: 16, right: 16 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F1F3F5')
  }

  getServiceColor(index: number) {
    const colors = ['#2A5CAA', '#FF6700', '#00B578', '#722ED1'];
    return colors[index % colors.length];
  }
}

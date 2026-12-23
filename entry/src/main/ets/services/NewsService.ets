// 模拟 API 响应接口
export interface ApiResponse<T> {
  code: number;
  message: string;
  data?: T;
}

export interface NewsItem {
  id: string;
  title: string;
  summary?: string;
  imageUrl?: string; // 暂时只用颜色块模拟
  source?: string;
  date?: string;
  views?: number;
  tags?: string[];
}

export class NewsService {
  // 获取轮播图新闻
  static async getBannerNews(): Promise<ApiResponse<NewsItem[]>> {
    return new Promise((resolve) => {
      setTimeout(() => {
        resolve({
          code: 200,
          message: 'Success',
          data: [
            { id: '1', title: 'SyncFlow 演示公告：原型工作台 v0.1.0-alpha', imageUrl: '#2A5CAA' },
            { id: '2', title: '科技连接未来：2024开发者大会', imageUrl: '#00B578' },
            { id: '3', title: '全球数字化转型趋势报告', imageUrl: '#FFBF00' }
          ]
        });
      }, 500);
    });
  }

  // 获取推荐新闻 (新浪新闻 Mock)
  static async getRecommendedNews(): Promise<ApiResponse<NewsItem[]>> {
    return new Promise((resolve) => {
      setTimeout(() => {
        resolve({
          code: 200,
          message: 'Success',
          data: [
            { id: '101', title: 'SpaceX 星舰第四次试飞成功', source: '新浪科技', date: '10分钟前', views: 10240, summary: 'SpaceX星舰在得克萨斯州博卡奇卡发射场点火升空...' },
            { id: '102', title: '鸿蒙生态设备突破8亿台', source: 'CCTV央视网', date: '30分钟前', views: 8500, summary: '华为开发者大会上宣布鸿蒙生态最新进展...' },
            { id: '103', title: '新能源汽车下半场：智能化决胜', source: '新浪财经', date: '1小时前', views: 5600, summary: '各大车企纷纷布局端到端大模型自动驾驶...' },
            { id: '104', title: 'AI 绘画工具 Midjourney V7 发布', source: '科技日报', date: '2小时前', views: 12000, summary: '新版本在光影处理和细节生成上有了质的飞跃...' },
            { id: '105', title: '量子计算领域取得重大突破', source: '科学网', date: '3小时前', views: 3400, summary: '中国科学家实现量子纠缠新纪录...' }
          ]
        });
      }, 800);
    });
  }

  // 获取每日精选 (百度热点 Mock)
  static async getDailyHot(): Promise<ApiResponse<NewsItem[]>> {
    return new Promise((resolve) => {
      setTimeout(() => {
        resolve({
          code: 200,
          message: 'Success',
          data: [
            { id: '201', title: '2024年GDP增长目标设定', tags: ['财经', '置顶'], views: 50000 },
            { id: '202', title: '奥运会最新奖牌榜', tags: ['体育', '热点'], views: 42000 },
            { id: '203', title: '最新养老金调整方案公布', tags: ['民生'], views: 38000 },
            { id: '204', title: '国产大模型能力评测报告', tags: ['科技'], views: 30000 },
            { id: '205', title: '全球股市遭遇黑色星期一', tags: ['财经'], views: 28000 }
          ]
        });
      }, 600);
    });
  }
}

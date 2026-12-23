import { UserPreferenceService } from './UserPreferenceService';
import { User } from '../models/User';

export interface ApiResponse<T> {
  code: number;
  message: string;
  data?: T;
}

/**
 * 本地演示会话服务（v0.1.0-alpha）
 * 明确说明：无真实后端认证、无密码存储与比对、不签发真实鉴权令牌。
 * 仅用于在本地体验界面跳转与 Preferences 演示档案读写。
 */
export class AuthService {
  private static context: Context | null = null;
  private static currentDemoUser: User | null = null;

  static async init(context: Context): Promise<void> {
    AuthService.context = context;
    await UserPreferenceService.getInstance().init(context);
  }

  static getCurrentDemoUser(): User | null {
    return AuthService.currentDemoUser;
  }

  static clearDemoSession(): void {
    AuthService.currentDemoUser = null;
  }

  // 无密码演示进入（若不存在则自动创建本地演示档案）
  static async enterDemo(username: string): Promise<ApiResponse<User>> {
    const trimmed = username.trim();
    if (trimmed.length === 0) {
      return {
        code: 400,
        message: '请输入演示昵称'
      };
    }

    await new Promise<void>(resolve => setTimeout(resolve, 300));

    let user = await UserPreferenceService.getInstance().getUser(trimmed);
    if (!user) {
      user = {
        id: 'demo_' + Date.now(),
        username: trimmed,
        mode: 'demo',
        avatar: ''
      };
      await UserPreferenceService.getInstance().saveUser(user);
    }

    AuthService.currentDemoUser = user;
    return {
      code: 200,
      message: '已进入本地演示模式（无真实认证）',
      data: user
    };
  }

  // 模拟第三方入口演示（无真实 OAuth 授权）
  static async enterProviderDemo(provider: 'wechat' | 'qq' | 'weibo'): Promise<ApiResponse<User>> {
    await new Promise<void>(resolve => setTimeout(resolve, 300));
    const demoUser: User = {
      id: `demo_${provider}`,
      username: `演示访客_${provider}`,
      mode: 'demo'
    };
    AuthService.currentDemoUser = demoUser;
    return {
      code: 200,
      message: `已使用 ${provider} 模拟入口进入演示模式`,
      data: demoUser
    };
  }
}

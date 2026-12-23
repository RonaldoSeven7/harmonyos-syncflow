import dataPreferences from '@ohos.data.preferences';
import common from '@ohos.app.ability.common';

// 简单的TypeScript日志工具
class Logger {
  static info(message: string, ...args: any[]) {
    console.log(`[INFO] ${message}`, ...args);
  }

  static error(message: string, ...args: any[]) {
    console.error(`[ERROR] ${message}`, ...args);
  }
}

/**
 * 用户状态管理工具
 */
export class UserStore {
  private static readonly PREF_NAME = 'EcoWorkStore';
  private static readonly KEY_TOKEN = 'auth_token';
  private static readonly KEY_USER_INFO = 'user_info';

  /**
   * 初始化 AppStorage
   */
  static async init(context: common.UIAbilityContext) {
    try {
      const preferences = await dataPreferences.getPreferences(context, UserStore.PREF_NAME);
      const token = await preferences.get(UserStore.KEY_TOKEN, '');
      const userInfoStr = await preferences.get(UserStore.KEY_USER_INFO, '{}');

      // 初始化 AppStorage
      AppStorage.SetOrCreate('token', token);
      AppStorage.SetOrCreate('userInfo', JSON.parse(userInfoStr as string));
      AppStorage.SetOrCreate('isLoggedIn', !!token);

      Logger.info('UserStore initialized', token ? 'Logged in' : 'Guest');
    } catch (err) {
      Logger.error('UserStore init failed', err);
    }
  }

  /**
   * 保存登录状态
   */
  static async login(context: common.UIAbilityContext, token: string, userInfo: Object) {
    try {
      const preferences = await dataPreferences.getPreferences(context, UserStore.PREF_NAME);
      await preferences.put(UserStore.KEY_TOKEN, token);
      await preferences.put(UserStore.KEY_USER_INFO, JSON.stringify(userInfo));
      await preferences.flush();

      // 更新 AppStorage
      AppStorage.Set('token', token);
      AppStorage.Set('userInfo', userInfo);
      AppStorage.Set('isLoggedIn', true);

      Logger.info('User logged in');
    } catch (err) {
      Logger.error('Login save failed', err);
    }
  }

  /**
   * 退出登录
   */
  static async logout(context: common.UIAbilityContext) {
    try {
      const preferences = await dataPreferences.getPreferences(context, UserStore.PREF_NAME);
      await preferences.delete(UserStore.KEY_TOKEN);
      await preferences.delete(UserStore.KEY_USER_INFO);
      await preferences.flush();

      // 更新 AppStorage
      AppStorage.Set('token', '');
      AppStorage.Set('userInfo', {});
      AppStorage.Set('isLoggedIn', false);

      Logger.info('User logged out');
    } catch (err) {
      Logger.error('Logout failed', err);
    }
  }
}

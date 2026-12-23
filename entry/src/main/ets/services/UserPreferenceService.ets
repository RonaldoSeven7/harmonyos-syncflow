import preferences from '@ohos.data.preferences';
import { User } from '../models/User';

const PREFERENCES_NAME = 'syncflow_demo_prefs';
const KEY_USERS = 'demo_profiles';

/**
 * 本地演示档案存储（基于 @ohos.data.preferences）
 * 注意：仅保存非敏感的演示昵称与占位头像字段，不保存密码或真实凭据。
 */
export class UserPreferenceService {
  private static instance: UserPreferenceService;
  private pref: preferences.Preferences | null = null;
  private context: Context | null = null;

  private constructor() {}

  static getInstance(): UserPreferenceService {
    if (!UserPreferenceService.instance) {
      UserPreferenceService.instance = new UserPreferenceService();
    }
    return UserPreferenceService.instance;
  }

  async init(context: Context): Promise<void> {
    this.context = context;
    this.pref = await preferences.getPreferences(context, PREFERENCES_NAME);
  }

  async saveUser(user: User): Promise<void> {
    if (!this.pref) {
      return;
    }
    const usersJson = await this.pref.get(KEY_USERS, '{}') as string;
    const usersMap: Record<string, User> = JSON.parse(usersJson) as Record<string, User>;

    // 仅写入无敏感字段的演示档案
    usersMap[user.username] = {
      id: user.id,
      username: user.username,
      mode: 'demo',
      avatar: user.avatar
    };

    await this.pref.put(KEY_USERS, JSON.stringify(usersMap));
    await this.pref.flush();
  }

  async getUser(username: string): Promise<User | undefined> {
    if (!this.pref) {
      return undefined;
    }
    const usersJson = await this.pref.get(KEY_USERS, '{}') as string;
    const usersMap: Record<string, User> = JSON.parse(usersJson) as Record<string, User>;
    return usersMap[username];
  }

  async getAllUsers(): Promise<User[]> {
    if (!this.pref) {
      return [];
    }
    const usersJson = await this.pref.get(KEY_USERS, '{}') as string;
    const usersMap: Record<string, User> = JSON.parse(usersJson) as Record<string, User>;
    return Object.values(usersMap);
  }
}

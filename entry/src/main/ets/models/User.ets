/**
 * 演示模式用户档案模型（v0.1.0-alpha）
 * 注意：本项目当前不含真实后端认证，不存储密码、令牌或真实用户敏感信息。
 */
export interface User {
  id: string;
  username: string;
  mode: 'demo';
  avatar?: string;
}

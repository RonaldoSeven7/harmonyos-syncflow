/**
 * 全局常量定义文件
 * 统一管理项目的常量，便于维护和修改
 */

/**
 * 应用设计规范常量
 */
export class DesignConstants {
  /** 主色调：深海蓝 */
  static readonly PRIMARY_COLOR = '#0A59F7';
  /** 背景色 */
  static readonly BACKGROUND_COLOR = '#F5F7FA';
  /** 卡片背景色：纯白 */
  static readonly CARD_COLOR = '#FFFFFF';
  /** 正文文字颜色：灰度 */
  static readonly TEXT_COLOR = '#666666';
  /** 标题文字颜色：深色 */
  static readonly TITLE_COLOR = '#333333';
  /** 次要文字颜色 */
  static readonly SECONDARY_TEXT_COLOR = '#999999';
  /** 错误颜色 */
  static readonly ERROR_COLOR = '#FF3B30';
  /** 成功颜色 */
  static readonly SUCCESS_COLOR = '#34C759';
  /** 警告颜色 */
  static readonly WARNING_COLOR = '#FF9500';

  /** 通用圆角大小 */
  static readonly BORDER_RADIUS = 16;
  /** 小圆角 */
  static readonly BORDER_RADIUS_SMALL = 8;
  /** 大圆角 */
  static readonly BORDER_RADIUS_LARGE = 24;

  /** 通用内边距 */
  static readonly PADDING = 16;
  /** 小内边距 */
  static readonly PADDING_SMALL = 8;
  /** 大内边距 */
  static readonly PADDING_LARGE = 24;

  /** 卡片阴影 */
  static readonly CARD_SHADOW: CardShadow = {
    radius: 8,
    color: '#1F000000',
    offsetX: 0,
    offsetY: 2
  };

  /** 字体大小 */
  static readonly FONT_SIZE: FontSize = {
    TITLE_LARGE: 24,
    TITLE: 18,
    BODY: 16,
    SMALL: 14,
    TINY: 12
  };
}

/**
 * 卡片阴影接口
 */
interface CardShadow {
  radius: number;
  color: string;
  offsetX: number;
  offsetY: number;
}

/**
 * 字体大小接口
 */
interface FontSize {
  TITLE_LARGE: number;
  TITLE: number;
  BODY: number;
  SMALL: number;
  TINY: number;
}

/**
 * HTTP请求常量
 */
export class HttpConstants {
  /** 默认请求超时时间（毫秒） */
  static readonly DEFAULT_TIMEOUT = 30000;
  /** 默认基础URL */
  static readonly BASE_URL = 'https://api.syncflow.com';
  /** 请求成功状态码 */
  static readonly SUCCESS_CODE = 200;
  /** 未授权状态码 */
  static readonly UNAUTHORIZED_CODE = 401;
  /** 服务器错误状态码 */
  static readonly SERVER_ERROR_CODE = 500;
}

/**
 * 日志常量
 */
export class LogConstants {
  /** 日志域名 */
  static readonly DOMAIN = 0x0000;
  /** 日志标签 */
  static readonly TAG = 'SyncFlow';
  /** 是否启用调试日志 */
  static readonly ENABLE_DEBUG = true;
}

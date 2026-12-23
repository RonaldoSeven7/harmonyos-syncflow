import { http } from '@kit.NetworkKit';

/**
 * 全局类型定义文件
 * 统一管理项目的类型和接口定义，避免类型污染和循环依赖
 */

/**
 * API统一响应格式
 * @template T - 响应数据的类型
 */
export interface ApiResponse<T> {
  /** HTTP状态码或业务状态码 */
  code: number;
  /** 响应消息 */
  message: string;
  /** 响应数据，可能为空 */
  data?: T;
  /** 时间戳 */
  timestamp?: number;
}

/**
 * HTTP请求配置接口
 * 参考Axios RequestConfig设计
 */
export interface HttpRequestConfig {
  /** 请求方法 */
  method?: http.RequestMethod;
  /** 请求头 */
  headers?: Record<string, string>;
  /** 请求参数（GET请求使用） */
  params?: Record<string, string | number | boolean>;
  /** 请求体（POST/PUT请求使用） */
  data?: object | string;
  /** 超时时间（毫秒） */
  timeout?: number;
  /** 是否显示加载提示 */
  showLoading?: boolean;
  /** 是否显示错误提示 */
  showError?: boolean;
}

/**
 * HTTP拦截器配置
 */
export interface InterceptorConfig {
  /** 请求拦截器 */
  onRequest?: (config: HttpRequestConfig) => HttpRequestConfig | Promise<HttpRequestConfig>;
  /** 响应拦截器 */
  onResponse?: <T>(response: ApiResponse<T>) => ApiResponse<T> | Promise<ApiResponse<T>>;
  /** 错误拦截器 */
  onError?: (error: Error) => void | Promise<void>;
}

/**
 * 日志级别枚举
 */
export enum LogLevel {
  /** 调试信息 */
  DEBUG = 0,
  /** 普通信息 */
  INFO = 1,
  /** 警告信息 */
  WARN = 2,
  /** 错误信息 */
  ERROR = 3
}

/**
 * 权限类型枚举
 */
export enum PermissionType {
  /** 相机权限 */
  CAMERA = 'ohos.permission.CAMERA',
  /** 麦克风权限 */
  MICROPHONE = 'ohos.permission.MICROPHONE',
  /** 音频录制权限 */
  RECORD_AUDIO = 'ohos.permission.RECORD_AUDIO',
  /** 位置权限 */
  LOCATION = 'ohos.permission.LOCATION_IN_BACKGROUND',
  /** 存储权限 */
  STORAGE = 'ohos.permission.READ_MEDIA'
}

/**
 * 权限请求结果
 */
export interface PermissionResult {
  /** 权限是否授予 */
  granted: boolean;
  /** 权限名称 */
  permission: string;
  /** 是否需要显示权限说明对话框 */
  shouldShowRationale?: boolean;
}

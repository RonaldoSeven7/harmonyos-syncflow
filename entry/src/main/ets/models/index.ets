/**
 * 数据模型定义文件
 * 统一管理应用的数据模型和接口定义
 */

/**
 * 用户模型
 */
export interface User {
  /** 用户ID */
  id: string;
  /** 用户名 */
  username: string;
  /** 头像URL */
  avatar?: string;
  /** 邮箱 */
  email?: string;
  /** 手机号 */
  phone?: string;
  /** 认证Token */
  token: string;
  /** 昵称 */
  nickname?: string;
  /** 部门 */
  department?: string;
  /** 职位 */
  position?: string;
}

/**
 * 工作记录类型枚举
 */
export enum WorkRecordType {
  /** 文字记录 */
  TEXT = 'text',
  /** 语音记录 */
  AUDIO = 'audio',
  /** 图片记录 */
  IMAGE = 'image',
  /** 混合记录（文字+媒体） */
  MIXED = 'mixed'
}

/**
 * 工作记录模型
 * 用于记录用户的工作日志、汇报等内容
 */
export interface WorkRecord {
  /** 记录ID */
  id: string;
  /** 用户ID */
  userId: string;
  /** 记录类型 */
  type: WorkRecordType | string;
  /** 标题 */
  title: string;
  /** 文字内容 */
  content?: string;
  /** 音频文件URL */
  audioUrl?: string;
  /** 音频时长（秒） */
  audioDuration?: number;
  /** 图片URL数组 */
  imageUrls?: string[];
  /** 创建时间戳 */
  createdAt: number;
  /** 更新时间戳 */
  updatedAt: number;
  /** 标签 */
  tags?: string[];
  /** 是否已上传 */
  uploaded?: boolean;
}

/**
 * 任务状态枚举
 */
export enum TaskStatus {
  /** 待处理 */
  PENDING = 'pending',
  /** 进行中 */
  IN_PROGRESS = 'in_progress',
  /** 已完成 */
  COMPLETED = 'completed',
  /** 已延期 */
  OVERDUE = 'overdue'
}

/**
 * 任务优先级枚举
 */
export enum TaskPriority {
  /** 低优先级 */
  LOW = 'low',
  /** 中优先级 */
  MEDIUM = 'medium',
  /** 高优先级 */
  HIGH = 'high'
}

/**
 * 任务模型
 */
export interface Task {
  /** 任务ID */
  id: string;
  /** 用户ID */
  userId: string;
  /** 任务标题 */
  title: string;
  /** 任务描述 */
  description?: string;
  /** 任务状态 */
  status: TaskStatus | string;
  /** 优先级 */
  priority: TaskPriority | string;
  /** 截止时间戳 */
  dueDate?: number;
  /** 创建时间戳 */
  createdAt: number;
  /** 完成时间戳 */
  completedAt?: number;
  /** 标签 */
  tags?: string[];
}

/**
 * 今日任务统计
 */
export interface TodayTaskStats {
  /** 今日完成数 */
  completed: number;
  /** 今日总数 */
  total: number;
}

/**
 * 周趋势数据点
 */
export interface WeeklyTrendPoint {
  /** 日期（如：周一、周二） */
  day: string;
  /** 日期数字（1-7） */
  dayNum: number;
  /** 工作时长（小时） */
  hours: number;
}

/**
 * 任务分布统计
 */
export interface TaskDistribution {
  /** 进行中数量 */
  inProgress: number;
  /** 已完成数量 */
  completed: number;
  /** 已延期数量 */
  overdue: number;
}

/**
 * 工作台统计数据模型
 * 用于首页数据看板展示
 */
export interface Statistics {
  /** 今日任务统计 */
  todayTasks: TodayTaskStats;
  /** 本周工作时长（小时） */
  weekWorkHours: number;
  /** 未读消息数 */
  unreadMessages: number;
  /** 效率评分（0-100） */
  efficiencyScore: number;
  /** 本周趋势数据 */
  weeklyTrend: WeeklyTrendPoint[];
  /** 任务分布 */
  taskDistribution: TaskDistribution;
}

/**
 * 快捷功能项
 */
export interface QuickAction {
  /** 功能ID */
  id: string;
  /** 功能名称 */
  name: string;
  /** 图标（Emoji或URL） */
  icon: string;
  /** 跳转路由 */
  route?: string;
  /** 点击回调 */
  action?: () => void;
}

/**
 * 最近动态项
 */
export interface RecentActivity {
  /** 动态ID */
  id: string;
  /** 动态类型 */
  type: 'task' | 'record' | 'message' | 'collaboration';
  /** 标题 */
  title: string;
  /** 描述 */
  description?: string;
  /** 时间戳 */
  timestamp: number;
  /** 图标 */
  icon?: string;
}

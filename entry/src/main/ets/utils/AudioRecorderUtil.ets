import { media } from '@kit.MediaKit';
import { fileIo } from '@kit.CoreFileKit';
import { Logger } from './Logger';
import { PermissionUtil } from './PermissionUtil';
import { PermissionType } from '../types';
import { promptAction } from '@kit.ArkUI';

/**
 * 日志参数接口
 */
interface LogParams {
  outputPath?: string;
  path?: string;
  duration?: string;
}

/**
 * Toast配置接口
 */
interface ToastConfig {
  message: string;
  duration: number;
}

/**
 * 音频录制工具类
 * 
 * 封装鸿蒙系统的音频录制功能，提供简洁易用的录音API。
 * 支持开始、暂停、恢复、停止录音，以及录音文件管理。
 * 
 * 设计原因：
 * - 统一封装录音相关逻辑，便于复用
 * - 自动处理权限申请
 * - 提供友好的错误提示
 * - 支持录音时长统计
 */
export class AudioRecorderUtil {
  private static recorder: media.AVRecorder | null = null;
  private static profile: media.AVRecorderProfile | null = null;
  private static outputPath: string = '';
  private static startTime: number = 0;
  private static pauseTime: number = 0;
  private static totalPauseDuration: number = 0;
  private static isRecording: boolean = false;
  private static isPaused: boolean = false;

  /**
   * 初始化录音器
   * 配置录音参数，准备录音环境
   * 
   * @returns Promise，成功返回true，失败返回false
   */
  static async initialize(): Promise<boolean> {
    try {
      // 1. 检查并申请麦克风权限
      const hasPermission = await PermissionUtil.checkPermission(PermissionType.MICROPHONE);
      if (!hasPermission) {
        const result = await PermissionUtil.requestPermission(PermissionType.MICROPHONE);
        if (!result.granted) {
          Logger.warn('麦克风权限未授予，无法录音');
          const toastConfig: ToastConfig = {
            message: '需要麦克风权限才能录音',
            duration: 2000
          };
          await promptAction.showToast(toastConfig);
          return false;
        }
      }

      // 2. 创建录音器实例
      AudioRecorderUtil.recorder = await media.createAVRecorder();
      
      // 3. 配置录音参数
      AudioRecorderUtil.profile = {
        audioBitrate: 128000,        // 音频比特率
        audioChannels: 2,            // 音频声道数（立体声）
        audioCodec: media.CodecMimeType.AUDIO_AAC,  // 音频编码格式
        audioSampleRate: 44100,      // 采样率
        fileFormat: media.ContainerFormatType.CFT_MPEG_4  // 文件格式
      };

      // 4. 准备录音文件路径
      // 注意：需要从调用方传入context，这里使用临时路径
      // 实际使用时应该通过initialize(context)传入context
      const timestamp = Date.now();
      // 临时使用固定路径，实际应该使用context.filesDir
      AudioRecorderUtil.outputPath = `/data/storage/el2/base/files/audio_${timestamp}.m4a`;

      const logParams: LogParams = {
        outputPath: AudioRecorderUtil.outputPath
      };
      Logger.info('音频录制器初始化成功', logParams);
      return true;
    } catch (error) {
      Logger.error('音频录制器初始化失败', error);
      const toastConfig: ToastConfig = {
        message: '录音器初始化失败',
        duration: 2000
      };
      await promptAction.showToast(toastConfig);
      return false;
    }
  }

  /**
   * 开始录音
   * 
   * @returns Promise，成功返回true，失败返回false
   */
  static async startRecording(): Promise<boolean> {
    try {
      if (!AudioRecorderUtil.recorder || !AudioRecorderUtil.profile) {
        const initialized = await AudioRecorderUtil.initialize();
        if (!initialized) {
          return false;
        }
      }

      if (AudioRecorderUtil.isRecording && !AudioRecorderUtil.isPaused) {
        Logger.warn('录音已在进行中');
        return false;
      }

      // 如果之前暂停了，恢复录音
      if (AudioRecorderUtil.isPaused) {
        await AudioRecorderUtil.recorder!.resume();
        AudioRecorderUtil.isPaused = false;
        AudioRecorderUtil.totalPauseDuration += Date.now() - AudioRecorderUtil.pauseTime;
        Logger.info('恢复录音');
      } else {
        // 首次开始录音
        const avConfig: media.AVRecorderConfig = {
          audioSourceType: media.AudioSourceType.AUDIO_SOURCE_TYPE_MIC,
          profile: AudioRecorderUtil.profile!,
          url: AudioRecorderUtil.outputPath
        };

        await AudioRecorderUtil.recorder!.prepare(avConfig);
        await AudioRecorderUtil.recorder!.start();
        AudioRecorderUtil.startTime = Date.now();
        AudioRecorderUtil.totalPauseDuration = 0;
        AudioRecorderUtil.isRecording = true;
        const logParams: LogParams = {
          outputPath: AudioRecorderUtil.outputPath
        };
        Logger.info('开始录音', logParams);
      }

      return true;
    } catch (error) {
      Logger.error('开始录音失败', error);
      const toastConfig: ToastConfig = {
        message: '开始录音失败',
        duration: 2000
      };
      await promptAction.showToast(toastConfig);
      return false;
    }
  }

  /**
   * 暂停录音
   * 
   * @returns Promise，成功返回true，失败返回false
   */
  static async pauseRecording(): Promise<boolean> {
    try {
      if (!AudioRecorderUtil.recorder || !AudioRecorderUtil.isRecording || AudioRecorderUtil.isPaused) {
        Logger.warn('录音未在进行中，无法暂停');
        return false;
      }

      await AudioRecorderUtil.recorder.pause();
      AudioRecorderUtil.isPaused = true;
      AudioRecorderUtil.pauseTime = Date.now();
      Logger.info('暂停录音');
      return true;
    } catch (error) {
      Logger.error('暂停录音失败', error);
      return false;
    }
  }

  /**
   * 停止录音
   * 
   * @returns Promise，成功返回录音文件路径，失败返回null
   */
  static async stopRecording(): Promise<string | null> {
    try {
      if (!AudioRecorderUtil.recorder || !AudioRecorderUtil.isRecording) {
        Logger.warn('录音未在进行中，无法停止');
        return null;
      }

      await AudioRecorderUtil.recorder.stop();
      await AudioRecorderUtil.recorder.release();
      
      AudioRecorderUtil.isRecording = false;
      AudioRecorderUtil.isPaused = false;
      const duration = AudioRecorderUtil.getRecordingDuration();
      
      const logParams: LogParams = {
        outputPath: AudioRecorderUtil.outputPath,
        duration: `${duration}秒`
      };
      Logger.info('停止录音', logParams);

      const filePath = AudioRecorderUtil.outputPath;
      AudioRecorderUtil.reset();
      
      return filePath;
    } catch (error) {
      Logger.error('停止录音失败', error);
      const toastConfig: ToastConfig = {
        message: '停止录音失败',
        duration: 2000
      };
      await promptAction.showToast(toastConfig);
      return null;
    }
  }

  /**
   * 取消录音
   * 停止录音并删除录音文件
   * 
   * @returns Promise，成功返回true，失败返回false
   */
  static async cancelRecording(): Promise<boolean> {
    try {
    if (AudioRecorderUtil.recorder && AudioRecorderUtil.isRecording) {
      await AudioRecorderUtil.recorder.stop();
      await AudioRecorderUtil.recorder.release();
      }

      // 删除录音文件
    if (AudioRecorderUtil.outputPath) {
        try {
        await fileIo.unlink(AudioRecorderUtil.outputPath);
        const logParams: LogParams = {
          path: AudioRecorderUtil.outputPath
        };
        Logger.info('已删除录音文件', logParams);
        } catch (deleteError) {
          Logger.warn('删除录音文件失败', deleteError);
        }
      }

      AudioRecorderUtil.reset();
      Logger.info('已取消录音');
      return true;
    } catch (error) {
      Logger.error('取消录音失败', error);
      return false;
    }
  }

  /**
   * 获取录音时长（秒）
   * 
   * @returns 录音时长（秒）
   */
  static getRecordingDuration(): number {
    if (!AudioRecorderUtil.isRecording) {
      return 0;
    }

    const currentTime = AudioRecorderUtil.isPaused ? AudioRecorderUtil.pauseTime : Date.now();
    const elapsed = currentTime - AudioRecorderUtil.startTime - AudioRecorderUtil.totalPauseDuration;
    return Math.floor(elapsed / 1000);
  }

  /**
   * 格式化录音时长显示
   * 格式：MM:SS
   * 
   * @param seconds - 秒数
   * @returns 格式化后的时间字符串
   */
  static formatDuration(seconds: number): string {
    const minutes = Math.floor(seconds / 60);
    const secs = seconds % 60;
    return `${minutes.toString().padStart(2, '0')}:${secs.toString().padStart(2, '0')}`;
  }

  /**
   * 检查是否正在录音
   * 
   * @returns 是否正在录音
   */
  static isCurrentlyRecording(): boolean {
    return AudioRecorderUtil.isRecording && !AudioRecorderUtil.isPaused;
  }

  /**
   * 检查是否已暂停
   * 
   * @returns 是否已暂停
   */
  static isCurrentlyPaused(): boolean {
    return AudioRecorderUtil.isPaused;
  }

  /**
   * 获取当前录音文件路径
   * 
   * @returns 录音文件路径，如果未开始录音则返回空字符串
   */
  static getOutputPath(): string {
    return AudioRecorderUtil.outputPath;
  }

  /**
   * 重置录音器状态
   * 释放资源，清空状态
   */
  private static reset(): void {
    AudioRecorderUtil.recorder = null;
    AudioRecorderUtil.profile = null;
    AudioRecorderUtil.outputPath = '';
    AudioRecorderUtil.startTime = 0;
    AudioRecorderUtil.pauseTime = 0;
    AudioRecorderUtil.totalPauseDuration = 0;
    AudioRecorderUtil.isRecording = false;
    AudioRecorderUtil.isPaused = false;
  }

  /**
   * 释放录音器资源
   * 在不需要使用录音器时调用，释放系统资源
   */
  static async release(): Promise<void> {
    try {
    if (AudioRecorderUtil.recorder) {
      if (AudioRecorderUtil.isRecording) {
        await AudioRecorderUtil.recorder.stop();
        }
      await AudioRecorderUtil.recorder.release();
      }
      AudioRecorderUtil.reset();
      Logger.info('录音器资源已释放');
    } catch (error) {
      Logger.error('释放录音器资源失败', error);
    }
  }

  /**
   * 设置录音文件输出路径
   * 允许外部设置自定义的录音文件路径
   * 
   * @param path - 录音文件路径
   */
  static setOutputPath(path: string): void {
    AudioRecorderUtil.outputPath = path;
    const logParams: LogParams = {
      path: path
    };
    Logger.debug('设置录音文件路径', logParams);
  }
}
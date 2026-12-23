import hilog from '@ohos.hilog';

/**
 * 日志工具类
 * 封装 hilog，提供统一的日志输出格式
 */
export class Logger {
  private static readonly DOMAIN: number = 0xFF00;
  private static readonly TAG: string = 'EcoWork';

  private static format(args: Object[]): string {
    return args.map((arg: Object) => {
      if (typeof arg === 'object') {
        try {
          return JSON.stringify(arg);
        } catch (e) {
          return String(arg);
        }
      }
      return String(arg);
    }).join(' ');
  }

  /**
   * 输出 Debug 级别日志
   * @param message 日志内容
   * @param args 可变参数
   */
  static debug(message: string, ...args: Object[]) {
    hilog.debug(Logger.DOMAIN, Logger.TAG, '%{public}s %{public}s', message, Logger.format(args));
  }

  /**
   * 输出 Info 级别日志
   * @param message 日志内容
   * @param args 可变参数
   */
  static info(message: string, ...args: Object[]) {
    hilog.info(Logger.DOMAIN, Logger.TAG, '%{public}s %{public}s', message, Logger.format(args));
  }

  /**
   * 输出 Warn 级别日志
   * @param message 日志内容
   * @param args 可变参数
   */
  static warn(message: string, ...args: Object[]) {
    hilog.warn(Logger.DOMAIN, Logger.TAG, '%{public}s %{public}s', message, Logger.format(args));
  }

  /**
   * 输出 Error 级别日志
   * @param message 日志内容
   * @param args 可变参数
   */
  static error(message: string, ...args: Object[]) {
    hilog.error(Logger.DOMAIN, Logger.TAG, '%{public}s %{public}s', message, Logger.format(args));
  }
}

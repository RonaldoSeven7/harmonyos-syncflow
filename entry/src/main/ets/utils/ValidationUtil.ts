/**
 * 校验工具类
 */
export class ValidationUtil {
  /**
   * 校验用户名 (6-20位字母数字组合)
   */
  static isValidUsername(username: string): boolean {
    const regex = /^[a-zA-Z0-9]{6,20}$/;
    return regex.test(username);
  }

  /**
   * 校验密码 (至少8位，包含字母和数字)
   */
  static isValidPassword(password: string): boolean {
    // 简单示例：8位以上，包含字母数字
    const regex = /^(?=.*[A-Za-z])(?=.*\d)[A-Za-z\d]{8,}$/;
    return regex.test(password);
  }

  /**
   * 校验手机号 (中国大陆)
   */
  static isValidPhone(phone: string): boolean {
    const regex = /^1[3-9]\d{9}$/;
    return regex.test(phone);
  }

  /**
   * 校验邮箱
   */
  static isValidEmail(email: string): boolean {
    const regex = /^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/;
    return regex.test(email);
  }
}

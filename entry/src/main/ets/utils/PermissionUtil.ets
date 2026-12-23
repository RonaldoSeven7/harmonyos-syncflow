import { abilityAccessCtrl, common, Permissions } from '@kit.AbilityKit';
import { Logger } from './Logger';
import type { PermissionResult, PermissionType } from '../types';
import { promptAction } from '@kit.ArkUI';

/**
 * 对话框按钮接口
 */
interface DialogButton {
  text: string;
  color: string;
}

/**
 * 对话框配置接口
 */
interface DialogConfig {
  title: string;
  message: string;
  buttons: Array<DialogButton>;
}

/**
 * 权限管理工具类
 * 
 * 统一处理应用权限申请逻辑，包括相机、麦克风等敏感权限。
 * 封装鸿蒙系统的权限申请流程，提供简洁易用的API。
 * 
 * 设计原因：
 * - 统一权限申请入口，便于维护和升级
 * - 封装复杂的权限申请流程，简化调用
 * - 提供统一的权限状态检查和错误处理
 * - 支持批量权限申请，提高用户体验
 */
export class PermissionUtil {
  private static context: common.UIAbilityContext | null = null;

  /**
   * 初始化权限工具类
   * 必须在应用启动时调用，传入Ability上下文
   * 
   * @param ctx - UIAbility上下文
   */
  static init(ctx: common.UIAbilityContext): void {
    PermissionUtil.context = ctx;
    Logger.info('PermissionUtil initialized');
  }

  /**
   * 检查单个权限是否已授予
   * 
   * @param permission - 权限类型
   * @returns 是否已授予权限
   */
  static async checkPermission(permission: PermissionType | string): Promise<boolean> {
    if (!PermissionUtil.context) {
      Logger.error('PermissionUtil not initialized, call init() first');
      return false;
    }

    try {
      const atManager = abilityAccessCtrl.createAtManager();
      const tokenId = PermissionUtil.context.applicationInfo.accessTokenId;
      const grantStatus = await atManager.checkAccessToken(tokenId, permission as Permissions);

      const granted = grantStatus === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED;
      Logger.debug(`Permission ${permission} check result: ${granted ? 'granted' : 'denied'}`);
      return granted;
    } catch (error) {
      Logger.error(`Failed to check permission: ${permission}`, error);
      return false;
    }
  }

  /**
   * 检查多个权限是否已授予
   * 
   * @param permissions - 权限类型数组
   * @returns 权限检查结果数组
   */
  static async checkPermissions(
    permissions: Array<PermissionType | string>
  ): Promise<Array<PermissionResult>> {
    const results: Array<PermissionResult> = [];

    for (const permission of permissions) {
      const granted = await PermissionUtil.checkPermission(permission);
      const result: PermissionResult = {
        granted: granted,
        permission: permission
      };
      results.push(result);
    }

    return results;
  }

  /**
   * 申请单个权限
   * 
   * @param permission - 权限类型
   * @param showRationale - 是否在拒绝后显示权限说明（默认true）
   * @returns 权限申请结果
   */
  static async requestPermission(
    permission: PermissionType | string,
    showRationale: boolean = true
  ): Promise<PermissionResult> {
    if (!PermissionUtil.context) {
      Logger.error('PermissionUtil not initialized, call init() first');
      const result: PermissionResult = {
        granted: false,
        permission: permission,
        shouldShowRationale: false
      };
      return result;
    }

    try {
      // 1. 先检查权限是否已授予
      const isGranted = await PermissionUtil.checkPermission(permission);
      if (isGranted) {
        Logger.info(`Permission ${permission} already granted`);
        const result: PermissionResult = {
          granted: true,
          permission: permission
        };
        return result;
      }

      // 2. 申请权限
      const atManager = abilityAccessCtrl.createAtManager();
      const permissionList: Array<Permissions> = [permission as Permissions];
      const requestResult = await atManager.requestPermissionsFromUser(
        PermissionUtil.context,
        permissionList
      );

      const granted: boolean = requestResult.authResults.length > 0 &&
        requestResult.authResults[0] === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED;
      
      Logger.info(
        `Permission ${permission} request result: ${granted ? 'granted' : 'denied'}`
      );

      // 3. 如果被拒绝且需要显示说明，弹出提示
      if (!granted && showRationale) {
        await PermissionUtil.showPermissionRationale(permission);
      }

      const result: PermissionResult = {
        granted: granted,
        permission: permission,
        shouldShowRationale: !granted && showRationale
      };
      return result;
    } catch (error) {
      Logger.error(`Failed to request permission: ${permission}`, error);
      const result: PermissionResult = {
        granted: false,
        permission: permission,
        shouldShowRationale: false
      };
      return result;
    }
  }

  /**
   * 申请多个权限
   * 批量申请权限，返回每个权限的申请结果
   * 
   * @param permissions - 权限类型数组
   * @param showRationale - 是否在拒绝后显示权限说明（默认true）
   * @returns 权限申请结果数组
   */
  static async requestPermissions(
    permissions: Array<PermissionType | string>,
    showRationale: boolean = true
  ): Promise<Array<PermissionResult>> {
    if (!PermissionUtil.context) {
      Logger.error('PermissionUtil not initialized, call init() first');
      const results: Array<PermissionResult> = [];
      for (const permission of permissions) {
        const result: PermissionResult = {
          granted: false,
          permission: permission,
          shouldShowRationale: false
        };
        results.push(result);
      }
      return results;
    }

    try {
      // 1. 检查已授予的权限
      const checkResults = await PermissionUtil.checkPermissions(permissions);
      const needRequest: Array<Permissions> = [];
      for (const result of checkResults) {
        if (!result.granted) {
          needRequest.push(result.permission as Permissions);
        }
      }

      // 2. 如果所有权限都已授予，直接返回
      if (needRequest.length === 0) {
        Logger.info('All permissions already granted');
        return checkResults;
      }

      // 3. 批量申请未授予的权限
      const atManager = abilityAccessCtrl.createAtManager();
      const requestResult = await atManager.requestPermissionsFromUser(
        PermissionUtil.context,
        needRequest
      );

      // 4. 构建结果数组
      const results: Array<PermissionResult> = [];
      let deniedCount = 0;

      for (let i = 0; i < permissions.length; i++) {
        const permission = permissions[i];
        const index = needRequest.indexOf(permission as Permissions);
        
        if (index === -1) {
          // 权限已授予（在检查阶段）
          const result: PermissionResult = {
            granted: true,
            permission: permission
          };
          results.push(result);
        } else {
          // 权限需要申请
          const granted = requestResult.authResults[index] === 
            abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED;
          
          if (!granted) {
            deniedCount++;
          }

          const result: PermissionResult = {
            granted: granted,
            permission: permission,
            shouldShowRationale: !granted && showRationale
          };
          results.push(result);
        }
      }

      Logger.info(
        `Permissions request completed: ${results.filter(r => r.granted).length}/${permissions.length} granted`
      );

      // 5. 如果有权限被拒绝且需要显示说明，弹出提示
      if (deniedCount > 0 && showRationale) {
        const deniedPermissions: Array<PermissionType | string> = [];
        for (const permission of permissions) {
          const found = results.find(r => r.permission === permission && r.granted);
          if (!found) {
            deniedPermissions.push(permission);
          }
        }
        await PermissionUtil.showPermissionRationale(deniedPermissions);
      }

      return results;
    } catch (error) {
      Logger.error('Failed to request permissions', error);
      const results: Array<PermissionResult> = [];
      for (const permission of permissions) {
        const result: PermissionResult = {
          granted: false,
          permission: permission,
          shouldShowRationale: false
        };
        results.push(result);
      }
      return results;
    }
  }

  /**
   * 显示权限说明对话框
   * 向用户解释为什么需要该权限
   * 
   * @param permissions - 权限类型或权限数组
   */
  private static async showPermissionRationale(
    permissions: PermissionType | string | Array<PermissionType | string>
  ): Promise<void> {
    try {
      const permissionList = Array.isArray(permissions) ? permissions : [permissions];
      const permissionNames: Array<string> = [];
      for (const p of permissionList) {
        permissionNames.push(PermissionUtil.getPermissionName(p));
      }
      const message = `应用需要${permissionNames.join('、')}权限才能正常使用相关功能，请在设置中开启。`;

      const cancelButton: DialogButton = {
        text: '取消',
        color: '#666666'
      };
      const settingsButton: DialogButton = {
        text: '前往设置',
        color: '#0A59F7'
      };
      
      const dialogConfig: DialogConfig = {
        title: '权限申请',
        message: message,
        buttons: [cancelButton, settingsButton]
      };

      await promptAction.showDialog(dialogConfig).then(result => {
        if (result.index === 1) {
          // 用户点击"前往设置"，可以在这里跳转到系统设置页面
          Logger.info('User wants to open settings');
          // TODO: 实现跳转到系统设置页面的逻辑
        }
      });
    } catch (error) {
      Logger.warn('Failed to show permission rationale', error);
    }
  }

  /**
   * 获取权限的中文名称
   * 用于在权限说明对话框中显示友好的权限名称
   * 
   * @param permission - 权限类型
   * @returns 权限的中文名称
   */
  private static getPermissionName(permission: PermissionType | string): string {
    const permissionMap: Record<string, string> = {
      'ohos.permission.CAMERA': '相机',
      'ohos.permission.MICROPHONE': '麦克风',
      'ohos.permission.RECORD_AUDIO': '音频录制',
      'ohos.permission.LOCATION_IN_BACKGROUND': '位置',
      'ohos.permission.READ_MEDIA': '存储'
    };

    return permissionMap[permission] || '相关';
  }

  /**
   * 检查并申请权限（便捷方法）
   * 如果权限未授予，则自动申请
   * 
   * @param permission - 权限类型
   * @returns 权限是否最终授予
   */
  static async ensurePermission(permission: PermissionType | string): Promise<boolean> {
    const result = await PermissionUtil.requestPermission(permission);
    return result.granted;
  }

  /**
   * 检查并申请多个权限（便捷方法）
   * 如果权限未授予，则自动申请
   * 
   * @param permissions - 权限类型数组
   * @returns 所有权限是否都已授予
   */
  static async ensurePermissions(
    permissions: Array<PermissionType | string>
  ): Promise<boolean> {
    const results = await PermissionUtil.requestPermissions(permissions);
    return results.every(result => result.granted);
  }
}

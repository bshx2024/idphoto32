/**
 * 权限管理工具类
 */

import { abilityAccessCtrl, Permissions } from '@kit.AbilityKit';
import { bundleManager } from '@kit.BundleServiceKit';
import { common } from '@kit.AbilityKit';
import { BusinessError } from '@ohos.base';
import { hilog } from '@kit.PerformanceAnalysisKit';

export class PermissionManager {
  private static readonly DOMAIN: number = 0x0005;
  private static readonly TAG: string = 'PermissionManager';
  
  /**
   * 检查权限是否已授予
   * @param permission 权限名称
   * @returns 是否已授予
   */
  static async checkPermission(permission: Permissions): Promise<boolean> {
    try {
      const atManager = abilityAccessCtrl.createAtManager();
      const bundleInfo = await bundleManager.getBundleInfoForSelf(
        bundleManager.BundleFlag.GET_BUNDLE_INFO_WITH_APPLICATION
      );
      const tokenId = bundleInfo.appInfo.accessTokenId;
      
      const result = await atManager.checkAccessToken(tokenId, permission);
      return result === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED;
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(this.DOMAIN, this.TAG, '权限检查失败:', {
        code: businessError.code,
        message: businessError.message,
        permission: permission
      });
      return false;
    }
  }
  
  /**
   * 请求权限
   * @param context UIAbility上下文
   * @param permissions 权限列表
   * @returns 是否全部授权成功
   */
  static async requestPermissions(
    context: common.UIAbilityContext,
    permissions: Permissions[]
  ): Promise<boolean> {
    try {
      const atManager = abilityAccessCtrl.createAtManager();
      const result = await atManager.requestPermissionsFromUser(context, permissions);
      
      return result.authResults.every(
        result => result === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED
      );
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(this.DOMAIN, this.TAG, '权限请求失败:', {
        code: businessError.code,
        message: businessError.message
      });
      return false;
    }
  }
  
  /**
   * 检查并请求相机权限
   * @param context UIAbility上下文
   * @returns 是否授权成功
   */
  static async checkAndRequestCameraPermission(context: common.UIAbilityContext): Promise<boolean> {
    const cameraPermission: Permissions = 'ohos.permission.CAMERA';
    
    // 检查权限
    const hasPermission = await this.checkPermission(cameraPermission);
    if (hasPermission) {
      return true;
    }
    
    // 请求权限
    return await this.requestPermissions(context, [cameraPermission]);
  }
  
  /**
   * 检查并请求存储权限
   * @param context UIAbility上下文
   * @returns 是否授权成功
   */
  static async checkAndRequestStoragePermission(context: common.UIAbilityContext): Promise<boolean> {
    const storagePermission: Permissions = 'ohos.permission.WRITE_MEDIA';
    
    // 检查权限
    const hasPermission = await this.checkPermission(storagePermission);
    if (hasPermission) {
      return true;
    }
    
    // 请求权限
    return await this.requestPermissions(context, [storagePermission]);
  }
}
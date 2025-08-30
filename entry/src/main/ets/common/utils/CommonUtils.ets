/**
 * 工具函数定义
 */

import { BusinessError } from '@ohos.base';
import { hilog } from '@kit.PerformanceAnalysisKit';

/**
 * 错误处理工具
 */
export class ErrorUtils {
  private static readonly DOMAIN: number = 0x0001;
  private static readonly TAG: string = 'IDPhotoApp';
  
  /**
   * 处理通用错误
   * @param error 错误对象
   * @param context 错误上下文描述
   */
  static handleError(error: Error | BusinessError, context: string): void {
    const businessError = error as BusinessError;
    hilog.error(this.DOMAIN, this.TAG, `${context}发生错误:`, {
      code: businessError.code,
      message: businessError.message,
      stack: businessError.stack
    });
  }
  
  /**
   * 格式化错误信息
   * @param error 错误对象
   * @returns 格式化后的错误信息
   */
  static formatError(error: Error | BusinessError): string {
    const businessError = error as BusinessError;
    return `错误码: ${businessError.code}, 错误信息: ${businessError.message}`;
  }
}

/**
 * 字符串工具
 */
export class StringUtils {
  /**
   * 检查字符串是否为空
   * @param str 待检查字符串
   * @returns 是否为空
   */
  static isEmpty(str: string | null | undefined): boolean {
    return !str || str.trim().length === 0;
  }
  
  /**
   * 十六进制颜色转RGB数组
   * @param hex 十六进制颜色值
   * @returns RGB数组
   */
  static hexToRgb(hex: string): [number, number, number] {
    const result = /^#?([a-f\d]{2})([a-f\d]{2})([a-f\d]{2})$/i.exec(hex);
    return result ? [
      parseInt(result[1], 16),
      parseInt(result[2], 16),
      parseInt(result[3], 16)
    ] : [0, 0, 0];
  }
}

/**
 * 数组工具
 */
export class ArrayUtils {
  /**
   * 检查数组是否为空
   * @param arr 待检查数组
   * @returns 是否为空
   */
  static isEmpty(arr: Object[] | null | undefined): boolean {
    return !arr || arr.length === 0;
  }
  
  /**
   * 获取数组第一个元素
   * @param arr 数组
   * @returns 第一个元素或undefined
   */
  static first<T>(arr: T[]): T | undefined {
    return arr && arr.length > 0 ? arr[0] : undefined;
  }
}
/**
 * 文件处理工具函数
 */

import { fileIo } from '@kit.CoreFileKit';
import { BusinessError } from '@ohos.base';
import { hilog } from '@kit.PerformanceAnalysisKit';

export class FileUtils {
  private static readonly DOMAIN: number = 0x0003;
  private static readonly TAG: string = 'FileUtils';
  
  /**
   * 读取文件内容
   * @param filePath 文件路径
   * @returns 文件内容的字节数组
   */
  static async readFile(filePath: string): Promise<Uint8Array | null> {
    try {
      // 检查文件是否存在
      const isExist = await fileIo.access(filePath);
      if (!isExist) {
        hilog.error(this.DOMAIN, this.TAG, '文件不存在: ' + filePath);
        return null;
      }
      
      // 读取文件
      const fileData = await fileIo.readFile(filePath);
      return fileData;
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(this.DOMAIN, this.TAG, '读取文件失败:', {
        code: businessError.code,
        message: businessError.message,
        filePath: filePath
      });
      return null;
    }
  }
  
  /**
   * 写入文件内容
   * @param filePath 文件路径
   * @param data 文件数据
   * @returns 是否写入成功
   */
  static async writeFile(filePath: string, data: Uint8Array): Promise<boolean> {
    try {
      // 写入文件
      await fileIo.writeFile(filePath, data);
      return true;
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(this.DOMAIN, this.TAG, '写入文件失败:', {
        code: businessError.code,
        message: businessError.message,
        filePath: filePath
      });
      return false;
    }
  }
  
  /**
   * 检查文件是否存在
   * @param filePath 文件路径
   * @returns 是否存在
   */
  static async fileExists(filePath: string): Promise<boolean> {
    try {
      return await fileIo.access(filePath);
    } catch (error) {
      return false;
    }
  }
  
  /**
   * 获取文件大小
   * @param filePath 文件路径
   * @returns 文件大小（字节）
   */
  static async getFileSize(filePath: string): Promise<number> {
    try {
      const stat = await fileIo.stat(filePath);
      return stat.size;
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(this.DOMAIN, this.TAG, '获取文件大小失败:', {
        code: businessError.code,
        message: businessError.message,
        filePath: filePath
      });
      return 0;
    }
  }
}
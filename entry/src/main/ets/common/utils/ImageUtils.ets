/**
 * 图像处理工具函数
 */

import { image } from '@kit.ImageKit';
import { BusinessError } from '@ohos.base';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { StringUtils } from '../utils/CommonUtils';

export class ImageUtils {
  private static readonly DOMAIN: number = 0x0002;
  private static readonly TAG: string = 'ImageUtils';
  
  /**
   * 将Base64字符串转换为PixelMap
   * @param base64 Base64字符串
   * @returns PixelMap对象
   */
  static async base64ToPixelMap(base64: string): Promise<image.PixelMap | null> {
    try {
      if (StringUtils.isEmpty(base64)) {
        return null;
      }
      
      // 移除Base64前缀
      const base64Data = base64.replace(/^data:image\/\w+;base64,/, '');
      
      // 创建图像源
      const imageSource = image.createImageSource(base64Data);
      if (!imageSource) {
        hilog.error(this.DOMAIN, this.TAG, '创建图像源失败');
        return null;
      }
      
      // 创建PixelMap
      const pixelMap = await imageSource.createPixelMap();
      return pixelMap;
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(this.DOMAIN, this.TAG, 'Base64转PixelMap失败:', {
        code: businessError.code,
        message: businessError.message
      });
      return null;
    }
  }
  
  /**
   * 将PixelMap转换为Base64字符串
   * @param pixelMap PixelMap对象
   * @returns Base64字符串
   */
  static async pixelMapToBase64(pixelMap: image.PixelMap): Promise<string | null> {
    try {
      if (!pixelMap) {
        return null;
      }
      
      // 创建图像组件
      const imageComponent = image.createImageComponent(pixelMap);
      if (!imageComponent) {
        hilog.error(this.DOMAIN, this.TAG, '创建图像组件失败');
        return null;
      }
      
      // 转换为JPEG格式
      const imageData = await imageComponent.getComponentData(image.ImageFormat.JPEG, 80);
      if (!imageData) {
        hilog.error(this.DOMAIN, this.TAG, '获取图像数据失败');
        return null;
      }
      
      // 转换为Base64
      const base64 = imageData.toString('base64');
      return `data:image/jpeg;base64,${base64}`;
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(this.DOMAIN, this.TAG, 'PixelMap转Base64失败:', {
        code: businessError.code,
        message: businessError.message
      });
      return null;
    }
  }
  
  /**
   * 调整图像尺寸
   * @param pixelMap 原始图像
   * @param width 目标宽度
   * @param height 目标高度
   * @returns 调整后的图像
   */
  static async resizeImage(pixelMap: image.PixelMap, width: number, height: number): Promise<image.PixelMap | null> {
    try {
      if (!pixelMap) {
        return null;
      }
      
      // 创建缩放选项
      const scaleOptions: image.ScaleOptions = {
        x: 0,
        y: 0,
        width: width,
        height: height,
        filterKey: image.FilterKey.FILTER_KEY_NONE
      };
      
      // 执行缩放
      const resizedPixelMap = await pixelMap.scalePixelMap(scaleOptions);
      return resizedPixelMap;
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(this.DOMAIN, this.TAG, '调整图像尺寸失败:', {
        code: businessError.code,
        message: businessError.message
      });
      return null;
    }
  }
  
  /**
   * 旋转图像
   * @param pixelMap 原始图像
   * @param degrees 旋转角度
   * @returns 旋转后的图像
   */
  static async rotateImage(pixelMap: image.PixelMap, degrees: number): Promise<image.PixelMap | null> {
    try {
      if (!pixelMap) {
        return null;
      }
      
      // 创建旋转选项
      const rotateOptions: image.RotateOptions = {
        centerX: pixelMap.width / 2,
        centerY: pixelMap.height / 2,
        degrees: degrees
      };
      
      // 执行旋转
      const rotatedPixelMap = await pixelMap.rotatePixelMap(rotateOptions);
      return rotatedPixelMap;
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(this.DOMAIN, this.TAG, '旋转图像失败:', {
        code: businessError.code,
        message: businessError.message
      });
      return null;
    }
  }
}
import { Logger } from './Logger';

/**
 * 图像预处理工具类
 */
export class ImagePreprocessor {
  private static logger: Logger = Logger.getInstance();

  /**
   * 图像尺寸调整
   */
  static async resize(imageData: ImageData, width: number, height: number): Promise<ImageData> {
    const canvas = new OffscreenCanvas(width, height);
    const ctx = canvas.getContext('2d');
    
    if (!ctx) {
      throw new Error('无法创建Canvas上下文');
    }

    // Create source canvas from ImageData
    const sourceCanvas = new OffscreenCanvas(imageData.width, imageData.height);
    const sourceCtx = sourceCanvas.getContext('2d');
    
    if (!sourceCtx) {
      throw new Error('无法创建源Canvas上下文');
    }

    sourceCtx.putImageData(imageData, 0, 0);
    
    // 缩放绘制 (使用类型转换)
    const bitmap = sourceCanvas.transferToImageBitmap();
    ctx.drawImage(bitmap, 0, 0, width, height);
    
    return ctx.getImageData(0, 0, width, height);
  }

  /**
   * 图像归一化
   */
  static normalize(imageData: ImageData, mean: number[] = [0.485, 0.456, 0.406], std: number[] = [0.229, 0.224, 0.225]): Float32Array {
    const width = imageData.width;
    const height = imageData.height;
    const data = imageData.data;
    const normalized = new Float32Array(width * height * 3);
    
    for (let i = 0; i < data.length; i += 4) {
      const pixelIndex = i / 4;
      const r = data[i] / 255.0;
      const g = data[i + 1] / 255.0;
      const b = data[i + 2] / 255.0;
      
      normalized[pixelIndex * 3] = (r - mean[0]) / std[0];
      normalized[pixelIndex * 3 + 1] = (g - mean[1]) / std[1];
      normalized[pixelIndex * 3 + 2] = (b - mean[2]) / std[2];
    }
    
    return normalized;
  }

  /**
   * 图像转换为张量格式
   */
  static async toTensor(imageData: ImageData, targetShape: number[]): Promise<Float32Array> {
    const batchSize = targetShape[0];
    const channels = targetShape[1];
    const height = targetShape[2];
    const width = targetShape[3];
    const resized = await ImagePreprocessor.resize(imageData, width, height);
    return ImagePreprocessor.normalize(resized);
  }
}

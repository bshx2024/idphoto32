import { ImagePreprocessor } from './ImagePreprocessor';

/**
 * ImagePreprocessor扩展方法
 */
export class ImagePreprocessorExtensions {
  /**
   * 为抠图模型预处理图像
   */
  static async preprocessForMatting(imageData: ImageData, width: number, height: number, normalize: boolean = true): Promise<Float32Array> {
    const resized = await ImagePreprocessor.resize(imageData, width, height);
    if (normalize) {
      return ImagePreprocessor.normalize(resized);
    }
    
    // 转换为Float32Array
    const result = new Float32Array(width * height * 3);
    for (let i = 0; i < resized.data.length; i += 4) {
      const pixelIndex = i / 4;
      result[pixelIndex * 3] = resized.data[i] / 255.0;
      result[pixelIndex * 3 + 1] = resized.data[i + 1] / 255.0;
      result[pixelIndex * 3 + 2] = resized.data[i + 2] / 255.0;
    }
    return result;
  }

  /**
   * 后处理抠图输出
   */
  static async postprocessMattingOutput(output: Float32Array, width: number, height: number): Promise<ImageData> {
    const maskData = new Uint8ClampedArray(width * height * 4);
    
    for (let i = 0; i < output.length; i++) {
      const alpha = Math.round(output[i] * 255);
      maskData[i * 4] = 255;     // R
      maskData[i * 4 + 1] = 255; // G
      maskData[i * 4 + 2] = 255; // B
      maskData[i * 4 + 3] = alpha; // A
    }
    
    return new ImageData(width, height, maskData);
  }
}

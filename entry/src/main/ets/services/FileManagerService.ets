import { fileIo } from '@kit.CoreFileKit';
import { photoAccessHelper } from '@kit.MediaLibraryKit';
import { AppConstants } from '../common/constants/AppConstants';

/**
 * 文件管理服务接口
 */
export interface IFileManagerService {
  /**
   * 保存图像到相册
   * @param imageData 图像数据
   * @param fileName 文件名
   * @returns 保存路径
   */
  saveImageToGallery(imageData: ImageData, fileName: string): Promise<string>;

  /**
   * 从相册选择图像
   * @returns 选中的图像数据
   */
  selectImageFromGallery(): Promise<ImageData>;

  /**
   * 拍照获取图像
   * @returns 拍摄的图像数据
   */
  captureImage(): Promise<ImageData>;

  /**
   * 获取临时文件路径
   * @param fileName 文件名
   * @returns 临时文件路径
   */
  getTempFilePath(fileName: string): string;

  /**
   * 清理临时文件
   */
  cleanTempFiles(): Promise<void>;
}

/**
 * 文件管理服务实现
 */
export class FileManagerService implements IFileManagerService {
  private tempDir: string;

  constructor() {
    this.tempDir = globalThis.abilityContext.tempDir;
  }

  async saveImageToGallery(imageData: ImageData, fileName: string): Promise<string> {
    try {
      // 创建PhotoAccessHelper实例
      const phAccessHelper = photoAccessHelper.getPhotoAccessHelper(globalThis.abilityContext);
      
      // 创建资源
      const uri = await phAccessHelper.createAsset(photoAccessHelper.PhotoType.IMAGE, fileName);
      
      // 将ImageData转换为文件并保存
      const tempPath = this.getTempFilePath(fileName);
      await this.saveImageDataToFile(imageData, tempPath);
      
      // 复制到相册
      const file = fileIo.openSync(tempPath, fileIo.OpenMode.READ_ONLY);
      const destFile = fileIo.openSync(uri, fileIo.OpenMode.WRITE_ONLY);
      
      await fileIo.copyFile(file.fd, destFile.fd);
      
      fileIo.closeSync(file);
      fileIo.closeSync(destFile);
      
      // 清理临时文件
      fileIo.unlinkSync(tempPath);
      
      return uri;
    } catch (error) {
      console.error('保存图像到相册失败:', error);
      throw new Error('保存图像到相册失败');
    }
  }

  async selectImageFromGallery(): Promise<ImageData> {
    try {
      // 使用PhotoViewPicker选择图像
      const photoSelectOptions = new photoAccessHelper.PhotoSelectOptions();
      photoSelectOptions.MIMEType = photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE;
      photoSelectOptions.maxSelectNumber = 1;

      const photoPicker = new photoAccessHelper.PhotoViewPicker();
      const photoSelectResult = await photoPicker.select(photoSelectOptions);
      
      if (photoSelectResult.photoUris.length > 0) {
        const uri = photoSelectResult.photoUris[0];
        return await this.loadImageFromUri(uri);
      } else {
        throw new Error('未选择图像');
      }
    } catch (error) {
      console.error('从相册选择图像失败:', error);
      throw new Error('从相册选择图像失败');
    }
  }

  async captureImage(): Promise<ImageData> {
    try {
      // 这里需要集成相机功能
      // 暂时返回空的ImageData，后续实现相机集成
      throw new Error('相机功能待实现');
    } catch (error) {
      console.error('拍照失败:', error);
      throw new Error('拍照失败');
    }
  }

  getTempFilePath(fileName: string): string {
    return `${this.tempDir}/${fileName}`;
  }

  async cleanTempFiles(): Promise<void> {
    try {
      const files = fileIo.listFileSync(this.tempDir);
      for (const file of files) {
        if (file.startsWith('idphoto_temp_')) {
          fileIo.unlinkSync(`${this.tempDir}/${file}`);
        }
      }
    } catch (error) {
      console.error('清理临时文件失败:', error);
    }
  }

  // 私有方法
  private async saveImageDataToFile(imageData: ImageData, filePath: string): Promise<void> {
    // 将ImageData转换为JPEG格式并保存
    // 直接将ImageData保存为原始数据文件（简化处理）
    const file = fileIo.openSync(filePath, fileIo.OpenMode.CREATE | fileIo.OpenMode.WRITE_ONLY);
    fileIo.writeSync(file.fd, imageData.data);
    fileIo.closeSync(file);
  }

  private async loadImageFromUri(uri: string): Promise<ImageData> {
    try {
      // 从URI加载图像数据
      const file = fileIo.openSync(uri, fileIo.OpenMode.READ_ONLY);
      const stat = fileIo.statSync(file.fd);
      
      if (stat.size > AppConstants.MAX_FILE_SIZE) {
        throw new Error('文件大小超过限制');
      }
      
      const buffer = new ArrayBuffer(stat.size);
      fileIo.readSync(file.fd, buffer);
      fileIo.closeSync(file);
      
      // 将buffer转换为ImageData
      return await this.bufferToImageData(buffer);
    } catch (error) {
      console.error('加载图像失败:', error);
      throw new Error('加载图像失败');
    }
  }

  private async bufferToImageData(buffer: ArrayBuffer): Promise<ImageData> {
    // 将ArrayBuffer转换为ImageData
    // 在这个简化版本中，我们假设buffer已经是ImageData格式
    // 实际应用中需要使用图像解码库
    const uint8Array = new Uint8Array(buffer);
    // 这里需要根据实际图像格式进行解析
    // 暂时返回一个默认的ImageData对象
    const clampedArray = new Uint8ClampedArray(uint8Array);
    return new ImageData(100, 100, clampedArray); // 假设100x100的图像
  }
}

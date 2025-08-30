/**
 * 证件照尺寸接口
 */
export interface PhotoSize {
  name: string;
  width: number;
  height: number;
  widthPx: number;
  heightPx: number;
  dpi: number;
  category?: string;
}

/**
 * 类型别名，用于解决命名冲突
 */
export type PhotoSizeDefinition = PhotoSize;

/**
 * 纸张尺寸接口
 */
export interface PaperSize {
  name: string;
  width: number;
  height: number;
  dpi?: number;
}

/**
 * 类型别名，用于解决命名冲突
 */
export type PaperSizeDefinition = PaperSize;

/**
 * 背景颜色选项
 */
export interface BackgroundColor {
  name: string;
  value: string;
  isDefault?: boolean;
}

/**
 * 尺寸接口
 */
export interface Size {
  width: number;
  height: number;
}

/**
 * 背景配置接口
 */
export interface BackgroundConfig {
  type: 'solid' | 'gradient' | 'image';
  solidColor?: string;
  gradientColors?: string[];
  imageUrl?: string;
  opacity?: number;
}

/**
 * 增强配置接口
 */
export interface EnhancementConfig {
  enabled: boolean;
  beautify?: boolean;
  beautifyIntensity?: number;
  autoColorCorrection?: boolean;
  skinOptimization?: boolean;
  brightness?: number;
  contrast?: number;
  saturation?: number;
}

/**
 * 布局配置接口
 */
export interface LayoutConfig {
  paperSize: PaperSize;
  copies: number;
  spacing?: number;
  margin?: number;
}

/**
 * 证件照配置接口
 */
export interface IDPhotoConfig {
  photoSize: PhotoSize;
  backgroundConfig?: BackgroundConfig;
  enhancementConfig?: EnhancementConfig;
  layoutConfig?: LayoutConfig;
  mattingModel?: string;
  saveConfig?: SaveOptions;
  imageSource?: ImageData;
}

export interface SaveOptions {
  format: 'JPEG' | 'PNG' | 'WEBP';
  quality: number;
  fileName?: string;
  directory?: string;
  addTimestamp: boolean;
}

/**
 * 证件照元数据接口
 */
export interface IDPhotoMetadata {
  photoSize: PhotoSize;
  backgroundConfig: BackgroundConfig;
  enhancementConfig: EnhancementConfig;
  processingTime: number;
  faceCount: number;
  mattingSuccess: boolean;
  createdAt: string;
}

/**
 * 证件照结果接口
 */
export interface IDPhotoResult {
  originalImage: ImageData;
  processedImage: ImageData;
  layoutImage?: ImageData;
  metadata: IDPhotoMetadata | Map<string, string | number | object>;
  processingTime: number;
  success: boolean;
  errorMessage?: string;
  previewResult?: object;
  faceDetectionResult?: object;
  mattingResult?: object;
  savedPaths?: string[];
}

/**
 * 图像处理选项
 */
export interface ProcessingOptions {
  photoSize: PhotoSize;
  backgroundColor: string;
  quality: number;
  format: 'jpg' | 'png';
}

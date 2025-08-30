/**
 * 数据模型定义
 */

// 用户信息模型
export interface UserInfo {
  id: string;
  name: string;
  email?: string;
  avatar?: string;
}

// API响应模型
export interface ApiResponse<T = any> {
  code: number;
  message: string;
  data?: T;
  timestamp: number;
}

// 证件照处理参数模型
export interface IDPhotoParams {
  // 输入图像路径或Base64数据
  inputImage: string;
  inputImageBase64?: string;
  
  // 证件照尺寸
  height: number;
  width: number;
  
  // 抠图模型
  humanMattingModel: string;
  
  // 人脸检测模型
  faceDetectModel: string;
  
  // 是否输出高清照
  hd: boolean;
  
  // DPI值
  dpi: number;
  
  // 是否进行人脸旋转矫正
  faceAlign: boolean;
  
  // 美白强度
  whiteningStrength: number;
  
  // 头部测量比例
  headMeasureRatio: number;
  
  // 头部高度比例
  headHeightRatio: number;
  
  // 头部顶部距离范围
  topDistanceMax: number;
  topDistanceMin: number;
  
  // 图像调整参数
  brightnessStrength: number;
  contrastStrength: number;
  sharpenStrength: number;
  saturationStrength: number;
}

// 人像抠图参数模型
export interface HumanMattingParams {
  inputImage: string;
  inputImageBase64?: string;
  humanMattingModel: string;
  dpi: number;
}

// 添加背景参数模型
export interface AddBackgroundParams {
  inputImage: string;
  inputImageBase64?: string;
  color: string;
  kb?: number;
  dpi: number;
  render: number;
}

// 生成排版照参数模型
export interface GenerateLayoutPhotosParams {
  inputImage: string;
  inputImageBase64?: string;
  height: number;
  width: number;
  kb?: number;
  dpi: number;
}

// 证件照裁剪参数模型
export interface IDPhotoCropParams {
  inputImage: string;
  inputImageBase64?: string;
  height: number;
  width: number;
  faceDetectModel: string;
  hd: boolean;
  dpi: number;
  headMeasureRatio: number;
  headHeightRatio: number;
  topDistanceMax: number;
  topDistanceMin: number;
}

// 证件照处理结果模型
export interface IDPhotoResult {
  status: boolean;
  imageBase64Standard?: string;
  imageBase64Hd?: string;
  errorMessage?: string;
}

// 人像抠图结果模型
export interface HumanMattingResult {
  status: boolean;
  imageBase64?: string;
  errorMessage?: string;
}

// 添加背景结果模型
export interface AddBackgroundResult {
  status: boolean;
  imageBase64?: string;
  errorMessage?: string;
}

// 生成排版照结果模型
export interface GenerateLayoutPhotosResult {
  status: boolean;
  imageBase64?: string;
  errorMessage?: string;
}
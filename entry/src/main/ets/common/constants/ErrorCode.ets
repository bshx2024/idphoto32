/**
 * 错误码常量定义
 */
export class ErrorCode {
  // 网络相关错误
  static readonly NETWORK_ERROR: number = 1001;
  static readonly NETWORK_TIMEOUT: number = 1002;
  
  // 权限相关错误
  static readonly PERMISSION_DENIED: number = 1003;
  
  // 数据相关错误
  static readonly DATA_NOT_FOUND: number = 1004;
  static readonly INVALID_PARAMETER: number = 1005;
  
  // 图像处理相关错误
  static readonly IMAGE_PROCESSING_ERROR: number = 2001;
  static readonly FACE_DETECTION_ERROR: number = 2002;
  static readonly NO_FACE_DETECTED: number = 2003;
  static readonly MULTI_FACE_DETECTED: number = 2004;
  
  // 文件相关错误
  static readonly FILE_READ_ERROR: number = 3001;
  static readonly FILE_WRITE_ERROR: number = 3002;
  static readonly INVALID_FILE_FORMAT: number = 3003;
  
  // 系统相关错误
  static readonly SYSTEM_ERROR: number = 9001;
}
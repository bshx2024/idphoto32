/**
 * 证件照处理相关常量定义
 */
export class PhotoConstants {
  // 默认证件照尺寸（像素）
  static readonly DEFAULT_ID_PHOTO_SIZE: [number, number] = [413, 295];
  
  // 默认DPI
  static readonly DEFAULT_DPI: number = 300;
  
  // 支持的抠图模型
  static readonly MATTING_MODELS: string[] = [
    'modnet_photographic_portrait_matting',
    'hivision_modnet',
    'rmbg-1.4',
    'birefnet-v1-lite'
  ];
  
  // 支持的人脸检测模型
  static readonly FACE_DETECT_MODELS: string[] = [
    'mtcnn',
    'retinaface-resnet50',
    'face++ (联网Online API)'
  ];
  
  // 背景渲染模式
  static readonly RENDER_MODES: Map<number, string> = new Map([
    [0, 'pure_color'],
    [1, 'updown_gradient'],
    [2, 'center_gradient']
  ]);
  
  // 默认背景色（十六进制）
  static readonly DEFAULT_BACKGROUND_COLOR: string = '638cce';
  
  // 支持的打印排版尺寸
  static readonly PRINT_LAYOUT_SIZES: Map<string, [number, number]> = new Map([
    ['六寸', [413, 295]],
    ['五寸', [354, 251]],
    ['A4', [413, 295]],
    ['3R', [354, 251]],
    ['4R', [413, 295]]
  ]);
}
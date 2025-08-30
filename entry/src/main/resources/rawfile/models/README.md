# AI模型文件目录

本目录存放用于HarmonyOS AI证件照应用的机器学习模型文件。

## 目录结构

```
models/
├── README.md                                    # 本文件
├── modnet_photographic_portrait_matting.ms     # MODNet人像抠图模型
├── hivision_modnet.ms                          # HivisionIDPhotos优化抠图模型
├── rmbg-1.4.ms                                 # RMBG抠图模型
├── birefnet-v1-lite.ms                         # BiRefNet轻量级抠图模型
└── face_detection/                             # 人脸检测模型目录
    ├── mtcnn.ms                                # MTCNN人脸检测模型
    └── retinaface-resnet50.ms                  # RetinaFace人脸检测模型
```

## 模型说明

### 人像抠图模型

1. **modnet_photographic_portrait_matting.ms**
   - 类型: 人像抠图
   - 大小: ~25MB
   - 精度: 中等
   - 速度: 快
   - 适用场景: 一般人像照片

2. **hivision_modnet.ms**
   - 类型: 人像抠图（优化版）
   - 大小: ~25MB
   - 精度: 高
   - 速度: 快
   - 适用场景: 证件照制作，纯色背景适配性好

3. **rmbg-1.4.ms**
   - 类型: 通用背景移除
   - 大小: ~180MB
   - 精度: 高
   - 速度: 中等
   - 适用场景: 复杂背景场景

4. **birefnet-v1-lite.ms**
   - 类型: 高精度抠图
   - 大小: ~230MB
   - 精度: 最高
   - 速度: 慢
   - 适用场景: 高质量要求的抠图任务

### 人脸检测模型

1. **mtcnn.ms**
   - 类型: 人脸检测
   - 大小: ~2MB
   - 精度: 中等
   - 速度: 很快
   - 适用场景: 实时人脸检测

2. **retinaface-resnet50.ms**
   - 类型: 人脸检测
   - 大小: ~30MB
   - 精度: 高
   - 速度: 中等
   - 适用场景: 高精度人脸检测

## 模型格式

所有模型文件均为MindSpore Lite格式（.ms），经过量化优化以适配移动端设备。

## 使用说明

1. 模型文件通过`rawfile://models/`路径访问
2. 首次使用时会自动加载到内存
3. 支持动态切换模型
4. 野兽模式下所有模型保持加载状态

## 性能参考

测试环境：HarmonyOS设备，512x512输入图像

| 模型名称 | 内存占用 | 推理时间 | 精度评分 |
|---------|---------|---------|---------|
| MODNet | 25MB | 200ms | 85% |
| HivisionMODNet | 25MB | 220ms | 90% |
| RMBG-1.4 | 180MB | 800ms | 92% |
| BiRefNet-Lite | 230MB | 1200ms | 95% |
| MTCNN | 2MB | 50ms | 80% |
| RetinaFace | 30MB | 300ms | 95% |

## 注意事项

1. 模型文件较大，建议在WiFi环境下下载
2. 首次加载模型需要一定时间
3. 建议根据设备性能选择合适的模型
4. 低端设备推荐使用MODNet和MTCNN组合

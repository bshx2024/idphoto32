# HarmonyOS AI证件照制作应用

<div align="center">
  <h1>🎯 AI证件照</h1>
  <p>基于HarmonyOS的智能证件照制作应用</p>
  
  ![HarmonyOS](https://img.shields.io/badge/HarmonyOS-5.1.0-blue)
  ![ArkTS](https://img.shields.io/badge/ArkTS-Latest-green)
  ![MindSpore](https://img.shields.io/badge/MindSpore-Lite-orange)
  ![License](https://img.shields.io/badge/License-MIT-yellow)
</div>

## ✨ 功能特色

### 🤖 AI智能处理
- **精准人像抠图**: 基于深度学习的人像分割技术
- **智能背景替换**: 支持纯色、渐变、自定义图片背景
- **人脸检测优化**: 自动检测人脸位置，智能裁剪构图
- **美颜增强**: 自然美颜效果，保持真实感

### 📐 专业规格支持
- **标准尺寸**: 一寸、二寸、小二寸等常用证件照规格
- **自定义尺寸**: 支持用户自定义照片尺寸
- **高清输出**: 300DPI高清输出，满足官方要求
- **打印布局**: 自动生成打印版面，节省打印成本

### 🎨 现代化界面
- **Material Design**: 遵循现代设计规范
- **深色主题**: 支持明暗主题切换
- **响应式布局**: 适配多种屏幕尺寸和设备
- **流畅动画**: 丰富的交互动画和微交互

### 🚀 用户体验
- **操作引导**: 首次使用引导和功能介绍
- **即时预览**: 实时预览处理效果
- **批量处理**: 支持多张照片批量制作
- **一键保存**: 快速保存到相册或分享

## 🏗️ 技术架构

### 核心技术栈
- **开发平台**: HarmonyOS 5.1.0
- **开发语言**: ArkTS
- **AI框架**: MindSpore Lite
- **图像处理**: HarmonyOS Graphics API
- **数据存储**: Preferences API

### 架构设计
```
├── 表现层 (Presentation Layer)
│   ├── 现代化UI界面
│   ├── 响应式布局系统
│   └── 交互动画组件
├── 业务层 (Business Layer)
│   ├── 证件照制作工作流
│   ├── 用户配置管理
│   └── 文件管理服务
├── 服务层 (Service Layer)
│   ├── AI图像处理服务
│   ├── 相机和相册服务
│   └── 打印布局服务
└── 数据层 (Data Layer)
    ├── AI模型管理
    ├── 用户偏好存储
    └── 临时文件缓存
```

## 📱 功能模块

### 1. 图像获取模块
- **相机拍摄**: 集成系统相机，支持实时预览
- **相册选择**: 从系统相册选择已有照片
- **权限管理**: 智能权限申请和处理

### 2. AI处理模块
- **人像抠图**: ModNet/U2Net模型精准分割
- **人脸检测**: MTCNN/RetinaFace人脸定位
- **图像增强**: 美颜、锐化、色彩校正
- **背景处理**: 纯色、渐变、模糊背景

### 3. 尺寸管理模块
- **标准规格**: 预设常用证件照尺寸
- **智能裁剪**: 基于人脸位置的智能构图
- **比例调整**: 支持不同宽高比适配
- **DPI设置**: 可调节输出分辨率

### 4. 输出模块
- **高清保存**: 支持JPEG/PNG格式输出
- **打印布局**: 自动排版生成打印文件
- **批量导出**: 一次性导出多种规格
- **分享功能**: 快速分享到其他应用

## 🎯 用户界面

### 主界面设计
- **简洁直观**: 卡片式布局，操作流程清晰
- **实时预览**: 原图与处理结果对比显示
- **进度反馈**: 处理进度条和状态提示
- **快速操作**: 常用功能一键直达

### 设置界面
- **分类管理**: 外观、处理、保存等分类设置
- **个性化**: 支持主题切换和个人偏好
- **高级选项**: 专业用户的详细参数调节
- **帮助支持**: 使用指南和问题反馈

## 🔧 开发环境

### 系统要求
- **操作系统**: Windows 10/11, macOS 10.15+, Ubuntu 18.04+
- **开发工具**: DevEco Studio 5.0+
- **SDK版本**: HarmonyOS SDK 5.1.0 (API Level 12)
- **设备要求**: HarmonyOS 5.0+ 设备

### 环境配置
1. **安装DevEco Studio**
   ```bash
   # 下载并安装DevEco Studio
   # 配置HarmonyOS SDK
   ```

2. **克隆项目**
   ```bash
   git clone https://github.com/your-repo/harmonyos-id-photo.git
   cd harmonyos-id-photo
   ```

3. **安装依赖**
   ```bash
   # 使用DevEco Studio打开项目
   # 自动下载依赖包
   ```

4. **运行项目**
   ```bash
   # 连接HarmonyOS设备或启动模拟器
   # 点击运行按钮或使用快捷键Ctrl+R
   ```

## 📦 项目结构

```
IDphoto32/
├── AppScope/                    # 应用全局配置
├── entry/                       # 主模块
│   ├── src/main/
│   │   ├── ets/
│   │   │   ├── common/         # 公共模块
│   │   │   │   ├── constants/  # 常量定义
│   │   │   │   ├── styles/     # 主题样式
│   │   │   │   └── utils/      # 工具类
│   │   │   ├── components/     # UI组件
│   │   │   │   ├── Toast.ets
│   │   │   │   ├── LoadingAnimation.ets
│   │   │   │   └── GuideOverlay.ets
│   │   │   ├── pages/          # 页面
│   │   │   │   ├── Index.ets
│   │   │   │   ├── IndexModern.ets
│   │   │   │   └── SettingsPage.ets
│   │   │   └── services/       # 业务服务
│   │   │       ├── IDPhotoMasterService.ets
│   │   │       ├── CameraService.ets
│   │   │       ├── BackgroundService.ets
│   │   │       └── ConfigService.ets
│   │   └── resources/          # 资源文件
├── HivisionIDPhotos/           # AI模型和算法
└── hvigor/                     # 构建配置
```

## 🚀 核心服务

### IDPhotoMasterService
统一的证件照制作服务，整合所有子服务：
- 图像源管理
- AI模型调用
- 处理流程控制
- 结果输出管理

### AI处理服务
- **ImageProcessingService**: 图像预处理和后处理
- **MattingService**: 人像抠图服务
- **FaceDetectionService**: 人脸检测服务
- **EnhancementService**: 图像增强服务

### 业务服务
- **CameraService**: 相机拍照和相册选择
- **BackgroundService**: 背景替换和处理
- **PhotoCropService**: 智能裁剪和尺寸管理
- **PrintLayoutService**: 打印布局生成

## 🎨 设计系统

### 色彩系统
- **主色调**: #007AFF (iOS蓝)
- **辅助色**: #5856D6 (紫色)
- **成功色**: #34C759 (绿色)
- **警告色**: #FF9500 (橙色)
- **错误色**: #FF3B30 (红色)

### 字体系统
- **标题**: 20-32px, Bold
- **正文**: 14-16px, Regular
- **说明**: 12px, Regular
- **按钮**: 16px, Medium

### 间距系统
- **XS**: 4px
- **SM**: 8px
- **MD**: 16px
- **LG**: 24px
- **XL**: 32px

## 📊 性能优化

### 内存管理
- **模型加载**: 按需加载AI模型，及时释放内存
- **图像缓存**: 智能图像缓存策略
- **组件复用**: 高效的组件复用机制

### 处理优化
- **异步处理**: 所有AI处理采用异步方式
- **进度反馈**: 实时处理进度显示
- **错误恢复**: 完善的错误处理和恢复机制

### 用户体验
- **启动优化**: 应用冷启动时间 < 2秒
- **响应速度**: UI操作响应时间 < 100ms
- **处理效率**: 单张照片处理时间 < 10秒

## 🔒 隐私安全

### 数据保护
- **本地处理**: 所有AI处理在设备本地完成
- **临时存储**: 处理过程中的临时文件自动清理
- **权限最小化**: 仅申请必要的系统权限

### 用户隐私
- **无数据上传**: 用户照片不会上传到服务器
- **透明处理**: 处理过程完全透明，用户可控
- **安全存储**: 用户设置采用加密存储

## 🤝 贡献指南

### 开发规范
1. **代码风格**: 遵循ArkTS官方编码规范
2. **提交规范**: 使用Conventional Commits格式
3. **测试要求**: 新功能需要包含单元测试
4. **文档更新**: 重要变更需要更新文档

### 参与贡献
1. Fork 项目仓库
2. 创建功能分支 (`git checkout -b feature/AmazingFeature`)
3. 提交更改 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 创建 Pull Request

## 📄 许可证

本项目采用 MIT 许可证 - 查看 [LICENSE](LICENSE) 文件了解详情。

## 🙏 致谢

- [HivisionIDPhotos](https://github.com/Zeyi-Lin/HivisionIDPhotos) - 提供核心AI算法
- [MindSpore](https://www.mindspore.cn/) - AI推理框架
- [HarmonyOS](https://developer.harmonyos.com/) - 应用开发平台

## 📞 联系我们

- **项目主页**: [GitHub Repository](https://github.com/your-repo/harmonyos-id-photo)
- **问题反馈**: [Issues](https://github.com/your-repo/harmonyos-id-photo/issues)
- **功能建议**: [Discussions](https://github.com/your-repo/harmonyos-id-photo/discussions)

---

<div align="center">
  <p>用AI技术，让证件照制作更简单 ✨</p>
</div>

import { AppTheme } from '../common/styles/AppTheme';

/**
 * 加载动画类型
 */
export enum LoadingType {
  SPINNER = 'spinner',
  DOTS = 'dots',
  PULSE = 'pulse',
  WAVE = 'wave'
}

/**
 * 加载动画组件
 */
@Component
export struct LoadingAnimation {
  @Prop type: LoadingType = LoadingType.SPINNER;
  @Prop animationSize: number = 40;
  @Prop color: string = AppTheme.colors.primary;
  @Prop message?: string;
  
  @State private rotateAngle: number = 0;
  @State private scaleValue: number = 1;
  @State private animationOpacity: number = 1;

  aboutToAppear() {
    this.startAnimation();
  }

  build() {
    Column() {
      // 加载动画
      this.buildLoadingContent()
      
      // 加载文字
      if (this.message) {
        Text(this.message)
          .fontSize(AppTheme.typography.body2.fontSize)
          .fontColor(AppTheme.colors.onSurfaceVariant)
          .margin({ top: 16 })
          .textAlign(TextAlign.Center)
      }
    }
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  buildLoadingContent() {
    if (this.type === LoadingType.SPINNER) {
      this.buildSpinner()
    } else if (this.type === LoadingType.DOTS) {
      this.buildDots()
    } else if (this.type === LoadingType.PULSE) {
      this.buildPulse()
    } else if (this.type === LoadingType.WAVE) {
      this.buildWave()
    }
  }

  @Builder
  buildSpinner() {
    Stack() {
      Circle()
        .width(this.animationSize)
        .height(this.animationSize)
        .stroke(AppTheme.colors.outline)
        .strokeWidth(3)
        .fill(Color.Transparent)
      
      Circle()
        .width(this.animationSize)
        .height(this.animationSize)
        .stroke(this.color)
        .strokeWidth(3)
        .fill(Color.Transparent)
    }
    .rotate({ angle: this.rotateAngle })
    .animation({
      duration: 1000,
      curve: Curve.Linear,
      iterations: -1
    })
  }

  @Builder
  buildDots() {
    Row({ space: 8 }) {
      ForEach([0, 1, 2], (index: number) => {
        Circle()
          .width(8)
          .height(8)
          .fill(this.color)
          .scale({ x: this.scaleValue, y: this.scaleValue })
          .animation({
            duration: 600,
            curve: Curve.EaseInOut,
            iterations: -1,
            playMode: PlayMode.Alternate,
            delay: index * 200
          })
      })
    }
  }

  @Builder
  buildPulse() {
    Stack() {
      Circle()
        .width(this.animationSize)
        .height(this.animationSize)
        .fill(this.color)
        .opacity(0.3)
        .scale({ x: this.scaleValue * 1.5, y: this.scaleValue * 1.5 })
        .animation({
          duration: 1000,
          curve: Curve.EaseInOut,
          iterations: -1,
          playMode: PlayMode.Alternate
        })
      
      Circle()
        .width(this.animationSize * 0.6)
        .height(this.animationSize * 0.6)
        .fill(this.color)
        .scale({ x: this.scaleValue, y: this.scaleValue })
        .animation({
          duration: 1000,
          curve: Curve.EaseInOut,
          iterations: -1,
          playMode: PlayMode.Alternate,
          delay: 500
        })
    }
  }

  @Builder
  buildWave() {
    Row({ space: 4 }) {
      ForEach([0, 1, 2, 3, 4], (index: number) => {
        Column()
          .width(4)
          .height(this.animationSize * (0.3 + 0.7 * this.scaleValue))
          .backgroundColor(this.color)
          .borderRadius(2)
          .animation({
            duration: 800,
            curve: Curve.EaseInOut,
            iterations: -1,
            playMode: PlayMode.Alternate,
            delay: index * 100
          })
      })
    }
  }

  private startAnimation() {
    switch (this.type) {
      case LoadingType.SPINNER:
        this.animateSpinner();
        break;
      case LoadingType.DOTS:
      case LoadingType.PULSE:
      case LoadingType.WAVE:
        this.animateScale();
        break;
    }
  }

  private animateSpinner() {
    animateTo({
      duration: 1000,
      curve: Curve.Linear,
      iterations: -1
    }, () => {
      this.rotateAngle = 360;
    });
  }

  private animateScale() {
    animateTo({
      duration: 1000,
      curve: Curve.EaseInOut,
      iterations: -1,
      playMode: PlayMode.Alternate
    }, () => {
      this.scaleValue = this.type === LoadingType.PULSE ? 1.2 : 0.5;
    });
  }
}

/**
 * 全屏加载遮罩组件
 */
@Component
export struct LoadingOverlay {
  @Prop isVisible: boolean = false;
  @Prop type: LoadingType = LoadingType.SPINNER;
  @Prop message?: string;
  @Prop overlayBackgroundColor: string = 'rgba(0, 0, 0, 0.5)';

  build() {
    if (this.isVisible) {
      Stack() {
        // 背景遮罩
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor(this.overlayBackgroundColor)
        
        // 加载内容
        Column() {
          LoadingAnimation({
            type: this.type,
            animationSize: 60,
            message: this.message
          })
        }
        .padding(32)
        .backgroundColor(AppTheme.colors.surface)
        .borderRadius(AppTheme.borderRadius.lg)
        .shadow({
          radius: 16,
          color: AppTheme.colors.shadowDark,
          offsetX: 0,
          offsetY: 8
        })
      }
      .width('100%')
      .height('100%')
      .alignContent(Alignment.Center)
      .transition({
        type: TransitionType.All,
        opacity: this.isVisible ? 1 : 0
      })
      .animation({
        duration: 300,
        curve: Curve.EaseInOut
      })
    }
  }
}

/**
 * 进度条组件
 */
@Component
export struct ProgressBar {
  @Prop progress: number = 0; // 0-100
  @Prop barHeight: number = 8;
  @Prop barBackgroundColor: string = AppTheme.colors.surfaceVariant;
  @Prop progressColor: string = AppTheme.colors.primary;
  @Prop showPercentage: boolean = false;
  @Prop animated: boolean = true;

  build() {
    Column() {
      // 进度条
      Stack({ alignContent: Alignment.Start }) {
        // 背景
        Column()
          .width('100%')
          .height(this.barHeight)
          .backgroundColor(this.barBackgroundColor)
          .borderRadius(this.barHeight / 2)
        
        // 进度
        Column()
          .width(`${Math.max(0, Math.min(100, this.progress))}%`)
          .height(this.barHeight)
          .backgroundColor(this.progressColor)
          .borderRadius(this.barHeight / 2)
          .animation(this.animated ? {
            duration: 300,
            curve: Curve.EaseOut
          } : undefined)
      }
      .width('100%')
      
      // 百分比显示
      if (this.showPercentage) {
        Text(`${Math.round(this.progress)}%`)
          .fontSize(AppTheme.typography.caption.fontSize)
          .fontColor(AppTheme.colors.onSurfaceVariant)
          .margin({ top: 8 })
          .alignSelf(ItemAlign.Center)
      }
    }
  }
}

/**
 * 骨架屏组件
 */
@Component
export struct SkeletonLoader {
  @Prop skeletonWidth: string | number = '100%';
  @Prop skeletonHeight: number = 20;
  @Prop skeletonBorderRadius: number = AppTheme.borderRadius.sm;
  @State private shimmerOffset: number = -100;

  aboutToAppear() {
    this.startShimmerAnimation();
  }

  build() {
    Stack() {
      // 基础背景
      Column()
        .width(this.skeletonWidth)
        .height(this.skeletonHeight)
        .backgroundColor(AppTheme.colors.surfaceVariant)
        .borderRadius(this.skeletonBorderRadius)
      
      // 闪光效果
      Column()
        .width('30%')
        .height('100%')
        .linearGradient({
          angle: 90,
          colors: [
            [AppTheme.colors.surfaceVariant, 0],
            ['rgba(255, 255, 255, 0.8)', 0.5],
            [AppTheme.colors.surfaceVariant, 1]
          ]
        })
        .translate({ x: `${this.shimmerOffset}%` })
        .animation({
          duration: 1500,
          curve: Curve.EaseInOut,
          iterations: -1
        })
    }
    .width(this.skeletonWidth)
    .height(this.skeletonHeight)
    .clip(true)
  }

  private startShimmerAnimation() {
    animateTo({
      duration: 1500,
      curve: Curve.EaseInOut,
      iterations: -1
    }, () => {
      this.shimmerOffset = 200;
    });
  }
}

/**
 * 骨架屏列表组件
 */
@Component
export struct SkeletonList {
  @Prop itemCount: number = 3;
  @Prop itemHeight: number = 60;
  @Prop showAvatar: boolean = true;
  @Prop showTitle: boolean = true;
  @Prop showSubtitle: boolean = true;

  build() {
    Column({ space: 16 }) {
      ForEach(Array.from<number, number>({ length: this.itemCount }, (_, i: number) => i), (index: number) => {
        Row({ space: 12 }) {
          // 头像骨架
          if (this.showAvatar) {
            SkeletonLoader({
              skeletonWidth: 40,
              skeletonHeight: 40,
              skeletonBorderRadius: AppTheme.borderRadius.full
            })
          }
          
          // 内容骨架
          Column({ space: 8 }) {
            if (this.showTitle) {
              SkeletonLoader({
                skeletonWidth: '80%',
                skeletonHeight: 16
              })
            }
            
            if (this.showSubtitle) {
              SkeletonLoader({
                skeletonWidth: '60%',
                skeletonHeight: 12
              })
            }
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)
        }
        .width('100%')
        .height(this.itemHeight)
        .alignItems(VerticalAlign.Center)
      })
    }
    .width('100%')
    .padding(16)
  }
}

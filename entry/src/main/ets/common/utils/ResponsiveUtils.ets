/**
 * 屏幕断点枚举
 */
export enum BreakPoint {
  XS = 'xs',  // < 600dp
  SM = 'sm',  // 600dp - 840dp
  MD = 'md',  // 840dp - 1200dp
  LG = 'lg',  // 1200dp - 1600dp
  XL = 'xl'   // > 1600dp
}

/**
 * 屏幕方向枚举
 */
export enum ScreenOrientation {
  PORTRAIT = 'portrait',
  LANDSCAPE = 'landscape'
}

/**
 * 响应式配置接口
 */
export interface ResponsiveConfig {
  xs?: number | string;
  sm?: number | string;
  md?: number | string;
  lg?: number | string;
  xl?: number | string;
}

/**
 * 响应式工具类
 */
export class ResponsiveUtils {
  private static instance: ResponsiveUtils;
  private currentBreakPoint: BreakPoint = BreakPoint.MD;
  private currentOrientation: ScreenOrientation = ScreenOrientation.PORTRAIT;
  private screenWidth: number = 0;
  private screenHeight: number = 0;
  private callbacks: ((breakPoint: BreakPoint, orientation: ScreenOrientation) => void)[] = [];

  static getInstance(): ResponsiveUtils {
    if (!ResponsiveUtils.instance) {
      ResponsiveUtils.instance = new ResponsiveUtils();
    }
    return ResponsiveUtils.instance;
  }

  /**
   * 初始化响应式工具
   */
  init(width: number, height: number): void {
    this.screenWidth = width;
    this.screenHeight = height;
    this.updateBreakPoint();
    this.updateOrientation();
  }

  /**
   * 更新屏幕尺寸
   */
  updateScreenSize(width: number, height: number): void {
    this.screenWidth = width;
    this.screenHeight = height;
    const oldBreakPoint = this.currentBreakPoint;
    const oldOrientation = this.currentOrientation;
    
    this.updateBreakPoint();
    this.updateOrientation();
    
    if (oldBreakPoint !== this.currentBreakPoint || oldOrientation !== this.currentOrientation) {
      this.notifyCallbacks();
    }
  }

  /**
   * 获取当前断点
   */
  getCurrentBreakPoint(): BreakPoint {
    return this.currentBreakPoint;
  }

  /**
   * 获取当前屏幕方向
   */
  getCurrentOrientation(): ScreenOrientation {
    return this.currentOrientation;
  }

  /**
   * 获取屏幕宽度
   */
  getScreenWidth(): number {
    return this.screenWidth;
  }

  /**
   * 获取屏幕高度
   */
  getScreenHeight(): number {
    return this.screenHeight;
  }

  /**
   * 判断是否为小屏幕
   */
  isSmallScreen(): boolean {
    return this.currentBreakPoint === BreakPoint.XS || this.currentBreakPoint === BreakPoint.SM;
  }

  /**
   * 判断是否为大屏幕
   */
  isLargeScreen(): boolean {
    return this.currentBreakPoint === BreakPoint.LG || this.currentBreakPoint === BreakPoint.XL;
  }

  /**
   * 判断是否为横屏
   */
  isLandscape(): boolean {
    return this.currentOrientation === ScreenOrientation.LANDSCAPE;
  }

  /**
   * 判断是否为竖屏
   */
  isPortrait(): boolean {
    return this.currentOrientation === ScreenOrientation.PORTRAIT;
  }

  /**
   * 根据断点获取响应式值
   */
  getResponsiveValue<T>(config: ResponsiveConfig): T {
    switch (this.currentBreakPoint) {
      case BreakPoint.XS:
        return config.xs ?? config.sm ?? config.md ?? config.lg ?? config.xl;
      case BreakPoint.SM:
        return config.sm ?? config.xs ?? config.md ?? config.lg ?? config.xl;
      case BreakPoint.MD:
        return config.md ?? config.sm ?? config.lg ?? config.xs ?? config.xl;
      case BreakPoint.LG:
        return config.lg ?? config.md ?? config.xl ?? config.sm ?? config.xs;
      case BreakPoint.XL:
        return config.xl ?? config.lg ?? config.md ?? config.sm ?? config.xs;
      default:
        return config.md ?? config.sm ?? config.lg ?? config.xs ?? config.xl;
    }
  }

  /**
   * 获取响应式间距
   */
  getResponsiveSpacing(): number {
    return this.getResponsiveValue({
      xs: 8,
      sm: 12,
      md: 16,
      lg: 20,
      xl: 24
    });
  }

  /**
   * 获取响应式内边距
   */
  getResponsivePadding(): number {
    return this.getResponsiveValue({
      xs: 12,
      sm: 16,
      md: 20,
      lg: 24,
      xl: 32
    });
  }

  /**
   * 获取响应式字体大小
   */
  getResponsiveFontSize(baseSize: number): number {
    const scale = this.getResponsiveValue({
      xs: 0.9,
      sm: 0.95,
      md: 1.0,
      lg: 1.05,
      xl: 1.1
    });
    return Math.round(baseSize * scale);
  }

  /**
   * 获取响应式列数
   */
  getResponsiveColumns(): number {
    return this.getResponsiveValue({
      xs: 1,
      sm: 2,
      md: 2,
      lg: 3,
      xl: 4
    });
  }

  /**
   * 获取响应式图片尺寸
   */
  getResponsiveImageSize(): Size {
    if (this.isSmallScreen()) {
      return { width: 100, height: 133 } as Size;
    } else if (this.isLargeScreen()) {
      return { width: 150, height: 200 } as Size;
    } else {
      return { width: 120, height: 160 } as Size;
    }
  }

  /**
   * 获取响应式按钮高度
   */
  getResponsiveButtonHeight(): number {
    return this.getResponsiveValue({
      xs: 44,
      sm: 48,
      md: 52,
      lg: 56,
      xl: 60
    });
  }

  /**
   * 监听断点变化
   */
  onBreakPointChange(callback: (breakPoint: BreakPoint, orientation: ScreenOrientation) => void): void {
    this.callbacks.push(callback);
  }

  /**
   * 移除断点变化监听
   */
  removeBreakPointListener(callback: (breakPoint: BreakPoint, orientation: ScreenOrientation) => void): void {
    const index = this.callbacks.indexOf(callback);
    if (index > -1) {
      this.callbacks.splice(index, 1);
    }
  }

  private updateBreakPoint(): void {
    const width = this.screenWidth;
    
    if (width < 600) {
      this.currentBreakPoint = BreakPoint.XS;
    } else if (width < 840) {
      this.currentBreakPoint = BreakPoint.SM;
    } else if (width < 1200) {
      this.currentBreakPoint = BreakPoint.MD;
    } else if (width < 1600) {
      this.currentBreakPoint = BreakPoint.LG;
    } else {
      this.currentBreakPoint = BreakPoint.XL;
    }
  }

  private updateOrientation(): void {
    this.currentOrientation = this.screenWidth > this.screenHeight 
      ? ScreenOrientation.LANDSCAPE 
      : ScreenOrientation.PORTRAIT;
  }

  private notifyCallbacks(): void {
    this.callbacks.forEach(callback => {
      callback(this.currentBreakPoint, this.currentOrientation);
    });
  }
}

/**
 * 响应式容器组件
 */
@Component
export struct ResponsiveContainer {
  @Prop children: () => void;
  @State private breakPoint: BreakPoint = BreakPoint.MD;
  @State private orientation: ScreenOrientation = ScreenOrientation.PORTRAIT;
  
  private responsiveUtils: ResponsiveUtils = ResponsiveUtils.getInstance();

  aboutToAppear() {
    // 监听断点变化
    this.responsiveUtils.onBreakPointChange((breakPoint: BreakPoint, orientation: ScreenOrientation) => {
      this.breakPoint = breakPoint;
      this.orientation = orientation;
    });
    
    this.breakPoint = this.responsiveUtils.getCurrentBreakPoint();
    this.orientation = this.responsiveUtils.getCurrentOrientation();
  }

  build() {
    Column() {
      this.children()
    }
    .width('100%')
    .padding(this.responsiveUtils.getResponsivePadding())
    .onAreaChange((oldValue: Area, newValue: Area) => {
      this.responsiveUtils.updateScreenSize(
        Number(newValue.width),
        Number(newValue.height)
      );
    })
  }
}

/**
 * 响应式网格组件
 */
@Component
export struct ResponsiveGrid {
  @Prop items: Object[];
  @Prop itemBuilder: (item: Object, index: number) => void;
  @Prop spacing?: number;
  @State private columns: number = 2;
  
  private responsiveUtils: ResponsiveUtils = ResponsiveUtils.getInstance();

  aboutToAppear() {
    this.columns = this.responsiveUtils.getResponsiveColumns();
    
    this.responsiveUtils.onBreakPointChange(() => {
      this.columns = this.responsiveUtils.getResponsiveColumns();
    });
  }

  build() {
    Grid() {
      ForEach(this.items, (item: Object, index: number) => {
        GridItem() {
          this.itemBuilder(item, index);
        }
      })
    }
    .columnsTemplate(this.getColumnsTemplate())
    .columnsGap(this.spacing ?? this.responsiveUtils.getResponsiveSpacing())
    .rowsGap(this.spacing ?? this.responsiveUtils.getResponsiveSpacing())
    .width('100%')
  }

  private getColumnsTemplate(): string {
    return '1fr '.repeat(this.columns).trim();
  }
}

/**
 * 响应式文本组件
 */
@Component
export struct ResponsiveText {
  @Prop content: string;
  @Prop baseSize: number = 16;
  @Prop color?: string;
  @Prop weight?: FontWeight;
  @State private fontSize: number = 16;
  
  private responsiveUtils: ResponsiveUtils = ResponsiveUtils.getInstance();

  aboutToAppear() {
    this.fontSize = this.responsiveUtils.getResponsiveFontSize(this.baseSize);
    
    this.responsiveUtils.onBreakPointChange(() => {
      this.fontSize = this.responsiveUtils.getResponsiveFontSize(this.baseSize);
    });
  }

  build() {
    Text(this.content)
      .fontSize(this.fontSize)
      .fontColor(this.color)
      .fontWeight(this.weight)
  }
}

/**
 * 响应式按钮组件
 */
@Component
export struct ResponsiveButton {
  @Prop label: string;
  @Prop onClick?: () => void;
  @Prop type?: 'primary' | 'secondary' | 'outline';
  @State private buttonHeight: number = 48;
  
  private responsiveUtils: ResponsiveUtils = ResponsiveUtils.getInstance();

  aboutToAppear() {
    this.buttonHeight = this.responsiveUtils.getResponsiveButtonHeight();
    
    this.responsiveUtils.onBreakPointChange(() => {
      this.buttonHeight = this.responsiveUtils.getResponsiveButtonHeight();
    });
  }

  build() {
    Button(this.label)
      .height(this.buttonHeight)
      .onClick(this.onClick)
  }
}

// 导出全局响应式工具实例
export const responsiveUtils = ResponsiveUtils.getInstance();

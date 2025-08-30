/**
/**
 * 字体样式接口
 */
interface TypographyStyle {
  fontSize: number;
  fontWeight: FontWeight;
  lineHeight?: number;
}

/**
 * 阴影样式接口
 */
interface ShadowStyle {
  radius: number;
  color: string;
  offsetX: number;
  offsetY: number;
}

/**
 * 动画配置接口
 */
interface AnimationConfig {
  duration: number;
  curve: Curve;
}

/**
 * 动画配置集合接口
 */
interface AnimationConfigSet {
  duration: Map<string, number>;
  curve: Map<string, Curve>;
}

/**
 * 渐变配置接口
 */
export interface GradientColorStop {
  color: string;
  offset: number;
}

export interface GradientConfig {
  angle: number;
  colors: GradientColorStop[];
}

/**
 * 按钮样式配置接口
 */
interface ButtonStyleConfig {
  backgroundColor: string;
  fontColor: string;
  borderRadius: number;
  paddingTop: number;
  paddingBottom: number;
  paddingLeft: number;
  paddingRight: number;
  borderColor?: string;
  borderWidth?: number;
}

interface ButtonStyleSet {
  primary: ButtonStyleConfig;
  secondary: ButtonStyleConfig;
  danger: ButtonStyleConfig;
}


/**
 * 卡片样式接口
 */
interface CardStyleConfig {
  backgroundColor: string;
  borderRadius: number;
  padding: number;
  shadowRadius: number;
  shadowColor: string;
  shadowOffsetX: number;
  shadowOffsetY: number;
}

interface CardStyleSet {
  default: CardStyleConfig;
  elevated: CardStyleConfig;
}

/**
 * 输入框样式接口
 */
interface InputStyleConfig {
  backgroundColor: string;
  borderRadius: number;
  paddingTop: number;
  paddingBottom: number;
  paddingLeft: number;
  paddingRight: number;
  borderColor?: string;
  borderWidth?: number;
  fontSize?: number;
  fontColor?: string;
}

interface InputStyleSet {
  default: InputStyleConfig;
  focused: InputStyleConfig;
  error: InputStyleConfig;
}

/**
 * 组件样式接口
 */
export interface ComponentStyles {
  button: ButtonStyleSet;
  card: CardStyleSet;
  input: InputStyleSet;
}

/**
 * ShadowStyle 实现类
 */
class ShadowStyleImpl implements ShadowStyle {
  radius: number;
  color: string;
  offsetX: number;
  offsetY: number;

  constructor(radius: number, color: string, offsetX: number, offsetY: number) {
    this.radius = radius;
    this.color = color;
    this.offsetX = offsetX;
    this.offsetY = offsetY;
  }
}

/**
 * GradientConfig 实现类
 */
class GradientConfigImpl implements GradientConfig {
  angle: number;
  colors: GradientColorStop[];

  constructor(angle: number, colors: GradientColorStop[]) {
    this.angle = angle;
    this.colors = colors;
  }
}

/**
 * TypographyStyle 实现类
 */
class TypographyStyleImpl implements TypographyStyle {
  fontSize: number;
  fontWeight: FontWeight;
  lineHeight: number;
  
  constructor(fontSize: number, fontWeight: FontWeight, lineHeight: number) {
    this.fontSize = fontSize;
    this.fontWeight = fontWeight;
    this.lineHeight = lineHeight;
  }
}

/**
 * AnimationConfigSet 实现类
 */
class AnimationConfigSetImpl implements AnimationConfigSet {
  duration: Map<string, number>;
  curve: Map<string, Curve>;

  constructor(duration: Map<string, number>, curve: Map<string, Curve>) {
    this.duration = duration;
    this.curve = curve;
  }
}

/**
 * TypographyStyles 实现类
 */
class TypographyStylesImpl {
  readonly h1: TypographyStyle = new TypographyStyleImpl(32, FontWeight.Bold, 40);
  readonly h2: TypographyStyle = new TypographyStyleImpl(28, FontWeight.Bold, 36);
  readonly h3: TypographyStyle = new TypographyStyleImpl(24, FontWeight.Bold, 32);
  readonly h4: TypographyStyle = new TypographyStyleImpl(20, FontWeight.Bold, 28);
  readonly h5: TypographyStyle = new TypographyStyleImpl(18, FontWeight.Medium, 24);
  readonly h6: TypographyStyle = new TypographyStyleImpl(16, FontWeight.Medium, 22);
  readonly body1: TypographyStyle = new TypographyStyleImpl(16, FontWeight.Normal, 24);
  readonly body2: TypographyStyle = new TypographyStyleImpl(14, FontWeight.Normal, 20);
  readonly caption: TypographyStyle = new TypographyStyleImpl(12, FontWeight.Normal, 16);
  readonly overline: TypographyStyle = new TypographyStyleImpl(10, FontWeight.Medium, 14);
  readonly button: TypographyStyle = new TypographyStyleImpl(16, FontWeight.Medium, 24);
  readonly buttonSmall: TypographyStyle = new TypographyStyleImpl(14, FontWeight.Medium, 20);
  
  get(key: string): TypographyStyle | undefined {
    switch (key) {
      case 'h1': return this.h1;
      case 'h2': return this.h2;
      case 'h3': return this.h3;
      case 'h4': return this.h4;
      case 'h5': return this.h5;
      case 'h6': return this.h6;
      case 'body1': return this.body1;
      case 'body2': return this.body2;
      case 'caption': return this.caption;
      case 'overline': return this.overline;
      case 'button': return this.button;
      case 'buttonSmall': return this.buttonSmall;
      default: return undefined;
    }
  }
}

/**
 * SpacingConfig 实现类
 */
class SpacingConfigImpl {
  readonly xs: number = 4;
  readonly sm: number = 8;
  readonly md: number = 16;
  readonly lg: number = 24;
  readonly xl: number = 32;
  readonly xxl: number = 48;
  
  get(key: string): number | undefined {
    switch (key) {
      case 'xs': return this.xs;
      case 'sm': return this.sm;
      case 'md': return this.md;
      case 'lg': return this.lg;
      case 'xl': return this.xl;
      case 'xxl': return this.xxl;
      default: return undefined;
    }
  }
}

/**
 * BorderRadiusConfig 实现类
 */
class BorderRadiusConfigImpl {
  readonly none: number = 0;
  readonly xs: number = 2;
  readonly sm: number = 4;
  readonly md: number = 8;
  readonly lg: number = 12;
  readonly xl: number = 16;
  readonly full: number = 9999;
  
  get(key: string): number | undefined {
    switch (key) {
      case 'none': return this.none;
      case 'xs': return this.xs;
      case 'sm': return this.sm;
      case 'md': return this.md;
      case 'lg': return this.lg;
      case 'xl': return this.xl;
      case 'full': return this.full;
      default: return undefined;
    }
  }
}

/**
 * ShadowConfig 实现类
 */
class ShadowConfigImpl {
  readonly none: ShadowStyle = new ShadowStyleImpl(0, 'transparent', 0, 0);
  readonly sm: ShadowStyle = new ShadowStyleImpl(2, 'rgba(0, 0, 0, 0.1)', 0, 1);
  readonly md: ShadowStyle = new ShadowStyleImpl(4, 'rgba(0, 0, 0, 0.1)', 0, 2);
  readonly lg: ShadowStyle = new ShadowStyleImpl(8, 'rgba(0, 0, 0, 0.1)', 0, 4);
  readonly xl: ShadowStyle = new ShadowStyleImpl(16, 'rgba(0, 0, 0, 0.2)', 0, 8);
  
  get(key: string): ShadowStyle | undefined {
    switch (key) {
      case 'none': return this.none;
      case 'sm': return this.sm;
      case 'md': return this.md;
      case 'lg': return this.lg;
      case 'xl': return this.xl;
      default: return undefined;
    }
  }
}

/**
 * ComponentStyles 实现类
 */
class ComponentStylesImpl implements ComponentStyles {
  button: ButtonStyleSet;
  card: CardStyleSet;
  input: InputStyleSet;

  constructor() {
    // 创建按钮样式实现类
    class ButtonStyleConfigImpl implements ButtonStyleConfig {
      backgroundColor: string;
      fontColor: string;
      borderRadius: number;
      paddingTop: number;
      paddingBottom: number;
      paddingLeft: number;
      paddingRight: number;
      borderColor?: string;
      borderWidth?: number;
      
      constructor(config: ButtonStyleConfig) {
        this.backgroundColor = config.backgroundColor;
        this.fontColor = config.fontColor;
        this.borderRadius = config.borderRadius;
        this.paddingTop = config.paddingTop;
        this.paddingBottom = config.paddingBottom;
        this.paddingLeft = config.paddingLeft;
        this.paddingRight = config.paddingRight;
        this.borderColor = config.borderColor;
        this.borderWidth = config.borderWidth;
      }
    }
    
    class ButtonStyleSetImpl implements ButtonStyleSet {
      primary: ButtonStyleConfig;
      secondary: ButtonStyleConfig;
      danger: ButtonStyleConfig;
      
      constructor() {
        this.primary = new ButtonStyleConfigImpl({
          backgroundColor: '#007AFF',
          fontColor: '#FFFFFF',
          borderRadius: 12,
          paddingTop: 12,
          paddingBottom: 12,
          paddingLeft: 24,
          paddingRight: 24
        } as ButtonStyleConfig);
        
        this.secondary = new ButtonStyleConfigImpl({
          backgroundColor: '#5856D6',
          fontColor: '#FFFFFF',
          borderRadius: 12,
          paddingTop: 12,
          paddingBottom: 12,
          paddingLeft: 24,
          paddingRight: 24
        } as ButtonStyleConfig);
        
        this.danger = new ButtonStyleConfigImpl({
          backgroundColor: '#FF3B30',
          fontColor: '#FFFFFF',
          borderRadius: 12,
          paddingTop: 12,
          paddingBottom: 12,
          paddingLeft: 24,
          paddingRight: 24
        } as ButtonStyleConfig);
      }
    }
    
    this.button = new ButtonStyleSetImpl();
    
    // 创建卡片样式实现类
    class CardStyleConfigImpl implements CardStyleConfig {
      backgroundColor: string;
      borderRadius: number;
      padding: number;
      shadowRadius: number;
      shadowColor: string;
      shadowOffsetX: number;
      shadowOffsetY: number;
      
      constructor(config: CardStyleConfig) {
        this.backgroundColor = config.backgroundColor;
        this.borderRadius = config.borderRadius;
        this.padding = config.padding;
        this.shadowRadius = config.shadowRadius;
        this.shadowColor = config.shadowColor;
        this.shadowOffsetX = config.shadowOffsetX;
        this.shadowOffsetY = config.shadowOffsetY;
      }
    }
    
    class CardStyleSetImpl implements CardStyleSet {
      default: CardStyleConfig;
      elevated: CardStyleConfig;
      
      constructor() {
        this.default = new CardStyleConfigImpl({
          backgroundColor: '#FFFFFF',
          borderRadius: 12,
          padding: 16,
          shadowRadius: 2,
          shadowColor: 'rgba(0, 0, 0, 0.1)',
          shadowOffsetX: 0,
          shadowOffsetY: 1
        } as CardStyleConfig);
        
        this.elevated = new CardStyleConfigImpl({
          backgroundColor: '#FFFFFF',
          borderRadius: 12,
          padding: 16,
          shadowRadius: 8,
          shadowColor: 'rgba(0, 0, 0, 0.15)',
          shadowOffsetX: 0,
          shadowOffsetY: 4
        } as CardStyleConfig);
      }
    }
    
    this.card = new CardStyleSetImpl();
    
    // 创建输入框样式实现类
    class InputStyleConfigImpl implements InputStyleConfig {
      backgroundColor: string;
      borderRadius: number;
      paddingTop: number;
      paddingBottom: number;
      paddingLeft: number;
      paddingRight: number;
      fontSize: number;
      fontColor: string;
      borderColor?: string;
      borderWidth?: number;
      
      constructor(config: InputStyleConfig) {
        this.backgroundColor = config.backgroundColor;
        this.borderRadius = config.borderRadius;
        this.paddingTop = config.paddingTop;
        this.paddingBottom = config.paddingBottom;
        this.paddingLeft = config.paddingLeft;
        this.paddingRight = config.paddingRight;
        this.fontSize = config.fontSize || 14;
        this.fontColor = config.fontColor || '#333333';
        this.borderColor = config.borderColor || '';
        this.borderWidth = config.borderWidth || 0;
      }
    }
    
    class InputStyleSetImpl implements InputStyleSet {
      default: InputStyleConfig;
      focused: InputStyleConfig;
      error: InputStyleConfig;
      
      constructor() {
        this.default = new InputStyleConfigImpl({
          backgroundColor: '#F8F8F8',
          borderRadius: 8,
          paddingTop: 12,
          paddingBottom: 12,
          paddingLeft: 16,
          paddingRight: 16,
          fontSize: 16,
          fontColor: '#1C1C1E'
        } as InputStyleConfig);
        
        this.focused = new InputStyleConfigImpl({
          backgroundColor: '#FFFFFF',
          borderColor: '#007AFF',
          borderWidth: 2,
          borderRadius: 8,
          paddingTop: 12,
          paddingBottom: 12,
          paddingLeft: 16,
          paddingRight: 16,
          fontSize: 16,
          fontColor: '#1C1C1E'
        } as InputStyleConfig);
        
        this.error = new InputStyleConfigImpl({
          backgroundColor: '#FFF2F2',
          borderColor: '#FF3B30',
          borderWidth: 2,
          borderRadius: 8,
          paddingTop: 12,
          paddingBottom: 12,
          paddingLeft: 16,
          paddingRight: 16,
          fontSize: 16,
          fontColor: '#1C1C1E'
        } as InputStyleConfig);
      }
    }
    
    this.input = new InputStyleSetImpl();
  }
}

/**
 * 颜色配置接口
 */
export interface ColorConfig {
  // 主色调
  primary: string;
  primaryLight: string;
  primaryDark: string;
  
  // 辅助色
  secondary: string;
  accent: string;
  success: string;
  warning: string;
  info: string;
  
  // 中性色
  background: string;
  surface: string;
  surfaceVariant: string;
  
  // 文字颜色
  onPrimary: string;
  onSecondary: string;
  onSurface: string;
  onSurfaceVariant: string;
  
  // 边框和分割线
  outline: string;
  outlineVariant: string;
  
  // 阴影
  shadow: string;
  shadowDark: string;
  
  // 状态色
  error: string;
  onError: string;
  disabled: string;
  
  // 渐变色定义
  gradientPrimary: string;
  gradientSecondary: string;
  gradientSuccess: string;
  gradientWarning: string;
}

/**
 * ColorConfig 实现类
 */
class ColorConfigImpl implements ColorConfig {
  // 主色调
  primary: string = '#007AFF';
  primaryLight: string = '#5AC8FA';
  primaryDark: string = '#0051D5';
  
  // 辅助色
  secondary: string = '#5856D6';
  accent: string = '#FF3B30';
  success: string = '#34C759';
  warning: string = '#FF9500';
  info: string = '#5AC8FA';
  
  // 中性色
  background: string = '#F2F2F7';
  surface: string = '#FFFFFF';
  surfaceVariant: string = '#F8F8F8';
  
  // 文字颜色
  onPrimary: string = '#FFFFFF';
  onSecondary: string = '#FFFFFF';
  onSurface: string = '#1C1C1E';
  onSurfaceVariant: string = '#8E8E93';
  
  // 边框和分割线
  outline: string = '#C6C6C8';
  outlineVariant: string = '#E5E5EA';
  
  // 阴影
  shadow: string = 'rgba(0, 0, 0, 0.1)';
  shadowDark: string = 'rgba(0, 0, 0, 0.2)';
  
  // 状态色
  error: string = '#FF3B30';
  onError: string = '#FFFFFF';
  disabled: string = '#8E8E93';
  
  // 渐变色（作为字符串使用）
  gradientPrimary: string = '#007AFF';
  gradientSecondary: string = '#5856D6';
  gradientSuccess: string = '#34C759';
  gradientWarning: string = '#FF9500';
}

/**
 * 应用主题样式系统
 */
export class AppTheme {
  // 颜色系统
  static readonly colors: ColorConfig = new ColorConfigImpl();


  // 字体系统
  static readonly typography: TypographyStylesImpl = new TypographyStylesImpl();

  // 间距系统
  static readonly spacing: SpacingConfigImpl = new SpacingConfigImpl();

  // 圆角系统
  static readonly borderRadius: BorderRadiusConfigImpl = new BorderRadiusConfigImpl();

  // 阴影系统
  static readonly shadows: ShadowConfigImpl = new ShadowConfigImpl();


  // 动画配置
  static readonly animations: AnimationConfigSet = new AnimationConfigSetImpl(
    new Map<string, number>([
      ['fast', 150],
      ['normal', 300],
      ['slow', 500]
    ]),
    new Map<string, Curve>([
      ['linear', Curve.Linear],
      ['ease', Curve.Ease],
      ['easeIn', Curve.EaseIn],
      ['easeOut', Curve.EaseOut],
      ['easeInOut', Curve.EaseInOut]
    ])
  );

  // 组件样式
  static readonly components: ComponentStyles = new ComponentStylesImpl();

  // 获取渐变色
  static getGradient(colorArray: string[]): GradientConfig {
    const colorStops = colorArray.map((color, index) => {
      class ColorStopImpl {
        color: string;
        offset: number;
        
        constructor(color: string, offset: number) {
          this.color = color;
          this.offset = offset;
        }
      }
      return new ColorStopImpl(color, index / (colorArray.length - 1));
    });
    
    class GradientConfigImpl implements GradientConfig {
      angle: number;
      colors: GradientColorStop[];
      
      constructor(angle: number, colors: GradientColorStop[]) {
        this.angle = angle;
        this.colors = colors;
      }
    }
    
    return new GradientConfigImpl(135, colorStops);
  }

  // 获取阴影样式
  static getShadow(shadowLevel: 'none' | 'sm' | 'md' | 'lg' | 'xl'): ShadowStyle {
    const shadow = AppTheme.shadows.get(shadowLevel);
    if (!shadow) {
      return AppTheme.shadows.none;
    }
    
    class ShadowStyleResult implements ShadowStyle {
      radius: number;
      color: string;
      offsetX: number;
      offsetY: number;
      
      constructor(radius: number, color: string, offsetX: number, offsetY: number) {
        this.radius = radius;
        this.color = color;
        this.offsetX = offsetX;
        this.offsetY = offsetY;
      }
    }
    
    return new ShadowStyleResult(shadow.radius, shadow.color, shadow.offsetX, shadow.offsetY);
  }

  // 获取动画配置
  static getAnimation(animationDuration: 'fast' | 'normal' | 'slow', animationCurve: 'linear' | 'ease' | 'easeIn' | 'easeOut' | 'easeInOut' = 'easeInOut'): AnimationConfig {
    class AnimationConfigImpl implements AnimationConfig {
      duration: number;
      curve: Curve;
      
      constructor(duration: number, curve: Curve) {
        this.duration = duration;
        this.curve = curve;
      }
    }
    
    return new AnimationConfigImpl(
      AppTheme.animations.duration[animationDuration],
      AppTheme.animations.curve[animationCurve]
    );
  }
}

/**
 * 深色主题颜色配置实现类
 */
class DarkColorConfigImpl implements ColorConfig {
  // 主色调
  primary: string = '#007AFF';
  primaryLight: string = '#5AC8FA';
  primaryDark: string = '#0051D5';
  
  // 辅助色
  secondary: string = '#5856D6';
  accent: string = '#FF3B30';
  success: string = '#34C759';
  warning: string = '#FF9500';
  info: string = '#5AC8FA';
  
  // 中性色
  background: string = '#000000';
  surface: string = '#1C1C1E';
  surfaceVariant: string = '#2C2C2E';
  
  // 文字颜色
  onPrimary: string = '#FFFFFF';
  onSecondary: string = '#FFFFFF';
  onSurface: string = '#FFFFFF';
  onSurfaceVariant: string = '#8E8E93';
  
  // 边框和分割线
  outline: string = '#48484A';
  outlineVariant: string = '#3A3A3C';
  
  // 阴影
  shadow: string = 'rgba(0, 0, 0, 0.3)';
  shadowDark: string = 'rgba(0, 0, 0, 0.5)';
  
  // 状态色
  error: string = '#FF3B30';
  onError: string = '#FFFFFF';
  disabled: string = '#8E8E93';
  
  // 渐变色（作为字符串使用）
  gradientPrimary: string = '#007AFF';
  gradientSecondary: string = '#5856D6';
  gradientSuccess: string = '#34C759';
  gradientWarning: string = '#FF9500';
}

/**
 * 深色主题类
 */
export class DarkTheme extends AppTheme {
  static readonly colors: ColorConfig = new DarkColorConfigImpl();
}

/**
 * 主题管理器接口
 */
export interface ThemeManagerInterface {
  getCurrentTheme(): AppTheme | DarkTheme;
  isDark(): boolean;
  toggleTheme(): void;
  setTheme(isDark: boolean): void;
  onThemeChange(callback: (isDark: boolean) => void): void;
}

/**
 * 主题管理器
 */
export class ThemeManager implements ThemeManagerInterface {
  private static instance: ThemeManager;
  private isDarkMode: boolean = false;
  private themeChangeCallbacks: ((isDark: boolean) => void)[] = [];

  static getInstance(): ThemeManager {
    if (!ThemeManager.instance) {
      ThemeManager.instance = new ThemeManager();
    }
    return ThemeManager.instance;
  }

  getCurrentTheme(): AppTheme | DarkTheme {
    return this.isDarkMode ? new DarkTheme() : new AppTheme();
  }

  isDark(): boolean {
    return this.isDarkMode;
  }

  toggleTheme(): void {
    this.isDarkMode = !this.isDarkMode;
    this.notifyThemeChange();
  }

  setTheme(isDark: boolean): void {
    if (this.isDarkMode !== isDark) {
      this.isDarkMode = isDark;
      this.notifyThemeChange();
    }
  }

  onThemeChange(callback: (isDark: boolean) => void): void {
    this.themeChangeCallbacks.push(callback);
  }

  private notifyThemeChange(): void {
    this.themeChangeCallbacks.forEach(callback => {
      callback(this.isDarkMode);
    });
  }
}

// 导出默认主题实例
export const theme = AppTheme;
export const themeManager = ThemeManager.getInstance();

/**
 * 日志管理工具
 */
export enum LogLevel {
  DEBUG = 0,
  INFO = 1,
  WARN = 2,
  ERROR = 3
}

export class Logger {
  private static instance: Logger;
  private logLevel: LogLevel = LogLevel.INFO;
  private logs: LogEntry[] = [];
  private readonly MAX_LOGS = 1000;

  static getInstance(): Logger {
    if (!Logger.instance) {
      Logger.instance = new Logger();
    }
    return Logger.instance;
  }

  setLogLevel(level: LogLevel): void {
    this.logLevel = level;
  }

  debug(tag: string, message: string, ...args: (string | number | boolean)[]): void {
    this.log(LogLevel.DEBUG, tag, message, ...args);
  }

  info(tag: string, message: string, ...args: (string | number | boolean)[]): void {
    this.log(LogLevel.INFO, tag, message, ...args);
  }

  warn(tag: string, message: string, ...args: (string | number | boolean)[]): void {
    this.log(LogLevel.WARN, tag, message, ...args);
  }

  error(tag: string, message: string, error?: Error, ...args: (string | number | boolean)[]): void {
    const errorMsg = error ? `${message} - ${error.message}` : message;
    this.log(LogLevel.ERROR, tag, errorMsg, ...args);
    if (error) {
      console.error(`[${tag}] Stack trace:`, error.stack);
    }
  }

  private log(level: LogLevel, tag: string, message: string, ...args: (string | number | boolean)[]): void {
    if (level < this.logLevel) {
      return;
    }

    const timestamp = new Date().toISOString();
    const levelStr = LogLevel[level];
    const logMessage = `[${timestamp}] [${levelStr}] [${tag}] ${message}`;

    // 输出到控制台
    switch (level) {
      case LogLevel.DEBUG:
        console.debug(logMessage, ...args);
        break;
      case LogLevel.INFO:
        console.info(logMessage, ...args);
        break;
      case LogLevel.WARN:
        console.warn(logMessage, ...args);
        break;
      case LogLevel.ERROR:
        console.error(logMessage, ...args);
        break;
    }

    // 保存到内存日志
    const logEntry: LogEntry = {
      timestamp,
      level,
      tag,
      message,
      args
    };

    this.logs.push(logEntry);
    
    // 限制日志数量
    if (this.logs.length > this.MAX_LOGS) {
      this.logs.shift();
    }
  }

  getLogs(level?: LogLevel): LogEntry[] {
    if (level !== undefined) {
      return this.logs.filter(log => log.level >= level);
    }
    return [...this.logs];
  }

  clearLogs(): void {
    this.logs = [];
  }

  exportLogs(): string {
    return this.logs.map(log => 
      `[${log.timestamp}] [${LogLevel[log.level]}] [${log.tag}] ${log.message}`
    ).join('\n');
  }
}

interface LogEntry {
  timestamp: string;
  level: LogLevel;
  tag: string;
  message: string;
  args: (string | number | boolean)[];
}

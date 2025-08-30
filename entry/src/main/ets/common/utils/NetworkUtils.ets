/**
 * 网络请求工具函数
 */

import { http } from '@kit.NetworkKit';
import { BusinessError } from '@ohos.base';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { ErrorCode } from '../constants/ErrorCode';
import { AppConstants } from '../constants/AppConstants';

export class NetworkUtils {
  private static readonly DOMAIN: number = 0x0004;
  private static readonly TAG: string = 'NetworkUtils';
  
  /**
   * 发送POST请求
   * @param url 请求URL
   * @param data 请求数据
   * @param headers 请求头
   * @returns 响应数据
   */
  static async post<T>(url: string, data: Object, headers: Record<string, string> = {}): Promise<T | null> {
    let request: http.HttpRequest | null = null;
    
    try {
      // 创建HTTP请求
      request = http.createHttp();
      
      // 设置默认请求头
      const defaultHeaders = {
        'Content-Type': 'application/json',
        ...headers
      };
      
      // 发送请求
      const response = await request.request(url, {
        method: http.RequestMethod.POST,
        header: defaultHeaders,
        extraData: JSON.stringify(data),
        timeout: AppConstants.NETWORK_TIMEOUT
      });
      
      // 检查响应状态
      if (response.responseCode !== http.ResponseCode.OK) {
        hilog.error(this.DOMAIN, this.TAG, '网络请求失败，状态码: ' + response.responseCode);
        return null;
      }
      
      // 解析响应数据
      const responseData = JSON.parse(response.result.toString());
      return responseData as T;
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(this.DOMAIN, this.TAG, '网络请求异常:', {
        code: businessError.code,
        message: businessError.message,
        url: url
      });
      return null;
    } finally {
      // 释放请求资源
      if (request) {
        request.destroy();
      }
    }
  }
  
  /**
   * 发送GET请求
   * @param url 请求URL
   * @param headers 请求头
   * @returns 响应数据
   */
  static async get<T>(url: string, headers: Record<string, string> = {}): Promise<T | null> {
    let request: http.HttpRequest | null = null;
    
    try {
      // 创建HTTP请求
      request = http.createHttp();
      
      // 设置默认请求头
      const defaultHeaders = {
        'Content-Type': 'application/json',
        ...headers
      };
      
      // 发送请求
      const response = await request.request(url, {
        method: http.RequestMethod.GET,
        header: defaultHeaders,
        timeout: AppConstants.NETWORK_TIMEOUT
      });
      
      // 检查响应状态
      if (response.responseCode !== http.ResponseCode.OK) {
        hilog.error(this.DOMAIN, this.TAG, '网络请求失败，状态码: ' + response.responseCode);
        return null;
      }
      
      // 解析响应数据
      const responseData = JSON.parse(response.result.toString());
      return responseData as T;
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(this.DOMAIN, this.TAG, '网络请求异常:', {
        code: businessError.code,
        message: businessError.message,
        url: url
      });
      return null;
    } finally {
      // 释放请求资源
      if (request) {
        request.destroy();
      }
    }
  }
  
  /**
   * 检查网络连接状态
   * @returns 是否连接网络
   */
  static async isNetworkConnected(): Promise<boolean> {
    try {
      // 这里可以实现具体的网络连接检查逻辑
      // 暂时返回true，实际项目中需要根据系统API实现
      return true;
    } catch (error) {
      return false;
    }
  }
}
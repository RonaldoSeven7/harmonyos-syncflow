import { http } from '@kit.NetworkKit';
import { BusinessError } from '@kit.BasicServicesKit';
import type { ApiResponse, HttpRequestConfig } from '../types';

/**
 * HTTP请求工具类
 * 
 * 封装鸿蒙系统的HTTP请求功能，提供简洁易用的网络请求API。
 * 支持GET、POST、PUT、DELETE等请求方法，以及请求配置和错误处理。
 */
export class HttpUtil {
  // 基础URL，请根据实际情况修改IP
  // 模拟器通常可以用 10.0.2.2 访问宿主机
  // 真机调试请使用电脑的局域网IP，如 192.168.1.x
  private static readonly BASE_URL = 'http://10.0.2.2:3000';

  /**
   * 发送HTTP请求
   */
  static async request<T>(url: string, config?: HttpRequestConfig): Promise<ApiResponse<T>> {
    const httpRequest = http.createHttp();
    try {
      const method = config?.method || http.RequestMethod.GET;
      const headers: Record<string, string> = config?.headers || {};
      headers['Content-Type'] = headers['Content-Type'] || 'application/json';
      
      // 处理完整URL
      const fullUrl = url.startsWith('http') ? url : `${HttpUtil.BASE_URL}${url}`;

      const requestOptions: http.HttpRequestOptions = {
        method: method,
        header: headers,
        expectDataType: http.HttpDataType.STRING,
        usingCache: config?.timeout ? false : true,
        readTimeout: config?.timeout || 10000,
        connectTimeout: config?.timeout || 10000
      };

      // 处理GET请求的查询参数
      if (method === http.RequestMethod.GET && config?.params) {
        const params: Array<string> = [];
        const keys = Object.keys(config.params);
        for (let i = 0; i < keys.length; i++) {
          const key = keys[i];
          const value = config.params[key];
          params.push(`${key}=${encodeURIComponent(String(value))}`);
        }
        if (params.length > 0) {
          url = `${url}?${params.join('&')}`;
        }
      }

      // 处理POST/PUT请求的请求体
      if ((method === http.RequestMethod.POST || method === http.RequestMethod.PUT) && config?.data) {
        requestOptions.extraData = typeof config.data === 'string' ? config.data : JSON.stringify(config.data);
      }

      const response = await httpRequest.request(fullUrl, requestOptions);
      
      // 解析响应数据
      let responseData: T | undefined;
      if (response.result) {
        try {
          responseData = JSON.parse(response.result as string) as T;
        } catch {
          responseData = response.result as T;
        }
      }

      const apiResponse: ApiResponse<T> = {
        code: response.responseCode || 200,
        message: 'success',
        data: responseData,
        timestamp: Date.now()
      };

      return apiResponse;
    } catch (err) {
      const error = err as BusinessError;
      const apiResponse: ApiResponse<T> = {
        code: error.code || 500,
        message: error.message || 'Request failed',
        timestamp: Date.now()
      };
      return apiResponse;
    } finally {
      httpRequest.destroy();
    }
  }

  /**
   * GET请求
   */
  static async get<T>(url: string, config?: HttpRequestConfig): Promise<ApiResponse<T>> {
    const requestConfig: HttpRequestConfig = config || {};
    requestConfig.method = http.RequestMethod.GET;
    return HttpUtil.request<T>(url, requestConfig);
  }

  /**
   * POST请求
   */
  static async post<T>(url: string, data?: object, config?: HttpRequestConfig): Promise<ApiResponse<T>> {
    const requestConfig: HttpRequestConfig = config || {};
    requestConfig.method = http.RequestMethod.POST;
    requestConfig.data = data;
    return HttpUtil.request<T>(url, requestConfig);
  }

  /**
   * PUT请求
   */
  static async put<T>(url: string, data?: object, config?: HttpRequestConfig): Promise<ApiResponse<T>> {
    const requestConfig: HttpRequestConfig = config || {};
    requestConfig.method = http.RequestMethod.PUT;
    requestConfig.data = data;
    return HttpUtil.request<T>(url, requestConfig);
  }

  /**
   * DELETE请求
   */
  static async delete<T>(url: string, config?: HttpRequestConfig): Promise<ApiResponse<T>> {
    const requestConfig: HttpRequestConfig = config || {};
    requestConfig.method = http.RequestMethod.DELETE;
    return HttpUtil.request<T>(url, requestConfig);
  }
}
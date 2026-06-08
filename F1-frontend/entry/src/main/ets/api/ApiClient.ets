import { http } from '@kit.NetworkKit';
import { preferences } from '@kit.ArkData';
import { ApiResponse } from '../model/ApiResponse';

const PREF_NAME = 'f1_race_control_prefs';
const TOKEN_KEY = 'jwt_token';

export class ApiClient {
  static BASE_URL: string = 'http://192.168.18.13:8080/api';
  private static token: string = '';

  static async init(context: Context): Promise<void> {
    try {
      const prefs = await preferences.getPreferences(context, PREF_NAME);
      ApiClient.token = await prefs.get(TOKEN_KEY, '') as string;
    } catch (_e) {
      ApiClient.token = '';
    }
  }

  static getToken(): string { return ApiClient.token; }

  static async setToken(context: Context, t: string): Promise<void> {
    ApiClient.token = t;
    const prefs = await preferences.getPreferences(context, PREF_NAME);
    await prefs.put(TOKEN_KEY, t);
    await prefs.flush();
  }

  static async clearToken(context: Context): Promise<void> {
    ApiClient.token = '';
    const prefs = await preferences.getPreferences(context, PREF_NAME);
    await prefs.put(TOKEN_KEY, '');
    await prefs.flush();
  }

  /**
   * POST 请求
   * 使用 req.request(url, options) — 完全复刻 StudentManager.ets 模式
   */
  static async post<T>(path: string, body: Object): Promise<ApiResponse<T>> {
    const req = http.createHttp();
    const header: Record<string, string> = { 'Content-Type': 'application/json' };
    if (ApiClient.token) {
      header['token'] = ApiClient.token;
    }
    const res = await req.request(`${ApiClient.BASE_URL}${path}`, {
      method: http.RequestMethod.POST,
      header: header,
      extraData: JSON.stringify(body)
    });
    req.destroy();
    const result: ApiResponse<T> = JSON.parse(res.result as string);
    return result;
  }

  /** GET 请求 */
  static async get<T>(path: string): Promise<ApiResponse<T>> {
    const req = http.createHttp();
    const header: Record<string, string> = { 'Content-Type': 'application/json' };
    if (ApiClient.token) {
      header['token'] = ApiClient.token;
    }
    const res = await req.request(`${ApiClient.BASE_URL}${path}`, {
      method: http.RequestMethod.GET,
      header: header
    });
    req.destroy();
    const result: ApiResponse<T> = JSON.parse(res.result as string);
    return result;
  }

  /** PUT 请求 */
  static async put<T>(path: string, body: Object): Promise<ApiResponse<T>> {
    const req = http.createHttp();
    const header: Record<string, string> = { 'Content-Type': 'application/json' };
    if (ApiClient.token) {
      header['token'] = ApiClient.token;
    }
    const res = await req.request(`${ApiClient.BASE_URL}${path}`, {
      method: http.RequestMethod.PUT,
      header: header,
      extraData: JSON.stringify(body)
    });
    req.destroy();
    const result: ApiResponse<T> = JSON.parse(res.result as string);
    return result;
  }

  /** DELETE 请求 */
  static async delete<T>(path: string): Promise<ApiResponse<T>> {
    const req = http.createHttp();
    const header: Record<string, string> = { 'Content-Type': 'application/json' };
    if (ApiClient.token) {
      header['token'] = ApiClient.token;
    }
    const res = await req.request(`${ApiClient.BASE_URL}${path}`, {
      method: http.RequestMethod.DELETE,
      header: header
    });
    req.destroy();
    const result: ApiResponse<T> = JSON.parse(res.result as string);
    return result;
  }
}

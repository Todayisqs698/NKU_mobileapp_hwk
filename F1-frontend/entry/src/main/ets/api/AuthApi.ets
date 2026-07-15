import { ApiClient } from './ApiClient';
import { ApiResponse } from '../model/ApiResponse';
import { LoginRequest, UserInfo } from '../model/UserModel';

/**
 * AuthApi — 认证模块胶水层
 * ─────────────────────────
 * 依赖: ApiClient (@ohos.net.http)
 * 职责: 参数适配 → POST/GET → ApiClient.request()
 * 不实现: HTTP、加密、Token 签发（后端处理）
 */
export class AuthApi {
  /** POST /api/auth/login — 登录 */
  static async login(req: LoginRequest): Promise<ApiResponse<UserInfo>> {
    return ApiClient.post<UserInfo>('/auth/login', req);
  }

  /** POST /api/auth/register — 注册 */
  static async register(req: LoginRequest): Promise<ApiResponse<null>> {
    return ApiClient.post<null>('/auth/register', req);
  }

  /** GET /api/auth/me — 获取当前用户信息 */
  static async me(): Promise<ApiResponse<UserInfo>> {
    return ApiClient.get<UserInfo>('/auth/me');
  }

  /** PUT /api/auth/profile — 保存个人信息 */
  static async updateProfile(body: ProfileBody): Promise<ApiResponse<string>> {
    return ApiClient.put<string>('/auth/profile', body);
  }
}

interface ProfileBody { email?: string; phone?: string; address?: string }

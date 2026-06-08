import { AuthApi } from '../api/AuthApi';
import { ApiClient } from '../api/ApiClient';
import { LoginRequest, UserInfo } from '../model/UserModel';

/**
 * AuthViewModel — 登录编排层
 * ───────────────────────────
 * 依赖: AuthApi (→ ApiClient → @ohos.net.http)
 *       ApiClient (→ @ohos.data.preferences)
 * 职责: 编排 API 调用 + Token 存储 + 角色路由决策
 * 不实现: 密码校验、Token 签发（后端处理）、HTTP 通信（@ohos.net.http）
 */
export class AuthViewModel {
  // 当前登录用户缓存（供子页面读取角色/teamId等信息）
  private static currentUser: UserInfo | null = null;
  static getCurrentUser(): UserInfo | null { return AuthViewModel.currentUser; }

  /**
   * 执行登录流程:
   * 1. 调用 POST /api/auth/login
   * 2. 成功后持久化 JWT token
   * 3. 缓存 currentUser 供页面读取
   * 4. 返回 UserInfo 供页面进行角色路由决策
   */
  static async login(context: Context, username: string, password: string): Promise<UserInfo | null> {
    const req: LoginRequest = { username, password };
    const res = await AuthApi.login(req);

    if (res.code === 200 && res.data) {
      await ApiClient.setToken(context, res.data.token);
      AuthViewModel.currentUser = res.data;  // 缓存用户信息
      return res.data;
    }
    return null;
  }

  /**
   * 注册 Guest 账号
   */
  static async register(username: string, password: string): Promise<string> {
    const res = await AuthApi.register({ username, password });
    return res.msg;
  }
  /**
   * 退出登录: 清除持久化 token
   */
  static async logout(context: Context): Promise<void> {
    AuthViewModel.currentUser = null;
    await ApiClient.clearToken(context);
  }

  /**
   * 角色 → 默认 Tab 索引路由决策
   * Admin → 2 (管理Tab), Steward → 2 (车队Tab), Guest → 0 (首页Tab)
   */
  static getDefaultTab(role: string): number {
    if (role === 'Admin') return 2;
    if (role === 'Steward') return 2;
    return 0; // Guest
  }
}

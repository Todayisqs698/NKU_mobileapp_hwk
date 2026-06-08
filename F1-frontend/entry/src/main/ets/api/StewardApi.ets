import { ApiClient } from './ApiClient';
import { ApiResponse } from '../model/ApiResponse';

/**
 * StewardApi — 车队管理模块胶水层
 * ────────────────────────────────
 * 依赖: ApiClient (@ohos.net.http)
 * 职责: 参数适配 → CRUD 请求 → ApiClient.request()
 */
export class StewardApi {
  /** GET /api/steward/dashboard — 本车队面板数据 */
  static async dashboard(): Promise<ApiResponse<object>> {
    return ApiClient.get<object>('/steward/dashboard');
  }

  /** POST /api/steward/drivers — 签约新车手 */
  static async addDriver(data: object): Promise<ApiResponse<null>> {
    return ApiClient.post<null>('/steward/drivers', data);
  }

  /** DELETE /api/steward/drivers/{id} — 解约车手 */
  static async deleteDriver(id: number): Promise<ApiResponse<null>> {
    return ApiClient.delete<null>(`/steward/drivers/${id}`);
  }
}

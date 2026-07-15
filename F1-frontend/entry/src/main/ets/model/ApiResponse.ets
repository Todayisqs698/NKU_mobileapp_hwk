/**
 * API response wrapper — matches backend Result<T> format.
 * 来源: 后端统一响应 { code, msg, data }
 */
export interface ApiResponse<T> {
  code: number;
  msg: string;
  data: T;
}

import { ApiClient } from './ApiClient';
import { ApiResponse } from '../model/ApiResponse';
import { AdminTeamItem, AdminTrackItem, AdminRaceItem, RaceDetailData } from '../model/ResponseData';

/**
 * AdminApi — 管理后台模块胶水层
 * ──────────────────────────────
 * 依赖: ApiClient (@ohos.net.http)
 * 职责: 参数适配 → CRUD 请求 → ApiClient.request()
 */
export class AdminApi {
  // ── Users ──
  static async getUsers(): Promise<ApiResponse<AdminUserItem[]>> {
    return ApiClient.get<AdminUserItem[]>('/admin/users');
  }

  static async deleteUser(id: number): Promise<ApiResponse<string>> {
    return ApiClient.delete<string>(`/admin/users/${id}`);
  }

  // ── Teams ──
  static async getTeams(): Promise<ApiResponse<AdminTeamItem[]>> {
    return ApiClient.get<AdminTeamItem[]>('/admin/teams');
  }

  static async addTeam(data: object): Promise<ApiResponse<string>> {
    return ApiClient.post<string>('/admin/teams', data);
  }

  static async editTeam(id: number, data: object): Promise<ApiResponse<string>> {
    return ApiClient.put<string>(`/admin/teams/${id}`, data);
  }

  static async deleteTeam(id: number): Promise<ApiResponse<string>> {
    return ApiClient.delete<string>(`/admin/teams/${id}`);
  }

  // ── Tracks ──
  static async getTracks(): Promise<ApiResponse<AdminTrackItem[]>> {
    return ApiClient.get<AdminTrackItem[]>('/admin/tracks');
  }

  static async addTrack(data: object): Promise<ApiResponse<string>> {
    return ApiClient.post<string>('/admin/tracks', data);
  }

  static async deleteTrack(id: number): Promise<ApiResponse<string>> {
    return ApiClient.delete<string>(`/admin/tracks/${id}`);
  }

  // ── Races ──
  static async getRaces(season?: number): Promise<ApiResponse<AdminRaceItem[]>> {
    const qs = season ? `?season=${season}` : '';
    return ApiClient.get<AdminRaceItem[]>(`/admin/races${qs}`);
  }

  static async addRace(data: object): Promise<ApiResponse<string>> {
    return ApiClient.post<string>('/admin/races', data);
  }

  static async editRace(id: number, data: object): Promise<ApiResponse<string>> {
    return ApiClient.put<string>(`/admin/races/${id}`, data);
  }

  // ── Results ──
  static async getResults(gpId: number): Promise<ApiResponse<RaceDetailData>> {
    return ApiClient.get<RaceDetailData>(`/admin/races/${gpId}/results`);
  }

  static async addResult(gpId: number, data: object): Promise<ApiResponse<string>> {
    return ApiClient.post<string>(`/admin/races/${gpId}/results`, data);
  }

  static async editResult(id: number, data: object): Promise<ApiResponse<string>> {
    return ApiClient.put<string>(`/admin/results/${id}`, data);
  }

  static async deleteResult(id: number): Promise<ApiResponse<string>> {
    return ApiClient.delete<string>(`/admin/results/${id}`);
  }
}

/** Admin 用户列表项 */
export interface AdminUserItem {
  userId: number;
  userName: string;
  userRole: string;
}

import { ApiClient } from './ApiClient';
import { ApiResponse } from '../model/ApiResponse';
import { Team, TeamStanding } from '../model/TeamModel';
import { DriverVO } from '../model/DriverModel';
import { RaceInfo, RaceResult } from '../model/RaceModel';
import { DriverStanding } from '../model/StandingsModel';
import { StandingsPageData, RacesListData, TeamDetailData, DriverDetailData, TeamsListData, RaceDetailData } from '../model/ResponseData';

/**
 * PublicApi — 公开浏览模块胶水层
 * ──────────────────────────────
 * 依赖: ApiClient (@ohos.net.http)
 * 职责: URL 参数拼接 + GET 请求 → ApiClient.request()
 */
export class PublicApi {
  // ── Teams ──
  static async getTeams(season: number = 2024, leader?: string): Promise<ApiResponse<TeamsListData>> {
    let path = `/public/teams?season=${season}`;
    if (leader) path += `&leader=${encodeURIComponent(leader)}`;
    return ApiClient.get<TeamsListData>(path);
  }

  static async getTeamById(id: number): Promise<ApiResponse<TeamDetailData>> {
    return ApiClient.get<TeamDetailData>(`/public/teams/${id}`);
  }

  // ── Drivers ──
  static async getDrivers(nation?: string, champion?: string): Promise<ApiResponse<DriverVO[]>> {
    let path = `/public/drivers?champion=${champion || '0'}`;
    if (nation) path += `&nation=${encodeURIComponent(nation)}`;
    return ApiClient.get<DriverVO[]>(path);
  }

  static async getDriverById(id: number, season?: number): Promise<ApiResponse<DriverDetailData>> {
    let path = `/public/drivers/${id}`;
    if (season) path += `?season=${season}`;
    return ApiClient.get<DriverDetailData>(path);
  }

  // ── Races ──
  static async getRaces(season?: string, city?: string): Promise<ApiResponse<RacesListData>> {
    let path = '/public/races';
    const params: string[] = [];
    if (season) params.push(`season=${encodeURIComponent(season)}`);
    if (city) params.push(`city=${encodeURIComponent(city)}`);
    if (params.length > 0) path += '?' + params.join('&');
    return ApiClient.get<RacesListData>(path);
  }

  static async getRaceById(id: number): Promise<ApiResponse<RaceDetailData>> {
    return ApiClient.get<RaceDetailData>(`/public/races/${id}`);
  }
  // ── Standings ──
  static async getStandings(season: number = 2024): Promise<ApiResponse<StandingsPageData>> {
    return ApiClient.get<StandingsPageData>(`/public/standings?season=${season}`);
  }
}

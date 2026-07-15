
import { PublicApi } from '../api/PublicApi';
import { DriverStanding } from '../model/StandingsModel';
import { TeamStanding } from '../model/TeamModel';
import { RaceInfo } from '../model/RaceModel';
import { StandingsPageData } from '../model/ResponseData';

/**
 * DashboardViewModel — 首页仪表板编排层
 * ──────────────────────────────────────
 * 依赖: PublicApi (→ ApiClient → @ohos.net.http)
 * 职责: 并行加载积分榜 + 赛事数据，返回组合结果
 */
export class DashboardViewModel {
  /** 加载仪表板数据：车手积分榜 + 车队积分榜 + 最近赛事 */
  static async loadDashboard(season: number = 2024): Promise<DashboardData | null> {
    const res = await PublicApi.getStandings(season);

    if (res.code === 200 && res.data) {
      const data: StandingsPageData = res.data;
      return {
        driverStandings: data.driverStandings || [],
        teamStandings: data.teamStandings || [],
        season: data.season || season
      };
    }
    return null;
  }
}

export interface DashboardData {
  driverStandings: DriverStanding[];
  teamStandings: TeamStanding[];
  season: number;
}

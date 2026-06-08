/**
 * 页面级 API 响应数据类型
 * ArkTS 禁止 object literal 作为类型声明 (arkts-no-obj-literals-as-types)
 * 所有接口必须定义为命名类型
 */
import { RaceInfo, RaceResult } from './RaceModel';
import { Team, TeamStanding } from './TeamModel';
import { DriverVO } from './DriverModel';
import { DriverStanding } from './StandingsModel';

/** GET /api/public/races/{id} → { race, results } */
export interface RaceDetailData {
  race: RaceInfo;
  results: RaceResult[];
}

/** GET /api/public/races → { races, season, city, cities, racesCount } */
export interface RacesListData {
  races: RaceInfo[];
  season: string;
  cities: string[];
  racesCount: number;
}

/** GET /api/public/teams/{id} → { team, drivers } */
export interface TeamDetailData {
  team: Team;
  drivers: DriverVO[];
}

/** GET /api/public/drivers/{id} → { driver, results } */
export interface DriverDetailData {
  driver: DriverVO;
  results: DriverResultItem[];
}

/** 车手参赛成绩项 */
export interface DriverResultItem {
  resultId: number;
  resultRank: number;
  resultPoints: number;
  fastestLap: string;
  finishTime: string;
  penaltyInfo: string;
  gpName: string;
  gpDate: string;
}

/** GET /api/public/standings → { driverStandings, teamStandings, season } */
export interface StandingsPageData {
  driverStandings: DriverStanding[];
  teamStandings: TeamStanding[];
  season: number;
}

/** GET /api/public/teams?season= → { teams, teamDrivers, teamPoints, season } */
export interface TeamsListData {
  teams: Team[];
}

/** 管理面板 — 车队列表项 */
export interface AdminTeamItem {
  teamId: number;
  teamName: string;
  teamAddress: string;
  teamLeader: string;
}

/** 管理面板 — 赛道列表项 */
export interface AdminTrackItem {
  trackId: number;
  trackName: string;
  trackCity: string;
  trackLength: number;
}

/** 管理面板 — 赛事列表项 */
export interface AdminRaceItem {
  gpId: number;
  gpName: string;
  gpDate: string;
  gpSeason: number;
  gpLaps: number;
  trackId: number;
  trackName: string;
  trackCity: string;
}

/** GET /api/steward/dashboard 响应 */
export interface StewardDashboardData {
  teamName: string;
  teamLeader: string;
  drivers: DriverVO[];
  driversCount: number;
}

/**
 * Grand Prix (race) info — 大奖赛
 * 来源: GrandPrix.java + JOIN track (backend)
 */
export interface RaceInfo {
  gpId: number;
  gpName: string;
  gpDate: string;           // ISO date string
  gpSeason: number;
  gpLaps: number;
  trackId: number;
  trackName: string;
  trackCity: string;
  auditUserId: number;
  auditorName?: string;
}

/**
 * Race result — 比赛成绩
 * 来源: Result.java + JOIN driver + team (backend)
 */
export interface RaceResult {
  resultId: number;
  resultRank: number;
  resultPoints: number;
  fastestLap: string;
  finishTime: string;
  penaltyInfo: string;
  driverId: number;
  driverName: string;
  driverNum: number;
  teamName: string;
  gpId: number;
}

/**
 * Track — 赛道信息
 */
export interface Track {
  trackId: number;
  trackName: string;
  trackCity: string;
  trackLength: number;
}

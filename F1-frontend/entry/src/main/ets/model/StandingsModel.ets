/**
 * Driver Standings — 车手积分榜
 * 来源: driver_standings_view (MySQL view)
 */
export interface DriverStanding {
  driverId: number;
  driverName: string;
  driverNum: number;
  driverNation: string;
  driverAge: number;
  teamName: string;
  totalPoints: number;
  racesCount: number;
  wins: number;
}

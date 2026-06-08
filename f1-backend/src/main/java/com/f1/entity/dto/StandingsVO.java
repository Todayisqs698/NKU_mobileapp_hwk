package com.f1.entity.dto;

/**
 * Standings View Object — for driver standings and team standings
 */
public class StandingsVO {
    private Integer driverId;
    private String driverName;
    private Integer driverNum;
    private String driverNation;
    private Integer driverAge;
    private String teamName;
    private Long totalPoints;
    private Integer racesCount;
    private Integer wins;
    private Integer teamId;

    public Integer getDriverId() { return driverId; }
    public void setDriverId(Integer driverId) { this.driverId = driverId; }
    public String getDriverName() { return driverName; }
    public void setDriverName(String driverName) { this.driverName = driverName; }
    public Integer getDriverNum() { return driverNum; }
    public void setDriverNum(Integer driverNum) { this.driverNum = driverNum; }
    public String getDriverNation() { return driverNation; }
    public void setDriverNation(String driverNation) { this.driverNation = driverNation; }
    public Integer getDriverAge() { return driverAge; }
    public void setDriverAge(Integer driverAge) { this.driverAge = driverAge; }
    public String getTeamName() { return teamName; }
    public void setTeamName(String teamName) { this.teamName = teamName; }
    public Long getTotalPoints() { return totalPoints; }
    public void setTotalPoints(Long totalPoints) { this.totalPoints = totalPoints; }
    public Integer getRacesCount() { return racesCount; }
    public void setRacesCount(Integer racesCount) { this.racesCount = racesCount; }
    public Integer getWins() { return wins; }
    public void setWins(Integer wins) { this.wins = wins; }
    public Integer getTeamId() { return teamId; }
    public void setTeamId(Integer teamId) { this.teamId = teamId; }
}

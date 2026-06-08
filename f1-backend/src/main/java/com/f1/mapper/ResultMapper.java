package com.f1.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.f1.entity.Result;
import com.f1.entity.dto.StandingsVO;
import org.apache.ibatis.annotations.*;

import java.util.List;
import java.util.Map;

public interface ResultMapper extends BaseMapper<Result> {

    /** Get results for a specific Grand Prix with driver and team info */
    @Select("SELECT r.result_id AS resultId, r.result_rank AS resultRank, " +
            "r.result_points AS resultPoints, r.fastest_lap AS fastestLap, " +
            "r.finish_time AS finishTime, r.penalty_info AS penaltyInfo, " +
            "r.driver_id AS driverId, r.gp_id AS gpId, " +
            "d.driver_name AS driverName, d.driver_num AS driverNum, t.team_name AS teamName " +
            "FROM result r " +
            "JOIN driver d ON r.driver_id = d.driver_id " +
            "JOIN team t ON d.team_id = t.team_id " +
            "WHERE r.gp_id = #{gpId} " +
            "ORDER BY r.result_rank")
    List<Map<String, Object>> getResultsByRace(@Param("gpId") Integer gpId);

    /**
     * Get all results for a specific driver, optionally filtered by season.
     * Used for driver detail page.
     */
    @Select("<script>" +
            "SELECT r.result_id AS resultId, r.result_rank AS resultRank, " +
            "r.result_points AS resultPoints, r.fastest_lap AS fastestLap, " +
            "r.finish_time AS finishTime, r.penalty_info AS penaltyInfo, " +
            "r.driver_id AS driverId, r.gp_id AS gpId, " +
            "g.gp_name AS gpName, g.gp_date AS gpDate, g.gp_season AS gpSeason " +
            "FROM result r " +
            "JOIN grandprix g ON r.gp_id = g.gp_id " +
            "WHERE r.driver_id = #{driverId} " +
            "<if test='season != null'>AND g.gp_season = #{season}</if> " +
            "ORDER BY g.gp_date" +
            "</script>")
    List<Map<String, Object>> getDriverResults(@Param("driverId") Integer driverId,
                                               @Param("season") Integer season);

    @Insert("INSERT INTO result (result_rank, result_points, fastest_lap, finish_time, " +
            "penalty_info, driver_id, gp_id) VALUES (#{resultRank}, #{resultPoints}, " +
            "#{fastestLap}, #{finishTime}, #{penaltyInfo}, #{driverId}, #{gpId})")
    @Options(useGeneratedKeys = true, keyProperty = "resultId")
    int insertResult(Result result);

    @Update("UPDATE result SET result_rank=#{resultRank}, result_points=#{resultPoints}, " +
            "fastest_lap=#{fastestLap}, finish_time=#{finishTime}, penalty_info=#{penaltyInfo} " +
            "WHERE result_id=#{resultId}")
    int updateResult(Result result);

    @Delete("DELETE FROM result WHERE result_id=#{resultId}")
    int deleteResult(@Param("resultId") Integer resultId);

    /**
     * Driver standings for a season, ordered by points.
     * Replicates Flask get_driver_standings()
     */
    @Select("SELECT d.driver_name AS driverName, d.driver_num AS driverNum, " +
            "t.team_name AS teamName, " +
            "SUM(r.result_points) AS totalPoints, " +
            "COUNT(CASE WHEN r.result_rank = 1 THEN 1 END) AS wins " +
            "FROM driver d " +
            "JOIN team t ON d.team_id = t.team_id " +
            "JOIN result r ON d.driver_id = r.driver_id " +
            "JOIN grandprix g ON r.gp_id = g.gp_id " +
            "WHERE g.gp_season = #{season} " +
            "GROUP BY d.driver_id, d.driver_name, d.driver_num, t.team_name " +
            "ORDER BY total_points DESC, wins DESC")
    List<Map<String, Object>> getDriverStandings(@Param("season") Integer season);

    /**
     * Query driver_standings_view, filtered by season.
     * gp_season IS NULL rows retained for drivers with 0 races.
     */
    @Select("<script>" +
            "SELECT * FROM driver_standings_view " +
            "<where>" +
            "  <if test='season != null'>gp_season = #{season} OR gp_season IS NULL</if>" +
            "</where> " +
            "ORDER BY total_points DESC, wins DESC" +
            "</script>")
    List<StandingsVO> queryDriverStandingsView(@Param("season") Integer season);

    /** Call stored procedure: update_race_result */
    @Update("CALL update_race_result(#{resultId}, #{newRank}, #{newPoints}, " +
            "#{fastestLap}, #{finishTime}, #{penalty}, @p_status)")
    void callUpdateRaceResult(@Param("resultId") Integer resultId,
                              @Param("newRank") Integer newRank,
                              @Param("newPoints") Integer newPoints,
                              @Param("fastestLap") String fastestLap,
                              @Param("finishTime") String finishTime,
                              @Param("penalty") String penalty);

    @Select("SELECT @p_status AS status")
    String getProcStatus();

    /** Call stored procedure: recalculate_season_points */
    @Select("CALL recalculate_season_points(#{season})")
    List<Map<String, Object>> callRecalculatePoints(@Param("season") Integer season);

    /**
     * Transactional delete — cascade delete results + subclass records by team_id.
     * Used in delete_team_with_drivers.
     */
    @Delete("DELETE r FROM result r " +
            "JOIN driver d ON r.driver_id = d.driver_id " +
            "WHERE d.team_id = #{teamId}")
    int deleteResultsByTeamId(@Param("teamId") Integer teamId);

    @Delete("DELETE f FROM fulltime_driver f " +
            "JOIN driver d ON f.driver_id = d.driver_id " +
            "WHERE d.team_id = #{teamId}")
    int deleteFulltimeByTeamId(@Param("teamId") Integer teamId);

    @Delete("DELETE r2 FROM reserve_driver r2 " +
            "JOIN driver d ON r2.driver_id = d.driver_id " +
            "WHERE d.team_id = #{teamId}")
    int deleteReserveByTeamId(@Param("teamId") Integer teamId);

    @Delete("DELETE FROM driver WHERE team_id = #{teamId}")
    int deleteDriversByTeamId(@Param("teamId") Integer teamId);

    @Delete("DELETE FROM team WHERE team_id = #{teamId}")
    int deleteTeamById(@Param("teamId") Integer teamId);
}

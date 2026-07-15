package com.f1.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.f1.entity.GrandPrix;
import org.apache.ibatis.annotations.*;

import java.util.List;
import java.util.Map;

public interface GrandPrixMapper extends BaseMapper<GrandPrix> {

    /**
     * Multi-table join: grandprix + track, with optional season and city filters
     */
    @Select("<script>" +
            "SELECT g.gp_id AS gpId, g.gp_name AS gpName, g.gp_date AS gpDate, " +
            "g.gp_season AS gpSeason, g.gp_laps AS gpLaps, " +
            "g.track_id AS trackId, g.audit_user_id AS auditUserId, " +
            "t.track_name AS trackName, t.track_city AS trackCity " +
            "FROM grandprix g " +
            "JOIN track t ON g.track_id = t.track_id " +
            "<where>" +
            "  <if test='season != null'>AND g.gp_season = #{season}</if>" +
            "  <if test='city != null and city != \"\"'>AND t.track_city LIKE CONCAT('%', #{city}, '%')</if>" +
            "</where> " +
            "ORDER BY g.gp_date" +
            "</script>")
    List<Map<String, Object>> getAllRaces(@Param("season") Integer season, @Param("city") String city);

    @Select("SELECT g.gp_id AS gpId, g.gp_name AS gpName, g.gp_date AS gpDate, " +
            "g.gp_season AS gpSeason, g.gp_laps AS gpLaps, " +
            "g.track_id AS trackId, g.audit_user_id AS auditUserId, " +
            "t.track_name AS trackName, t.track_city AS trackCity, t.track_length AS trackLength, " +
            "u.user_name AS auditorName " +
            "FROM grandprix g " +
            "JOIN track t ON g.track_id = t.track_id " +
            "JOIN user u ON g.audit_user_id = u.user_id " +
            "WHERE g.gp_id = #{gpId}")
    Map<String, Object> getRaceById(@Param("gpId") Integer gpId);

    @Insert("INSERT INTO grandprix (gp_name, gp_date, gp_season, gp_laps, track_id, audit_user_id) " +
            "VALUES (#{gpName}, #{gpDate}, #{gpSeason}, #{gpLaps}, #{trackId}, #{auditUserId})")
    @Options(useGeneratedKeys = true, keyProperty = "gpId")
    int insertRace(GrandPrix grandPrix);

    @Update("UPDATE grandprix SET gp_name=#{gpName}, gp_date=#{gpDate}, gp_season=#{gpSeason}, " +
            "gp_laps=#{gpLaps}, track_id=#{trackId} WHERE gp_id=#{gpId}")
    int updateRace(GrandPrix grandPrix);
}

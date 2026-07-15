package com.f1.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.f1.entity.Team;
import com.f1.entity.dto.StandingsVO;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.util.List;

public interface TeamMapper extends BaseMapper<Team> {

    @Select("SELECT * FROM team ORDER BY team_name")
    List<Team> getAllTeams();

    @Select("SELECT * FROM team WHERE team_id = #{teamId}")
    Team getTeamById(@Param("teamId") Integer teamId);

    /**
     * Aggregate query: total points per team for a given season.
     * LEFT JOIN ensures all teams appear (even those with 0 points).
     */
    @Select("SELECT t.team_id, t.team_name, " +
            "COALESCE(SUM(s.pts), 0) AS totalPoints " +
            "FROM team t " +
            "LEFT JOIN driver d ON t.team_id = d.team_id " +
            "LEFT JOIN ( " +
            "  SELECT r.driver_id, r.result_points AS pts " +
            "  FROM result r " +
            "  JOIN grandprix g ON r.gp_id = g.gp_id " +
            "  WHERE g.gp_season = #{season} " +
            ") s ON d.driver_id = s.driver_id " +
            "GROUP BY t.team_id, t.team_name " +
            "ORDER BY totalPoints DESC")
    List<StandingsVO> getTeamStandings(@Param("season") Integer season);
}

package com.f1.service;

import com.f1.entity.Team;
import com.f1.entity.User;
import com.f1.entity.dto.StandingsVO;
import com.f1.mapper.ResultMapper;
import com.f1.mapper.TeamMapper;
import com.f1.mapper.UserMapper;
import com.f1.utils.Md5Util;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
public class TeamService {

    @Autowired
    private TeamMapper teamMapper;
    @Autowired
    private UserMapper userMapper;
    @Autowired
    private ResultMapper resultMapper;

    public List<Team> getAllTeams() {
        return teamMapper.getAllTeams();
    }

    public Team getTeamById(Integer teamId) {
        return teamMapper.getTeamById(teamId);
    }

    /**
     * Create a team and optionally a linked steward account.
     * Transactional: both succeed or both roll back.
     * Replicates Flask create_team().
     */
    @Transactional(rollbackFor = Exception.class)
    public int createTeam(String name, String address, String leader,
                          String stewardUser, String stewardPass) {
        Team team = new Team();
        team.setTeamName(name);
        team.setTeamAddress(address);
        team.setTeamLeader(leader);
        teamMapper.insert(team);
        int teamId = team.getTeamId();

        if (stewardUser != null && !stewardUser.isEmpty() &&
                stewardPass != null && !stewardPass.isEmpty()) {
            User user = new User();
            user.setUserName(stewardUser);
            user.setPassword(Md5Util.md5(stewardPass));
            user.setUserRole("Steward");
            user.setTeamId(teamId);
            userMapper.insert(user);
        }
        return teamId;
    }

    public void updateTeam(Integer teamId, String name, String address, String leader) {
        Team team = new Team();
        team.setTeamId(teamId);
        team.setTeamName(name);
        team.setTeamAddress(address);
        team.setTeamLeader(leader);
        teamMapper.updateById(team);
    }

    /**
     * Aggregate query: team standings for a season.
     * Replicates Flask get_team_standings().
     */
    public List<StandingsVO> getTeamStandings(Integer season) {
        return teamMapper.getTeamStandings(season);
    }

    /**
     * Transactional delete: team + all drivers + results + subclass records.
     * Any step fails → automatic rollback.
     * Replicates Flask delete_team_with_drivers().
     */
    @Transactional(rollbackFor = Exception.class)
    public void deleteTeamWithDrivers(Integer teamId) {
        // 1. Delete results for all drivers in this team
        resultMapper.deleteResultsByTeamId(teamId);
        // 2. Delete fulltime_driver subclass records
        resultMapper.deleteFulltimeByTeamId(teamId);
        // 3. Delete reserve_driver subclass records
        resultMapper.deleteReserveByTeamId(teamId);
        // 4. Delete all drivers in this team
        resultMapper.deleteDriversByTeamId(teamId);
        // 5. Delete the team itself
        resultMapper.deleteTeamById(teamId);
    }
}

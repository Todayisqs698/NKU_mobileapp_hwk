package com.f1.service;

import com.f1.entity.Result;
import com.f1.entity.dto.StandingsVO;
import com.f1.mapper.ResultMapper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalTime;
import java.util.List;
import java.util.Map;

@Service
public class ResultService {

    @Autowired
    private ResultMapper resultMapper;

    /** Get results for a specific race with driver + team info. Replicates Flask get_results_by_race(). */
    public List<Map<String, Object>> getResultsByRace(Integer gpId) {
        return resultMapper.getResultsByRace(gpId);
    }

    /** Get all results for a specific driver. Replicates Flask get_driver_results(). */
    public List<Map<String, Object>> getDriverResults(Integer driverId, Integer season) {
        return resultMapper.getDriverResults(driverId, season);
    }

    public int createResult(Integer rank, Integer points, String fastestLap,
                            String finishTime, String penalty, Integer driverId, Integer gpId) {
        Result r = new Result();
        r.setResultRank(rank);
        r.setResultPoints(points);
        if (fastestLap != null && !fastestLap.isEmpty()) {
            r.setFastestLap(LocalTime.parse(fastestLap));
        }
        if (finishTime != null && !finishTime.isEmpty()) {
            r.setFinishTime(LocalTime.parse(finishTime));
        }
        r.setPenaltyInfo(penalty);
        r.setDriverId(driverId);
        r.setGpId(gpId);
        resultMapper.insertResult(r);
        return r.getResultId();
    }

    public void updateResult(Integer resultId, Integer rank, Integer points,
                             String fastestLap, String finishTime, String penalty) {
        Result r = new Result();
        r.setResultId(resultId);
        r.setResultRank(rank);
        r.setResultPoints(points);
        if (fastestLap != null && !fastestLap.isEmpty()) {
            r.setFastestLap(LocalTime.parse(fastestLap));
        }
        if (finishTime != null && !finishTime.isEmpty()) {
            r.setFinishTime(LocalTime.parse(finishTime));
        }
        r.setPenaltyInfo(penalty);
        resultMapper.updateResult(r);
    }

    public void deleteResult(Integer resultId) {
        resultMapper.deleteResult(resultId);
    }

    /** Driver standings for a season. Replicates Flask get_driver_standings(). */
    public List<Map<String, Object>> getDriverStandings(Integer season) {
        return resultMapper.getDriverStandings(season);
    }

    /** Query driver_standings_view. Replicates Flask query_driver_standings_view(). */
    public List<StandingsVO> queryDriverStandingsView(Integer season) {
        return resultMapper.queryDriverStandingsView(season);
    }

    /**
     * Call stored procedure update_race_result with transaction.
     * Replicates Flask call_update_race_result().
     */
    @Transactional(rollbackFor = Exception.class)
    public String callUpdateRaceResult(Integer resultId, Integer newRank, Integer newPoints,
                                       String fastestLap, String finishTime, String penalty) {
        resultMapper.callUpdateRaceResult(resultId, newRank, newPoints,
                fastestLap, finishTime, penalty);
        return resultMapper.getProcStatus();
    }

    /** Call stored procedure recalculate_season_points. Replicates Flask call_recalculate_points(). */
    public List<Map<String, Object>> callRecalculatePoints(Integer season) {
        return resultMapper.callRecalculatePoints(season);
    }
}

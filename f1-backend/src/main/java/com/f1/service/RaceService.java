package com.f1.service;

import com.f1.entity.GrandPrix;
import com.f1.mapper.GrandPrixMapper;
import com.f1.mapper.TrackMapper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.util.List;
import java.util.Map;

@Service
public class RaceService {

    @Autowired
    private GrandPrixMapper grandPrixMapper;
    @Autowired
    private TrackMapper trackMapper;

    /**
     * Multi-table join: grandprix + track, with optional filters.
     * Replicates Flask get_all_races().
     */
    public List<Map<String, Object>> getAllRaces(Integer season, String city) {
        return grandPrixMapper.getAllRaces(season, city);
    }

    public Map<String, Object> getRaceById(Integer gpId) {
        return grandPrixMapper.getRaceById(gpId);
    }

    public int createRace(String name, LocalDate date, Integer season,
                          Integer laps, Integer trackId, Integer auditUserId) {
        GrandPrix gp = new GrandPrix();
        gp.setGpName(name);
        gp.setGpDate(date);
        gp.setGpSeason(season);
        gp.setGpLaps(laps);
        gp.setTrackId(trackId);
        gp.setAuditUserId(auditUserId);
        grandPrixMapper.insertRace(gp);
        return gp.getGpId();
    }

    public void updateRace(Integer gpId, String name, LocalDate date,
                           Integer season, Integer laps, Integer trackId) {
        GrandPrix gp = new GrandPrix();
        gp.setGpId(gpId);
        gp.setGpName(name);
        gp.setGpDate(date);
        gp.setGpSeason(season);
        gp.setGpLaps(laps);
        gp.setTrackId(trackId);
        grandPrixMapper.updateRace(gp);
    }

    // --- Track operations ---

    public List<com.f1.entity.Track> getAllTracks() {
        return trackMapper.getAllTracks();
    }

    public List<String> getTrackCities() {
        return trackMapper.getTrackCities();
    }

    public int createTrack(String name, String city, java.math.BigDecimal length) {
        com.f1.entity.Track track = new com.f1.entity.Track();
        track.setTrackName(name);
        track.setTrackCity(city);
        track.setTrackLength(length);
        trackMapper.insert(track);
        return track.getTrackId();
    }

    /**
     * Delete track only if no Grand Prix references it.
     * Replicates Flask delete_track() with FK check.
     */
    public void deleteTrack(Integer trackId) {
        int refs = trackMapper.countRaceRefs(trackId);
        if (refs > 0) {
            throw new RuntimeException("该赛道已关联 " + refs + " 场大奖赛，无法删除，请先删除相关赛事");
        }
        trackMapper.deleteTrack(trackId);
    }
}

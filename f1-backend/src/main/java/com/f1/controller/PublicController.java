package com.f1.controller;

import com.f1.entity.dto.DriverVO;
import com.f1.entity.dto.StandingsVO;
import com.f1.service.*;
import com.f1.utils.Result;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.*;
import java.util.stream.Collectors;

/**
 * Public controller — /api/public/*
 * Replicates all Flask routes/public.py functionality.
 * Requires login (JWT token), accessible by all roles.
 */
@RestController
@RequestMapping("/api/public")
public class PublicController {

    @Autowired
    private TeamService teamService;
    @Autowired
    private DriverService driverService;
    @Autowired
    private RaceService raceService;
    @Autowired
    private ResultService resultService;

    // ================================================================
    // Teams
    // ================================================================
    @GetMapping("/teams")
    public Result<?> listTeams(@RequestParam(defaultValue = "2024") Integer season,
                                @RequestParam(required = false) String leader) {
        var teams = teamService.getAllTeams();
        var teamPoints = teamService.getTeamStandings(season).stream()
                .collect(Collectors.toMap(StandingsVO::getTeamName, StandingsVO::getTotalPoints));

        var allDrivers = driverService.getAllDrivers();
        Map<Integer, List<DriverVO>> teamDrivers = new HashMap<>();
        for (DriverVO d : allDrivers) {
            teamDrivers.computeIfAbsent(d.getTeamId(), k -> new ArrayList<>()).add(d);
        }

        // Filter by leader name
        if (leader != null && !leader.isEmpty()) {
            teams = teams.stream()
                    .filter(t -> t.getTeamLeader().toLowerCase().contains(leader.toLowerCase()))
                    .collect(Collectors.toList());
        }

        Map<String, Object> result = new LinkedHashMap<>();
        result.put("teams", teams);
        result.put("teamDrivers", teamDrivers);
        result.put("teamPoints", teamPoints);
        result.put("season", season);
        return Result.ok(result);
    }

    @GetMapping("/teams/{id}")
    public Result<?> teamDetail(@PathVariable Integer id) {
        var team = teamService.getTeamById(id);
        var drivers = driverService.getAllDrivers().stream()
                .filter(d -> d.getTeamId().equals(id))
                .collect(Collectors.toList());
        Map<String, Object> result = new LinkedHashMap<>();
        result.put("team", team);
        result.put("drivers", drivers);
        return Result.ok(result);
    }

    // ================================================================
    // Drivers
    // ================================================================
    @GetMapping("/drivers")
    public Result<?> listDrivers(@RequestParam(required = false) String nation,
                                  @RequestParam(defaultValue = "0") String champion) {
        var allDrivers = driverService.getAllDrivers();
        Set<Integer> championIds = driverService.getChampionDriverIds();
        Set<Integer> matchedIds;

        // Single-table filter by nation
        if (nation != null && !nation.isEmpty()) {
            matchedIds = allDrivers.stream()
                    .filter(d -> d.getDriverNation().equalsIgnoreCase(nation))
                    .map(DriverVO::getDriverId)
                    .collect(Collectors.toSet());
        } else {
            matchedIds = allDrivers.stream()
                    .map(DriverVO::getDriverId)
                    .collect(Collectors.toSet());
        }

        // EXISTS filter (champion only)
        if ("1".equals(champion)) {
            matchedIds.retainAll(championIds);
        }

        var displayDrivers = allDrivers.stream()
                .filter(d -> matchedIds.contains(d.getDriverId()))
                .collect(Collectors.toList());

        var nations = allDrivers.stream()
                .map(DriverVO::getDriverNation)
                .distinct()
                .sorted()
                .collect(Collectors.toList());

        Map<String, Object> result = new LinkedHashMap<>();
        result.put("drivers", displayDrivers);
        result.put("championIds", championIds);
        result.put("nations", nations);
        result.put("nation", nation);
        result.put("championOnly", champion);
        return Result.ok(result);
    }

    @GetMapping("/drivers/{id}")
    public Result<?> driverDetail(@PathVariable Integer id,
                                   @RequestParam(required = false) Integer season) {
        var driver = driverService.getDriverById(id);
        var results = resultService.getDriverResults(id, season);
        Map<String, Object> result = new LinkedHashMap<>();
        result.put("driver", driver);
        result.put("results", results);
        return Result.ok(result);
    }

    // ================================================================
    // Races (JOIN grandprix + track)
    // ================================================================
    @GetMapping("/races")
    public Result<?> listRaces(@RequestParam(required = false) String season,
                                @RequestParam(required = false) String city) {
        Integer seasonInt = (season != null && !season.isEmpty()) ? Integer.parseInt(season) : null;
        var races = raceService.getAllRaces(seasonInt, city);
        var cities = raceService.getTrackCities();

        Map<String, Object> result = new LinkedHashMap<>();
        result.put("races", races);
        result.put("season", season);
        result.put("city", city);
        result.put("cities", cities);
        result.put("racesCount", races.size());
        return Result.ok(result);
    }

    @GetMapping("/races/{id}")
    public Result<?> raceDetail(@PathVariable Integer id) {
        var race = raceService.getRaceById(id);
        var results = resultService.getResultsByRace(id);
        Map<String, Object> result = new LinkedHashMap<>();
        result.put("race", race);
        result.put("results", results);
        return Result.ok(result);
    }

    // ================================================================
    // Standings (views + aggregate queries)
    // ================================================================
    @GetMapping("/standings")
    public Result<?> standings(@RequestParam(defaultValue = "2024") Integer season) {
        var driverStandings = resultService.queryDriverStandingsView(season);
        var teamStandings = teamService.getTeamStandings(season);

        Map<String, Object> result = new LinkedHashMap<>();
        result.put("driverStandings", driverStandings);
        result.put("teamStandings", teamStandings);
        result.put("season", season);
        return Result.ok(result);
    }

    @GetMapping("/standings/drivers")
    public Result<?> driverStandings(@RequestParam(defaultValue = "2024") Integer season) {
        return Result.ok(resultService.queryDriverStandingsView(season));
    }

    @GetMapping("/standings/teams")
    public Result<?> teamStandings(@RequestParam(defaultValue = "2024") Integer season) {
        return Result.ok(teamService.getTeamStandings(season));
    }
}

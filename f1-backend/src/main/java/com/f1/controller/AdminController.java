package com.f1.controller;

import com.f1.service.*;
import com.f1.utils.Result;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.Map;

/**
 * Admin controller — /api/admin/*
 * Replicates all Flask routes/admin.py functionality.
 * Role: Admin only.
 */
@RestController
@RequestMapping("/api/admin")
public class AdminController {

    @Autowired
    private UserService userService;
    @Autowired
    private TeamService teamService;
    @Autowired
    private DriverService driverService;
    @Autowired
    private RaceService raceService;
    @Autowired
    private ResultService resultService;

    // ================================================================
    // Helper: check Admin role
    // ================================================================
    private boolean isAdmin(HttpServletRequest request) {
        return "Admin".equals(request.getAttribute("userRole"));
    }

    private Result<?> requireAdmin(HttpServletRequest request) {
        if (!isAdmin(request)) {
            return Result.forbidden();
        }
        return null;
    }

    // ================================================================
    // User Management
    // ================================================================
    @GetMapping("/users")
    public Result<?> listUsers(HttpServletRequest request) {
        Result<?> denied = requireAdmin(request);
        if (denied != null) return denied;
        return Result.ok(userService.getAllUsers());
    }

    @DeleteMapping("/users/{id}")
    public Result<?> deleteUser(@PathVariable Integer id, HttpServletRequest request) {
        Result<?> denied = requireAdmin(request);
        if (denied != null) return denied;
        userService.deleteUser(id);
        return Result.ok("用户已删除");
    }

    // ================================================================
    // Team CRUD
    // ================================================================
    @GetMapping("/teams")
    public Result<?> listTeams(HttpServletRequest request) {
        Result<?> denied = requireAdmin(request);
        if (denied != null) return denied;
        return Result.ok(teamService.getAllTeams());
    }

    @PostMapping("/teams")
    public Result<?> addTeam(@RequestBody Map<String, String> body, HttpServletRequest request) {
        Result<?> denied = requireAdmin(request);
        if (denied != null) return denied;
        try {
            String stewardUser = body.getOrDefault("stewardUser", "").trim();
            String stewardPass = body.getOrDefault("stewardPass", "").trim();
            int teamId = teamService.createTeam(
                    body.get("name"),
                    body.get("address"),
                    body.get("leader"),
                    stewardUser.isEmpty() ? null : stewardUser,
                    stewardPass.isEmpty() ? null : stewardPass);
            if (!stewardUser.isEmpty()) {
                return Result.ok("车队添加成功，领队账号 " + stewardUser + " 已创建");
            }
            return Result.ok("车队添加成功 (未创建领队账号)");
        } catch (Exception e) {
            return Result.error("添加失败: " + e.getMessage());
        }
    }

    @PutMapping("/teams/{id}")
    public Result<?> editTeam(@PathVariable Integer id, @RequestBody Map<String, String> body,
                               HttpServletRequest request) {
        Result<?> denied = requireAdmin(request);
        if (denied != null) return denied;
        teamService.updateTeam(id,
                body.get("name"), body.get("address"), body.get("leader"));
        return Result.ok("车队修改成功");
    }

    @DeleteMapping("/teams/{id}")
    public Result<?> deleteTeam(@PathVariable Integer id, HttpServletRequest request) {
        Result<?> denied = requireAdmin(request);
        if (denied != null) return denied;
        try {
            teamService.deleteTeamWithDrivers(id);
            return Result.ok("事务删除成功: 车队及其全部车手/成绩已清除");
        } catch (Exception e) {
            return Result.error("事务删除失败, 已自动回滚: " + e.getMessage());
        }
    }

    // ================================================================
    // Track CRUD
    // ================================================================
    @GetMapping("/tracks")
    public Result<?> listTracks(HttpServletRequest request) {
        Result<?> denied = requireAdmin(request);
        if (denied != null) return denied;
        return Result.ok(raceService.getAllTracks());
    }

    @PostMapping("/tracks")
    public Result<?> addTrack(@RequestBody Map<String, String> body, HttpServletRequest request) {
        Result<?> denied = requireAdmin(request);
        if (denied != null) return denied;
        raceService.createTrack(
                body.get("name"),
                body.get("city"),
                new BigDecimal(body.get("length")));
        return Result.ok("赛道添加成功");
    }

    @DeleteMapping("/tracks/{id}")
    public Result<?> deleteTrack(@PathVariable Integer id, HttpServletRequest request) {
        Result<?> denied = requireAdmin(request);
        if (denied != null) return denied;
        try {
            raceService.deleteTrack(id);
            return Result.ok("赛道删除成功");
        } catch (Exception e) {
            return Result.error("删除失败: " + e.getMessage());
        }
    }

    // ================================================================
    // Grand Prix CRUD
    // ================================================================
    @GetMapping("/races")
    public Result<?> listRaces(@RequestParam(required = false) Integer season,
                                HttpServletRequest request) {
        Result<?> denied = requireAdmin(request);
        if (denied != null) return denied;
        return Result.ok(raceService.getAllRaces(season, null));
    }

    @PostMapping("/races")
    public Result<?> addRace(@RequestBody Map<String, String> body, HttpServletRequest request) {
        Result<?> denied = requireAdmin(request);
        if (denied != null) return denied;
        Integer auditUserId = (Integer) request.getAttribute("userId");
        raceService.createRace(
                body.get("name"),
                LocalDate.parse(body.get("date")),
                Integer.parseInt(body.get("season")),
                Integer.parseInt(body.get("laps")),
                Integer.parseInt(body.get("trackId")),
                auditUserId);
        return Result.ok("大奖赛添加成功");
    }

    @PutMapping("/races/{id}")
    public Result<?> editRace(@PathVariable Integer id, @RequestBody Map<String, String> body,
                               HttpServletRequest request) {
        Result<?> denied = requireAdmin(request);
        if (denied != null) return denied;
        raceService.updateRace(id,
                body.get("name"),
                LocalDate.parse(body.get("date")),
                Integer.parseInt(body.get("season")),
                Integer.parseInt(body.get("laps")),
                Integer.parseInt(body.get("trackId")));
        return Result.ok("大奖赛修改成功");
    }

    // ================================================================
    // Result CRUD
    // ================================================================
    @GetMapping("/races/{gpId}/results")
    public Result<?> listResults(@PathVariable Integer gpId, HttpServletRequest request) {
        Result<?> denied = requireAdmin(request);
        if (denied != null) return denied;
        return Result.ok(resultService.getResultsByRace(gpId));
    }

    @PostMapping("/races/{gpId}/results")
    public Result<?> addResult(@PathVariable Integer gpId,
                                @RequestBody Map<String, String> body,
                                HttpServletRequest request) {
        Result<?> denied = requireAdmin(request);
        if (denied != null) return denied;
        try {
            resultService.createResult(
                    Integer.parseInt(body.get("rank")),
                    Integer.parseInt(body.get("points")),
                    body.getOrDefault("fastestLap", null),
                    body.getOrDefault("finishTime", null),
                    body.getOrDefault("penalty", null),
                    Integer.parseInt(body.get("driverId")),
                    gpId);
            return Result.ok("成绩录入成功");
        } catch (Exception e) {
            return Result.error("数据库校验拒绝: " + e.getMessage());
        }
    }

    @PutMapping("/results/{id}")
    public Result<?> editResult(@PathVariable Integer id,
                                 @RequestBody Map<String, String> body,
                                 HttpServletRequest request) {
        Result<?> denied = requireAdmin(request);
        if (denied != null) return denied;
        try {
            resultService.updateResult(id,
                    Integer.parseInt(body.get("rank")),
                    Integer.parseInt(body.get("points")),
                    body.getOrDefault("fastestLap", null),
                    body.getOrDefault("finishTime", null),
                    body.getOrDefault("penalty", null));
            return Result.ok("成绩修改成功");
        } catch (Exception e) {
            return Result.error("数据库校验拒绝: " + e.getMessage());
        }
    }

    @DeleteMapping("/results/{id}")
    public Result<?> deleteResult(@PathVariable Integer id, HttpServletRequest request) {
        Result<?> denied = requireAdmin(request);
        if (denied != null) return denied;
        resultService.deleteResult(id);
        return Result.ok("成绩记录已删除");
    }

    // ================================================================
    // Stored Procedure interface
    // ================================================================
    @PostMapping("/procedure/update-result")
    public Result<?> procedureUpdateResult(@RequestBody Map<String, String> body,
                                           HttpServletRequest request) {
        Result<?> denied = requireAdmin(request);
        if (denied != null) return denied;
        try {
            String status = resultService.callUpdateRaceResult(
                    body.get("resultId") != null ? Integer.parseInt(body.get("resultId")) : null,
                    body.get("rank") != null ? Integer.parseInt(body.get("rank")) : null,
                    body.get("points") != null ? Integer.parseInt(body.get("points")) : null,
                    body.getOrDefault("fastestLap", null),
                    body.getOrDefault("finishTime", null),
                    body.getOrDefault("penalty", null));
            return Result.ok("存储过程执行: " + status);
        } catch (Exception e) {
            return Result.error("存储过程执行失败: " + e.getMessage());
        }
    }
}

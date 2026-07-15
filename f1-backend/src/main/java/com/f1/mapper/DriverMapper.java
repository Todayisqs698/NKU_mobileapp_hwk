package com.f1.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.f1.entity.Driver;
import com.f1.entity.dto.DriverVO;
import org.apache.ibatis.annotations.*;

import java.util.List;

public interface DriverMapper extends BaseMapper<Driver> {

    /**
     * Get all drivers with team name, driver type (fulltime/reserve), salary, test hours.
     * LEFT JOIN both subclass tables, use CASE WHEN to determine type.
     */
    @Select("SELECT d.*, t.team_name, " +
            "CASE WHEN f.driver_id IS NOT NULL THEN '全职' ELSE '储备' END AS driver_type, " +
            "f.driver_salary, r.test_hours " +
            "FROM driver d " +
            "JOIN team t ON d.team_id = t.team_id " +
            "LEFT JOIN fulltime_driver f ON d.driver_id = f.driver_id " +
            "LEFT JOIN reserve_driver r ON d.driver_id = r.driver_id " +
            "ORDER BY d.driver_num")
    @Results({
            @Result(property = "driverSalary", column = "driver_salary"),
            @Result(property = "testHours", column = "test_hours")
    })
    List<DriverVO> getAllDrivers();

    @Select("SELECT d.*, t.team_name, " +
            "f.driver_salary, r.test_hours " +
            "FROM driver d " +
            "JOIN team t ON d.team_id = t.team_id " +
            "LEFT JOIN fulltime_driver f ON d.driver_id = f.driver_id " +
            "LEFT JOIN reserve_driver r ON d.driver_id = r.driver_id " +
            "WHERE d.driver_id = #{driverId}")
    DriverVO getDriverById(@Param("driverId") Integer driverId);

    @Select("SELECT d.*, t.team_name, " +
            "CASE WHEN f.driver_id IS NOT NULL THEN '全职' ELSE '储备' END AS driver_type, " +
            "f.driver_salary, r.test_hours " +
            "FROM driver d " +
            "JOIN team t ON d.team_id = t.team_id " +
            "LEFT JOIN fulltime_driver f ON d.driver_id = f.driver_id " +
            "LEFT JOIN reserve_driver r ON d.driver_id = r.driver_id " +
            "WHERE d.team_id = #{teamId} " +
            "ORDER BY d.driver_num")
    List<DriverVO> getDriversByTeam(@Param("teamId") Integer teamId);

    /** Single-table query: by nation */
    @Select("SELECT driver_id, driver_name, driver_num, driver_nation " +
            "FROM driver WHERE driver_nation = #{nation} ORDER BY driver_num")
    List<Driver> getDriversByNation(@Param("nation") String nation);

    /** Nested subquery: by team leader name */
    @Select("SELECT driver_name FROM driver " +
            "WHERE team_id IN (SELECT team_id FROM team WHERE team_leader = #{leader})")
    List<String> getDriversByTeamLeader(@Param("leader") String leader);

    /** EXISTS query: drivers who have won races */
    @Select("SELECT d.driver_name, d.driver_num " +
            "FROM driver d WHERE EXISTS ( " +
            "  SELECT 1 FROM result r " +
            "  WHERE r.driver_id = d.driver_id AND r.result_rank = 1 " +
            ")")
    List<Driver> getRaceWinners();

    /** Get driver IDs that have won at least one race */
    @Select("SELECT DISTINCT driver_id FROM result WHERE result_rank = 1")
    List<Integer> getChampionDriverIds();

    /** Insert driver main table, return driver_id */
    @Insert("INSERT INTO driver (driver_name, driver_num, driver_nation, driver_age, team_id) " +
            "VALUES (#{driverName}, #{driverNum}, #{driverNation}, #{driverAge}, #{teamId})")
    @Options(useGeneratedKeys = true, keyProperty = "driverId")
    int insertDriver(Driver driver);

    @Delete("DELETE FROM driver WHERE driver_id = #{driverId}")
    int deleteDriver(@Param("driverId") Integer driverId);
}

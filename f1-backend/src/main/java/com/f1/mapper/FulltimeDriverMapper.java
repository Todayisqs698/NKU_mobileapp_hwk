package com.f1.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.f1.entity.FulltimeDriver;
import org.apache.ibatis.annotations.Delete;
import org.apache.ibatis.annotations.Insert;
import org.apache.ibatis.annotations.Param;

public interface FulltimeDriverMapper extends BaseMapper<FulltimeDriver> {

    @Insert("INSERT INTO fulltime_driver (driver_id, driver_salary) VALUES (#{driverId}, #{driverSalary})")
    int insert(@Param("driverId") Integer driverId, @Param("driverSalary") java.math.BigDecimal driverSalary);

    @Delete("DELETE FROM fulltime_driver WHERE driver_id = #{driverId}")
    int deleteByDriverId(@Param("driverId") Integer driverId);
}

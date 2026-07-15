package com.f1.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.f1.entity.User;
import org.apache.ibatis.annotations.Delete;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.util.List;

public interface UserMapper extends BaseMapper<User> {

    @Select("SELECT user_id, user_name, user_role FROM user ORDER BY user_id")
    List<User> getAllUsers();

    @Select("SELECT user_id, user_name, user_role, team_id FROM user WHERE user_name = #{userName} AND password = #{password}")
    User verifyLogin(@Param("userName") String userName, @Param("password") String password);

    @Select("SELECT user_id, user_name, user_role, team_id FROM user WHERE user_name = #{userName}")
    User findByUsername(@Param("userName") String userName);

    @Delete("DELETE FROM user WHERE user_id = #{userId}")
    int deleteUser(@Param("userId") Integer userId);
}

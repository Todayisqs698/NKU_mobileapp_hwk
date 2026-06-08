package com.f1.service;

import com.f1.entity.User;
import com.f1.entity.dto.UserInfoDTO;
import com.f1.mapper.UserMapper;
import com.f1.utils.JwtUtil;
import com.f1.utils.Md5Util;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class UserService {

    @Autowired
    private UserMapper userMapper;
    @Autowired
    private JwtUtil jwtUtil;

    public List<User> getAllUsers() {
        return userMapper.getAllUsers();
    }

    /**
     * Create user with MD5 hashed password.
     * Replicates Flask create_user().
     */
    public int createUser(String username, String password, String role, Integer teamId) {
        User user = new User();
        user.setUserName(username);
        user.setPassword(Md5Util.md5(password));
        user.setUserRole(role);
        user.setTeamId(teamId);
        userMapper.insert(user);
        return user.getUserId();
    }

    /**
     * Verify login credentials and return user info with JWT token.
     * Replicates Flask verify_login().
     */
    public UserInfoDTO login(String username, String password) {
        String hashedPassword = Md5Util.md5(password);
        User user = userMapper.verifyLogin(username, hashedPassword);
        if (user == null) {
            return null;
        }

        UserInfoDTO dto = new UserInfoDTO();
        dto.setUserId(user.getUserId());
        dto.setUserName(user.getUserName());
        dto.setUserRole(user.getUserRole());
        dto.setTeamId(user.getTeamId());
        dto.setToken(jwtUtil.createToken(
                user.getUserId(), user.getUserName(),
                user.getUserRole(), user.getTeamId()));
        return dto;
    }

    public User findByUsername(String username) {
        return userMapper.findByUsername(username);
    }

    public void deleteUser(Integer userId) {
        userMapper.deleteUser(userId);
    }

    public User findById(Integer userId) {
        return userMapper.selectById(userId);
    }

    public void updateUser(User user) {
        userMapper.updateById(user);
    }
}

package com.f1.controller;

import com.f1.entity.User;
import com.f1.entity.dto.LoginDTO;
import com.f1.entity.dto.UserInfoDTO;
import com.f1.service.UserService;
import com.f1.utils.Result;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;
import java.util.Map;

@RestController
@RequestMapping("/api/auth")
public class AuthController {

    @Autowired
    private UserService userService;

    /**
     * Login — POST /api/auth/login
     * Replicates Flask /login POST
     */
    @PostMapping("/login")
    public Result<UserInfoDTO> login(@RequestBody LoginDTO loginDTO) {
        if (loginDTO.getUsername() == null || loginDTO.getPassword() == null ||
                loginDTO.getUsername().isEmpty() || loginDTO.getPassword().isEmpty()) {
            return Result.error("用户名和密码不能为空");
        }
        UserInfoDTO userInfo = userService.login(loginDTO.getUsername(), loginDTO.getPassword());
        if (userInfo == null) {
            return Result.error("用户名或密码错误");
        }
        return Result.ok("登录成功", userInfo);
    }

    /**
     * Register — POST /api/auth/register
     * Replicates Flask /register POST
     * All self-registered users get Guest role.
     */
    @PostMapping("/register")
    public Result<?> register(@RequestBody LoginDTO dto) {
        if (dto.getUsername() == null || dto.getPassword() == null ||
                dto.getUsername().isEmpty() || dto.getPassword().isEmpty()) {
            return Result.error("用户名和密码不能为空");
        }
        // Check if username already exists
        if (userService.findByUsername(dto.getUsername()) != null) {
            return Result.error("用户名已存在");
        }
        userService.createUser(dto.getUsername(), dto.getPassword(), "Guest", null);
        return Result.ok("注册成功，请登录");
    }

    /**
     * Get current user info — GET /api/auth/me
     * Requires login token.
     */
    @GetMapping("/me")
    public Result<?> me(HttpServletRequest request) {
        Integer userId = (Integer) request.getAttribute("userId");
        User user = userService.findById(userId);
        if (user == null) return Result.error("用户不存在");

        UserInfoDTO dto = new UserInfoDTO();
        dto.setUserId(user.getUserId());
        dto.setUserName(user.getUserName());
        dto.setUserRole(user.getUserRole());
        dto.setTeamId(user.getTeamId());
        dto.setEmail(user.getEmail());
        dto.setPhone(user.getPhone());
        dto.setAddress(user.getAddress());
        return Result.ok(dto);
    }

    @PutMapping("/profile")
    public Result<?> updateProfile(@RequestBody Map<String, String> body, HttpServletRequest request) {
        Integer userId = (Integer) request.getAttribute("userId");
        User user = userService.findById(userId);
        if (user == null) return Result.error("用户不存在");
        if (body.containsKey("email")) user.setEmail(body.get("email"));
        if (body.containsKey("phone")) user.setPhone(body.get("phone"));
        if (body.containsKey("address")) user.setAddress(body.get("address"));
        userService.updateUser(user);
        return Result.ok("个人信息已保存");
    }
}

package com.f1.exception;

import com.f1.utils.Result;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;

import java.sql.SQLException;

/**
 * Global exception handler — catches all unhandled exceptions and returns unified Result format.
 */
@RestControllerAdvice
public class GlobalExceptionHandler {

    private static final Logger log = LoggerFactory.getLogger(GlobalExceptionHandler.class);

    @ExceptionHandler(SQLException.class)
    public Result<?> handleSQLException(SQLException e) {
        log.error("Database error: {}", e.getMessage());
        String msg = e.getMessage();
        // Extract MySQL signal messages (trigger violations, etc.)
        if (msg.contains("45000") || msg.contains("年龄")) {
            return Result.error(msg);
        }
        if (msg.contains("Duplicate")) {
            return Result.error("数据已存在，请检查唯一字段");
        }
        return Result.error("数据库操作失败: " + msg);
    }

    @ExceptionHandler(RuntimeException.class)
    public Result<?> handleRuntimeException(RuntimeException e) {
        log.error("Runtime error: {}", e.getMessage());
        return Result.error(e.getMessage());
    }

    @ExceptionHandler(Exception.class)
    public Result<?> handleException(Exception e) {
        log.error("Unknown error: {}", e.getMessage(), e);
        return Result.error("服务器内部错误: " + e.getMessage());
    }
}

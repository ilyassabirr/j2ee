package com.pfa.userservice.controller;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/v1/users")
public class UserController {

    @GetMapping
    public List<UserDto> getAllUsers() {
        // Mock data for now
        return List.of(
                new UserDto(1L, "ilyas", "ilyas@example.com"),
                new UserDto(2L, "admin", "admin@example.com"));
    }

    @GetMapping("/{id}")
    public UserDto getUserById(@PathVariable Long id) {
        return new UserDto(id, "user_" + id, "user" + id + "@example.com");
    }

    @Data
    @AllArgsConstructor
    @NoArgsConstructor
    static class UserDto {
        private Long id;
        private String username;
        private String email;
    }
}

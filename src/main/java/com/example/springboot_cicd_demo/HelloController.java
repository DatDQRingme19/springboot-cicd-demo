package com.example.springboot_cicd_demo;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import java.net.InetAddress;
import java.util.Map;

@RestController
public class HelloController {

    @Value("${app.message:Hello from Spring Boot CI/CD!}")
    private String appMessage;

    @Value("${app.version:v1}")
    private String appVersion;

    @GetMapping("/")
    public Map<String, String> hello() {
        String hostname = "unknown";
        try {
            // Trong K8s, Hostname của container chính là TÊN POD (ví dụ: springboot-demo-7d8f9-abc12)
            hostname = InetAddress.getLocalHost().getHostName();
        } catch (Exception ignored) {
        }
        return Map.of(
                "message", appMessage,
                "version", appVersion,
                "pod", hostname
        );
    }
}
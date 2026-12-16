# ==========================================
# STAGE 1: BUILDER (Dùng để biên dịch ra file .jar)
# ==========================================
FROM maven:3.9-eclipse-temurin-17-alpine AS builder
WORKDIR /build

# Copy pom.xml trước và tải sẵn thư viện -> Tận dụng Docker Layer Cache
COPY pom.xml .
RUN mvn dependency:go-offline -B

# Sau đó mới copy source code và build ra file .jar
COPY src ./src
RUN mvn clean package -DskipTests -B

# ==========================================
# STAGE 2: RUNTIME (Image cuối cùng để chạy trên K8s)
# ==========================================
FROM eclipse-temurin:17-jre-alpine
WORKDIR /app

# Tạo user thường (non-root) để chạy app an toàn hơn
RUN addgroup -S spring && adduser -S spring -G spring
USER spring:spring

# Chỉ lấy đúng file .jar đã build từ Stage 1 sang Stage 2
COPY --from=builder /build/target/*.jar app.jar

EXPOSE 8081

# Giới hạn Heap JVM = 75% RAM limits của container (tránh lỗi OOMKilled trên K8s)
ENTRYPOINT ["java", "-XX:MaxRAMPercentage=75.0", "-jar", "app.jar"]
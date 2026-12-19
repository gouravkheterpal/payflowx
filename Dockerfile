# Stage 1: Build Spring Boot application
FROM maven:3.9.9-eclipse-temurin-21 AS build

WORKDIR /app

COPY pom.xml .
COPY src ./src

RUN mvn -B clean package -DskipTests

# Create Kafka-specific truststore with Aiven CA
COPY aiven-ca.pem /app/aiven-ca.pem

RUN keytool -importcert \
    -noprompt \
    -trustcacerts \
    -alias aiven-ca \
    -file /app/aiven-ca.pem \
    -keystore /app/aiven-truststore.jks \
    -storepass changeit

# Stage 2: Run application
FROM eclipse-temurin:21-jre

WORKDIR /app

COPY --from=build /app/target/*.jar app.jar
COPY --from=build /app/aiven-truststore.jks /app/aiven-truststore.jks

EXPOSE 8080

ENTRYPOINT ["sh", "-c", "java -XX:MaxRAMPercentage=75.0 -Dserver.port=${PORT:-8080} -jar app.jar"]
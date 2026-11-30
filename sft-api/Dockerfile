# Build stage
FROM eclipse-temurin:17-jdk-alpine AS builder

ARG APP_VERSION

WORKDIR /app

COPY target/simflightstracker-${APP_VERSION}.jar sft.jar

# Runtime stage
FROM eclipse-temurin:17-jre-alpine

ARG APP_VERSION

LABEL author="NodeNinja"
LABEL version="${APP_VERSION}"
LABEL description="Sim Flights Tracker API"

WORKDIR /app

COPY --from=builder /app/sft.jar .

EXPOSE 8080

ENTRYPOINT ["java", "-jar", "sft.jar"]

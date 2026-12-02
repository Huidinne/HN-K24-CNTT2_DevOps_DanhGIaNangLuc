# Build stage: Gradle + JDK 17
FROM gradle:8.10.2-jdk17-alpine AS build
WORKDIR /src

COPY build.gradle settings.gradle ./
COPY src ./src
RUN gradle bootJar --no-daemon

# Runtime stage: JRE 17 only, non-root user (UID 1001)
FROM eclipse-temurin:17-jre-alpine
WORKDIR /app

RUN addgroup -g 1001 -S shoplite \
    && adduser -u 1001 -S -G shoplite shoplite

COPY --from=build --chown=1001:1001 /src/build/libs/shoplite.jar /app/shoplite.jar

ARG APP_VERSION=dev
ENV APP_VERSION=${APP_VERSION}

USER 1001
EXPOSE 8080

ENTRYPOINT ["java", "-jar", "/app/shoplite.jar"]

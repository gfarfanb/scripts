# build stage
FROM eclipse-temurin:25-jdk AS build
RUN apt-get update \
    && apt-get install -y --no-install-recommends git ca-certificates \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /src
RUN git clone --depth 1 https://github.com/plantuml/plantuml-mcp.git .
RUN ./gradlew bootJar -PjavaVersion=25 --no-daemon

# runtime stage
FROM eclipse-temurin:25-jre
WORKDIR /app
COPY --from=build /src/build/libs/plantuml-mcp-1.0.0.jar app.jar
EXPOSE 12423
ENTRYPOINT ["java", "-jar", "/app/app.jar", "--spring.profiles.active=http", "--server.port=12423"]

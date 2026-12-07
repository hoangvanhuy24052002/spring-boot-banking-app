# ---- Build stage ----
FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /app
COPY pom.xml .
RUN mvn -B -q dependency:go-offline
COPY src ./src
# Tests are skipped here: FormTest is a Selenium UI test that needs a browser
RUN mvn -B -q package -DskipTests

# ---- Run stage ----
FROM eclipse-temurin:17-jre
WORKDIR /app
RUN groupadd --system app && useradd --system --gid app app
COPY --from=build /app/target/*.jar app.jar
USER app

# The H2 web console can run arbitrary SQL, so it is switched off in deployed containers.
# (Running locally with mvnw keeps it on.)
ENV SPRING_H2_CONSOLE_ENABLED=false
ENV JAVA_TOOL_OPTIONS="-XX:MaxRAMPercentage=75"

EXPOSE 8080
# Listen on the port the host gives us in $PORT (Vercel, Render, Railway), or 8080 by default
ENTRYPOINT ["sh", "-c", "exec java -Dserver.port=${PORT:-8080} -jar /app/app.jar"]

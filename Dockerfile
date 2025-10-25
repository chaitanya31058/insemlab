# multi-stage for smaller image
FROM maven:3.9.5-eclipse-temurin-17 AS build
WORKDIR /workspace
COPY pom.xml mvnw ./
COPY .mvn .mvn
RUN mvn -v
# copy full source and build
COPY src ./src
RUN mvn -B -DskipTests package

# runtime image
FROM eclipse-temurin:17-jre-jammy
WORKDIR /app
# copy jar from build stage, adapt to your artifactId/version if different
COPY --from=build /workspace/target/*.jar app.jar
EXPOSE 8081
# healthcheck uses curl; ensure container has it (alpine not necessary here)
HEALTHCHECK --interval=30s --timeout=3s --start-period=30s \
  CMD curl -f http://localhost:8081/actuator/health || exit 1
ENTRYPOINT ["java","-jar","/app/app.jar"]

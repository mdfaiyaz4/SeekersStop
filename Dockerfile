FROM maven:3.9.16-eclipse-temurin-21 AS build

WORKDIR /build

# 1. Copy pom.xml first and cache dependencies
COPY pom.xml ./pom.xml
RUN mvn -B dependency:go-offline

# 2. Now copy source code and build (reuses cached dependencies)
COPY src ./src
RUN mvn -B -DskipTests package

FROM eclipse-temurin:21-jre

WORKDIR /app

COPY --from=build /build/target/*.jar app.jar

EXPOSE 8081

ENTRYPOINT ["java", "-jar", "app.jar"]

FROM eclipse-temurin:21-jdk-jammy AS build
WORKDIR /app
# deps first so code changes reuse the maven cache layer
COPY mvnw pom.xml ./
COPY .mvn .mvn
RUN chmod +x ./mvnw && ./mvnw -q dependency:go-offline
COPY src src
RUN ./mvnw -q clean package -DskipTests

FROM eclipse-temurin:21-jre-jammy
WORKDIR /app
RUN useradd --system --uid 1001 app && mkdir -p /app/keys && chown app /app/keys
COPY --from=build /app/target/*.jar app.jar
COPY --chmod=755 docker/entrypoint.sh /entrypoint.sh
ENV JWT_PUBLIC_KEY=file:/app/keys/app.pub \
    JWT_PRIVATE_KEY=file:/app/keys/app.key \
    JAVA_OPTS="-XX:MaxRAMPercentage=75"
USER app
EXPOSE 8080
ENTRYPOINT ["/entrypoint.sh"]

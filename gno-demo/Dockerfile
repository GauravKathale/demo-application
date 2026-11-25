# Dockerfile for GNO Application
FROM eclipse-temurin:21-jre-jammy

WORKDIR /app

# Install curl for health checks
RUN apt-get update && apt-get install -y curl && apt-get clean && rm -rf /var/lib/apt/lists/*

# Copy the built JAR file
COPY target/gno-0.0.1-SNAPSHOT.jar app.jar

# Expose port 8084 (configured in application)
EXPOSE 8080

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
    CMD curl -f http://localhost:8084/actuator/health || exit 1

# Run the application with JVM options for Docker and hostname handling
ENTRYPOINT ["java", \
  "-XX:+UseContainerSupport", \
  "-XX:MaxRAMPercentage=75.0", \
  "-Djava.net.preferIPv4Stack=true", \
  "-Dlog4j2.formatMsgNoLookups=true", \
  "-jar", "app.jar"]





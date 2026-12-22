FROM eclipse-temurin:17-jre

LABEL csc418.app="shopcalc-160"

WORKDIR /app

COPY target/shopcalc.jar /app/shopcalc.jar

USER 10001:10001

EXPOSE 8080

ENTRYPOINT ["java", "-Xmx128m", "-jar", "/app/shopcalc.jar"]
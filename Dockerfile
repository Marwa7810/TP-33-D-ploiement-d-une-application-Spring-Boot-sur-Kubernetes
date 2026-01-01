FROM eclipse-temurin:17-jdk-alpine

WORKDIR /app

# On copie le JAR généré par Maven vers l'image sous le nom app.jar
COPY target/demo-k8s-0.0.1-SNAPSHOT.jar app.jar

EXPOSE 8080

ENTRYPOINT ["java","-jar","app.jar"]
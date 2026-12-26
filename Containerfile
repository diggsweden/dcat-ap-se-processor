FROM docker.io/library/eclipse-temurin:27-jdk@sha256:aa7488aba88894cbf34bd8f278353741e7382aaa8e53599a21b74dde45bf5351 AS build

RUN mkdir /build
COPY pom.xml /build/
COPY src /build/src/
COPY .mvn /build/.mvn
COPY mvnw /build/mvnw
WORKDIR /build
RUN ./mvnw clean package spring-boot:repackage

# Note: The default non root chainguard user is 65532
FROM cgr.dev/chainguard/jdk@sha256:325b07100ec5d02524e263fa56ab66ad1566a72fd62b641cf8cd5d6bb463ac29

USER 0
RUN mkdir -p /opt/.logs \
    && mkdir -p /apidef
RUN chown -R 65532:65532 /opt/
USER 65532
COPY --from=build /build/target/dcat-ap-se-processor-*.jar /opt/app.jar

ENV JDK_JAVA_OPTIONS -Duser.language=sv-SE -Duser.region=SE -Duser.timezone=Europe/Stockholm
WORKDIR /opt
USER 0
RUN chmod +x app.jar
USER 65532
ENV PORT 8080
EXPOSE 8080
CMD ["java","-jar","app.jar"]
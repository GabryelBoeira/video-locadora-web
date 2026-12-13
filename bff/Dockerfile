FROM eclipse-temurin:25-jdk AS build
WORKDIR /build

COPY [".mvn/", ".mvn/"]
COPY ["mvnw", "mvnw"]
COPY ["pom.xml", "pom.xml"]

RUN sed -i 's/\r$//' mvnw && chmod +x mvnw
# Retry para contornar HTTP 429 (rate limit) transitorio do Maven Central/download do Maven.
RUN n=0; until ./mvnw -q -DskipTests dependency:go-offline; do \
      n=$((n+1)); [ "$n" -ge 5 ] && echo "falhou apos 5 tentativas" && exit 1; \
      echo "tentativa $n falhou (ex.: HTTP 429), aguardando..."; sleep 20; \
    done

COPY ["src/", "src/"]
RUN ./mvnw clean package -DskipTests

FROM eclipse-temurin:25-jre
WORKDIR /app

COPY --from=build /build/target/*.jar ./application.jar

EXPOSE 8083

ENTRYPOINT ["java", "-jar", "application.jar"]

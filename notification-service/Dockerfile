# --- Stage 1: Build ---
FROM eclipse-temurin:25-jdk AS build
WORKDIR /build

# 1. Copia o wrapper e arquivos de configuração do Gradle primeiro (para cache de camadas)
COPY ["gradlew", "gradlew"]
COPY ["gradle/", "gradle/"]
COPY ["build.gradle*", "settings.gradle*", "gradle.properties*", "./"]

# Corrigi quebras de linha estilo Windows (\r) no script gradlew e dá permissão de execução
RUN sed -i 's/\r$//' gradlew && chmod +x gradlew

# Baixa as dependências e o próprio Gradle Wrapper (cache das dependências).
# Retry para contornar HTTP 429 (rate limit) transitorio; tolera falha final (warmup).
RUN n=0; until ./gradlew dependencies --no-daemon; do \
      n=$((n+1)); [ "$n" -ge 5 ] && echo "aviso: pre-download nao concluiu, seguindo" && break; \
      echo "tentativa $n falhou (ex.: HTTP 429), aguardando..."; sleep 20; \
    done

# 2. Copia o código-fonte da aplicação
COPY ["src/", "src/"]

# Gera o arquivo JAR ignorando os testes unitários.
# Retry para contornar HTTP 429 (rate limit) transitorio do Maven Central/Gradle.
RUN n=0; until ./gradlew bootJar -x test --no-daemon; do \
      n=$((n+1)); [ "$n" -ge 5 ] && echo "falhou apos 5 tentativas" && exit 1; \
      echo "tentativa $n falhou (ex.: HTTP 429), aguardando..."; sleep 20; \
    done

# --- Stage 2: Runtime ---
FROM eclipse-temurin:25-jre
WORKDIR /app

# Copia o JAR gerado no estágio de build (geralmente fica em build/libs/)
COPY --from=build /build/build/libs/*.jar ./application.jar

EXPOSE 8082

ENTRYPOINT ["java", "-jar", "application.jar"]
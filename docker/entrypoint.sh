#!/bin/sh

set -e

apt-get update
apt-get install -y --no-install-recommends fontconfig libfreetype6 maven
rm -rf /var/lib/apt/lists/*

export MAVEN_OPTS="-Dmaven.repo.local=/app/docker/.m2"

# Build da aplicação (uma vez por start)
./mvnw clean package -DskipTests

chmod 777 -R target

# Debug JVM (porta 5005) e start da API
java \
  -agentlib:jdwp=transport=dt_socket,server=y,suspend=n,address=*:5005 \
  -Xms128m \
  -Xmx1G \
  -XX:MaxMetaspaceSize=256m \
  ${JAVA_OPTS} \
  -jar target/*jar \
  --spring.profiles.active="${SPRING_PROFILES_ACTIVE:-default}" \
  --server.port="${PORT:-8080}"

# Render uses this file to build and run the website.

# Step 1: compile the Java code
FROM tomcat:9.0-jdk8-temurin AS build
WORKDIR /app
COPY . .
RUN mkdir -p web/WEB-INF/classes web/WEB-INF/lib \
 && cp lib/postgresql-*.jar web/WEB-INF/lib/ \
 && find src/java -name '*.java' > sources.txt \
 && javac -encoding UTF-8 -source 1.8 -target 1.8 \
      -cp "/usr/local/tomcat/lib/*:lib/*" -d web/WEB-INF/classes @sources.txt

# Step 2: run it on Tomcat
FROM tomcat:9.0-jre8-temurin
COPY --from=build /app/web /usr/local/tomcat/webapps/ROOT
# Malaysian time, so booking and payment dates are right
ENV TZ=Asia/Kuala_Lumpur
# Keeps Java inside the 512 MB of memory on Render's free plan
ENV JAVA_OPTS="-Xmx256m -XX:MaxMetaspaceSize=128m -Duser.timezone=Asia/Kuala_Lumpur"
# Shows a clear message if the Neon connection string is missing
ENV REQUIRE_DATABASE_URL=1
# Render says which port to listen on through PORT
CMD ["sh", "-c", "sed -i \"s/port=\\\"8080\\\"/port=\\\"${PORT:-8080}\\\"/\" conf/server.xml && exec catalina.sh run"]

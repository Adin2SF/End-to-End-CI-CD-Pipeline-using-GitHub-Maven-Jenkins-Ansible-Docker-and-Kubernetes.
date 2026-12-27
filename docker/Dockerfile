FROM tomcat:10.1-jdk17-temurin

# Remove the default Tomcat applications from the image.
RUN rm -rf /usr/local/tomcat/webapps/*

# Deploy the Maven WAR as the ROOT application.
COPY application/target/maven-web-app.war /usr/local/tomcat/webapps/ROOT.war

EXPOSE 8080

<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>CI/CD Demo Application</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 0; background: #f3f6fb; color: #1f2937; }
        main { max-width: 760px; margin: 8vh auto; padding: 2rem; background: white;
               border-radius: 14px; box-shadow: 0 8px 28px rgba(15, 23, 42, .08); }
        h1 { color: #1457a6; }
        .tag { display: inline-block; padding: .35rem .7rem; border-radius: 20px;
               background: #e5f3eb; color: #17663a; font-size: .9rem; }
        code { background: #eef2f7; padding: .15rem .35rem; border-radius: 4px; }
    </style>
</head>
<body>
<main>
    <span class="tag">Application is running</span>
    <h1>Hello from the Maven Web Application!</h1>
    <p>This simple Java web application is packaged as a WAR file using Maven.</p>
    <p>It is served by Apache Tomcat inside a Docker container and can be deployed to
       Kubernetes on Amazon EKS through a Jenkins CI/CD pipeline.</p>
    <p><strong>Build:</strong> <code>maven-web-app</code></p>
    <p><strong>Runtime:</strong> Apache Tomcat</p>
</main>
</body>
</html>

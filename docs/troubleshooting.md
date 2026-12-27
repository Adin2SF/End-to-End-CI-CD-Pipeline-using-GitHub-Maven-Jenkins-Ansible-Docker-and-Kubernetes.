# Troubleshooting checklist

## Maven build fails
- Confirm Maven is configured in Jenkins with the exact name `Maven-3.9.9`.
- Confirm the pipeline runs from the repository root.
- Confirm `application/pom.xml` exists.
- Check the build with `mvn -f application/pom.xml clean package`.

## Docker build fails
- Confirm Docker is installed on the Jenkins agent.
- Confirm the Jenkins execution user can access the Docker daemon.
- Confirm Maven generated `application/target/maven-web-app.war`.
- Confirm the Docker build context is the repository root.

## Docker push fails
- Confirm Jenkins credential ID is `dockerhub-credentials`.
- Confirm the Docker Hub username and access token.
- Confirm `DOCKERHUB_REPOSITORY` points to a repository your account can push to.

## kubectl deployment fails
- Run `aws sts get-caller-identity` on Jenkins to verify its AWS identity.
- Run `aws eks update-kubeconfig --region ap-south-1 --name YOUR_CLUSTER_NAME`.
- Run `kubectl get nodes` and `kubectl auth can-i create deployments`.
- Confirm the Jenkins IAM role is authorised in EKS and has the required Kubernetes permissions.

## Application is not accessible
- Check `kubectl get pods` and `kubectl describe pod`.
- Check `kubectl get service maven-web-app`.
- Wait for the external load-balancer hostname/address.
- Check EKS load-balancer integration, subnet tags and network rules.

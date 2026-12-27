# Jenkins server setup

The lab notes use an Ubuntu EC2 instance for Jenkins.

## Setup sequence

1. Launch an Ubuntu EC2 instance.
2. Allow inbound TCP 8080 only from a trusted IP while setting up Jenkins.
3. Install OpenJDK 17.
4. Add the official Jenkins Debian repository and install Jenkins using current Jenkins installation instructions.
5. Enable and start Jenkins.
6. Retrieve the initial administrator password from `/var/lib/jenkins/secrets/initialAdminPassword`.
7. Open Jenkins, create the administrator account and install required plugins.
8. Configure Maven under **Manage Jenkins → Tools** with installation name `Maven-3.9.9`.
9. Install Docker and configure the Jenkins build agent to access the Docker daemon.
10. Install AWS CLI v2 and a `kubectl` version compatible with the EKS cluster.
11. Create a Pipeline job connected to the GitHub repository; set Script Path to `jenkins/Jenkinsfile`.

## Required plugins/integrations

- Pipeline
- Git
- Credentials Binding

Docker CLI and daemon must be available on the Jenkins agent. The pipeline uses shell commands rather than requiring the Docker Pipeline plugin.

## Credentials

Create a **Username with password** Jenkins credential with ID `dockerhub-credentials`. Use a Docker Hub access token as the password. Never place credentials in the Jenkinsfile.

## Docker access warning

Membership in the Linux `docker` group grants effectively root-equivalent control of the host. Use a dedicated, secured build host/agent and restrict who can configure jobs that execute on it.

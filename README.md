# CI/CD Pipeline using Jenkins, SonarQube, Nexus, Docker and Kubernetes

## Overview
This project demonstrates the implementation of an automated CI/CD pipeline for a Java web application using Jenkins, Maven, SonarQube, Nexus Repository Manager, Docker, Docker Hub and Kubernetes on Amazon EKS.
The objective is to automate the application delivery process, starting from source code retrieval and build execution to code quality analysis, artifact management, container image publishing and Kubernetes deployment.

## Architecture Diagram

![CI/CD Architecture](project2.png)

### Technologies Used

- **Cloud:** AWS EC2, Amazon EKS, IAM
- **CI/CD:** Jenkins
- **Build Tool:** Maven
- **Version Control:** Git, GitHub
- **Code Quality:** SonarQube
- **Artifact Repository:** Nexus Repository Manager 3
- **Containerization:** Docker, Docker Hub
- **Container Orchestration:** Kubernetes
- **Command-Line Tools:** AWS CLI, kubectl, eksctl
- **Application Server:** Apache Tomcat

### Pipeline Workflow

GitHub → Jenkins → Maven Build → SonarQube Analysis → Nexus Artifact Upload → Docker Image Build → Docker Hub Push → Kubernetes Deployment on Amazon EKS

---

## Implementation

## Project Implementation

### 1. Infrastructure Setup on AWS

The project infrastructure was prepared using AWS EC2 and Amazon EKS.

The required EC2 instances were launched to host the Jenkins server, SonarQube server and Nexus Repository Manager.

The EKS management host was configured to manage the Kubernetes cluster.

The following infrastructure components were configured:

- EKS Management Host – Ubuntu EC2 (`t2.micro`)
- Jenkins Server – Ubuntu EC2 (`t2.medium`)
- SonarQube Server – Amazon Linux EC2 (`t2.medium`)
- Nexus Server – Linux EC2
- Amazon EKS Cluster – `adi-cluster`
- AWS Region – `ap-south-1`

Security Groups were configured to provide the required connectivity between the services.

### 2. Amazon EKS Cluster Configuration

An Ubuntu EC2 instance was configured as the EKS Management Host.

The required command-line tools were installed:

- kubectl
- AWS CLI
- eksctl

An IAM role was configured for the EC2 instances to provide the necessary AWS permissions.

The Kubernetes cluster was created using `eksctl` with the cluster name `adi-cluster` in the `ap-south-1` region.

Cluster connectivity was verified using:

```bash
kubectl get nodes
```

### 3. Jenkins Server Setup

An Ubuntu EC2 instance (`t2.medium`) was configured as the Jenkins automation server.

Java 17 and Jenkins were installed and configured.

Docker was installed on the Jenkins server to support container image creation.

AWS CLI and kubectl were also configured to allow Jenkins to interact with AWS and deploy applications to Amazon EKS.

The required Jenkins plugins and global tool configurations were prepared, including Maven integration and the plugins required for SonarQube and Nexus.

Maven was configured under:

`Manage Jenkins → Tools → Maven Installations`

The configured Maven installation name used in the project is:

`Maven-3.9.9`

### 4. SonarQube Server Setup and Jenkins Integration

A separate Amazon Linux EC2 instance (`t2.medium`) was configured for SonarQube.

Docker was installed and SonarQube was launched as a Docker container using:

```bash
docker run -d \
  --name sonarqube \
  -p 9000:9000 \
  -p 9092:9092 \
  sonarqube:lts-community
```

Port `9000` was configured in the EC2 Security Group to access the SonarQube dashboard.

The initial login was completed, and an authentication token was generated.

The SonarQube Scanner plugin was installed in Jenkins.

The authentication token was securely stored in Jenkins Credentials using the ID `Sonartoken`.

The SonarQube server was configured under:

`Manage Jenkins → System → SonarQube servers`

The configured server name used in the pipeline is:

`sonar-9.9.3`

A `Code Review` stage was added to the Jenkins pipeline to execute Maven SonarQube analysis and submit the results to the SonarQube server.

### 5. Nexus Repository Manager Setup and Jenkins Integration

A separate Linux EC2 instance was configured for Nexus Repository Manager 3.

Docker was installed, and Nexus was launched using:

```bash
docker run -d \
  -p 8081:8081 \
  --name nexus \
  sonatype/nexus3
```

Port `8081` was enabled in the EC2 Security Group to access the Nexus dashboard.

The initial administrator password was retrieved from the running Docker container using:

```bash
docker ps

docker exec -it <container-id> /bin/bash

cat /nexus-data/admin.password
```

After logging in, the administrator password was reset.

A hosted Maven repository was created for storing application artifacts.

The Nexus Artifact Uploader plugin was installed in Jenkins, and Nexus credentials were configured in Jenkins Credentials.

The `Nexus Upload` stage was included in the pipeline to publish the generated Maven WAR artifact to the configured Nexus repository.

### 6. Docker Image Creation and Docker Hub Integration

Docker was configured on the Jenkins server to build container images.

A Dockerfile was maintained inside the project's `docker/` directory.

After the Maven build generated the WAR artifact, Jenkins used the Dockerfile to package the application into a Docker image.

A Docker Hub repository was created to store the application image.

Docker Hub credentials were securely configured in Jenkins Credentials.

The pipeline was configured with two stages:

- `Docker Image` – Builds the Docker image using the application artifact.
- `Image Push` – Authenticates with Docker Hub and pushes the image to the configured repository.

This makes the application image available for deployment on the Kubernetes cluster.

### 7. Kubernetes Deployment on Amazon EKS

The Kubernetes configuration files are maintained in the project's `kubernetes/` directory.

The Deployment manifest defines the application container, image, replica count and container port.

The Service manifest exposes the application through a Kubernetes LoadBalancer Service.

The Jenkins pipeline uses `kubectl apply` to deploy the Kubernetes manifests to the Amazon EKS cluster.

After deployment, the Kubernetes resources are verified using:

```bash
kubectl get nodes

kubectl get pods

kubectl get deployments

kubectl get svc
```

Once the LoadBalancer receives an external address, the application can be accessed through its DNS name.

### 8. End-to-End CI/CD Pipeline Execution

The complete workflow is orchestrated through a Jenkins Declarative Pipeline.

The pipeline consists of the following stages:

| Stage | Implementation |
|---|---|
| Clone Repo | Retrieves application source code from GitHub |
| Maven Build | Builds the Java application and generates the WAR artifact |
| Code Review | Performs code quality analysis using SonarQube |
| Nexus Upload | Uploads the WAR artifact to Nexus Repository Manager |
| Docker Image | Builds the application Docker image |
| Image Push | Pushes the Docker image to Docker Hub |
| K8S Deploy | Deploys the application to Amazon EKS |

The pipeline connects source control, code analysis, artifact management, containerization and Kubernetes deployment into a unified delivery workflow.

![CI/CD Pipeline](pipeline2.png)

### 9. Deployment Verification and Cleanup

After successful pipeline execution, the Kubernetes Pods and Services are checked to verify application deployment.

The LoadBalancer DNS name is used to access the deployed application.

After completing the project, unused AWS resources such as EC2 instances, Load Balancers, NAT Gateways, EBS Volumes and Network Interfaces should be reviewed and cleaned up to avoid unnecessary AWS charges.

Terminate the EC2 instances if they are no longer required.
Also check for remaining AWS resources such as:

- Load Balancers
- NAT Gateways
- EBS Volumes
- Network Interfaces
- Security Groups

This helps prevent unnecessary AWS charges.

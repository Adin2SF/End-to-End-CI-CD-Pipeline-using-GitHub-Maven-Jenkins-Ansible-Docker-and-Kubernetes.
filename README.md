# CI/CD Pipeline Using Jenkins, Ansible, Maven, Docker & Kubernetes (Amazon EKS)

## Overview
This project implements an end-to-end CI/CD pipeline using Jenkins, Ansible, Maven, Docker and Kubernetes on AWS. The pipeline automates the process of retrieving application source code from GitHub, building the Java web application using Maven, executing Ansible playbooks for remote automation, creating a Docker image, publishing it to Docker Hub, and deploying the application to an Amazon EKS cluster. To distribute the workload and reduce resource consumption on the Jenkins controller, a dedicated Ansible Control Node is configured as a Jenkins agent. Ansible manages two remote machines: a Docker Host and an EKS Management Host.

The entire deployment process is automated through a Jenkins Declarative Pipeline.

## Architecture Diagram

![Workflow](description.png)

### Technologies Used

- **Cloud:** AWS EC2, Amazon EKS, IAM
- **CI/CD:** Jenkins
- **Build Tool:** Apache Maven
- **Configuration Management:** Ansible
- **Version Control:** Git, GitHub
- **Code Quality:** SonarQube
- **Artifact Repository:** Nexus Repository Manager
- **Containerization:** Docker, Docker Hub
- **Container Orchestration:** Kubernetes
- **Command-Line Tools:** AWS CLI, kubectl, eksctl
- **Application Server:** Apache Tomcat

### Pipeline Workflow

GitHub → Jenkins → Maven Build → SonarQube Analysis → Nexus Artifact Upload → Docker Image Build → Docker Hub Push → Kubernetes Deployment on Amazon EKS

---

## Implementation

1. Jenkins Server Setup
- Launch a Linux EC2 instance.
- Install Java and Jenkins.
- Configure Jenkins initial administration.
- Install the required Jenkins plugins.
- Configure Maven under Global Tool Configuration.
- Configure the Ansible Control Node as a Jenkins agent.
2. Ansible Control Node Setup
- Launch a separate Linux EC2 instance.
- Create a dedicated ansadmin user.
- Install Java 17, Git and Ansible.
- Generate SSH key pairs for remote communication.
- Configure SSH access to the Docker Host and EKS Host.
- Add both managed nodes to the Ansible inventory.
- Verify connectivity using the Ansible ping module.
Verify connectivity:
ansible all -i ansible/inventory.ini -m ping
3. Docker Host Setup
- Launch a Linux EC2 instance.
- Install Docker.
- Start and enable the Docker service.
- Configure the ansadmin user with the required Docker permissions.
- Configure SSH connectivity from the Ansible Control Node.
- Verify Docker installation.
sudo systemctl start docker
sudo systemctl enable docker
sudo systemctl status docker
4. Amazon EKS Host Setup
An existing Amazon EKS cluster is used for Kubernetes deployment.
- Launch or reuse the EKS Management EC2 instance.
- Install AWS CLI.
- Install kubectl.
- Install eksctl.
- Configure the EC2 instance with an appropriate IAM role.
- Configure the Kubernetes cluster access.
- Provide the ansadmin user with the required kubeconfig and permissions.
Configure the EKS cluster:
aws eks update-kubeconfig \
  --region ap-south-1 \
  --name <cluster-name>
Verify cluster connectivity:
kubectl get nodes
Ansible Configuration
Ansible is used as the central automation tool to manage the Docker Host and EKS Host.
1. SSH Authentication
SSH key-based authentication is configured between the Ansible Control Node and both managed nodes.

Generate SSH keys:
ssh-keygen -t ed25519
Copy the public key to the managed hosts:
ssh-copy-id ansadmin@docker-host
ssh-copy-id ansadmin@eks-host
2. Inventory Configuration
The Ansible inventory file contains the managed hosts and their connection details.

File: ansible/inventory.ini

The inventory contains two groups:
- docker_host – Docker EC2 instance.
- eks_host – EKS Management EC2 instance.
Private IP addresses and SSH connection settings are maintained in the inventory.
3. Ansible Playbook
File: ansible/deploy.yml

The playbook contains two major plays.

Play 1: Docker Image Creation and Publishing

Tasks performed on the Docker Host:
1. Create an application directory.
2. Copy the generated WAR artifact.
3. Copy the Dockerfile.
4. Authenticate with Docker Hub using Jenkins-provided credentials.
5. Build the Docker image.
6. Push the Docker image to Docker Hub.
Play 2: Kubernetes Deployment

Tasks performed on the EKS Host:
1. Create the Kubernetes deployment directory.
2. Copy the Kubernetes manifest.
3. Update the container image reference.
4. Execute kubectl apply.
5. Deploy the application to Amazon EKS.
Jenkins Configuration
1. Configure Ansible Control Node as Jenkins Agent
Navigate to:

Manage Jenkins → Nodes → New Node

Configure the following:
Parameter	Configuration
Node Name	Ansible-CN
Remote Root Directory	/home/ansadmin/jenkins-agent
Labels	ansible-node
Usage	Only build jobs with label expressions
Launch Method	Launch agents via SSH
Credentials	SSH credentials for ansadmin
The Ansible Control Node acts as the Jenkins agent and executes the Maven build and Ansible automation tasks.
2. Configure Maven
Navigate to:

Manage Jenkins → Tools → Maven Installations

Configure Maven with the name:

Maven-3.9.9
3. Configure Docker Hub Credentials
Navigate to:

Manage Jenkins → Credentials → Global Credentials

Create a username/password credential with the ID:

dockerhub-creds

The credential is securely injected into the pipeline using Jenkins Credentials Binding.
4. Create Jenkins Pipeline Job
- Create a new Jenkins item.
- Select Pipeline.
- Configure the pipeline script.
- Use the Declarative Pipeline syntax.
- Configure the agent label as ansible-node.
- Save and execute the job.
CI/CD Pipeline Execution
The Jenkins pipeline consists of three main stages.
Stage 1: Git Clone
Jenkins retrieves the application source code from the GitHub repository.
git branch: 'main',
    url: 'https://github.com/Adin2SF/CI-CD-Pipeline-using-Jenkins-SonarQube-Nexus-Docker-and-Kubernetes.git'
Stage 2: Maven Build
Maven compiles the Java application, executes the configured build lifecycle and generates the WAR artifact.
mvn clean package
The generated artifact is:
application/target/maven-web-app.war
Stage 3: Execute Ansible Playbook
Jenkins invokes the Ansible playbook from the Ansible Control Node.
ansible-playbook \
  -i ansible/inventory.ini \
  ansible/deploy.yml \
  --extra-vars "app_image=DOCKERHUB_USERNAME/mavenwebapp:BUILD_NUMBER"
The playbook automates Docker image creation, Docker Hub publishing and Kubernetes deployment.
Docker Image Creation
The Docker Host receives the WAR artifact and Dockerfile from the Ansible Control Node.

The Docker image is created using:
docker build -t DOCKERHUB_USERNAME/mavenwebapp:BUILD_NUMBER .
The generated image is pushed to Docker Hub:
docker push DOCKERHUB_USERNAME/mavenwebapp:BUILD_NUMBER
The image is subsequently referenced by the Kubernetes deployment manifest.
Kubernetes Deployment
The Ansible playbook copies the Kubernetes manifest to the EKS Management Host.

The deployment is triggered using:
kubectl apply -f deploy.yml
The Kubernetes manifest defines:
- Application Deployment.
- Two application replicas.
- Container port 8080.
- LoadBalancer Service.
- External access through the AWS load balancer integration.
Kubernetes pulls the Docker image from Docker Hub and deploys the application inside the EKS cluster.
Verification and Testing
After successful pipeline execution, verify the following components.
1. Verify Docker Image
On Docker Host:
docker images
2. Verify Docker Hub
Check the published application image in the Docker Hub repository.
3. Verify Kubernetes Nodes
kubectl get nodes
4. Verify Kubernetes Pods
kubectl get pods
5. Verify Deployment
kubectl get deployments
6. Verify Services
kubectl get services
7. Verify Application Access
Retrieve the LoadBalancer endpoint:
kubectl get svc
Access the application using the external LoadBalancer endpoint.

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

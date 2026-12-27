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

---

## Implementation

### Step 1: Create AWS EC2 Infrastructure

Created separate Linux EC2 instances to distribute the CI/CD workload across multiple machines.

- Launched an EC2 instance for the Docker Host and installed Docker.
- Reused the existing EKS Management Host and configured the Amazon EKS cluster.
- Launched a separate EC2 instance for the Ansible Control Node and installed Ansible.
- Created a Jenkins Server to manage and execute the CI/CD pipeline.

### Step 2: Configure Ansible Control Node and Managed Nodes

Configured the Ansible Control Node to remotely manage the Docker Host and EKS Management Host.

- Created a dedicated `ansadmin` user on the Ansible Control Node and both managed nodes.
- Generated SSH key pairs on the Ansible Control Node.
- Configured passwordless SSH authentication between the Ansible Control Node and the managed nodes.
- Created an Ansible inventory file containing the private IP addresses of the Docker Host and EKS Management Host.
- Grouped the managed machines into `docker_host` and `eks_host` in the inventory file.
- Verified connectivity between the control node and managed nodes using the Ansible ad-hoc ping command.

### Step 3: Configure Jenkins Controller-Agent Architecture

Configured the Ansible Control Node as a Jenkins agent to distribute pipeline execution workload and reduce resource consumption on the Jenkins Controller.

- Connected the Ansible Control Node to the Jenkins Server using SSH-based agent configuration.
- Configured the agent label as `ansible-node`.
- Installed and configured Java and the required build dependencies on the agent.
- Configured Maven as a global tool in Jenkins.
- Verified successful communication between the Jenkins Controller and Ansible Control Node.

### Step 4: Configure Docker Host

Prepared the Docker Host for automated container image creation and publishing.

- Installed Docker and configured the Docker service.
- Enabled Docker to start automatically during system boot.
- Configured the `ansadmin` user with the required Docker permissions.
- Verified Docker installation and service availability.
- Established SSH connectivity from the Ansible Control Node to the Docker Host.

### Step 5: Configure Amazon EKS Management Host

Prepared the EKS Management Host to execute Kubernetes deployment operations.

- Installed and configured AWS CLI, kubectl and eksctl.
- Configured the EC2 instance with the appropriate IAM permissions for Amazon EKS access.
- Configured Kubernetes cluster access for the `ansadmin` user.
- Verified cluster connectivity and Kubernetes worker nodes using `kubectl get nodes`.
- Established SSH connectivity from the Ansible Control Node to the EKS Management Host.

### Step 6: Develop Ansible Inventory and Playbook

Created Ansible configuration and automation files inside the project repository.

- Configured `ansible.cfg` to define inventory location and execution settings.
- Created `inventory.ini` to maintain Docker Host and EKS Management Host connection details.
- Developed `deploy.yml` containing two separate Ansible plays.

The first play targets the Docker Host and performs the following operations:

- Creates an application deployment directory.
- Copies the Maven-generated WAR artifact and Dockerfile from the Ansible Control Node.
- Authenticates with Docker Hub using credentials supplied securely through Jenkins.
- Builds the Docker image using the copied application artifact.
- Pushes the generated Docker image to Docker Hub.

The second play targets the EKS Management Host and performs the following operations:

- Creates a Kubernetes deployment directory.
- Copies the Kubernetes deployment manifest.
- Updates the container image reference with the newly published Docker image.
- Executes `kubectl apply` to deploy the application to the Amazon EKS cluster.

### Step 7: Configure Jenkins Pipeline

Created a Jenkins Declarative Pipeline to automate the complete CI/CD workflow.

Configured the pipeline to execute on the Ansible Control Node using the `ansible-node` agent label.

The pipeline consists of three major stages:

**Stage 1 – Git Clone:** Jenkins retrieves the application source code from the GitHub repository using Git integration.

**Stage 2 – Maven Build:** Maven compiles the Java application, executes the build lifecycle and generates the WAR artifact inside the application's target directory.

**Stage 3 – Execute Ansible Playbook:** Jenkins invokes the Ansible playbook from the Ansible Control Node. The playbook transfers the WAR artifact and Dockerfile to the Docker Host, builds the Docker image, pushes it to Docker Hub, copies the Kubernetes manifest to the EKS Management Host and deploys the application to Amazon EKS.

Configured Jenkins credentials to securely provide Docker Hub authentication details during pipeline execution.

### Step 8: Execute and Verify CI/CD Pipeline

Triggered the Jenkins pipeline and verified the execution of all stages.

- Verified successful GitHub source code retrieval.
- Verified Maven build completion and WAR artifact generation.
- Verified Ansible connectivity and playbook execution.
- Verified Docker image creation on the Docker Host.
- Verified successful image publishing to Docker Hub.
- Verified Kubernetes deployment on the Amazon EKS cluster.
- Checked application pods, deployments and services using kubectl commands.
- Verified application accessibility through the Kubernetes LoadBalancer service.

![Overall Process](process.png)

### Final Outcome

Implemented an automated CI/CD workflow integrating Jenkins, GitHub, Maven, Ansible, Docker and Amazon EKS. The implementation distributes build and deployment responsibilities across dedicated infrastructure nodes and automates application packaging, container image publishing and Kubernetes deployment through a Jenkins pipeline.

After completing the project, unused AWS resources such as EC2 instances, Load Balancers, NAT Gateways, EBS Volumes and Network Interfaces should be reviewed and cleaned up to avoid unnecessary AWS charges.

Terminate the EC2 instances if they are no longer required.
Also check for remaining AWS resources such as:

- Load Balancers
- NAT Gateways
- EBS Volumes
- Network Interfaces
- Security Groups

This helps prevent unnecessary AWS charges.

# Project architecture

The developer pushes the source to GitHub. Jenkins checks out the repository and runs the five-stage pipeline: Maven build, Docker image build, Docker Hub push and Kubernetes deployment (including the checkout stage).

```mermaid
flowchart TD
    A[GitHub] --> B[Jenkins]
    B --> C[Maven package]
    C --> D[Docker build]
    D --> E[Docker Hub]
    E --> F[Amazon EKS]
    F --> G[Deployment]
    G --> H[Pods]
    H --> I[LoadBalancer Service]
```

The Kubernetes Deployment runs two replicas of the Tomcat container. The Service exposes port 80 and forwards traffic to container port 8080.

# AWS EKS setup and Jenkins access

This guide organises the management-host and Jenkins-host workflow from the supplied notes.

## 1. EKS management host

Launch an Ubuntu EC2 management host and install AWS CLI v2, `kubectl` compatible with the EKS Kubernetes version, and `eksctl`. Use current official AWS installation instructions rather than relying on the old version-pinned `kubectl` download URL in historical notes.

Verify:

```bash
aws --version
kubectl version --client
eksctl version
```

## 2. IAM role

The notes attach an EC2 IAM role to both the EKS management host and Jenkins host. Prefer IAM roles over storing AWS access keys locally.

**Security correction:** Do not use `AdministratorAccess` as the default. Cluster provisioning and application deployment require different permissions. Use scoped permissions for cluster creation, and grant the Jenkins role only the AWS/EKS access needed for deployment. Authorise the Jenkins role in EKS and grant the necessary Kubernetes permissions.

The role name in the notes was `eksroleec2`; use your own role name if recreating the lab. Never publish account IDs, role ARNs or credentials.

## 3. Create an EKS cluster

Choose a currently supported Kubernetes version, region, instance type and availability zones. Verify regional availability and costs before creating resources.

```bash
eksctl create cluster \
  --name YOUR_CLUSTER_NAME \
  --region ap-south-1 \
  --node-type YOUR_SUPPORTED_INSTANCE_TYPE \
  --nodes 2 \
  --zones YOUR_AZ_1,YOUR_AZ_2
```

Check:

```bash
kubectl get nodes
```

## 4. Configure Jenkins to access EKS

Install AWS CLI v2 and a compatible `kubectl` on Jenkins. Attach an IAM role to the Jenkins EC2 instance, authorise that role in EKS, and configure kubeconfig:

```bash
aws eks update-kubeconfig --region ap-south-1 --name YOUR_CLUSTER_NAME
kubectl get nodes
```

The historical notes also describe copying `.kube/config` from the management host into `/var/lib/jenkins`. Prefer the IAM-role-based method. Never commit kubeconfig files to GitHub.

## 5. Deploy and verify

```bash
kubectl get nodes
kubectl get deployments
kubectl get pods
kubectl get services
kubectl rollout status deployment/maven-web-app
```

The Service is `type: LoadBalancer`; its external hostname/address depends on the AWS load-balancer integration and subnet configuration.

## 6. Cleanup

```bash
kubectl delete -f kubernetes/
eksctl delete cluster --name YOUR_CLUSTER_NAME --region ap-south-1
```

Check for leftover EC2 instances, load balancers, NAT gateways, EBS volumes, network interfaces and other billable resources.

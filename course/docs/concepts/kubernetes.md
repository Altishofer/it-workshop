# Kubernetes

**Kubernetes** (K8s) runs many containers on many servers and keeps them running: it starts copies, replaces broken ones, spreads them over servers and rolls out new versions.

We did not build a Kubernetes cluster: it adds cost and complexity without changing what you need to understand. Our setup does the same jobs with simpler AWS services:

| Job | In our course | In Kubernetes |
|---|---|---|
| Run several copies of a container | ECS service with `app_copies` | Deployment with replicas |
| Replace a broken copy | ECS with health checks (session 9) | Liveness probe |
| Send visitors to healthy copies | Application load balancer | Service and Ingress |
| Package the configuration | Terraform | Helm charts, YAML manifests |

Kubernetes is offered by every cloud: **EKS** (AWS), **AKS** (Azure), **GKE** (Google). **OpenShift** is Red Hat's version, common in large companies.

**In a CV:** Kubernetes experience is valuable and takes time to learn. "Used Kubernetes" (deployed to it) is different from "operated Kubernetes clusters" (ran the platform).

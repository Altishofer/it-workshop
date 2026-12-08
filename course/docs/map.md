# The whole system on one page

```mermaid
flowchart LR
  subgraph You
    B[Browser or phone]
    CS[Codespace: VS Code in the browser]
  end
  subgraph GitHub
    R[Repository: code, tests, Terraform]
    P[Pipeline: GitHub Actions]
  end
  subgraph AWS
    CF[CloudFront CDN + WAF firewall]
    S3[(Private bucket: React frontend)]
    ALB[Internal load balancer]
    ECS[API containers x2]
    RDS[(PostgreSQL database)]
    SM[Secrets store]
    LOG[Logs]
    ECR[(Image registry)]
  end
  CS -- "git push (session 2)" --> R
  R -- "pull request: tests (session 5)" --> P
  P -- "image (session 7)" --> ECR
  P -- "ship: test, then prod (session 8)" --> ECS
  P -- frontend --> S3
  B -- HTTPS --> CF
  CF -- "pages (session 6)" --> S3
  CF -- "/api/* (session 1)" --> ALB --> ECS
  ECS -- "SQL (session 4)" --> RDS
  ECS --> SM
  ECS --> LOG
  ECR --> ECS
```

| Box | What it does | Session |
|---|---|---|
| Codespace | Your workplace: editor, terminal and all tools in the browser. | 1 |
| Repository | All code, tests and the cloud setup, with every version. | 2 |
| API containers | The backend: the REST API in Python, two copies for safety. | 1, 3, 7 |
| PostgreSQL database | Stores the todos; managed by AWS with daily backups. | 4 |
| Pipeline | Tests every change and ships it, first to test, then to production. | 5, 8 |
| React frontend | The screen in the browser; files in a private storage bucket. | 6 |
| Image registry | Stores the container images the pipeline builds. | 7 |
| CloudFront and WAF | The front door: HTTPS, fast delivery, blocks attacks. | 8, 9 |
| Load balancer | Sends visitors to healthy API copies only. | 8, 9 |
| Secrets store | Keeps the database password; only the API may read it. | 8 |
| Logs | What the API and the firewall did, for finding problems. | 3, 9 |

Everything exists twice: a **test stage** and a **production stage**. Only the registry is shared, so production runs exactly the image that was tested.

## Architecture diagram

```mermaid
flowchart LR
  U[Browser] -->|HTTPS| CF[CloudFront + WAF]
  CF -->|origin access control| S3[(Private frontend bucket)]
  CF -->|/api/* via VPC origin| ALB[Internal load balancer]
  subgraph VPC["Private network (VPC), private subnets"]
    ALB --> ECS[ECS Fargate: API x2]
    ECS --> RDS[(RDS PostgreSQL)]
  end
  ECS --> SM[Secrets Manager]
  GH[GitHub Actions] -->|OIDC role per stage| ECR[(Shared ECR)] --> ECS
```

Abbreviations: **WAF** web application firewall, **VPC** virtual private cloud, **ECS** Elastic Container Service, **RDS** Relational Database Service, **ECR** Elastic Container Registry, **OIDC** OpenID Connect (GitHub's login to AWS without a stored password).

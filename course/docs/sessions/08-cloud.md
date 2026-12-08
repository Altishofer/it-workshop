# Session 8: Cloud architecture and the first rollout

**Time:** 1 hour. **Start:** `scripts/catch-up.sh 07` (from now on only `infra/` changes). **Result:** your change runs on a public HTTPS address, first on the test stage, then in production.

## Videos

- [What is Cloud Computing?](https://www.youtube.com/watch?v=mxT233EdY5c) (Amazon Web Services).
- [Terraform in 100 Seconds](https://www.youtube.com/watch?v=tomUWcQ0P3k) (Fireship).

## Goals

- You can walk through the [map of the whole system](../map.md) and say what each box does.
- You read **infrastructure as code** (IaC): the cloud setup is written in **Terraform** files in `infra/`, kept in Git like the app.
- You see **continuous delivery**: a merged change is tested, shipped to the **test stage**, and shipped to **production** only after someone approves.

## Exercise

1. **Tour (20 minutes).** Open the [map](../map.md). Your facilitator opens the AWS console (Amazon Web Services, the cloud provider) and shows each box: CloudFront, the firewall, the load balancer, the containers, the database, the secrets store, the logs.
2. **Change the infrastructure.** Open `infra/envs/test/main.tf` and change `app_copies = 2` to `app_copies = 3`. Your facilitator runs `terraform plan`: read the plan together (`~` means *change*). Then `terraform apply`. In the console a third copy of the API starts.
3. **Ship an app change.** Create a branch, open `work/frontend-react/src/App.jsx` and change the page title in `PAGE_TITLE`. Push, open a pull request, wait for the green tests, merge.
4. **Watch the pipeline.** On GitHub, open **Actions → Deploy**: tests, then *Ship to test*. Open the test address. Then the run waits: you approve *Ship to production*. Open the production address on your phone.

!!! note "A playground limit"
    Your browser talks HTTPS to CloudFront. Behind CloudFront, the request travels as plain HTTP inside AWS to the load balancer, because the course has no domain name of its own. A production system would use its own domain and certificate for that hop too.

## Planned failure

Change `vpc_cidr` in `infra/envs/test/main.tf` (the address range of the private network). The plan now says **must be replaced** for the network and nearly everything in it: Terraform would delete and rebuild them, with the database. Your facilitator does **not** apply. Put the value back. Reading the plan before applying is the safety net.

## CV words

AWS, Azure, GCP, cloud, region, Terraform, IaC, CloudFormation, Pulumi, CDN, load balancer, staging, production, continuous delivery, DevOps. See the [CV words card for session 8](../cards/08-cloud.md).

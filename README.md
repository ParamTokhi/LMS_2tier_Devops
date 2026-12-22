# 2-Tier Library Management System on AWS (DevOps Project)

A Flask + MySQL web application deployed on AWS using Docker, Terraform and a GitHub Actions CI/CD pipeline.

![Application running on AWS](docs/screenshots/live-site.png)

*The application running on an AWS EC2 server (opened through the server's public IP).*


## About this project

The application is an existing open-source Flask app. This repository contains my DevOps work around it:

- Containerizing the app with Docker and Docker Compose
- Building the AWS infrastructure with Terraform
- Creating a CI/CD pipeline with GitHub Actions
- Deploying and troubleshooting the app on AWS

I did not change the application code or the database content.

## Architecture

![View the architecture diagram](docs/screenshots/architecture.png)

- A custom VPC with one public subnet and two private subnets.
- The EC2 server (public subnet) runs the app in a Docker container. Users reach it on port 80.
- The MySQL database runs on Amazon RDS in the private subnets and is not reachable from the internet.
- The database security group allows port 3306 only from the app's security group.
- The Docker image is stored in Amazon ECR.
- The EC2 server uses an IAM role to pull images from ECR, so no AWS keys are stored on it.

## Tools used and why

| Tool | Why I used it |
|---|---|
| Docker and Docker Compose | The app runs the same way on my laptop and on the server |
| Terraform | The infrastructure is written as code, so it can be created and destroyed repeatedly |
| GitHub Actions | Builds, checks and deploys automatically |
| AWS EC2, RDS, VPC | Server, managed MySQL database and private network |
| AWS ECR | Stores the Docker images inside my AWS account |
| AWS IAM | Gives each part only the permission it needs |
| Linux, Git | Working on the server and tracking changes |

## CI/CD pipeline

The pipeline is defined in `.github/workflows/cicd.yml`.

1. **Push to any branch or open a pull request:** the `build` job builds the Docker image. If the build fails, the pipeline stops.
2. **Merge to `master`:** after `build` passes, the `deploy` job runs.
3. The `deploy` job logs in to AWS, builds the image, pushes it to ECR with the commit ID as the tag, connects to the EC2 server over SSH, pulls the new image and restarts the container.
4. On branches and pull requests the `deploy` job is skipped, so unreviewed code never reaches the server.

![View a successful pipeline run](docs/screenshots/pipeline.png)

More screenshots: [docs/screenshots](docs/screenshots)

## Security choices

- Passwords and keys are stored in GitHub Secrets, never in the repository.
- The pipeline uses a separate IAM user that can only push to one ECR repository.
- The server uses an IAM role (pull-only) instead of stored keys.
- The database is in private subnets.
- Known trade-off: SSH (port 22) is open to the internet so GitHub Actions can connect, and it is protected only by the key pair. A future improvement is AWS Systems Manager.

## How to run it

### Locally with Docker Compose

```bash
git clone https://github.com/ParamTokhi/LMS_2tier_Devops.git
cd LMS_2tier_Devops
cp .env.example .env
# edit .env and fill in the values
docker compose up -d --build
```

Open `http://localhost:5000`.

### On AWS

1. In the `terraform` folder, create a `terraform.tfvars` file with `key_name`, `my_ip` and `db_password`.
2. Run `terraform init`, then `terraform apply`.
3. Update the GitHub Secrets `EC2_HOST` and `MYSQL_HOST` with the values from `terraform output`.
4. On the EC2 server, load `db/lms.sql` and then `db/02-verify-default.sql` into the RDS database.
5. Merge a change to `master` so the pipeline builds and deploys the app.
6. Open `http://<EC2 public IP>`.
7. When finished, run `terraform destroy` to avoid cost.

Required GitHub Secrets: `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `EC2_HOST`, `EC2_SSH_KEY`, `MYSQL_HOST`, `MYSQL_USER`, `MYSQL_PASSWORD`, `MYSQL_DB`, `SECRET_KEY`.

## Challenge and how I solved it

| Problem | Cause | Fix |
|---|---|---|
| Login blocked by email verification | The app wanted an email to be verified | Disabled the mailer and set the default of `verify` to 1 with an SQL file |

## Future improvements

- Automated MySQL backups to S3 with a tested restore
- CloudWatch logs and alarms

## Cost note

The AWS resources are destroyed after each session to avoid cost, so there is no live link. See the demo video above.
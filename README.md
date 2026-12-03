# Reproducible Nginx infrastructure

This lab answers a practical operations question: can a web server be rebuilt from source after its container and network disappear? Terraform provisions the local Docker resources. Ansible configures and hardens Ubuntu and Nginx. Python and Bash check the result from outside the container.

The local lab was destroyed and rebuilt. In one trial the interval from starting the creation plan to receiving the expected HTTP response was **542 seconds**, including package downloads and configuration. The AWS design is independently validated with three mocked plan tests. [Measurement details](docs/results.md)

```mermaid
flowchart LR
    TF[Terraform] -->|local Docker API| D[Network and Ubuntu container]
    A[Ansible common, security and nginx roles] -->|Docker connection| D
    D --> N[Nginx worker]
    P[Ubuntu diagnostics] -->|HTTP via loopback port 18081| N
    P -->|inspect process and container state| D
```

## Reproduce the local deployment

Use Ubuntu Linux or WSL 2 with access to a Linux Docker daemon at `/var/run/docker.sock`. The tested toolchain used Python 3.14, Terraform 1.17.2, Docker Engine 29.9.1 and Ansible Core 2.22.0. Allow space for the pinned Ubuntu image and package indexes. The first run downloads packages.

From a fresh checkout:

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements-dev.txt
terraform -chdir=terraform-local init
terraform -chdir=terraform-local validate
terraform -chdir=terraform-local plan -out=lab.tfplan
terraform -chdir=terraform-local apply lab.tfplan
cd terraform-local
ansible-playbook -i ansible/local.yml ansible/configure.yml
curl -i http://127.0.0.1:18081/
ansible-playbook -i ansible/local.yml ansible/configure.yml
cd ..
```

The first play boots Python in the container, updates Ubuntu packages, creates a non-login worker account and validates the Nginx configuration before installing it. A handler reloads Nginx when its configuration changes. A healthy request returns HTTP 200 and `Portfolio Docker lab is healthy`. An immediate repeat should report zero changes.

## What to inspect

| Path | Purpose |
|---|---|
| `terraform-local/` | Docker provider, pinned Ubuntu image, dedicated network and loopback port mapping |
| `terraform-local/ansible/` | Container inventory, reusable roles, landing-page template and reload handler |
| `terraform/` | Separate AWS network and Ubuntu EC2 design for Frankfurt, with mocked tests |
| `scripts/health_check.py` | Timestamped JSON including host resource use, container state, HTTP status and expected body |
| `scripts/system_report.sh` | Human-readable Linux capacity and service checks |
| `lab/nginx/` | Earlier user-owned systemd exercise on port 18080 |
| `docs/` | [Linux troubleshooting runbook](docs/linux-practice.md) and [actual results](docs/results.md) |

## Verify health and hardening

```bash
python -m pytest -q
python scripts/health_check.py
bash scripts/system_report.sh
curl -I http://127.0.0.1:18081/
curl -i -X POST http://127.0.0.1:18081/
docker port portfolio-p1-web
terraform -chdir=terraform-local plan -detailed-exitcode
```

Both diagnostics return zero when the lab is healthy and one when the container stops. CPU, memory and disk usage describe the Ubuntu observer. The HTTP probe checks the response body as well as status. Nginx permits GET and HEAD and returns 403 to POST. Its worker uses the locked `portfolio-web` account and can read the page. Only the root master can read the service configuration. Access to the Docker socket remains privileged.

If Docker commands time out, check `docker version` for both client and server. In WSL, verify Docker Desktop integration for the specific distribution. A refused connection on port 18081 can also mean the container is waiting for Ansible to publish its configuration.

## AWS design

The separate AWS module describes a VPC, subnet, internet gateway, routes and an Ubuntu 24.04 EC2 instance selected from Canonical's images. The security group limits SSH to one administrator IPv4 /32 and optionally permits HTTP from the same address. The root volume is encrypted and EC2 metadata requires IMDSv2. Provider versions are locked in both modules.

```bash
terraform -chdir=terraform init -backend=false
terraform -chdir=terraform fmt -check -recursive
terraform -chdir=terraform validate
terraform -chdir=terraform test
```

These tests need no AWS credentials. Actual provisioning would require a separately reviewed plan, temporary credentials, cost review and approval. The measured timings in this repository come from Docker.

## Cleanup

Review `terraform -chdir=terraform-local plan -destroy` before running `terraform -chdir=terraform-local destroy`. The lab container and bridge network are removed and Terraform releases its image reference. The image remains in Docker's cache. Container-local changes disappear. Source, example configuration and results stay in Git; live plans, state and real inventory are ignored.

![Sanitized health report from the rebuilt local service](docs/health-check.png)

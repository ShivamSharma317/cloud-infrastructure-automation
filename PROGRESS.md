# Milestones

- [x] Initialize and verify the WSL toolchain and local repository.
- [x] Diagnose and recover Nginx in a user-owned Linux service.
- [x] Validate the AWS design with three mocked Terraform plans.
- [x] Provision the local Docker deployment with Terraform.
- [x] Configure and harden Nginx with Ansible roles.
- [x] Verify eight diagnostic tests and a controlled service outage.
- [x] Destroy and rebuild the local network and container. Verify HTTP 200, zero changed tasks on repeat and zero Terraform drift.

The live deployment target chosen for this project is local Docker. AWS was modeled and mock-tested. [Measured results](docs/results.md)

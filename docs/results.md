# Measured results

## Local Docker deployment on 2026-11-30

One trial from the Desktop repository in Ubuntu WSL 2 used Docker Engine 29.9.1, Terraform 1.17.2 and Docker provider 3.9.0. Bash timed each command separately. Terraform apply took 14.843 s with the Ubuntu 24.04 image already cached and the plan already saved. It added three managed resources (image, bridge network and container). The first Ansible playbook run included package downloads, took 328.597 s and reported four changes including its handler. The same playbook immediately ran again in 19.881 s with three tasks OK, zero changes and zero failures. Curl returned HTTP 200 and the expected greeting at 127.0.0.1:18081. A final Terraform plan reported zero drift. Destruction and fresh recreation were not exercised in this trial.

On 2026-11-25, one controlled trial in Ubuntu 26.04.1 LTS on WSL 2 used the user-owned Nginx service and a loopback HTTP client. Baseline returned HTTP 200. After a deliberate stop, systemd reported inactive, the port had zero listeners and curl exited 7. After starting the service, HTTP returned 200 and systemd reported active.

Elapsed time from immediately before issuing the start command to a confirmed successful HTTP request was 131 ms using GNU date nanosecond timestamps. This measures local recovery after an operator-issued start and includes command overhead. One trial supports reporting the observation only. AWS provisioning, configuration and repeatability measurements are pending.

The learner independently reproduced the failed connection (exit 7, no listening socket) and restored HTTP 200. The second trial was untimed.

On 2026-11-25, Terraform 1.17.2 with hashicorp/aws 6.74.0 passed recursive formatting and validation. All three mocked plan tests passed: SSH only by default, optional administrator-only HTTP, and rejection of unrestricted SSH. The default-case test also checks encrypted root storage and IMDSv2. Live provisioning time and connectivity are unmeasured.

On 2026-11-30 the learner reproduced the original three-task play with zero changes and zero failures. After splitting it into common, security and nginx roles, the first static-page configuration returned HTTP 500 despite passing syntax validation. Using try_files to select the rendered page restored HTTP 200 and the expected greeting. The final repeat run reported five tasks OK, zero changes, zero unreachable hosts and zero failures. Ansible lint passed on six files. Process inspection showed Nginx master UID 0 and worker UID 999 (portfolio-web).

P1.4 on 2026-11-30: One live trial returned 200 for GET and HEAD, and 403 for POST, PUT and DELETE on the local landing page. The server header omitted the version. Tests executed as portfolio-web confirmed the configuration was unreadable and the landing page readable but unwritable. The package upgrade simulation went from four pending to zero after applying upgrades. Restarting the lab container briefly refused the first request, then returned HTTP 200 on retry. Final playbook recap: ok=6, changed=0, failed=0. Ansible lint passed.

P1.5 on 2026-11-30: Eight mocked Python tests passed in 0.30 s. Bash syntax validation and the healthy Bash report through Ansible's local connection passed. In one controlled Docker stop/start trial, both probes exited 0 before stopping, 1 during the outage, and 0 after recovery. During the outage Python reported exited, null HTTP status and healthy=false. After restart the probe confirmed the expected greeting, Nginx as PID 1 and HTTP 200.

P1.6 acceptance review: Three mocked AWS plan tests and eight Python tests passed. Both modules passed recursive formatting and validation. The live health report returned HTTP 200 and healthy=true, and the Docker plan found zero drift. The teardown preview counted three Terraform resources. The subsequent rebuild is recorded below.

## Clean rebuild and acceptance

One local trial on December 2 removed the Terraform-managed container, bridge and image reference, verified container and network removal, and recreated all three resources. The downloaded base image remained cached. From the start of the creation plan through configuration and the successful HTTP check, elapsed wall time was **542 seconds**. The first play reported seven changes including its handler.

On December 3 the rebuilt deployment returned HTTP 200 and the expected greeting. An immediate Ansible repeat reported six tasks OK, zero changed and zero failed. Terraform reported no drift. All eight Python tests passed.

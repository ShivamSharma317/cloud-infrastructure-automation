# Progress

- [x] Initialize local repository on main.
- [x] Verify shared Ubuntu toolchain and Docker.
- [x] P1.1 tested one local Nginx outage and recovery. Learner independently reproduced curl exit 7 and HTTP 200 after recovery.
- [x] P1.2 local checkpoint. Learner confirmed the Desktop test run. Three mocked plan tests passed.
- [x] P1.2 live deployment uses local Docker. Three Terraform resources applied and the subsequent plan reported no changes.
- [x] Initial local Ansible configuration served HTTP 200 and the second run changed zero tasks. See docs/results.md.
- [x] Learner reproduced the original playbook with three tasks OK and zero changes or failures. HTTP independently verified by tutor.
- [x] P1.3 local roles passed syntax and lint checks, HTTP 200 and a repeat run with five tasks OK and zero changes. Worker UID 999 verified.
- Learner requested moving on after tutor verification of P1.3.
- [ ] Implement and test project milestones from the portfolio guide.
- [ ] Document measured results and reproduction steps.

## P1.4 local hardening, 2026-11-30

- [x] Tested loopback port binding, HTTP method restrictions, worker file permissions and locked password. Applied Ubuntu package upgrades. Restarted the lab container and verified HTTP 200. Final Ansible repeat had six tasks OK and zero changes or failures.
- [ ] Reproduce the allowed and denied requests. Next milestone is P1.5 Python and Bash diagnostics.

## P1.5 diagnostics, 2026-11-30

- [x] Implemented Python JSON and Bash terminal reports. Eight mocked tests passed. Both scripts detected a controlled outage and passed after restoring the lab.
- [x] Learner confirmed the healthy diagnostics checkpoint.

## P1.6 acceptance review

- [x] Both modules passed formatting and validation, three mocked AWS plans passed, and eight Python tests passed. The live Docker endpoint returned HTTP 200 and Terraform found zero drift.
- [x] Reviewed the local teardown preview. It contains the lab container, network and managed image reference. Docker retains the cached image. The container has no mounted volumes and is the network?s only attached container.
- [ ] Obtain permission before teardown, then verify removal, recreate from the runbook and retest.

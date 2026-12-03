mock_provider "aws" {}
variables {
  ssh_public_key_path = "tests/mock.pub"
  admin_cidr          = "192.0.2.10/32"
}
run "ssh_only" {
  command = plan
  assert {
    condition     = length(aws_security_group.lab.ingress) == 1 && alltrue([for rule in aws_security_group.lab.ingress : rule.from_port == 22 && rule.to_port == 22 && contains(rule.cidr_blocks, var.admin_cidr)])
    error_message = "Default ingress must be administrator SSH only."
  }
  assert {
    condition     = aws_instance.lab.root_block_device[0].encrypted && aws_instance.lab.metadata_options[0].http_tokens == "required"
    error_message = "Require encrypted storage and IMDSv2."
  }
}
run "optional_http" {
  command = plan
  variables { enable_http = true }
  assert {
    condition     = toset([for rule in aws_security_group.lab.ingress : rule.from_port]) == toset([22, 80]) && alltrue([for rule in aws_security_group.lab.ingress : rule.cidr_blocks == tolist([var.admin_cidr])])
    error_message = "Both ports must be administrator-only."
  }
}
run "reject_open_ssh" {
  command = plan
  variables { admin_cidr = "0.0.0.0/0" }
  expect_failures = [var.admin_cidr]
}

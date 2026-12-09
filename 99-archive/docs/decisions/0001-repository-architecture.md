# ADR 0001: Repository architecture

- Date: 2026-12-08
- Status: accepted

## Context

The repository must eventually cover Xubuntu desktop, other Ubuntu flavors, Ubuntu Server, and other distributions. The first target is one fresh Xubuntu 26.04 desktop. A framework such as Ansible would add a dependency, a control node, and a learning curve for a single-user workstation. A flat folder of shell scripts would not separate shared mechanics from distribution decisions.

## Decision

Use a small Bash CLI with three layers:

1. `bin/formato` for orchestration.
2. `lib/` for shared mechanics that do not know a distribution.
3. `profiles/<os>-<version>-<role>/` for distribution, version, and role decisions.

A profile is a directory, not a branch in shared code. Steps are numbered shell files with a fixed contract. Package names live in text files that both install and verify read.

## Consequences

- The code is inspectable by a single engineer and runs from a cloned repository with no extra runtime.
- Adding a profile does not risk the working one.
- There is no declarative state engine. Idempotency is a discipline enforced by helpers and tests.
- Fleet management would outgrow this design. That is not a Phase 1 requirement.
- Bash portability matters for `plan` on macOS. The target uses Bash 5, but helpers stay compatible with Bash 3.2 where practical.

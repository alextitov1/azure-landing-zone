
## About

This repository is a multi-cloud landing zone, modelled on a mid-size organization.

In a real company, cloud infrastructure is made of many connected parts. Different teams own different parts, and each comes with its own guardrails. Rebuilding even a small piece of this by hand is slow and hard.

I use this repository to prototype and test new ideas. The code is split the way a real organization splits ownership and duties, so experiments stay close to reality. The code lets me rebuild the environment quickly and with little effort.

Everything is written in Terraform. State lives in HCP Terraform, and its VCS integration deploys changes automatically.


## Links

- [HCP Terraform bootstrap (tier 0)](./bootstrap/HCP/README.md)
- [HCP Terraform projects and workspaces (tier 1)](./HCP/README.md)

- [Entra ID tenant bootstrap (tier 0)](./bootstrap/Azure/README.md)
- [Entra ID tenants (tier 1)](./entraid/README.md)

- [Scripts: destroy the paid resources while the lab is idle](./scripts/README.md)


## Azure 

### Architecture

- ![Azure landing zone diagram](./docs/pics/azure-landing-zone.drawio.svg)

### Best practices


- [Cloud Adoption Framework (CAF)](https://learn.microsoft.com/azure/cloud-adoption-framework/overview) guides organization-wide Azure adoption, including strategy, planning, governance, security, and management.
- [Azure landing zones](https://learn.microsoft.com/azure/cloud-adoption-framework/ready/landing-zone/) provide a foundation for governing, securing, and scaling Azure workloads. They are part of CAF.
- [Well-Architected Framework (WAF)](https://learn.microsoft.com/azure/well-architected/pillars) helps assess individual workloads across reliability, security, cost optimization, operational excellence, and performance efficiency.
- [Microsoft Cloud Security Benchmark](https://learn.microsoft.com/security/benchmark/azure/introduction) provides security controls and guidance, including mappings to industry frameworks such as CIS and NIST.
- [Azure Advisor](https://learn.microsoft.com/azure/advisor/) gives recommendations based on deployed resources and usage.


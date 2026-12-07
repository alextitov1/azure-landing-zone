# Workloads

Tier-2 workloads: the applications that run in the landing zone. Each workload has its own directory, HCP
Terraform workspace and OIDC identities. Its pipeline has **Contributor on its own resource group only** (and,
where a workload needs it, the right to join its own subnet). It cannot assign roles or change the subscription,
the network or other workloads.

| Directory | HCP Terraform workspace | Resource group |
|---|---|---|
| `cortex/` | `4esnok_vs_azure_cortex_r2` | `rg-cortex-dev-nzn-01` |
| `jumpbox/` | `4esnok_vs_azure_jumpbox_r2` | `rg-jumpbox-dev-nzn-01` |
| `ls260/` | `4esnok_vs_azure_ls260_r2` | `rg-ls260-dev-nzn-01` |

## Layout

```
<workload>/
├── README.md
├── config/<environment>.yaml   # what the workload owns: subscription, location, names, resource group
└── terraform/                  # working directory of the workspace
```

## Platform IDs

A workload never hardcodes IDs of resources it does not own. Platform workspaces publish them as outputs and
share their state with the workloads listed in their `remote_state`
(`HCP/config.yaml`). The workload reads them with `data "tfe_outputs"`:

| Workspace | Outputs |
|---|---|
| `4esnok_vs_azure_networking_r1` | `subnets` (`"<vnet>/<subnet>"` => ID), `reservations` (`"<spoke>/<name>"` => address prefix reserved in IPAM), `vnets`, `private_dns_zone_ids` (zone name => ID), `public_dns_zones` (zone name => ID, resource group, name servers), `resource_group_id` |
| `4esnok_vs_azure_mgmt_r1` | `log_analytics_workspace_id`, `azure_monitor_workspace_id`, `private_link_scope_id`, `resource_group_id` |

## Adding a workload

| Step | File | What |
|---|---|---|
| 1 | `entraid/tenants/4esnok_vs/config.yaml` | Applications `sp-hcp-4esnok-su-<workload>-t2-plan-r0` / `-apply-r0` (federated credentials for the workspace), user group `sg-az-<workload>-contributor-t2` |
| 2 | `HCP/config.yaml` | Workspace `4esnok_vs_azure_<workload>_r2`, and the workload in `remote_state.workspaces` of the platform workspaces it reads |
| 3 | `ESLZ/governance/subscriptions/landingzone-<workload>.yaml` | The landing zone ([subscription vending](../governance/README.md#subscriptions)): resource group `rg-<workload>-<env>-<region>-01` with Reader for the plan application, Contributor for the apply application and the user group; the `resource_providers` the workload deploys; `managed_identities` with their role assignments, if the workload needs identities with roles (its pipeline cannot assign roles) |
| 4 | `ESLZ/connectivity/config/network.yaml` | A spoke for the workload, if it needs a network, with the apply application (and any managed identity of step 3 that must join, such as an AKS control plane) in `consumers` of each subnet it attaches NICs or private endpoints to (see `ESLZ/connectivity/README.md`), and `reservations` for ranges it uses outside the VNet. For a private endpoint of a new service: its zone in `private_dns_zones`, and its policy in `Deploy-PrivateLink-DNS` (`ESLZ/governance/alz-lib`) |
| 5 | `ESLZ/workloads/<workload>/` | Copy `cortex/` and rename |

**Merge order.** Steps 1 and 2 can go in one merge: tier 1 runs again after the Entra ID workspace has created
the applications. Merge step 3 (and 4) after that, because role assignments and subnet consumers name the
applications. If consumers name a managed identity of step 3, merge step 4 after step 3 has applied. Merge step 5
last. Its first plan needs the resource group, its role assignments and the connectivity outputs.

Keep the applications out of `sg-az-mg4esnok-*-t1`. Those groups give users rights on `mg-4esnok`.

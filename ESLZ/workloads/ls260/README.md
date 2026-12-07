# ls260

Tier-2 workload, applied by the HCP Terraform workspace `4esnok_vs_azure_ls260_r2`. It deploys two Ubuntu 24.04 LTS
VMs in `rg-ls260-dev-nzn-01`, on the hub subnet `snet-shared`:

| Host name | Azure VM name | Size |
|---|---|---|
| `control-plane` | `vm-ls260-dev-nzn-01` | `Standard_B2as_v2` (2 vCPU, 8 GiB) |
| `workernode` | `vm-ls260-dev-nzn-02` | `Standard_B2as_v2` (2 vCPU, 8 GiB) |

Configuration: `config/dev.yaml`. Terraform: `terraform/`, using the Azure Verified Module
[`avm-res-compute-virtualmachine`](https://registry.terraform.io/modules/Azure/avm-res-compute-virtualmachine/azurerm).
Each VM has a 64 GiB Standard SSD OS disk, Trusted Launch, automatic platform patching, a public IP for inbound SSH
and outbound internet access, and a system-assigned managed identity for Entra ID SSH sign-in.

## What comes from the platform

The workload pipeline has Contributor on its resource group only, so it cannot assign roles or change the network.
Everything else is created by the platform workspaces:

| What | Created by | Read by ls260 |
|---|---|---|
| Resource group `rg-ls260-dev-nzn-01`, Reader for plan, Contributor for apply, and Virtual Machine Administrator Login for the admin group | `ESLZ/governance` (`subscriptions/landingzone-ls260.yaml`) | name in `dev.yaml` |
| Subnet `snet-shared` in `vnet-hub-dev-nzn-01`, and join for the apply application | `ESLZ/connectivity` | `subnets` output |
| NSG rule allowing SSH from `60.234.52.225/32` | `ESLZ/connectivity` | applied to both VM NICs |
| Group `sg-az-ls260-admin-t2` | `entraid` (tenant config) | role assignment from governance |

**Merge order:** Entra ID and HCP workspace configuration first; then governance and connectivity; then this workload.
The first workload plan requires the resource group, its role assignment, the subnet consumer and the network output
sharing to be applied.

## Sign in

The `AADSSHLoginForLinux` extension enables Entra ID/OpenSSH certificate-based sign-in. Members of
`sg-az-ls260-admin-t2` have **Virtual Machine Administrator Login** on the resource group. Install the Azure CLI SSH
extension if needed (`az extension add --name ssh`), then connect from the allowed source address:

```sh
az ssh vm -g rg-ls260-dev-nzn-01 -n vm-ls260-dev-nzn-01
az ssh vm -g rg-ls260-dev-nzn-01 -n vm-ls260-dev-nzn-02
```

The subnet NSG permits inbound TCP 22 only from `60.234.52.225/32`. This address is published in the public
repository; change the rule in `ESLZ/connectivity/config/network.yaml` if it changes. Entra ID SSH also needs outbound
HTTPS from each VM to the Microsoft identity, RBAC and package endpoints. Password authentication is disabled. The
VM module generates a local administrator SSH key in Terraform state as required by Azure VM provisioning. It is not
exposed as a workload output; state readers could retrieve it, so protect state access. Use Entra ID for normal
sign-in.

The public IP outputs are in `terraform output servers`. Stop the VMs with `az vm deallocate` and start them with
`az vm start`, or destroy them when idle ([scripts](../../../scripts/README.md)).

**Remove ls260:** in HCP Terraform, workspace `4esnok_vs_azure_ls260_r2` → Settings → Destruction and Deletion →
Queue destroy plan.

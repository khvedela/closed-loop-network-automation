# Setup: from a clean machine to a running environment

This guide builds the whole environment: a Linux VM, the four-site Kubernetes cluster and the router backbone. Every step is scripted and every version is pinned in [`versions.env`](../versions.env), so two machines that follow it end up identical.

**Time:** about 30 minutes the first time, most of it downloads.

## What you need

| | Minimum | Used by the team |
| --- | --- | --- |
| Machine | Linux, or a Mac with Apple silicon | Mac Studio, Apple silicon |
| Memory | 16 GB for the 4-router lab, 32 GB for 8 routers | 128 GB |
| CPU | 8 cores | |
| Disk | 30 GB free | |

Everything runs inside one Linux VM. The Kubernetes nodes (kind) and the routers (containerlab) are containers in that VM's Docker, on the same host, which is what lets the sites be wired to the routers later (KAN-9).

## 1. Create the Linux VM

**On a Mac:** containerlab needs a Linux kernel, so use a Linux VM. [OrbStack](https://orbstack.dev/) is the option the containerlab docs recommend for Apple silicon; [Colima](https://github.com/abiosoft/colima) or [UTM](https://mac.getutm.app/) also work.

```bash
brew install orbstack          # skip if OrbStack is already installed; then open the app once
orb create ubuntu clab         # an arm64 Ubuntu VM named "clab"
orb -m clab                    # open a shell in it; every later command runs here
```

**On Linux:** skip this step and run everything directly on the host.

## 2. Install Docker and containerlab (inside the VM)

```bash
curl -sL https://containerlab.dev/setup | sudo -E bash -s "all"
exit                           # log out and back in so your user can use Docker
orb -m clab
```

## 3. Get the repository

```bash
git clone https://github.com/khvedela/closed-loop-network-automation
cd closed-loop-network-automation
make doctor                    # shows what is installed and what is missing
```

## 4. Build the environment

```bash
make up
```

`make up` runs these steps in order; each can also be run alone and is safe to re-run:

| Step | Command | What it does |
| --- | --- | --- |
| Tools | `make tools` | Installs kind, kubectl and helm at the pinned versions |
| Cluster | `make cluster` | Creates the cluster: 1 control plane and 4 workers labelled `edgeA`, `edgeB`, `fog`, `cloud` |
| Add-ons | `make addons` | Installs metrics-server, Chaos Mesh, Argo CD, and applies the latency targets |
| Backbone | `make lab` | Starts the 4 SR Linux routers and sets the link delays |
| Check | `make verify` | Checks labels, pod placement and latency targets; fails loudly if one is wrong |

## 5. Daily use

| Command | When |
| --- | --- |
| `make status` | See what is running |
| `make argocd` | Open the Argo CD web UI; prints the login and the address |
| `make verify` | After any change to the cluster |
| `make lab-down`, `make lab` | Rebuild the backbone from scratch |
| `make down` | Remove everything; `make up` brings it back identically |
| `make lint` | Before pushing: same shell and YAML checks as CI |

## Troubleshooting

| Symptom | Cause | Fix |
| --- | --- | --- |
| `Run this inside the Linux VM` | Command ran on macOS | `orb -m clab`, then retry |
| `Docker is installed but ... cannot use it` | Docker group not active yet | `exit`, then `orb -m clab` |
| `make doctor` shows `differs` | A tool is not at the pinned version | `make tools` |
| A worker has no site label | Cluster created by an older script | `make cluster` re-applies the labels |
| metrics-server never becomes ready | kind uses self-signed kubelet certificates | `make addons` adds the needed flag; re-run it |
| Routers stay in `starting` | Not enough memory | Close other VMs; each SR Linux router needs over 1 GB |

## Changing a version

Edit [`versions.env`](../versions.env), then run `make tools` (for kind, kubectl, helm), `make addons` (for add-ons) or `make lab-down && make lab` (for the router image). Commit the change so the other machine picks it up.

The Kubernetes version inside the cluster is the default of the pinned kind version.

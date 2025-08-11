# kubeman (gitops-system scaffold)

This repository is a scaffold for a self-managed ArgoCD GitOps system.
Target: local `kind` for development and AWS EKS for production with minimal changes.

Repo name: `jelical/kubeman` (you will push this repo to GitHub).

Contents:
- `bootstrap/` - scripts to bootstrap `kind` and ArgoCD (local dev)
- `charts/` - vendored Helm charts (placeholders created)
- `apps/` - ArgoCD Application manifests for system components
- `appset/` - ApplicationSet templates (static + git discovery)
- `manifests/` - plain manifests & kustomize overlays
- `cluster-scoped/` - CRDs required by system components
- `secrets/` - sample SOPS encrypted secrets (use `age` locally)
- `.gpt/tasks/conversation.json` - conversation context for future refinement

See `bootstrap/README-bootstrap.md` for how to run the bootstrap locally.

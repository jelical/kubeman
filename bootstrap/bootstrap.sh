#!/usr/bin/env bash
set -euo pipefail
# Minimal interactive bootstrap for local kind + ArgoCD
KIND_CLUSTER_NAME="kubeman-kind"
KIND_CONFIG="../kind-config.yaml"
ARGO_NAMESPACE="argocd"

echo "This bootstrap will create a local kind cluster and install minimal ArgoCD components."
read -p "Proceed? [y/N] " ans
if [[ "$ans" != "y" && "$ans" != "Y" ]]; then
  echo "Aborted."
  exit 1
fi

if ! command -v kind >/dev/null 2>&1; then
  echo "kind is not installed. Install from https://kind.sigs.k8s.io/"
  exit 1
fi

if ! kind get clusters | grep -q "^${KIND_CLUSTER_NAME}$"; then
  echo "Creating kind cluster ${KIND_CLUSTER_NAME}..."
  kind create cluster --name "${KIND_CLUSTER_NAME}" --config "${KIND_CONFIG}"
else
  echo "kind cluster ${KIND_CLUSTER_NAME} already exists."
fi

echo "Setting kubectl context to kind-${KIND_CLUSTER_NAME}..."
kubectl cluster-info --context "kind-${KIND_CLUSTER_NAME}"

echo "Applying cluster-scoped CRDs..."
kubectl apply -f ../cluster-scoped/crds.yaml || true

echo "Creating argocd namespace..."
kubectl create ns ${ARGO_NAMESPACE} || true

echo "Installing minimal ArgoCD manifests from apps/argocd/argocd-install-raw.yaml ..."
kubectl apply -n ${ARGO_NAMESPACE} -f ../apps/argocd/argocd-install-raw.yaml

echo "Waiting for argocd server deployment to be available... (120s timeout)"
kubectl -n ${ARGO_NAMESPACE} wait --for=condition=available deployment/argocd-server --timeout=120s || true

echo "Seeding initial Argo Application to let Argo adopt system apps..."
cat <<EOF | kubectl apply -n ${ARGO_NAMESPACE} -f -
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: kubeman-system
spec:
  project: default
  destination:
    server: https://kubernetes.default.svc
    namespace: default
  source:
    repoURL: 'git@github.com:jelical/kubeman.git'
    path: apps
    targetRevision: main
  syncPolicy:
    automated:
      prune: true
      selfHeal: true
EOF

echo "Bootstrap complete. ArgoCD should pick up apps from the repository."
echo "To access ArgoCD UI, you can port-forward the argocd-server service:"
echo "  kubectl port-forward svc/argocd-server -n ${ARGO_NAMESPACE} 8080:443 &"

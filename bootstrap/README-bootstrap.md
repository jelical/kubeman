# Bootstrap instructions (local kind)

Prerequisites:
- docker
- kind
- kubectl
- helm
- kustomize (optional)
- git
- sops and age
- ssh key configured to access GitHub (your account with push access to jelical/kubeman)

Steps (high level):
1. Create the GitHub repo `jelical/kubeman` (use `gh repo create jelical/kubeman --public` or via web UI).
2. Clone this scaffold or unzip the delivered archive.
3. Initialize git and push to GitHub:
   ```bash
   git init
   git remote add origin git@github.com:jelical/kubeman.git
   git add .
   git commit -m "Initial kubeman scaffold"
   git push -u origin main
   ```
4. Ensure your SSH key can push to GitHub (test `ssh -T git@github.com`).
5. Run the bootstrap script:
   ```bash
   cd bootstrap
   ./bootstrap.sh
   ```

The script will create a `kind` cluster, apply CRDs, install a minimal ArgoCD, and seed the initial Argo Application that points back to the `apps/` folder in this repo.

Note: This bootstrap script assumes the repo is already pushed to GitHub and accessible via SSH.

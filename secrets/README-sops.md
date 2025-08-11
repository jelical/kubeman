# SOPS / age setup (local)

This directory holds example encrypted secrets using SOPS and age.

Generate an age keypair locally:

  age-keygen -o ~/.config/sops/age.key
  age-keygen -y -o ~/.config/sops/age.pub ~/.config/sops/age.key

Create SOPS config in .sops.yaml to include the age public key as a recipient.

Encrypt a secret:

  sops --encrypt --age $(cat ~/.config/sops/age.pub) secrets/plain-secret.yaml > secrets/secret.enc.yaml

Don't commit your private age key to git.

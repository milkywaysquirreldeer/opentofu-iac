# Node Express.js Service

This is a basic Express.js web service to be deployed to the web using OpenTofu, Ansible, and GitHub Actions. The service itself is a simple *"Hello, world!"*-type app.

The focus is on the CI/CD pipeline:
- cloud infrastructure provisioning using OpenTofu
- app deployment as a systemd service using Ansible

Some important features:
- A multi-job workflow with the first job passing outputs to the second job
- GitHub Actions environments / secrets
- GitHub Actions OIDC-based authentication to the cloud provider

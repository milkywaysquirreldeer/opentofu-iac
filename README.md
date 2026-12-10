# OpenTofu (Terraform) IaC Projects

## [WordPress Cloud Architectures](./wordpress-cloud-architectures/)

This is a collection of modules representing the progression from a monolithic WordPress architecture into a much more resilient and scalable design.
It also includes GitHub Actions for automated infrastructure deployment.

[![Diagram montage 00](./wordpress-cloud-architectures/diagrams/wp00_montage.png)](./wordpress-cloud-architectures/)

## [Node Express.js Service](./node-express-service/)

This is a basic Express.js web service to be deployed to the web using OpenTofu, Ansible, and GitHub Actions.

The focus is on the CI/CD pipeline:
- cloud infrastructure provisioning using OpenTofu
- app deployment as a systemd service using Ansible

Some important features:
- A multi-job workflow with the first job passing outputs to the second job
- GitHub Actions environments / secrets
- GitHub Actions OIDC-based authentication to the cloud provider

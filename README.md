# NET2008 PA3 – Containerized Infrastructure Pipeline
This project analyzes web server access logs and publishes JSON and XML summaries using Docker, Terraform and Ansible.

## Requirements
- Docker Desktop, Terraform, Ansible, Python 3 and curl.
- Install the Ansible collection: `ansible-galaxy collection install community.docker`

## Usage
- Start Docker Desktop.
- Run `./run.sh` to build, deploy and verify the pipeline.
- Open `http://localhost:8800` to view the report.
- Run `./run.sh destroy` to remove the infrastructure.

Execution evidence is saved in the `evidence/` directory.

#!/usr/bin/env bash

set -euo pipefail

# Move to the project root
cd "$(dirname "$0")"

# Handle the destroy command
if [[ "${1:-}" == "destroy" ]]; then
    terraform -chdir=infra init
    terraform -chdir=infra destroy -auto-approve
    exit 0
fi

# Create the evidence directory
mkdir -p evidence

# Stage A: Build the Docker image
echo "Building Docker image..."
docker build -t net2008-pa3:1.0 app/

# Stage B: Create infrastructure
echo "Creating infrastructure..."
terraform -chdir=infra init
terraform -chdir=infra apply -auto-approve 2>&1 | tee evidence/terraform_apply.txt

# Read Terraform outputs
STUDENT_ID=$(terraform -chdir=infra output -raw student_id_last4)
REPORT_URL=$(terraform -chdir=infra output -raw report_url)

# Stage C: First Ansible run
echo "Running Ansible for the first time..."
ansible-playbook -i ansible/inventory.ini ansible/site.yml \
    -e "student_id_last4=$STUDENT_ID"

# Second Ansible run
echo "Checking Ansible idempotency..."
ansible-playbook -i ansible/inventory.ini ansible/site.yml \
    -e "student_id_last4=$STUDENT_ID" 2>&1 | tee evidence/ansible_run2.txt

# Verify idempotency
grep -Eq 'changed=0([[:space:]]|$)' evidence/ansible_run2.txt

# Stage D: Verify the report
echo "Checking report..."
python3 tools/check_report.py "$REPORT_URL" 2>&1 | tee evidence/check_report.txt

# Save the published JSON report
curl -fsS "$REPORT_URL/summary.json" -o evidence/summary.json

echo "Pipeline completed successfully!"
echo "Report URL: $REPORT_URL"

exit 0
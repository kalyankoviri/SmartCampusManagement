#!/bin/bash

set -e

ORG="SmartCampusOrg"
METADATA_DIR="$1"

if [ -z "$METADATA_DIR" ]; then
    echo "Usage: ./scripts/deployment/deploy_metadata.sh <metadata-directory>"
    exit 1
fi

if [ ! -f "$METADATA_DIR/package.xml" ]; then
    echo "Error: package.xml not found in $METADATA_DIR"
    exit 1
fi

echo "=================================="
echo " SmartCampus Metadata Deployment"
echo "=================================="

echo "Step 1: Validating metadata..."

sf project deploy start \
    --metadata-dir "$METADATA_DIR" \
    --target-org "$ORG" \
    --dry-run

echo "Validation successful."

echo "Step 2: Deploying metadata..."

sf project deploy start \
    --metadata-dir "$METADATA_DIR" \
    --target-org "$ORG"

echo "Deployment completed."

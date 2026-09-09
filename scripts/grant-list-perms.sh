#!/usr/bin/env bash
# ============================================================================
# EP2 - S4b: grant the model-discovery permissions LIVE (the on-camera fix)
# ============================================================================
# This is the single clean command run on camera between the empty dropdown
# (S4a) and the populated dropdown (S4c). It attaches the discovery managed
# policy (ListFoundationModels + ListInferenceProfiles + GetInferenceProfile)
# to the demo user, then waits a beat for IAM to propagate.
#
# create-demo-iam.sh prints the DISCOVERY_ARN. Pass it in, or let this script
# look it up by policy name.
set -euo pipefail

USER_NAME="ep2-n8n-bedrock-demo"
POL_DISCOVERY="ep2-n8n-bedrock-discovery"

DISCOVERY_ARN="${DISCOVERY_ARN:-$(aws iam list-policies --scope Local \
  --query "Policies[?PolicyName=='$POL_DISCOVERY'].Arn" --output text)}"

if [ -z "${DISCOVERY_ARN:-}" ] || [ "$DISCOVERY_ARN" = "None" ]; then
  echo "ERROR: could not find the discovery policy. Run create-demo-iam.sh first." >&2
  exit 1
fi

echo "==> Attaching discovery perms to $USER_NAME:"
echo "      bedrock:ListFoundationModels"
echo "      bedrock:ListInferenceProfiles"
echo "      bedrock:GetInferenceProfile"
aws iam attach-user-policy --user-name "$USER_NAME" --policy-arn "$DISCOVERY_ARN"

echo "==> Attached. Waiting ~10s for IAM to propagate before reopening the dropdown..."
sleep 10
echo "==> Done. Reopen the n8n model dropdown now - it should populate live."

#!/usr/bin/env bash
# ============================================================================
# EP2 - Create the demo IAM user + credentials for the n8n AWS Bedrock Chat Model
# ============================================================================
# Run ONCE from an admin session BEFORE recording. Creates a dedicated, disposable
# IAM user whose access key goes into the n8n "AWS (IAM)" credential. The user
# starts INVOKE-ONLY (no model-discovery perms) so the model dropdown is empty on
# camera; grant-list-perms.sh then adds discovery LIVE during the shoot.
#
# Everything is tagged demo-auditor=true and named with the ep2-n8n-bedrock- prefix
# so teardown-demo-iam.sh can find and remove it. Nothing here is a real identity.
#
# Least privilege: this user can ONLY talk to Bedrock. It is NOT the EC2 instance
# role and NOT an admin. It is the n8n->Bedrock caller credential, and nothing else.
set -euo pipefail

REGION="${AWS_REGION:-us-east-1}"
USER_NAME="ep2-n8n-bedrock-demo"
POL_INVOKE="ep2-n8n-bedrock-invoke-only"      # BEFORE: invoke, no discovery
POL_DISCOVERY="ep2-n8n-bedrock-discovery"     # added LIVE in S4b to populate the dropdown
IAM_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../iam" && pwd)"
TAG="Key=demo-auditor,Value=true"

echo "==> Region: $REGION"
echo "==> Creating demo IAM user: $USER_NAME (tagged demo-auditor=true)"
aws iam create-user \
  --user-name "$USER_NAME" \
  --tags "$TAG" >/dev/null 2>&1 || echo "    user already exists, continuing"

# ---- BEFORE policy: invoke-only (managed policy so we can attach/detach cleanly) ----
echo "==> Creating managed policy: $POL_INVOKE (invoke-only, no discovery)"
INVOKE_ARN="$(aws iam create-policy \
  --policy-name "$POL_INVOKE" \
  --policy-document "file://$IAM_DIR/bedrock-chat-model-policy-BEFORE-no-list.json" \
  --tags "$TAG" \
  --query 'Policy.Arn' --output text 2>/dev/null || true)"
if [ -z "${INVOKE_ARN:-}" ]; then
  INVOKE_ARN="$(aws iam list-policies --scope Local \
    --query "Policies[?PolicyName=='$POL_INVOKE'].Arn" --output text)"
  echo "    policy already exists: $POL_INVOKE"
fi

# ---- DISCOVERY policy: the two List perms (+ GetInferenceProfile). NOT attached yet. ----
# We build it from the discovery statement in the final policy. Kept as its own managed
# policy so S4b can attach it with a single, clean, on-camera command.
echo "==> Creating managed policy: $POL_DISCOVERY (discovery perms; attached LIVE in S4b)"
DISCOVERY_DOC="$(cat <<'JSON'
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "BedrockModelDiscoveryForDropdown",
      "Effect": "Allow",
      "Action": [
        "bedrock:ListFoundationModels",
        "bedrock:ListInferenceProfiles",
        "bedrock:GetInferenceProfile"
      ],
      "Resource": "*"
    }
  ]
}
JSON
)"
DISCOVERY_ARN="$(aws iam create-policy \
  --policy-name "$POL_DISCOVERY" \
  --policy-document "$DISCOVERY_DOC" \
  --tags "$TAG" \
  --query 'Policy.Arn' --output text 2>/dev/null || true)"
if [ -z "${DISCOVERY_ARN:-}" ]; then
  DISCOVERY_ARN="$(aws iam list-policies --scope Local \
    --query "Policies[?PolicyName=='$POL_DISCOVERY'].Arn" --output text)"
  echo "    policy already exists: $POL_DISCOVERY"
fi

# ---- Attach ONLY the invoke-only policy for now (the BEFORE state) ----
echo "==> Attaching invoke-only policy to $USER_NAME (discovery stays OFF for the empty-dropdown shot)"
aws iam attach-user-policy --user-name "$USER_NAME" --policy-arn "$INVOKE_ARN"

# ---- Create an access key for the n8n credential ----
echo "==> Creating access key for the n8n AWS (IAM) credential"
KEY_JSON="$(aws iam create-access-key --user-name "$USER_NAME" --output json)"
AK="$(echo "$KEY_JSON" | python3 -c 'import sys,json;print(json.load(sys.stdin)["AccessKey"]["AccessKeyId"])')"
SK="$(echo "$KEY_JSON" | python3 -c 'import sys,json;print(json.load(sys.stdin)["AccessKey"]["SecretAccessKey"])')"

# Mask the secret on screen: the Access Key ID is safe to show for a throwaway user,
# but the Secret Access Key should never sit in your terminal history or a screen share.
# The real value goes to a chmod 600 file below; only the last 4 chars are shown here.
SK_MASKED="****************************************${SK: -4}"

echo
echo "============================================================"
echo "  Paste these into the n8n 'AWS (IAM)' credential (region $REGION):"
echo "    Access Key ID:     $AK"
echo "    Secret Access Key: $SK_MASKED"
echo "============================================================"
echo "  Discovery policy (attached later, live): $POL_DISCOVERY"
echo "  DEMO ONLY - throwaway user. The secret is masked here; read the real value with:"
echo "    cat /tmp/ep2-iam-keys.env      (EP2_SK=...)   Do NOT commit it. Run teardown after."

# Real keys, readable only by you (umask 077), removed by teardown-demo-iam.sh.
KEYFILE="/tmp/ep2-iam-keys.env"
umask 077
printf 'EP2_AK=%s\nEP2_SK=%s\n' "$AK" "$SK" > "$KEYFILE"
echo "  (key file: $KEYFILE - real secret, chmod 600, removed by teardown)"
echo
echo "Next on camera:"
echo "  1) open the model dropdown  -> EMPTY (invoke-only)."
echo "  2) run: ./scripts/grant-list-perms.sh"
echo "  3) reopen the dropdown      -> POPULATES live."

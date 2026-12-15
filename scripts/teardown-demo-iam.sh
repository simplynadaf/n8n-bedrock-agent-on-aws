#!/usr/bin/env bash
# ============================================================================
# EP2 - Tear down the demo IAM user + policies (run AFTER recording)
# ============================================================================
# Removes everything create-demo-iam.sh made: the access key(s), attached
# policies, the two managed policies, and the user. Safe to re-run; missing
# pieces are skipped. Only touches the ep2-n8n-bedrock-* demo resources.
set -euo pipefail

USER_NAME="ep2-n8n-bedrock-demo"
POL_INVOKE="ep2-n8n-bedrock-invoke-only"
POL_DISCOVERY="ep2-n8n-bedrock-discovery"

arn_of() { aws iam list-policies --scope Local \
  --query "Policies[?PolicyName=='$1'].Arn" --output text 2>/dev/null; }

echo "==> Detaching + deleting access keys for $USER_NAME"
for k in $(aws iam list-access-keys --user-name "$USER_NAME" \
             --query 'AccessKeyMetadata[].AccessKeyId' --output text 2>/dev/null || true); do
  [ -n "$k" ] && aws iam delete-access-key --user-name "$USER_NAME" --access-key-id "$k" || true
done

for POL in "$POL_INVOKE" "$POL_DISCOVERY"; do
  ARN="$(arn_of "$POL")"
  if [ -n "${ARN:-}" ] && [ "$ARN" != "None" ]; then
    echo "==> Detaching $POL from $USER_NAME (if attached)"
    aws iam detach-user-policy --user-name "$USER_NAME" --policy-arn "$ARN" 2>/dev/null || true
    echo "==> Deleting managed policy $POL"
    # delete non-default versions first, then the policy
    for v in $(aws iam list-policy-versions --policy-arn "$ARN" \
                 --query 'Versions[?IsDefaultVersion==`false`].VersionId' --output text 2>/dev/null || true); do
      [ -n "$v" ] && aws iam delete-policy-version --policy-arn "$ARN" --version-id "$v" || true
    done
    aws iam delete-policy --policy-arn "$ARN" 2>/dev/null || true
  fi
done

echo "==> Deleting user $USER_NAME"
aws iam delete-user --user-name "$USER_NAME" 2>/dev/null || echo "    user already gone"

# Remove the local key files the create script wrote (real secret lived here).
echo "==> Removing local key files (/tmp/ep2-iam-keys.env, /tmp/ep2-iam.out)"
rm -f /tmp/ep2-iam-keys.env /tmp/ep2-iam.out 2>/dev/null || true

echo "==> Teardown complete. Verify nothing named ep2-n8n-bedrock-* remains:"
aws iam list-users  --query "Users[?starts_with(UserName,'ep2-n8n-bedrock')].UserName" --output text || true
aws iam list-policies --scope Local \
  --query "Policies[?starts_with(PolicyName,'ep2-n8n-bedrock')].PolicyName" --output text || true

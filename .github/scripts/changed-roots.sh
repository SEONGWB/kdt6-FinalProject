#!/usr/bin/env bash
#================================================
# .github/scripts/changed-roots.sh
# 바뀐 파일을 보고 Terraform 실행 폴더(providers.tf가 있는 폴더) 목록을 JSON으로 출력한다
#   사용: bash .github/scripts/changed-roots.sh <base-sha> <head-sha>
#   출력: dirs=["infra/aws/core", ...]
#   - 실행 폴더 안이 바뀌면 그 폴더
#   - infra/<클라우드>/modules 가 바뀌면 그 클라우드의 실행 폴더 전부
#   - infra/<클라우드>/global 은 로컬 전용(OIDC·IAM)이라 CI 대상에서 뺀다
#   - base가 비어 있거나 0000… 이면(첫 push) 실행 폴더 전부
#================================================
set -euo pipefail

base="${1:-}"
head="${2:-HEAD}"

roots=$(find infra -name providers.tf -not -path "*/modules/*" -not -path "*/.terraform/*" -not -path "infra/*/global/*" -exec dirname {} \; 2>/dev/null | sort)

if [[ -z "$base" || "$base" =~ ^0+$ ]]; then
  changed=$(printf '%s/\n' $roots)
else
  changed=$(git diff --name-only "$base...$head" -- infra)
fi

dirs=()
for root in $roots; do
  cloud=$(echo "$root" | cut -d/ -f2)
  if echo "$changed" | grep -q -e "^$root/" -e "^infra/$cloud/modules/"; then
    dirs+=("$root")
  fi
done

json=$(printf '%s\n' "${dirs[@]+"${dirs[@]}"}" | jq -R . | jq -cs 'map(select(. != ""))')
echo "검사 대상: $json" >&2
echo "dirs=$json"

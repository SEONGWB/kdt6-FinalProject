#================================================
# aws/global/locals.tf
#================================================

locals {
  org       = "kdt6"
  project   = "weact"
  namespace = "${local.org}-${local.project}"
  region    = "ap-northeast-2"

  github = {
    owner    = "SEONGWB"
    owner_id = "140199967"
    repo     = "kdt6-FinalProject"
    repo_id  = "1501403476"
  }

  # 2026-07-15 이후 저장소는 토큰 sub가 불변 형식(이름@ID)이다
  #   예) repo:SEONGWB@140199967/kdt6-FinalProject@1501403476:ref:refs/heads/main
  sub_prefix = "repo:${local.github.owner}@${local.github.owner_id}/${local.github.repo}@${local.github.repo_id}"

  # 같은 URL의 OIDC provider는 계정에 하나만 만들 수 있다
  iamoidcp = {
    name = "github-actions"

    url             = "https://token.actions.githubusercontent.com"
    client_id_list  = ["sts.amazonaws.com"]
    thumbprint_list = ["ffffffffffffffffffffffffffffffffffffffff"]
  }

  # 역할 2개: 누가 받을 수 있나(sub) + 무엇을 할 수 있나(policy)
  iamrole = {
    # dev → main PR 의 plan: PR에서 받을 수 있지만 읽기만 가능
    gha-plan = {
      aud        = "sts.amazonaws.com"
      sub        = "${local.sub_prefix}:pull_request"
      policy_arn = data.aws_iam_policy.readonly_access.arn
    }

    # main 병합 후 apply: main 브랜치에서만 받을 수 있음
    gha-apply = {
      aud        = "sts.amazonaws.com"
      sub        = "${local.sub_prefix}:ref:refs/heads/main"
      policy_arn = data.aws_iam_policy.admin_access.arn
    }
  }
}

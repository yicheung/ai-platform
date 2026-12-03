# AI Platform — AWS + Amazon Bedrock + AgentCore (Terraform)

Terraform for a multi-environment AI platform on AWS: private networking, encryption,
Bedrock Guardrails and Knowledge Bases, and Amazon Bedrock AgentCore (Runtime, Memory,
Gateway), with observability built in.

## Layout

```
ai-platform/
├── bootstrap/                  # One-time per account: TF state bucket (+ GitHub OIDC deploy role)
├── environments/               # Root modules — one per environment, thin wrappers
│   ├── dev/                    #   backend.hcl + terraform.tfvars differ per env
│   ├── staging/
│   └── prod/
├── stacks/
│   └── ai-platform/            # Composition: wires all modules together for one env
├── modules/
│   ├── networking/             # VPC, private subnets, NAT, VPC endpoints (Bedrock, AgentCore, ECR, Logs…)
│   ├── kms/                    # Platform CMK (S3, ECR, Logs, S3 Vectors, Bedrock, AgentCore)
│   ├── storage/                # S3: knowledge-base docs, agent artifacts, logs
│   ├── ecr/                    # One image repo per agent
│   ├── bedrock-guardrail/      # Content filters, prompt-attack, PII, denied topics + published version
│   ├── bedrock-knowledge-base/ # KB on Amazon S3 Vectors + S3 data source
│   ├── agentcore-runtime/      # Agent runtime + execution role + named endpoints
│   ├── agentcore-memory/       # Memory + long-term strategies (semantic, preferences, summaries)
│   ├── agentcore-gateway/      # MCP tool gateway (IAM or JWT inbound auth)
│   └── observability/          # Model invocation logging, alarms, SNS, dashboard
├── agents/
│   └── sample-agent/           # Strands agent container for AgentCore Runtime (ARM64)
├── docs/architecture.md
├── .github/workflows/terraform.yml
├── Makefile
├── .tflint.hcl
└── .pre-commit-config.yaml
```

## Prerequisites

- Terraform >= 1.10 (S3-native state locking), AWS provider ~> 6.25
- AWS CLI v2, Docker with `buildx` (ARM64 builds), `jq`
- Bedrock model access enabled in the target region for the models you use
  (Claude, Titan Text Embeddings v2)
- Optional: `tflint`, `pre-commit`, `checkov`

## Quick start

```bash
# 1. One-time per account: remote state
make bootstrap
#    -> copy `state_bucket` output into environments/*/backend.hcl

# 2. Deploy the platform (ECR repo for each agent is created; runtimes wait for an image)
make init  ENV=dev
make plan  ENV=dev
make apply ENV=dev

# 3. Build + push the sample agent, then enable its runtime
make agent-push ENV=dev AGENT=sample-agent TAG=0.1.0
#    -> set agents.sample-agent.image_tag = "0.1.0" in environments/dev/terraform.tfvars
make plan ENV=dev && make apply ENV=dev

# 4. Load documents into the knowledge base
aws s3 cp ./docs-to-index s3://$(terraform -chdir=environments/dev output -json platform | jq -r '.buckets["knowledge-base"]')/ --recursive
make kb-sync ENV=dev
```

## Design notes

- **Environments are thin.** All logic lives in `stacks/ai-platform`; env folders only set
  backend + tfvars, so dev/staging/prod can't drift structurally.
- **Two-phase agent rollout.** An agent in `agents = {}` gets an ECR repo immediately; its
  AgentCore runtime is created once `image_tag` is set. Use immutable tags — each new tag
  creates a new runtime version, and the `live` endpoint is moved to it.
- **Private by default.** Runtimes run in `VPC` network mode; Bedrock, AgentCore, ECR, Logs,
  STS, KMS and X-Ray are reached through VPC endpoints.
- **Least-privilege roles per agent.** Each runtime role can only invoke the allowed model /
  inference-profile ARNs and the platform's guardrail, KB, memory and gateway.
- **Platform wiring via env vars.** Runtimes receive `MODEL_ID`, `GUARDRAIL_ID`,
  `GUARDRAIL_VERSION`, `KNOWLEDGE_BASE_ID`, `MEMORY_ID`, `GATEWAY_URL`.
- **Model invocation logging is an account+region singleton.** If several environments
  share one account/region, enable it in only one (`enable_model_invocation_logging`).
- **Knowledge base uses S3 Vectors** to avoid OpenSearch Serverless' baseline cost; switch the
  module's `storage_configuration` if you need hybrid search.

## Next steps / TODO

- [ ] Enable CloudWatch Transaction Search (one-time per account) for AgentCore traces in
      CloudWatch GenAI Observability
- [ ] Add `aws_bedrockagentcore_gateway_target` resources for your tools (Lambda / OpenAPI / MCP)
- [ ] Add identity: Cognito/Okta user pool + `agent_jwt_authorizer` / `gateway_jwt_authorizer`
- [ ] Scope down the CI deploy role (`bootstrap/variables.tf: ci_role_policy_arns`)
- [ ] Optional modules: AgentCore Browser / Code Interpreter, Bedrock prompt management,
      provisioned throughput, cost budgets (`aws_budgets_budget`) per environment

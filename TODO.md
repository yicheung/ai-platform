# TODO / Roadmap

Backlog for the AI Platform. "Next up" is planned work; "On hold" is work we
have deliberately deferred, with the trigger that would make us pick it up.

## Next up

- [ ] **Turn on CloudWatch Transaction Search** (one-time per account/region) so AgentCore
      traces show up in CloudWatch GenAI Observability.
- [ ] **Gateway tool targets** — add `aws_bedrockagentcore_gateway_target` resources for our
      tools (Lambda / OpenAPI / MCP servers).
- [ ] **Identity** — Cognito or Okta user pool, then set `agent_jwt_authorizer` and
      `gateway_jwt_authorizer`.
- [ ] **Scope down the CI deploy role** (`bootstrap/variables.tf` → `ci_role_policy_arns`).
- [ ] **AI-specific dashboard metrics** — time to first token, cost per completed task,
      agent task success rate, Code Interpreter session start latency. Build on the existing
      Bedrock token / latency / error widgets once agents are live.
- [ ] **Cost guardrails** — `aws_budgets_budget` per environment with alerts to the alarm topic.
- [ ] **Optional AgentCore tools** — AgentCore Browser module, Bedrock prompt management.

## On hold

Deferred after reviewing the "AI Workload Infrastructure" architecture discussion
(Dec 2026). Our platform uses **managed** inference (Bedrock) and **managed** agent
sandboxes (AgentCore Runtime + Code Interpreter, one Firecracker microVM per session),
so these self-managed layers aren't needed yet.

### Self-hosted GPU inference on ECS or EKS
- **What:** GPU clusters running open-weight models with vLLM / SGLang / Triton.
- **Pick up when:** we need a model Bedrock doesn't offer, a fine-tuned open-weight model,
  or GPU unit costs beat Bedrock pricing at our volume.
- **Preferred path:** ECS Managed Instances (lighter to run than EKS).
  - Fractional GPUs on G6f (`GPU=0.125 | 0.25 | 0.5` in the task definition) for small models.
  - NVIDIA MPS GPU sharing for packing several small models on one GPU. **Caveat:** MPS is
    software sharing, placement is by GPU memory only, and limits can be bypassed from inside
    the container — use it only between workloads we trust, never as a tenant boundary.
  - Fargate has no GPU support, so GPU tasks need ECS Managed Instances or ECS on EC2.
- **Alternative for light inference:** Lambda Managed Instances with GPUs (up to 48 GB
  accelerator memory, one GPU per environment). Expect cold starts measured in minutes
  for large models, so keep capacity warm.

### Kubernetes GPU scheduling stack (EKS + Kueue / Karpenter / NVIDIA GPU Operator / Volcano)
- **Pick up when:** we need advanced batch/queue scheduling, multi-cloud portability, or
  Kubernetes-native tooling that ECS can't provide.
- **Why on hold:** much higher operational overhead; nothing on the roadmap needs it.

### Self-managed microVM sandboxes (Firecracker / Kata Containers / snapshot restore)
- **Pick up when:** AgentCore Code Interpreter can't meet a requirement (custom runtimes,
  sub-second start at very high volume, or running outside AWS).
- **Why on hold:** AgentCore Runtime and Code Interpreter already give each session its own
  microVM that is wiped on exit.

### Durable workflow orchestration (Temporal or AWS Step Functions, with SQS)
- **Pick up when:** we run long, multi-agent workflows that need retries, checkpoints and
  fan-out beyond a single agent session (e.g. one request spawning many parallel workers).
- **Why on hold:** AgentCore Memory + session storage cover conversation and context
  durability for today's agents.

### Multi-cloud federation / GPU brokerage
- **Pick up when:** data-residency, capacity or cost requirements force workloads onto
  another cloud.
- **Why on hold:** the platform is AWS-only and Bedrock-based; cross-cloud model and data
  transfer costs would outweigh the benefit.

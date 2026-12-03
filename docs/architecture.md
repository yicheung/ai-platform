# Architecture

```mermaid
flowchart LR
  subgraph Clients
    APP[Apps / APIs]
    MCPC[MCP clients]
  end

  subgraph AWS["AWS account (per environment)"]
    subgraph VPC["VPC - private subnets"]
      RT["AgentCore Runtime<br/>(agent containers, ARM64)"]
      VPCE["VPC endpoints<br/>bedrock-runtime, bedrock-agentcore,<br/>ecr, logs, sts, kms, xray, s3"]
    end

    GW["AgentCore Gateway (MCP)"]
    MEM["AgentCore Memory<br/>short + long term"]
    BR["Bedrock models<br/>(Claude, Nova, Titan)"]
    GR["Bedrock Guardrail"]
    KB["Bedrock Knowledge Base"]
    S3V[("S3 Vectors index")]
    S3D[("S3 KB documents")]
    ECR[("ECR")]
    OBS["CloudWatch<br/>logs, metrics, traces,<br/>dashboard, alarms -> SNS"]
    KMS{{"KMS CMK"}}
  end

  APP -->|InvokeAgentRuntime<br/>SigV4 or JWT| RT
  MCPC --> GW
  RT --> VPCE
  VPCE --> BR
  RT --> GR
  RT --> KB
  RT --> MEM
  RT --> GW
  GW --> TOOLS[Lambda / OpenAPI / MCP tools]
  KB --> S3V
  KB --> S3D
  ECR --> RT
  RT -.-> OBS
  BR -.->|invocation logs| OBS
  KMS -.-> S3D & S3V & MEM & ECR & OBS
```

## Module dependency order

1. `kms` → 2. `networking`, `storage`, `ecr` → 3. `observability`, `bedrock-guardrail`,
`bedrock-knowledge-base` → 4. `agentcore-memory`, `agentcore-gateway` → 5. `agentcore-runtime`
(per agent).

## State

One S3 state file per environment (`ai-platform/<env>/terraform.tfstate`) in the bootstrap
bucket, using S3-native locking (`use_lockfile = true`).

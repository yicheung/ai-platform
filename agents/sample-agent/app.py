"""Sample agent for Amazon Bedrock AgentCore Runtime.

Uses the Strands Agents SDK + the AgentCore runtime SDK. Platform resources
(model, guardrail, knowledge base, memory, gateway) arrive as environment
variables set by Terraform (stacks/ai-platform/main.tf).
"""

import os

from bedrock_agentcore.runtime import BedrockAgentCoreApp
from strands import Agent
from strands.models import BedrockModel

app = BedrockAgentCoreApp()

model = BedrockModel(
    model_id=os.environ.get("MODEL_ID", "us.anthropic.claude-sonnet-4-5-20250929-v1:0"),
    guardrail_id=os.environ.get("GUARDRAIL_ID"),
    guardrail_version=os.environ.get("GUARDRAIL_VERSION"),
)

agent = Agent(
    model=model,
    system_prompt="You are a helpful assistant running on the internal AI platform.",
)


@app.entrypoint
def invoke(payload: dict) -> dict:
    prompt = payload.get("prompt", "Hello!")
    result = agent(prompt)
    return {"result": str(result)}


if __name__ == "__main__":
    app.run()

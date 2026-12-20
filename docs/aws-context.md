# AWS context — superbuilder

Use this page whenever a superbuilder spec touches AWS.

## MCP servers and skills: Agent Toolkit for AWS
Source: https://github.com/aws/agent-toolkit-for-aws (AWS-supported MCP servers,
skills and plugins for coding agents, including Kiro).

Relevant plugin families documented there:

| Plugin | Covers |
|---|---|
| `aws-core` | service selection, CDK/CloudFormation, serverless, containers, storage, observability, billing, SDK usage, deployment |
| `aws-agents` | building AI agents on AWS with Amazon Bedrock and AgentCore |
| `aws-data-analytics` | data lake, analytics, ETL with S3 Tables, Glue, Athena |
| `aws-agents-for-devsecops` | incident investigation, code review/UAT, vulnerability scans, penetration tests |
| `aws-continuum` | discovers, prioritizes, validates and remediates security risks across the SDLC |
| `aws-startup-advisor` | startup architecture, cost, security, migrations |

Install surfaces: AWS CLI (`aws configure agent-toolkit`), Claude Code plugin
marketplace, Codex, Cursor, Devin, and Kiro (`aws-core` power on kiro.dev, or the
Kiro IDE Powers panel importing from the repository).

Wiring task (later phase, spec task T7): add the Agent Toolkit MCP server
context to the crew so agents can call AWS tooling directly.

## Methodology: AWS prescriptive guidance
Source: https://docs.aws.amazon.com/prescriptive-guidance/latest/migration-operations-integration/best-practices.html

Best-practice areas listed there: AWS services for automation; operations
readiness; operations automation; tools integration; operations testing; AIOps.
Cite the specific page used when a spec adopts one of these practices.

## Rules
- Never embed AWS credentials in specs, templates or code; environment or vault
  only.
- Prefer prescriptive-guidance recommendations over invented AWS process.

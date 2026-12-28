---
name: aws-emulator-testing
description: Test AWS-based code and infrastructure on AWS Emulator, on this machine, before any real AWS deploy. Use when a spec or PR touches DynamoDB, S3, Secrets Manager, KMS, Lambda, API Gateway or CDK, or when the user says "test on the emulator", "no AWS account", or "before deploy".
triggers: aws emulator, test aws code locally, emulator test, test infrastructure before deploy, emulatorTest
inject_on_trigger: false
---

# AWS Emulator testing (superbuilder)

[AWS Emulator](https://docs.aws.amazon.com/emulator/latest/userguide/what-is-service.html)
serves AWS APIs on `127.0.0.1:9297` with no AWS account. It is the first gate
before real AWS. It is not a replacement for real AWS.

## When

- Any task whose code calls an AWS SDK (data store, blob store, secrets, KMS).
- Any task that adds or changes CDK or CloudFormation infrastructure.
- Run it before the first real deploy, and again on each AWS-facing PR.

## Steps

1. **Start it.** Build the image once from the
   [Docker guide](https://docs.aws.amazon.com/emulator/latest/userguide/getting-started-docker.html)
   (`docker build -t aws-emulator .`), then:

   ```bash
   mkdir -p ~/.aws/emulator
   docker run --rm --name aws-emulator --memory=1500m -p 127.0.0.1:9297:9297 \
     -e HOME="$HOME" -e EMULATOR_TELEMETRY=off \
     -v "$HOME/.aws/emulator:$HOME/.aws/emulator" aws-emulator -p 9297
   ```

   State lives in memory and is lost on stop. Run it as a background job.
2. **Add a separate test stage.** Name emulator tests `*EmulatorIT` (or the
   stack's equivalent). A normal test run must skip them. Add one task, for
   example `emulatorTest`, that runs only them.
3. **Point the test process at the emulator, and only that process.** Set:
   - `AWS_ENDPOINT_URL=https://127.0.0.1:9297`
   - `AWS_SHARED_CREDENTIALS_FILE` and `AWS_CONFIG_FILE` to the files under
     `~/.aws/emulator/9297/`
   - `AWS_REGION=us-east-1`, `AWS_EC2_METADATA_DISABLED=true`
   - Remove `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_SESSION_TOKEN`
     and `AWS_PROFILE`, so real credentials are never used.
   - Trust `~/.aws/emulator/9297/truststore.p12` inside the test process only.
     Never add the emulator certificate to the system trust store.
4. **Guard each test.** Enable it only when `AWS_ENDPOINT_URL` matches
   `https://127.0.0.1:.*`. A test must never run against real AWS.
5. **Cover the AWS behavior the code relies on.** Examples: conditional writes
   and races, pagination, write-once puts, delete by prefix, secret loading,
   encryption with one customer managed key.
6. **Infrastructure.** Run `cdk deploy` with the endpoint set, then a script
   (for example `scripts/emulator-check.sh`) that lists the created tables,
   buckets, keys, secrets, functions and APIs and fails if one is missing.
7. **Clean up.** Each test creates its own resources and deletes them.
8. **Document it.** Add `docs/emulator.md` to the project with steps 1 to 3.

## Limits to state in the design

- The emulator does not check IAM policies. Test least privilege with CDK
  assertion tests, then on real AWS.
- It has one region and one account.
- Support for CloudFormation, Lambda and CloudFront varies. A call it does not
  implement returns `501 NotImplemented`. Report each `501` in the PR. Never
  hide it and never mock it away.
- CloudFront behavior, real sign-in providers and quotas need real AWS.

## Report

In the PR, list what ran on the emulator, what returned `501`, and what is
left for real AWS.

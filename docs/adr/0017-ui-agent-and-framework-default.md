# ADR 0017 — UI agent, UI stages and a default component framework

- **Status**: accepted (owner request, 2026-12-24)
- **Context**: UI work had no design lens, no mockup step and no framework
  rule. Earlier projects got a mockup only when the owner asked for one.
- **Decision**:
  - Add `ui-agent` and the `ui-design` skill. They map four goals to skills:
    looks, ease of use, standing out and review. The skills come from five
    public repositories and are fetched by `scripts/fetch-deps.sh`, never
    copied into this repository (ADR-0003, ADR-0004).
  - `dev-bugfix-workflow` marks a task as a UI task after research. A UI task
    gets a clickable mockup and a UI review gate before human approval, UI
    slices after approval, and a screen review after each slice.
  - `impeccable` is used for review only. Authoring uses the lens skills.
  - Default component framework: Cloudscape for React. It suits data-dense app
    and admin screens, ships accessible components and design tokens, and has
    an Apache-2.0 licence. A project changes it with a `## Tradeoffs` row that
    names Cloudscape and gives the project reasons, checked by the UI review
    gate. Marketing sites, consumer brand work and non-React stacks are the
    expected reasons.
- **Consequences**: UI tasks cost one more agent run and a mockup. Upstream
  skills follow `main`, so their changes change agent behavior. This risk is
  accepted; pinning by commit is a later task. The impeccable launcher
  downloads a binary that it checks against `engine-checksums.txt`.

# Workload semantics contract

Status: normative for `atlas.workload_snapshot.v1` and
`atlas.project_recommendation.v2`.

## Planning values fail closed

Workload readiness, size, risk, suggested actor, and verification fields use
the wire values published by `workload_planning_service.dart`.

- Application write boundaries reject unknown values with `invalid_argument`,
  the field name, the received value, and allowed values.
- Persisted legacy or corrupted values remain visible, but the projected card
  is forced into `review_needed` with `manual_review` and structured
  `planningValidationIssues`.
- Opening a corrupt item in the editor presents an explicit repair state;
  saving cannot silently convert it to executable defaults.
- Bulk planning changes preflight every reference and commit atomically.
- Invalid planning data is never an execution candidate.
- External workload filters reject blank, unknown, or wrong-type values.
  Omission alone means no filter.

## Freshness is an execution gate

A ready card requires explicit review within 14 days before it can be returned
as suggested or executable work.

- Missing or older review evidence places the card in `revalidationItems`.
- Revalidation items also appear after explicit review items in the review
  frontier.
- Stale work receives a positive score penalty and cannot outrank fresh
  executable work.
- Marking a card reviewed re-evaluates eligibility from the recorded timestamp.

## Recommendation policy

`atlas.project_recommendation.v2` retains the four legacy recommendation fields
and adds stable subject identity, accountable owner, next actor, a structured
gate, required proof, and deterministic selection metadata.

Selection follows `gates_then_wip_then_ready.v1`:

1. Protocol and freshness gates.
2. Pending acceptance, explicit review, and required decisions.
3. Existing work in progress.
4. Fresh, valid ready work.
5. Explicit revalidation of stale ready work.
6. Recorded blockers when no executable lane exists.
7. A bounded planning fallback.

The recommendation records WIP count and a selection reason. Decision and risk
summaries are ordered by `createdAt` descending, then stable ID descending,
before the five-item display cap is applied.

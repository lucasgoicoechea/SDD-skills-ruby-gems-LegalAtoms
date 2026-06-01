# Technical Decisions

Accepted decisions for the questionnaire evaluation engine. Records are written in passive or subjectless form to keep documentation neutral and review-friendly.

## DEC-001: Treat configuration as a declarative domain contract

Status: Accepted

Decision:
Questionnaire YAML is treated as a declarative domain contract rather than a terminal rendering template.

Rationale:
Legal questionnaire workflows may later require multiple renderers, document generation, e-filing payloads, audit behavior, and stronger validation. A declarative contract keeps business rules independent from output format.

Alternatives considered:

| Alternative | Tradeoff |
|---|---|
| Render directly from YAML | Faster initial implementation, weaker validation and harder extension. |
| Hard-code questionnaire classes | Strong typing, but poor configurability for new court or legal workflows. |
| Declarative contract plus evaluation engine | Slightly more structure, stronger extensibility and safer change management. |

Consequence:
Rendering must depend on evaluated domain objects, not on raw YAML.

## DEC-002: Use a validation, compilation, analysis, evaluation, rendering pipeline

Status: Accepted

Decision:
Configuration processing is split into JSON Schema validation, compilation, static analysis, evaluation, and rendering.

Rationale:
Each step has a narrow responsibility. Invalid syntax, invalid domain references, runtime visibility, and terminal formatting are separated to keep failures easier to understand.

Consequence:
The CLI can fail early with clear errors before user responses are evaluated.

## DEC-003: Compile YAML into an intermediate representation

Status: Accepted

Decision:
Validated YAML is compiled into typed internal definitions before evaluation.

Rationale:
An intermediate representation allows normalization of presets, options, condition trees, references, and repeatable groups. Static checks can be performed against a consistent model instead of raw hashes.

Consequence:
Additional renderers or exporters can consume the same evaluated model without duplicating YAML parsing rules.

## DEC-004: Add static analysis before runtime evaluation

Status: Accepted

Decision:
Configuration is statically analyzed before responses are applied.

Rationale:
Broken references, invalid question ids, incompatible comparison values, and dependency cycles are configuration defects. These defects should be reported before rendering starts.

Planned checks:

- Missing question ids referenced by labels or visibility conditions.
- Invalid condition targets.
- Type mismatches between condition values and target question types.
- Visibility dependency cycles.
- Reference dependency cycles.

Consequence:
Some errors are rejected earlier than strictly required by the assignment, improving reliability and review confidence.

## DEC-005: Preserve hidden answers as inactive values

Status: Accepted

Decision:
Answers hidden by visibility changes are preserved in the response store and excluded from the evaluated active answer set.

Rationale:
Automatic deletion may cause accidental data loss in legal workflows. Preserved inactive values allow user input to reappear when visibility becomes true again, while generated output only uses answers currently valid under visibility rules.

Response model:

```yaml
answers:
  has_alias: false
  alias: Sammy

evaluation:
  active:
    has_alias: false
  inactive:
    alias: Sammy
```

Consequence:
Renderers and exporters must consume active evaluated answers, not raw stored answers.

## DEC-006: Resolve missing or hidden references to explicit placeholders

Status: Accepted

Decision:
Question label references are resolved at render time. Missing or hidden referenced answers are rendered as explicit placeholders.

Example placeholder:

```text
[missing: personal_information.name]
```

Rationale:
Silent empty strings can hide data issues. Exceptions during rendering can make partially completed questionnaires unusable. Explicit placeholders keep the output readable while exposing incomplete dependencies.

Consequence:
Reference resolution must be visibility-aware.

## DEC-007: Model repeating groups as a compound question type

Status: Accepted

Decision:
Repeating groups are modeled as compound questions with repeatable child question definitions.

Rationale:
Repeating data such as children, incidents, addresses, or prior cases requires repeated structure rather than duplicated configuration. A compound type keeps repeated entities consistent and easier to validate.

Example shape:

```yaml
- id: children
  type: repeating_group
  label: List each child
  item_label: Child
  questions:
    - id: name
      type: text
    - id: date_of_birth
      type: text
    - id: school
      type: text
```

Consequence:
Evaluation must support scoped answer paths such as `children[0].name`.

## DEC-008: Keep terminal rendering as an adapter

Status: Accepted

Decision:
Terminal output is implemented as an adapter over `EvaluationResult`.

Rationale:
Terminal rendering is required by the assignment, but legal workflows may later require web forms, PDFs, court filing payloads, or audit exports. Rendering should not own visibility, reference, or stale-answer rules.

Consequence:
Terminal formatting can be tested independently from evaluation behavior.

## DEC-009: Maintain English documentation with neutral voice

Status: Accepted

Decision:
Delivery documentation is written in English with passive or subjectless phrasing.

Rationale:
The assignment and expected review context are in English. Neutral wording keeps documentation professional and avoids AI/person attribution.

Consequence:
Documentation should avoid personal attribution and author-focused phrasing.

## DEC-010: Use stable question paths across questionnaires

Status: Accepted

Decision:
Question paths use the format `<questionnaire_id>.<question_id>`.

Rationale:
Visibility conditions and label references need stable identifiers that remain independent from rendering order. Cross-questionnaire references become explicit and easy to analyze.

Examples:

```text
personal_information.name
about_the_situation.lives_in_us
```

Consequence:
Static analysis must resolve paths against compiled questionnaire definitions.

## DEC-011: Use `options_source` for preset expansion

Status: Accepted

Decision:
Preset-backed options are declared through `options_source`.

Rationale:
Preset expansion belongs to compilation, not rendering. The configuration remains compact while the evaluated model can expose concrete options.

Supported sources:

- `genders`
- `ethnicities`
- `us_states_sample`
- `countries_sample`

Consequence:
The compiler must expand presets before terminal rendering.

## DEC-012: Group response data by questionnaire id

Status: Accepted

Decision:
Response payloads are grouped by questionnaire id.

Rationale:
The response structure mirrors stable question paths and keeps answers from different questionnaires isolated.

Example:

```yaml
personal_information:
  name: Sam
about_the_situation:
  lives_in_us: true
```

Consequence:
Answer lookup can derive stable paths from nested response keys.

## DEC-013: Validate questionnaire configuration before domain compilation

Status: Accepted

Decision:
Questionnaire YAML is validated against `schema/questionnaire.schema.json` before compilation.

Rationale:
Schema validation catches malformed configuration early. Domain compilation can then focus on semantic checks such as missing references, type compatibility, and dependency cycles.

Consequence:
Malformed files should fail before any response evaluation is attempted.

## DEC-014: Use `json_schemer` for Ruby JSON Schema validation

Status: Accepted

Decision:
Ruby-side JSON Schema validation is routed through the `json_schemer` gem.

Rationale:
JSON Schema validation is an explicit assignment requirement. A dedicated validator keeps schema behavior outside the compiler and avoids custom schema interpretation code.

Consequence:
Runtime setup requires `bundle install` before the CLI and specs can run.

## DEC-015: Keep the intermediate representation mostly immutable

Status: Accepted

Decision:
Compiled questionnaire, question, option, and condition objects expose readers and freeze collection attributes.

Rationale:
Compiled definitions should behave like a stable contract after YAML validation and compilation. Later stages can evaluate responses without mutating configuration.

Consequence:
Evaluation state must live in separate runtime objects instead of being attached to compiled definitions.

## DEC-016: Expand presets during compilation

Status: Accepted

Decision:
`options_source` values are expanded into concrete option definitions during compilation.

Rationale:
Renderers and evaluators should not need to understand preset names. The compiled model should expose concrete options consistently, regardless of whether they were configured inline or by preset.

Consequence:
The compiler owns preset lookup errors and option normalization.

## DEC-017: Analyze configuration semantics before evaluation

Status: Accepted

Decision:
Compiled questionnaire definitions are statically analyzed before response evaluation.

Rationale:
Broken label references, invalid visibility targets, incompatible comparison values, and dependency cycles are authoring defects. These defects should fail before user responses are processed.

Consequence:
The CLI now validates schema, compiles configuration, and runs static analysis before evaluation and rendering phases.

## DEC-018: Represent analyzer findings as structured issues

Status: Accepted

Decision:
Static analysis findings are represented with code, source path, dependency path, and message.

Rationale:
Structured issues are easier to test, render, and later expose in automation. Human-readable strings remain derived output, not the primary error model.

Consequence:
Specs assert issue codes instead of brittle full messages.

## DEC-019: Normalize indexed repeatable paths during analysis

Status: Accepted

Decision:
Runtime indexed paths are normalized by removing numeric indexes before static path lookup.

Rationale:
Repeatable group child definitions exist as structural paths before runtime response indexes exist.

Example:

```text
personal_information.children[0].name
```

is checked against:

```text
personal_information.children.name
```

Consequence:
Static analysis can validate references to repeatable child definitions while evaluation remains responsible for runtime item indexes.

## DEC-020: Produce evaluated state without mutating stored responses

Status: Accepted

Decision:
Evaluation partitions raw answers into active and inactive maps without changing the stored response payload.

Rationale:
Legal workflows should preserve user-entered data while ensuring hidden answers are excluded from rendered and exported output.

Consequence:
Renderers and exporters must consume `EvaluationResult`, not raw responses.

## DEC-021: Resolve labels after visibility evaluation

Status: Accepted

Decision:
Question label references are resolved after visibility has been evaluated.

Rationale:
Referenced answers hidden by visibility rules should not leak into visible labels. Visibility-aware resolution keeps references consistent with stale-answer handling.

Consequence:
Missing, hidden, or unanswered references resolve to explicit placeholders.

## DEC-022: Keep repeatable group answers indexed at evaluation time

Status: Accepted

Decision:
Repeatable group child answers are flattened into indexed runtime paths during evaluation.

Rationale:
Compiled definitions use structural paths, but response data needs indexes to preserve each repeated item.

Example:

```text
personal_information.children[0].name
personal_information.children[1].school
```

Consequence:
Terminal rendering can later print repeatable group instances without losing item boundaries.

## DEC-023: Keep terminal rendering as a pure adapter over evaluated state

Status: Accepted

Decision:
Terminal rendering consumes `EvaluationResult` and does not read YAML, evaluate visibility, resolve references, or mutate responses.

Rationale:
Rendering should remain replaceable by future adapters such as web, PDF, or court filing exporters. Business rules must remain in evaluation and analysis layers.

Consequence:
Renderer tests build evaluated state through the same pipeline used by the CLI.

## DEC-024: Number only visible top-level questions

Status: Accepted

Decision:
Terminal numbering is applied to visible top-level questions and restarts per questionnaire.

Rationale:
Hidden questions should not leave numbering gaps. Repeating group child questions belong to their repeated item sections rather than the top-level numbering sequence.

Consequence:
The terminal output remains compact while repeatable group answers keep item boundaries.

## DEC-025: Render text answers when responses are provided

Status: Accepted

Decision:
Text answers are printed when present, followed by configured length constraints.

Rationale:
The command evaluates questionnaires with user responses. Printing current text values makes reference resolution and response evaluation visible during review.

Consequence:
The output is slightly more informative than a blank form template.

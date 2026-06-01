# Implementation Journal

Step-by-step record for the LegalAtoms questionnaire evaluation engine. Entries capture what changed, why the decision was taken, and what tradeoff was accepted.

## Phase 0: Documentation foundation

Status: Completed

### Step 0.1: Repository structure prepared

Action:
Documentation, configuration, schema, source, and test directories were created.

Rationale:
A predictable structure makes the assignment easier to review and keeps implementation phases separated. Documentation can evolve beside the code instead of being reconstructed at the end.

Tradeoff:
A small amount of upfront structure is added before runtime behavior exists. The benefit is stronger reviewer orientation and lower implementation drift.

### Step 0.2: README delivery contract created

Action:
`README.md` was created with target command, architecture summary, assignment coverage plan, project structure, development phases, and verification target.

Rationale:
The README should answer the first reviewer questions quickly: what is being built, how it is expected to run, how requirements are covered, and where deeper decisions are documented.

Tradeoff:
Runtime commands are documented as targets before implementation exists. Status notes make the current phase explicit to avoid misrepresenting readiness.

### Step 0.3: Technical decisions recorded

Action:
`DECISIONS.md` was created with accepted decisions for the declarative contract, pipeline, intermediate representation, static analysis, stale answers, references, repeating groups, terminal adapter, and documentation voice.

Rationale:
The assignment explicitly asks for reasoning around open-ended requirements. Decision records make tradeoffs reviewable without forcing reviewers to infer intent from code.

Tradeoff:
More written design is added up front. The benefit is stronger alignment with spec-driven and AI-assisted development expectations from the role description.

### Step 0.4: Architecture notes and diagrams added

Action:
`docs/architecture.md` and Mermaid diagram sources were added for the evaluation pipeline and dependency graph.

Rationale:
The design should be understandable at a glance. A pipeline diagram clarifies processing stages, while a dependency graph clarifies why static analysis matters.

Tradeoff:
Diagrams may need updates as implementation details change. Keeping diagram sources in versioned documentation makes those updates low-cost.

### Step 0.5: Documentation voice established

Action:
English documentation was written with neutral, passive, or subjectless phrasing.

Rationale:
Professional review artifacts should avoid personal attribution and keep focus on decisions, behavior, and tradeoffs.

Tradeoff:
Some sentences become slightly more formal. The benefit is consistency with a polished engineering delivery.

## Phase 1: Declarative contract

Status: Completed

### Step 1.1: Questionnaire YAML files added

Action:
`config/personal_information.yaml` and `config/about_the_situation.yaml` were added.

Rationale:
Concrete configuration examples make the domain contract reviewable before runtime code is introduced. The assignment requirements are represented as data instead of hard-coded behavior.

Tradeoff:
Some runtime behavior is implied before executable classes exist. The benefit is a clearer target for compiler, analyzer, evaluator, and renderer implementation.

### Step 1.2: Sample response payload added

Action:
`config/user_response.yaml` was added with answers for both questionnaires.

Rationale:
A stable response fixture gives the future CLI, evaluator, and renderer a shared verification target.

Tradeoff:
The fixture includes a deliberately hidden country answer to demonstrate stale-answer behavior. This adds complexity but makes the open-ended requirement testable.

### Step 1.3: JSON Schema added

Action:
`schema/questionnaire.schema.json` was added for questionnaire configuration validation.

Rationale:
Malformed configuration should fail before domain compilation. Schema validation separates syntax and shape checks from semantic checks.

Tradeoff:
The schema duplicates some domain expectations that will also exist in Ruby classes. The benefit is early failure and clearer configuration errors.

### Step 1.4: Configuration contract documented

Action:
`docs/configuration.md` was added with stable paths, references, visibility conditions, presets, checkbox response shape, repeating groups, and stale-answer behavior.

Rationale:
The YAML contract should be understandable without reading implementation code. Reviewers can verify configuration intent before evaluating Ruby classes.

Tradeoff:
Documentation must be maintained as the contract evolves. The benefit is lower ambiguity during implementation and review.

## Phase 2: Compiler and intermediate representation

Status: Completed

### Step 2.1: Ruby project dependencies declared

Action:
`Gemfile` was added with JSON Schema validation and RSpec dependencies.

Rationale:
The assignment requires Ruby execution, JSON Schema validation, and RSpec tests. Dependency declaration keeps runtime setup explicit and repeatable.

Tradeoff:
A bundle installation step becomes required before execution. The benefit is avoiding custom schema validation code.

### Step 2.2: CLI validation and compilation entrypoint added

Action:
`questionnaire.rb` was added with `--config`, `--responses`, and `--schema` options.

Rationale:
The target command now has an executable boundary for loading, validating, and compiling questionnaire configuration. Rendering remains intentionally deferred to later phases.

Tradeoff:
The CLI does not yet produce the final assignment terminal output. The benefit is an incremental pipeline that can be verified before evaluation and rendering rules are added.

### Step 2.3: Loader and schema validator added

Action:
`QuestionnaireLoader` and `SchemaValidator` were added.

Rationale:
File loading and schema validation are separate responsibilities. Loader errors, schema errors, and compilation errors can be reported from different boundaries.

Tradeoff:
More small classes are introduced. The benefit is simpler testing and clearer failure ownership.

### Step 2.4: Preset registry and compiler added

Action:
`PresetRegistry` and `QuestionnaireCompiler` were added.

Rationale:
Preset expansion and raw YAML normalization should happen before evaluation or rendering. Later phases can consume concrete option definitions without knowing whether options came from inline configuration or presets.

Tradeoff:
Preset values are centralized in code. The benefit is consistent expansion and simpler renderer behavior.

### Step 2.5: Domain and condition objects added

Action:
Compiled questionnaire, question, option, and visibility condition objects were added.

Rationale:
An explicit intermediate representation keeps raw YAML away from evaluation and rendering. Dependency extraction from condition objects also prepares the static analyzer phase.

Tradeoff:
The model is intentionally not split into many question subclasses yet. The benefit is a compact IR that can still support static analysis and rendering cleanly.

### Step 2.6: Initial RSpec coverage added

Action:
Compiler and schema validator specs were added.

Rationale:
Tests document expected compiler behavior: stable paths, preset expansion, checkbox special options, and recursive visibility dependencies.

Tradeoff:
Specs cannot be executed locally until Ruby is available in the environment. The benefit is a ready verification target once Ruby setup is resolved.


### Step 2.7: Supporting diagrams added

Action:
Intermediate representation and static analysis flow diagram sources were added.

Rationale:
The compiler and upcoming static analyzer introduce boundaries that are easier to review visually. Diagrams clarify how validated YAML becomes compiled definitions and how static checks will gate evaluation.

Tradeoff:
Additional documentation must stay aligned with implementation. The benefit is lower reviewer effort when validating architecture intent.

## Phase 3: Static analyzer

Status: Completed

### Step 3.1: Reference extractor added

Action:
`ReferenceExtractor` was added to parse `{{ path }}` expressions from question labels.

Rationale:
Reference extraction belongs outside rendering. Static analysis and runtime label resolution need the same reference syntax.

Tradeoff:
A small parser object is introduced early. The benefit is shared reference behavior for analysis and evaluation.

### Step 3.2: Static analyzer issue model added

Action:
Structured analysis issues and a strict static analysis error were added.

Rationale:
Analyzer findings need stable codes for tests and automation. Messages can remain readable while codes stay machine-verifiable.

Tradeoff:
The error model is slightly more formal than a string list. The benefit is clearer reporting and test stability.

### Step 3.3: Semantic analyzer checks added

Action:
Static analysis now checks unknown label references, unknown condition targets, incompatible condition values, and dependency cycles.

Rationale:
These defects are configuration authoring problems. They should be caught before response evaluation and terminal rendering.

Tradeoff:
The analyzer rejects some configurations before runtime. The benefit is earlier feedback and safer questionnaire changes.

### Step 3.4: CLI analysis gate added

Action:
`questionnaire.rb` now runs static analysis after schema validation and compilation.

Rationale:
The command-line pipeline should fail before evaluation when configuration is semantically invalid.

Tradeoff:
The CLI still does not render the final assignment output. The benefit is a stronger pipeline foundation.

### Step 3.5: Static analyzer specs added

Action:
RSpec examples were added for valid questionnaires, unknown label references, unknown condition targets, incompatible values, dependency cycles, and strict validation errors.

Rationale:
The analyzer's value is only credible if invalid configurations are covered by tests.

Tradeoff:
Specs still require Ruby availability before execution. The benefit is a ready verification target once the environment is fixed.

### Step 3.6: Static analysis documentation added

Action:
`docs/static-analysis.md` was added and related README, architecture, decisions, and journal entries were updated.

Rationale:
Static analysis is a differentiating design choice. Reviewers should understand what is checked and why it exists.

Tradeoff:
Documentation surface area grows. The benefit is stronger reviewability for the “another level” architecture goal.

### Step 3.7: Require order refactored

Action:
`lib/questionnaire_engine.rb` was reordered so domain and condition definitions load before compiler and analyzer classes.

Rationale:
The public require file should express dependency order clearly, even when Ruby would resolve constants later at runtime.

Tradeoff:
No behavior change is introduced. The benefit is a cleaner entrypoint for future maintainers.

## Phase 4: Evaluation engine

Status: Completed

### Step 4.1: Response store added

Action:
`ResponseStore` was added to read answers by stable path and flatten response payloads.

Rationale:
Evaluation needs a single boundary for raw response access. Flattening also supports active and inactive answer partitioning.

Tradeoff:
Path parsing is now centralized in a small object. The benefit is avoiding repeated nested hash traversal across evaluator components.

### Step 4.2: Visibility evaluator added

Action:
`VisibilityEvaluator` was added for `value_check`, `and`, `or`, and `not` conditions.

Rationale:
Visibility rules should be evaluated independently from rendering and reference resolution.

Tradeoff:
Missing dependency answers currently evaluate as non-matches. The benefit is predictable hidden-by-default behavior for incomplete responses.

### Step 4.3: Reference resolver added

Action:
`ReferenceResolver` was added to interpolate labels with visibility-aware answer values.

Rationale:
References must compose with visibility rules. Hidden or missing referenced answers should not silently leak or disappear.

Tradeoff:
Explicit placeholders appear in partially answered evaluations. The benefit is clearer incomplete-data signaling.

### Step 4.4: Questionnaire evaluator and result model added

Action:
`QuestionnaireEvaluator`, evaluated question models, and `EvaluationResult` were added.

Rationale:
Rendering should receive evaluated state rather than raw YAML or raw responses. This keeps terminal output as an adapter over domain evaluation.

Tradeoff:
Additional result objects are introduced before renderer implementation. The benefit is a clean boundary for the next phase.

### Step 4.5: Evaluation specs added

Action:
RSpec examples were added for response lookup, visible questions, resolved references, stale inactive answers, repeatable group answers, and missing reference placeholders.

Rationale:
Evaluation behavior is central to the assignment and needs explicit examples before terminal formatting is added.

Tradeoff:
Specs still require Ruby availability before execution. The benefit is a ready verification target once the environment is fixed.

### Step 4.6: Evaluation documentation and diagram added

Action:
`docs/evaluation.md` and `docs/diagrams/evaluation-flow.mmd` were added. README, architecture notes, decisions, and journal entries were updated.

Rationale:
Evaluation is the boundary where visibility, references, stale answers, and repeatable groups come together. A diagram reduces review effort.

Tradeoff:
Documentation grows with the implementation. The benefit is stronger reviewability and alignment with the assignment's open-ended requirements.

## Phase 5: Terminal renderer

Status: Completed

### Step 5.1: Terminal renderer added

Action:
`TerminalRenderer` was added to render evaluated questionnaires as plain text.

Rationale:
The assignment requires terminal output. Rendering from `EvaluationResult` keeps output formatting separate from validation, compilation, static analysis, and evaluation.

Tradeoff:
The renderer depends on evaluated objects rather than raw configuration. The benefit is a clean adapter boundary and reusable domain logic.

### Step 5.2: CLI connected to renderer

Action:
`questionnaire.rb` now prints the rendered questionnaire output instead of an evaluation summary.

Rationale:
The target command should produce the assignment-facing terminal output.

Tradeoff:
Debug summary counts are no longer printed by default. The benefit is output focused on the requested delivery.

### Step 5.3: Renderer specs added

Action:
RSpec examples were added for headings, visible questions, hidden question omission, answers, constraints, selected options, visibility annotations, and repeatable group items.

Rationale:
Terminal output is easy to regress. Representative assertions keep formatting behavior explicit without snapshotting the entire output.

Tradeoff:
The tests check selected key lines rather than every character. The benefit is lower brittleness while preserving meaningful coverage.

### Step 5.4: Terminal renderer documentation and diagram added

Action:
`docs/terminal-renderer.md` and `docs/diagrams/terminal-rendering-flow.mmd` were added. README, decisions, architecture, and journal entries were updated.

Rationale:
The renderer is the user-facing adapter. Its boundaries and output rules should be clear for review.

Tradeoff:
Documentation grows with another focused page. The benefit is clearer final delivery review.

## Next phase: Verification and polish

Planned outcome:
The full delivery will be verified against requirements and prepared for submission.

Planned files:

- `docs/final-verification.md`
- final zip or delivery package

Planned decisions:

- Whether `skills/` is included in the employer submission package.
- Whether process-heavy docs are included or trimmed for final delivery.
- Final command examples and expected output excerpts.


## Workflow skills inventory

Status: Completed

### Step W.1: Local skill references vendored

Action:
A `skills/` folder was added with skills used during the current work and skills that would be useful if the assignment were restarted from the beginning.

Rationale:
The workflow behind the solution becomes inspectable. Reviewable process references can explain why documentation, phased implementation, SDD-style planning, and final adversarial review were selected.

Tradeoff:
Additional files are added outside the runtime Ruby solution. The benefit is stronger process transparency. These files are not runtime dependencies.

### Step W.2: skills.sh search completed

Action:
The workspace, `.codex` skill directory, `Documents`, and `Downloads` search scope were checked for `skills.sh`.

Rationale:
A local script could have exposed a better or more complete skill source. Verification was required before assuming the available skill set was complete.

Tradeoff:
The broader user-folder search timed out once, then narrower relevant paths were checked. No `skills.sh` file was found.

### Step W.3: Project skill registry generated

Action:
`.atl/skill-registry.md` was generated with active project skill paths. `.atl/` was added to `.gitignore`.

Rationale:
The registry gives future agents exact `SKILL.md` paths without treating vendored SDD references as active execution skills.

Tradeoff:
The registry is a local agent artifact rather than submission documentation. The benefit is better continuity for future work.

## Ruby environment setup

Status: Completed

### Step E.1: Ruby installed

Action:
Ruby 3.3.11 with DevKit was installed through `winget` and verified from `C:\Ruby33-x64\bin`.

Rationale:
Runtime execution and RSpec verification require a real Ruby environment. Static YAML and Python checks were not enough to prove assignment behavior.

Tradeoff:
The installer did not immediately expose Ruby through the current shell `PATH`. The current session prepends `C:\Ruby33-x64\bin` explicitly.

### Step E.2: Bundler isolated to the project workspace

Action:
Bundler was configured to use project-local `.bundle` and `vendor/bundle` paths.

Rationale:
The default Bundler cache attempted to write outside the workspace. Project-local dependency paths keep generated files contained and easier to ignore.

Tradeoff:
Shell environment variables are required in the current session unless Ruby/Bundler global configuration is adjusted separately.

### Step E.3: Test suite executed

Action:
`bundle exec rspec` and the questionnaire CLI were executed successfully.

Result:
`18 examples, 0 failures`.

Rationale:
The implementation is now verified by Ruby runtime execution instead of static inspection only.

## Pre-package polish

Status: Completed

### Step P.1: Assignment command aligned

Action:
Root-level questionnaire YAML files were added so the assignment command can run with `personal_information.yaml,about_the_situation.yaml` directly.

Rationale:
The requested delivery command should work without requiring reviewers to infer the `config/` folder layout.

Tradeoff:
Configuration examples are duplicated at the root and under `config/`. The benefit is frictionless assignment execution.

### Step P.2: Terminal output aligned with sample details

Action:
Dropdown visibility annotations were moved before dropdown options, and the checkbox `Other` value was changed to `_`.

Rationale:
The sample output uses visibility annotations before dropdown options and shows `Other (value: '_')`. Matching these details reduces reviewer friction.

Tradeoff:
The internal value `_` is less semantic than `other`. The benefit is closer alignment with the assignment sample.

### Step P.3: Final verification document added

Action:
`docs/final-verification.md` was added with command, requirement coverage, and package include/exclude guidance.

Rationale:
Final review should be requirement-driven rather than based on confidence alone.

Tradeoff:
Another documentation artifact is added. The benefit is a clear checklist before packaging.

### Step P.4: Complex visibility fixture added

Action:
`urgent_support_resources` was added to the situation questionnaire with an `or` condition and a nested `not` condition.

Rationale:
The condition engine already supported `or` and `not`, but visible sample coverage reduces reviewer doubt before packaging.

Tradeoff:
One extra question appears in the terminal output. The benefit is stronger end-to-end evidence for the full visibility requirement.

### Step P.5: Challenge package generated

Action:
`legalAtoms-challenge.zip` was generated with a top-level `legalAtoms-challenge/` folder.

Rationale:
The package name should clearly identify the project and challenge submission.

Tradeoff:
`skills/` is included as optional reference material, while generated dependency caches and local agent state remain outside the zip.

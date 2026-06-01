# Questionnaire Evaluation Engine

A Ruby-based engine for declarative questionnaires. YAML definitions are validated, compiled into an intermediate representation, analyzed for configuration errors, evaluated against user responses, and rendered through a terminal adapter.

Originally developed from a LegalAtoms coding exercise, the repository has been expanded into a reviewable reference implementation focused on configuration safety, explicit domain boundaries, and predictable evaluation behavior.

## Highlights

- Declarative questionnaires defined in YAML.
- JSON Schema validation before domain loading.
- Static analysis for broken references, invalid conditions, type mismatches, and dependency cycles.
- Visibility rules composed through `value_check`, `and`, `or`, and `not`.
- Visibility-aware question references such as `{{ personal_information.name }}`.
- Active and inactive answer tracking without destructive deletion.
- Repeating groups with nested questions.
- Assignment-compatible terminal rendering.
- RSpec coverage for loading, compilation, analysis, evaluation, and rendering.

## Quick start

### Requirements

- Ruby `3.3.x`
- Bundler `2.5+`

### Install and verify

```bash
bundle install
bundle exec rspec
```

Expected result:

```text
23 examples, 0 failures
```

### Run the sample questionnaire

```bash
ruby questionnaire.rb \
  --config personal_information.yaml,about_the_situation.yaml \
  --responses user_response.yaml
```

PowerShell equivalent:

```powershell
ruby questionnaire.rb `
  --config personal_information.yaml,about_the_situation.yaml `
  --responses user_response.yaml
```

On Windows, RubyInstaller with DevKit can be used. If Ruby is not available in the current shell, the installation directory can be prepended temporarily:

```powershell
$env:Path = 'C:\Ruby33-x64\bin;' + $env:Path
```

## Example output

```text
**Personal Information**

1. What is the respondent's name? (text question)
   Answer: Sam
   You can enter at least <1> characters and at most <100> characters.

3. Do you have an alias? (boolean question)
   - (x) Yes (value: true)
   - ( ) No (value: false)

7. List each child. (repeating group question)
   Child 1:
   - Child name: Alex
   - Child date of birth: 2015-04-20
   - Child school: Lincoln Elementary
```

## Architecture

```mermaid
flowchart TD
  A[YAML questionnaire files] --> B[JSON Schema validation]
  B --> C[Configuration compiler]
  C --> D[Intermediate representation]
  D --> E[Static analyzer]
  E --> F[Evaluation engine]
  F --> G[Terminal renderer]
```

Questionnaire configuration is treated as a declarative domain contract rather than as a terminal rendering template.

| Layer | Responsibility |
|---|---|
| YAML configuration | Declares questionnaires, questions, options, visibility rules, references, and repeating groups. |
| JSON Schema validation | Rejects malformed documents before compilation. |
| Compiler | Normalizes raw YAML into typed internal definitions. |
| Static analyzer | Detects invalid references, incompatible conditions, and cycles before evaluation. |
| Evaluation engine | Resolves visibility, references, active answers, and inactive answers. |
| Terminal renderer | Formats evaluated questionnaires without owning business rules. |

## Key design decisions

| Decision | Rationale | Details |
|---|---|---|
| Preserve hidden answers as inactive values | Conditional navigation must not silently delete user input. | [Evaluation model](docs/evaluation.md) |
| Compile configuration before evaluation | Rendering concerns must remain separated from domain interpretation. | [Intermediate representation](docs/intermediate-representation.md) |
| Analyze dependencies statically | Broken references and cycles should fail before questionnaire execution. | [Static analysis](docs/static-analysis.md) |
| Keep rendering replaceable | The evaluated result should support future adapters beyond the terminal. | [Terminal renderer](docs/terminal-renderer.md) |

Additional tradeoffs are recorded in [DECISIONS.md](DECISIONS.md).

## Verification

Latest local verification:

```text
RSpec: 23 examples, 0 failures
CLI: evaluated questionnaires rendered successfully
```

The complete requirement matrix is available in [docs/final-verification.md](docs/final-verification.md). Continuous integration repeats the RSpec suite and CLI smoke test on every push and pull request.

## Project structure

```text
questionnaire.rb                 # CLI entrypoint
lib/                             # Loader, validator, compiler, analyzer, evaluator, renderer
config/                          # Organized questionnaire and response examples
schema/                          # JSON Schema contract
spec/                            # RSpec suite
docs/                            # Architecture, configuration, evaluation, and verification notes
skills/                          # Optional workflow reference material
personal_information.yaml        # Root questionnaire example
about_the_situation.yaml         # Root questionnaire example
user_response.yaml               # Root response example
```

## Documentation

| Document | Purpose |
|---|---|
| [Architecture](docs/architecture.md) | Evaluation pipeline and review guide. |
| [Configuration](docs/configuration.md) | YAML contract and response shape. |
| [Intermediate representation](docs/intermediate-representation.md) | Compiled domain model boundaries. |
| [Static analysis](docs/static-analysis.md) | Analyzer checks and error model. |
| [Evaluation](docs/evaluation.md) | Visibility, references, and answer-state behavior. |
| [Terminal renderer](docs/terminal-renderer.md) | Output rules and adapter boundary. |
| [Final verification](docs/final-verification.md) | Requirement coverage and executed checks. |
| [Implementation journal](docs/IMPLEMENTATION_JOURNAL.md) | Detailed construction record. |

## License

Released under the [MIT License](LICENSE).

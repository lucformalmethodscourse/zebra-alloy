# Maintaining this exemplar

This is a teaching repository. Favor clarity, reproducibility, and small,
inspectable examples over infrastructure that distracts from the models.

## Standardize the interface, not the environment

- Keep essential tasks runnable from a terminal with a checkout and the
  prerequisites documented in the README. Do not require a particular editor,
  extension, AI coding harness, or hosted environment.
- Use GNU Make as the shared interface for contributors and CI. Keep recipes
  compatible with macOS GNU Make 3.81. Optional GUI or editor integrations
  should not replace or duplicate the terminal workflow.
- Prefer lightweight, on-demand tool acquisition. Introduce a custom
  devcontainer only when a demonstrated provisioning or reproducibility need
  justifies it; keep it optional.

## Build and verification

- Pin tool versions in the Makefile. Keep automatic setup and an override for
  an existing tool installation. Keep downloads in `.tools/` and generated
  results in `.build/`, out of version control.
- Keep setup, environment diagnostics, syntax checks, and model execution
  separately invocable and discoverable through `make help`.
- Distinguish successful execution from verification of an expected outcome.
  Express expected outcomes in the specification where supported. Use small,
  reproducible scopes, keep diagnostic output, and check independent models
  even when one fails.
- Separate structural constraints, puzzle clues, and expected outcomes.
  Check expected outcomes as consequences of the clues, not as assumptions,
  and pair those checks with a run that shows the clues are satisfiable.

## Continuous integration

- Run the same Make targets as contributors; do not duplicate tool versions,
  model lists, or verification logic in the workflow.
- For JVM-based exemplars, test the tool's documented minimum Java version and
  the current recommended LTS. Pin the major versions explicitly and review
  the recommendation when a new LTS arrives.
- Let matrix jobs finish independently and give failure artifacts distinct
  names per configuration. Use least-privilege permissions and bounded run
  times.

## Evolving these conventions

- Keep the README synchronized with the workflow: document prerequisites,
  minimum and recommended runtimes, local reproduction, and how to interpret
  results. Do not make this file the only source of student-facing instructions.
- Record new, generalizable conventions here as they emerge. Keep concrete
  settings in the files that implement them. Promote a convention to shared
  guidance only after it has worked across exemplars, and scope it to the
  projects it actually fits.
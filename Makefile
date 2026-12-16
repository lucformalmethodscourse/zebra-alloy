# Alloy Analyzer façade for the puzzle models. Keep tools and per-run
# artifacts out of the source tree's model directories.
ALLOY_VERSION ?= 6.2.0
ALLOY_ARTIFACT := org.alloytools.alloy.dist
ALLOY_JAR_URL ?= https://repo.maven.apache.org/maven2/org/alloytools/$(ALLOY_ARTIFACT)/$(ALLOY_VERSION)/$(ALLOY_ARTIFACT)-$(ALLOY_VERSION).jar
LOCAL_JAR := .tools/alloy-$(ALLOY_VERSION).jar
ALLOY_JAR ?= $(LOCAL_JAR)
JAVA ?= java
COMMAND ?= 0
SOLVER ?= sat4j
REPEAT ?= 1
FORMAT ?= table
ALLOY_FLAGS ?=
BUILD_DIR := .build

# Modules may include helpers; only models are entry points for analysis.
MODULES := zebra superheroes
MODELS := zebra superheroes
MODEL ?= $(firstword $(MODELS))
MODEL_FILE = models/$(MODEL).als
# Alloy probes native solver libraries even when the selected solver is SAT4J.
ALLOY_JAVA = "$(JAVA)" --enable-native-access=ALL-UNNAMED
ALLOY = $(ALLOY_JAVA) -Djava.awt.headless=true -jar "$(ALLOY_JAR)"

.DEFAULT_GOAL := help
.PHONY: help list-modules list-models setup doctor syntax commands run check check-all gui clean require-java require-model

help:
	@printf '%s\n' \
	  'make list-modules List source modules' \
	  'make list-models  List runnable models' \
	  'make setup        Check or download the Alloy JAR' \
	  'make doctor       Check Java and the selected JAR (no download)' \
	  'make syntax       Parse and type-check all modules without solving' \
	  'make commands     List commands for MODEL' \
	  'make run          Execute COMMAND for MODEL and display the solutions' \
	  'make check        Execute all run and check commands for MODEL' \
	  'make check-all    Execute all models, continuing after failures' \
	  'make gui          Open MODEL in the Alloy Analyzer' \
	  'make clean        Remove .build/ artifacts, keeping .tools/' \
	  'Defaults: MODEL=$(firstword $(MODELS)), COMMAND=0, SOLVER=sat4j, REPEAT=1, FORMAT=table' \
	  'Overrides: ALLOY_VERSION, ALLOY_JAR_URL, ALLOY_JAR, JAVA, ALLOY_FLAGS' \
	  'Formats: table, text, json, xml, none'

list-modules:
	@printf '%s\n' $(MODULES)

list-models:
	@printf '%s\n' $(MODELS)

# Publish only a complete download. An external JAR is never overwritten.
setup: require-java
	@set -eu; \
	if [ ! -r "$(ALLOY_JAR)" ] || [ ! -f "$(ALLOY_JAR)" ]; then \
	  if [ "$(ALLOY_JAR)" != "$(LOCAL_JAR)" ]; then \
	    printf 'Alloy JAR not found or unreadable: %s\n' "$(ALLOY_JAR)" >&2; exit 1; \
	  fi; \
	  mkdir -p .tools; \
	  tmp=$$(mktemp "$(LOCAL_JAR).XXXXXX"); \
	  trap 'rm -f "$$tmp"' EXIT; \
	  trap 'exit 1' HUP INT TERM; \
	  printf 'Downloading Alloy %s from %s\n' "$(ALLOY_VERSION)" "$(ALLOY_JAR_URL)"; \
	  curl -fL --connect-timeout 15 --max-time 120 "$(ALLOY_JAR_URL)" -o "$$tmp"; \
	  mv -f "$$tmp" "$(LOCAL_JAR)"; \
	fi

require-java:
	@command -v "$(JAVA)" >/dev/null 2>&1 || { printf 'Java not found: %s\n' "$(JAVA)" >&2; exit 1; }

doctor: require-java
	@"$(JAVA)" -version
	@test -f "$(ALLOY_JAR)" && test -r "$(ALLOY_JAR)" || \
	  { printf 'Alloy JAR not found or unreadable: %s (run make setup)\n' "$(ALLOY_JAR)" >&2; exit 1; }
	@printf 'Alloy JAR: %s\n' "$(ALLOY_JAR)"
	@$(ALLOY) version

# `commands` uses the Analyzer's full parser/type checker, but invokes no solver.
syntax: setup
	@status=0; for module in $(MODULES); do \
	  printf 'Parsing models/%s.als\n' "$$module"; \
	  $(ALLOY) commands "models/$$module.als" >/dev/null || status=1; \
	done; exit $$status

require-model:
	@for model in $(MODELS); do \
	  if [ "$$model" = "$(MODEL)" ]; then \
	    if [ -f "$(MODEL_FILE)" ]; then exit 0; fi; \
	    printf 'Model file not found: %s\n' "$(MODEL_FILE)" >&2; exit 1; \
	  fi; \
	done; printf 'Unknown model: %s (run make list-models)\n' "$(MODEL)" >&2; exit 1

commands: require-model setup
	@$(ALLOY) commands "$(MODEL_FILE)"

# Use a fresh output directory: failed analyses keep their diagnostics, and
# repeated or parallel analyses never overwrite another run's results.
define execute
set -eu; \
mkdir -p "$(BUILD_DIR)/$(MODEL)"; \
work=$$(mktemp -d "$(BUILD_DIR)/$(MODEL)/run.XXXXXX"); \
printf 'Alloy output: %s\n' "$$work"; \
$(ALLOY) exec $(ALLOY_FLAGS) -o "$$work" -s "$(SOLVER)" -r "$(REPEAT)" -t "$(FORMAT)" $(1) "$(MODEL_FILE)"; \
test -s "$$work/receipt.json" || { printf 'No Alloy command executed (run make commands MODEL=%s)\n' "$(MODEL)" >&2; exit 1; }; \
$(2)
endef

run: require-model setup
	@$(call execute,-c "$(COMMAND)",for solution in "$$work"/*-solution-*; do \
	  if [ -f "$$solution" ]; then printf '\n--- %s ---\n' "$$solution"; cat "$$solution"; printf '\n'; fi; \
	done)

# The CLI enforces explicit Alloy `expect` annotations. SAT by itself is not
# a failure: a run may be looking for an instance rather than a counterexample.
check: require-model setup
	@$(call execute,, :)

check-all: setup
	@status=0; for model in $(MODELS); do \
	  printf '\n=== %s ===\n' "$$model"; \
	  $(MAKE) --no-print-directory check MODEL="$$model" || status=1; \
	done; exit $$status

gui: require-model setup
	@$(ALLOY_JAVA) -jar "$(ALLOY_JAR)" gui "$(MODEL_FILE)"

clean:
	rm -rf -- "$(BUILD_DIR)"
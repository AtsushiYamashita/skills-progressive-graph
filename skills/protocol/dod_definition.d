# DoD Protocol Definition
#
# Template for defining verifiable completion criteria.
# Each work package (WP) MUST have a DoD entry following this structure.
#
# LOGGING: Every DoD evaluation MUST emit verbose log entries at each check.

# === DoD Entry Format ===
# Fields marked [REQUIRED] must be present for every WP.

TASK_ID       = ""       # [REQUIRED] WBS ID (e.g., "1.1.1.1")
TASK_NAME     = ""       # [REQUIRED] Human-readable name
PARENT_ID     = ""       # [REQUIRED] Parent WBS node
EFFORT        = ""       # [REQUIRED] S | M | L | XL

# --- Completion Criteria ---
# List all conditions that must be TRUE for this WP to be "done".
# Each criterion MUST be objectively verifiable (no subjective judgment).
# Format: CRITERION_N = "measurable condition"

CRITERION_1   = ""       # [REQUIRED] At least one criterion
CRITERION_2   = ""       # [OPTIONAL]
CRITERION_3   = ""       # [OPTIONAL]

# --- Verification Method ---
# How each criterion is checked.
# Types: AUTO (command/script), MANUAL (checklist), ARTIFACT (file exists)

VERIFY_1      = ""       # [REQUIRED] Matches CRITERION_1
VERIFY_1_TYPE = "AUTO"   # AUTO | MANUAL | ARTIFACT
VERIFY_2      = ""       # [OPTIONAL]
VERIFY_2_TYPE = ""       # [OPTIONAL]
VERIFY_3      = ""       # [OPTIONAL]
VERIFY_3_TYPE = ""       # [OPTIONAL]

# --- Artifacts ---
# Files/outputs produced when this WP is done.

ARTIFACT_1    = ""       # [REQUIRED] At least one deliverable path
ARTIFACT_2    = ""       # [OPTIONAL]

# --- Logging Directives ---
# Verbose logging is MANDATORY for every DoD evaluation.
# The evaluator MUST emit the following log events:

LOG_LEVEL     = "VERBOSE"  # VERBOSE | NORMAL | QUIET
LOG_FORMAT    = "[DOD-EVAL] WP:{TASK_ID} | CHECK:{CRITERION_N} | RESULT:{PASS|FAIL} | DETAIL:{reason}"

# Log events required per evaluation:
#   1. [DOD-EVAL-START]  WP:{TASK_ID} | Evaluating {N} criteria
#   2. [DOD-EVAL-CHECK]  WP:{TASK_ID} | CHECK:{N} | CRITERION:"{text}" | RESULT:{PASS|FAIL}
#   3. [DOD-EVAL-END]    WP:{TASK_ID} | OVERALL:{PASS|FAIL} | PASSED:{n}/{total}
#   4. [DOD-EVAL-FAIL]   WP:{TASK_ID} | FAILED_CRITERIA:[list] | REMEDIATION:"{suggestion}"

# === Example ===
#
# TASK_ID       = "1.1.1.1"
# TASK_NAME     = "JWT signing function"
# PARENT_ID     = "1.1.1"
# EFFORT        = "M"
# CRITERION_1   = "Function returns valid RS256 JWT token"
# CRITERION_2   = "Unit test coverage >= 80%"
# CRITERION_3   = "No lint warnings (ruff check --select ALL)"
# VERIFY_1      = "pytest tests/test_jwt.py -v"
# VERIFY_1_TYPE = "AUTO"
# VERIFY_2      = "pytest --cov=src/jwt --cov-report=term"
# VERIFY_2_TYPE = "AUTO"
# VERIFY_3      = "ruff check src/jwt.py"
# VERIFY_3_TYPE = "AUTO"
# ARTIFACT_1    = "src/jwt.py"
# ARTIFACT_2    = "tests/test_jwt.py"
#
# Expected log output:
# [DOD-EVAL-START]  WP:1.1.1.1 | Evaluating 3 criteria
# [DOD-EVAL-CHECK]  WP:1.1.1.1 | CHECK:1 | CRITERION:"Function returns valid RS256 JWT token" | RESULT:PASS
# [DOD-EVAL-CHECK]  WP:1.1.1.1 | CHECK:2 | CRITERION:"Unit test coverage >= 80%" | RESULT:PASS
# [DOD-EVAL-CHECK]  WP:1.1.1.1 | CHECK:3 | CRITERION:"No lint warnings" | RESULT:FAIL
# [DOD-EVAL-END]    WP:1.1.1.1 | OVERALL:FAIL | PASSED:2/3
# [DOD-EVAL-FAIL]   WP:1.1.1.1 | FAILED_CRITERIA:[3] | REMEDIATION:"Run ruff check --fix src/jwt.py"

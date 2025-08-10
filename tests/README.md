# Tradekeep Content Automation Tests

Comprehensive test suite for validating N8N workflow functionality, content quality, and system reliability.

## Quick Start

```bash
# Run all tests
cd tests
npm test

# Run individual test types
npm run test:unit          # Topic Analysis unit tests  
npm run test:regression    # Validator scoring regression tests
npm run test:e2e          # End-to-end workflow tests

# Direct execution
node run-all-tests.js
node unit/topic-analysis.test.js
node regression/validator-scoring.test.js
node e2e/end-to-end-workflow.test.js
```

## Test Types

### 1. Unit Tests (`unit/`)
- **Topic Analysis**: Tests 20 sample topics → brand pillar mappings
- Validates trigger word matching and default fallback logic
- Success criteria: ≥95% accuracy rate

### 2. Regression Tests (`regression/`)  
- **Validator Scoring**: Ensures scoring thresholds remain consistent
- Tests content quality assessment across multiple scenarios
- Prevents unintended changes to validation logic

### 3. End-to-End Tests (`e2e/`)
- **Complete Workflow**: POST request → content generation → validation → database → metrics
- Tests the revenge trading scenario specified in requirements
- Validates full system integration

## Test Results

Results are automatically saved to `results/`:
- `topic-analysis-test-results.json`
- `validator-regression-results.json` 
- `e2e-workflow-results.json`
- `comprehensive-test-report.json`

## Requirements

- Node.js ≥14.0.0
- N8N instance running (for E2E tests)
- PostgreSQL database (for E2E tests)

## Documentation

See `/docs/testing.md` for complete testing documentation.

## Exit Codes

- `0`: All tests passed
- `1`: One or more tests failed

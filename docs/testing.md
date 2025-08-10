# Tradekeep Content Automation Testing Documentation

## Overview

This document outlines the comprehensive testing strategy and implementation for the Tradekeep Content Automation N8N workflows. The testing suite ensures reliable topic analysis, validation scoring, and end-to-end workflow functionality.

## Test Suite Architecture

```
tests/
├── unit/
│   └── topic-analysis.test.js      # Unit tests for Topic Analysis mappings
├── regression/
│   └── validator-scoring.test.js   # Regression tests for Validator scoring
├── e2e/
│   └── end-to-end-workflow.test.js # End-to-end workflow tests
├── results/                        # Test execution results
├── run-all-tests.js               # Master test runner
└── package.json                   # Test configuration
```

## Testing Implementation

### 1. Topic Analysis Unit Tests (`tests/unit/topic-analysis.test.js`)

**Purpose**: Validates that the Topic Analysis node correctly maps 20 sample topics to their expected brand pillars.

**Test Coverage**:
- **20 sample topics** tested across all 4 brand pillars
- Tests keyword trigger matching logic
- Validates default fallback behavior
- Includes edge cases and combined triggers

**Brand Pillars Tested**:
1. **Internal Operating System** - triggers: `discipline`, `system`, `internal`, `results`, `consistency`
2. **Psychology Over Strategy** - triggers: `psychology`, `mental`, `emotional`, `mindset`, `control`  
3. **Discipline Over Dopamine** - triggers: `discipline`, `consistency`, `emotional`, `dopamine`, `choice`
4. **Systems vs Reactive Trading** - triggers: `amateur`, `professional`, `systematic`, `reactive`, `execution`

**Sample Test Cases**:
```javascript
// High-confidence matches
{ topic: 'Trading Psychology Fundamentals', expectedPillar: 'Psychology Over Strategy' }
{ topic: 'Building Trading Discipline', expectedPillar: 'Internal Operating System' }
{ topic: 'Amateur vs Professional Trading', expectedPillar: 'Systems vs Reactive Trading' }

// Edge cases
{ topic: 'revenge trading', expectedPillar: 'Internal Operating System' } // Default fallback
{ topic: 'Emotional Consistency in Trading', expectedPillar: 'Discipline Over Dopamine' } // Multiple triggers
```

**Success Criteria**: ≥95% accuracy rate (19/20 tests passing)

### 2. Validator Scoring Regression Tests (`tests/regression/validator-scoring.test.js`)

**Purpose**: Ensures validation scoring thresholds remain consistent and catch content quality issues reliably.

**Test Coverage**:
- **Threshold regression verification** - ensures scoring thresholds haven't changed
- **Content quality assessment** across multiple quality levels
- **Auto-approval logic testing** 
- **Platform-specific scoring validation**
- **Edge cases** (too short, too long, borderline quality content)

**Validation Scoring System**:
```javascript
const thresholds = {
  minOverallScore: 7.0,        // Content must score 7/10 to auto-approve
  minBrandVoiceScore: 6.0,     // Brand voice alignment minimum
  minClarityScore: 6.5,        // Content clarity minimum  
  minEngagementScore: 6.0,     // Predicted engagement minimum
  minTechnicalScore: 5.0,      // Technical quality minimum
  maxContentLength: 2000,      // Character limit
  minContentLength: 50         // Minimum useful content length
};
```

**Scoring Components**:
- **Brand Voice** (30% weight) - TK-specific patterns and language
- **Clarity** (25% weight) - Content structure and readability
- **Engagement** (25% weight) - Platform-optimized engagement factors
- **Technical** (10% weight) - Grammar, formatting, length
- **Length** (10% weight) - Optimal content length scoring

**Test Scenarios**:
1. **High Quality TK Content** - Should auto-approve (≥7.5 overall score)
2. **Poor Quality Content** - Should reject (≤5.0 overall score) 
3. **Borderline Content** - Should require human approval (6.0-7.0 range)
4. **Platform-Specific Content** - Instagram POV format optimization
5. **Length Edge Cases** - Too short/long content handling

### 3. End-to-End Workflow Tests (`tests/e2e/end-to-end-workflow.test.js`)

**Purpose**: Tests the complete workflow from POST request through to published content and metrics collection.

**Test Workflow**:
```
POST Request → Topic Analysis → Content Generation → Validation → Approval Routing → Database Storage → Metrics Collection
```

**Primary Test Case** (as specified in requirements):
```json
{
  "topic": "revenge trading",
  "contentType": "deep-educational", 
  "platform": "instagram"
}
```

**Expected Workflow Outcomes**:
- **Topic Analysis**: Maps to "Internal Operating System" pillar (default)
- **Content Generation**: Produces TK brand-compliant educational content
- **Validation**: Scores content and routes for human approval
- **Database**: Creates content and approval records
- **Metrics**: Tracks processing times and performance data

**Test Stages**:
1. **POST Request** - Webhook receives request and returns valid response
2. **Workflow Completion** - Verifies N8N workflow executes successfully  
3. **Database Verification** - Confirms records created in PostgreSQL
4. **Metrics Collection** - Validates performance tracking data

**Additional Scenario Tests**:
- Trading Psychology → LinkedIn → Psychology Over Strategy
- Building Discipline → Twitter → Internal Operating System  
- Systematic Trading → Instagram → Systems vs Reactive Trading

## Running the Tests

### Prerequisites
- Node.js ≥14.0.0
- N8N instance running (for E2E tests)
- PostgreSQL database accessible (for E2E tests)

### Quick Start
```bash
# Run all tests
cd tests
npm test

# Run individual test suites
npm run test:unit          # Topic Analysis tests
npm run test:regression    # Validator scoring tests  
npm run test:e2e          # End-to-end workflow tests

# Alternative direct execution
node tests/run-all-tests.js
node tests/unit/topic-analysis.test.js
node tests/regression/validator-scoring.test.js
node tests/e2e/end-to-end-workflow.test.js
```

### Environment Configuration

For E2E tests, set environment variables:
```bash
export N8N_WEBHOOK_URL="http://localhost:5678/webhook"  # N8N webhook base URL
export DB_HOST="localhost"                              # PostgreSQL host
export DB_PORT="5432"                                   # PostgreSQL port
export DB_NAME="automation"                             # Database name
export DB_USER="n8n_user"                              # Database user
export DB_PASS="your_password"                         # Database password
```

## Test Results and Reports

### Automated Reports
All test runs generate detailed reports:
- `tests/results/topic-analysis-test-results.json` - Unit test results
- `tests/results/validator-regression-results.json` - Regression test results
- `tests/results/e2e-workflow-results.json` - E2E test results  
- `tests/results/comprehensive-test-report.json` - Combined results

### Success Criteria
- **Unit Tests**: ≥95% pass rate (19/20 topic mappings correct)
- **Regression Tests**: 100% pass rate (no threshold changes, all scenarios behave consistently)
- **E2E Tests**: 100% pass rate (complete workflow functions correctly)

### Performance Benchmarks
- **Total Test Execution**: <60 seconds
- **Individual Workflow**: <30 seconds
- **Content Generation**: <15 seconds
- **Database Operations**: <3 seconds

## Quality Gates

### Pre-Deployment Checklist
- [ ] All unit tests passing
- [ ] No regression test failures
- [ ] E2E workflow test successful
- [ ] Performance benchmarks met
- [ ] No validation threshold changes without approval

### Continuous Integration
Tests can be integrated into CI/CD pipelines:
```bash
# CI/CD script example
#!/bin/bash
cd tests
npm test
EXIT_CODE=$?

if [ $EXIT_CODE -eq 0 ]; then
  echo "✅ All tests passed - Ready for deployment"
else
  echo "❌ Tests failed - Blocking deployment" 
  exit 1
fi
```

## Test Data Management

### Topic Analysis Test Data
- **20 carefully selected topics** covering all brand pillars
- **Edge cases** including low-trigger topics and multi-trigger scenarios
- **Platform variations** (Instagram, LinkedIn, Twitter)
- **Content type coverage** (deep-educational, pov-scenarios, power-statements, comparison-charts)

### Validation Test Data
- **High-quality TK content** with authentic brand voice patterns
- **Poor-quality content** with hype language and weak messaging
- **Borderline content** for threshold testing
- **Platform-specific formats** (Instagram POV, LinkedIn posts)
- **Length extremes** (too short, too long, optimal)

## Troubleshooting

### Common Issues

**Topic Analysis Tests Failing**:
- Verify brand pillar trigger words haven't changed
- Check default fallback logic for unmatched topics
- Validate test expectations against actual trigger matching

**Validator Regression Failures**:
- Review scoring threshold changes in validator logic
- Check if brand voice patterns have been modified
- Verify weighted scoring calculation remains consistent

**E2E Tests Timeout**:
- Increase timeout values for slower environments
- Verify N8N webhook URLs are accessible
- Check database connectivity and credentials

### Debugging
Enable verbose logging:
```bash
DEBUG=1 node tests/run-all-tests.js
```

## Maintenance

### Regular Updates
- **Monthly**: Review and update test cases based on content patterns
- **Quarterly**: Validate scoring thresholds against real content performance
- **On workflow changes**: Update E2E tests to match new workflow logic

### Adding New Tests
1. Create test file in appropriate directory (`unit/`, `regression/`, `e2e/`)
2. Add to test runner in `tests/run-all-tests.js`
3. Update this documentation
4. Verify integration with existing test suite

## Compliance and Validation

### Brand Alignment Testing
All tests validate content adheres to Tradekeep brand standards:
- **Contrarian truth formula** patterns
- **Internal systems language** usage
- **Choice statements** structure  
- **Psychology focus** over technical analysis
- **Anti-hype language** enforcement

### Quality Assurance
- Tests cover all critical workflow paths
- Edge cases and failure scenarios included
- Performance benchmarks prevent regression
- Database integrity validated
- Metrics collection verified

---

**Version**: 1.0.0  
**Last Updated**: 2024-01-09  
**Maintained by**: Tradekeep Systems Team

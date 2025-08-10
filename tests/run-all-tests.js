#!/usr/bin/env node
// Test Runner - Executes all TK Content Automation tests in the correct sequence
// Usage: node tests/run-all-tests.js

const { execSync } = require('child_process');
const fs = require('fs');
const path = require('path');

console.log('🧪 TRADEKEEP CONTENT AUTOMATION TEST SUITE');
console.log('===========================================\n');

const testSuites = [
  {
    name: 'Topic Analysis Unit Tests',
    file: 'tests/unit/topic-analysis.test.js',
    description: 'Tests Topic Analysis mappings: 20 sample topics → correct brand pillar output'
  },
  {
    name: 'Validator Scoring Regression Tests', 
    file: 'tests/regression/validator-scoring.test.js',
    description: 'Tests Validator scoring thresholds for consistency'
  },
  {
    name: 'End-to-End Workflow Tests',
    file: 'tests/e2e/end-to-end-workflow.test.js', 
    description: 'Tests complete flow: POST {topic:\'revenge trading\', contentType:\'deep-educational\', platform:\'instagram\'} → published + metrics'
  }
];

let totalTests = 0;
let passedTests = 0;
let failedTests = 0;
const results = [];

console.log('📋 Test Execution Plan:');
testSuites.forEach((suite, index) => {
  console.log(`${index + 1}. ${suite.name}`);
  console.log(`   ${suite.description}`);
});
console.log('\n🚀 Starting test execution...\n');

// Run each test suite
for (const [index, suite] of testSuites.entries()) {
  console.log(`\n${'='.repeat(60)}`);
  console.log(`RUNNING: ${suite.name} (${index + 1}/${testSuites.length})`);
  console.log(`${'='.repeat(60)}\n`);
  
  const startTime = Date.now();
  let testResult = {
    name: suite.name,
    file: suite.file,
    description: suite.description,
    startTime: new Date().toISOString(),
    success: false,
    executionTime: 0,
    output: '',
    error: null
  };
  
  try {
    // Execute the test file
    const output = execSync(`node "${suite.file}"`, { 
      encoding: 'utf8',
      stdio: 'pipe',
      timeout: 120000 // 2 minute timeout per test suite
    });
    
    const executionTime = Date.now() - startTime;
    testResult.success = true;
    testResult.executionTime = executionTime;
    testResult.output = output;
    
    console.log(output);
    console.log(`\n✅ ${suite.name} COMPLETED SUCCESSFULLY`);
    console.log(`⏱️  Execution Time: ${executionTime}ms`);
    
    passedTests++;
    
  } catch (error) {
    const executionTime = Date.now() - startTime;
    testResult.success = false;
    testResult.executionTime = executionTime;
    testResult.error = error.message;
    testResult.output = error.stdout || error.stderr || '';
    
    console.log(`❌ ${suite.name} FAILED`);
    console.log(`⏱️  Execution Time: ${executionTime}ms`);
    console.log(`Error: ${error.message}`);
    
    if (error.stdout) {
      console.log('\nSTDOUT:');
      console.log(error.stdout);
    }
    
    if (error.stderr) {
      console.log('\nSTDERR:');
      console.log(error.stderr);
    }
    
    failedTests++;
  }
  
  results.push(testResult);
  totalTests++;
}

// Generate final report
console.log(`\n${'='.repeat(60)}`);
console.log('FINAL TEST SUITE RESULTS');
console.log(`${'='.repeat(60)}\n`);

console.log('📊 SUMMARY');
console.log('----------');
console.log(`Total Test Suites: ${totalTests}`);
console.log(`✅ Passed: ${passedTests}`);
console.log(`❌ Failed: ${failedTests}`);
console.log(`🎯 Success Rate: ${Math.round((passedTests/totalTests)*100)}%`);

console.log('\n📋 DETAILED RESULTS');
console.log('-------------------');
results.forEach((result, index) => {
  const status = result.success ? '✅ PASS' : '❌ FAIL';
  const time = `${result.executionTime}ms`;
  console.log(`${index + 1}. ${status} ${result.name} (${time})`);
  if (!result.success && result.error) {
    console.log(`   Error: ${result.error}`);
  }
});

// Save comprehensive test report
const finalReport = {
  timestamp: new Date().toISOString(),
  testSuiteVersion: '1.0.0',
  totalTestSuites: totalTests,
  passedTestSuites: passedTests,
  failedTestSuites: failedTests,
  overallSuccessRate: Math.round((passedTests/totalTests)*100),
  executionTimeTotal: results.reduce((sum, r) => sum + r.executionTime, 0),
  testSuites: results,
  environment: {
    nodeVersion: process.version,
    platform: process.platform,
    workingDirectory: process.cwd()
  }
};

// Ensure results directory exists
if (!fs.existsSync('tests/results')) {
  fs.mkdirSync('tests/results', { recursive: true });
}

fs.writeFileSync(
  'tests/results/comprehensive-test-report.json',
  JSON.stringify(finalReport, null, 2)
);

console.log('\n💾 REPORTS SAVED');
console.log('----------------');
console.log('✅ Comprehensive report: tests/results/comprehensive-test-report.json');
console.log('✅ Individual test results available in tests/results/');

// Performance insights
const totalExecutionTime = finalReport.executionTimeTotal;
console.log('\n⚡ PERFORMANCE INSIGHTS');
console.log('-----------------------');
console.log(`Total Execution Time: ${totalExecutionTime}ms (${Math.round(totalExecutionTime/1000)}s)`);

if (totalExecutionTime > 60000) {
  console.log('⚠️  Test suite execution took longer than 1 minute');
} else {
  console.log('✅ Test execution completed within acceptable time');
}

// Quality gate check
console.log('\n🚪 QUALITY GATE');
console.log('---------------');

if (passedTests === totalTests) {
  console.log('✅ ALL TESTS PASSED - Quality gate: PASS');
  console.log('🚀 System ready for deployment');
} else {
  console.log('❌ SOME TESTS FAILED - Quality gate: FAIL');
  console.log('🛑 Review failures before deployment');
}

// Exit with appropriate code for CI/CD
const exitCode = passedTests === totalTests ? 0 : 1;
console.log(`\n🏁 Test suite completed with exit code: ${exitCode}\n`);
process.exit(exitCode);

// Topic Analysis Unit Tests
// Tests the Topic Analysis node's ability to map topics to correct brand pillars

const crypto = require('crypto');

// Mock the Topic Analysis logic extracted from the workflow
const tkBrandPillars = {
  'Internal Operating System': {
    triggers: ['discipline', 'system', 'internal', 'results', 'consistency'],
    patterns: ['contrarian_truth_formula', 'internal_systems_language'],
    contentTypes: ['deep-educational', 'power-statements']
  },
  'Psychology Over Strategy': {
    triggers: ['psychology', 'mental', 'emotional', 'mindset', 'control'],
    patterns: ['contrarian_truth_formula', 'choice_statements'],
    contentTypes: ['deep-educational', 'pov-scenarios']
  },
  'Discipline Over Dopamine': {
    triggers: ['discipline', 'consistency', 'emotional', 'dopamine', 'choice'],
    patterns: ['choice_statements', 'internal_systems_language'],
    contentTypes: ['power-statements', 'pov-scenarios']
  },
  'Systems vs Reactive Trading': {
    triggers: ['amateur', 'professional', 'systematic', 'reactive', 'execution'],
    patterns: ['contrarian_truth_formula'],
    contentTypes: ['comparison-charts', 'deep-educational']
  }
};

// Topic Analysis function extracted from workflow
function analyzeTopicForBrandPillar(topic, contentType, platform, urgency = 'normal') {
  const topicLower = topic.toLowerCase();

  // Find matching brand pillar
  let matchedPillar = null;
  let maxMatches = 0;

  for (const [pillar, data] of Object.entries(tkBrandPillars)) {
    const matches = data.triggers.filter(trigger => topicLower.includes(trigger)).length;
    if (matches > maxMatches) {
      maxMatches = matches;
      matchedPillar = { name: pillar, ...data };
    }
  }

  // Default to Internal Operating System if no match
  if (!matchedPillar) {
    matchedPillar = { name: 'Internal Operating System', ...tkBrandPillars['Internal Operating System'] };
  }

  return {
    originalTopic: topic,
    brandPillar: matchedPillar.name,
    recommendedPatterns: matchedPillar.patterns,
    contentType: contentType,
    platform: platform,
    urgency: urgency,
    tkContext: {
      tone: 'Authoritative but relatable, tough love coaching approach',
      focus: 'Psychology and internal systems over technical analysis',
      approach: 'Challenge common trading assumptions with contrarian insights'
    }
  };
}

// Test Data: 20 sample topics with expected brand pillar mappings
const testCases = [
  // Internal Operating System - should match on 'discipline', 'system', 'internal', 'results', 'consistency'
  {
    topic: 'Building Trading Discipline',
    contentType: 'deep-educational',
    platform: 'instagram',
    expectedPillar: 'Internal Operating System'
  },
  {
    topic: 'Creating Consistent Results',
    contentType: 'power-statements',
    platform: 'twitter',
    expectedPillar: 'Internal Operating System'
  },
  {
    topic: 'Your Internal Trading System',
    contentType: 'deep-educational', 
    platform: 'linkedin',
    expectedPillar: 'Internal Operating System'
  },
  
  // Psychology Over Strategy - should match on 'psychology', 'mental', 'emotional', 'mindset', 'control'
  {
    topic: 'Trading Psychology Fundamentals',
    contentType: 'deep-educational',
    platform: 'instagram',
    expectedPillar: 'Psychology Over Strategy'
  },
  {
    topic: 'Mental Game of Trading',
    contentType: 'pov-scenarios',
    platform: 'twitter',
    expectedPillar: 'Psychology Over Strategy'
  },
  {
    topic: 'Emotional Control in Markets',
    contentType: 'deep-educational',
    platform: 'linkedin',
    expectedPillar: 'Psychology Over Strategy'
  },
  {
    topic: 'Developing Trading Mindset',
    contentType: 'pov-scenarios',
    platform: 'instagram',
    expectedPillar: 'Psychology Over Strategy'
  },
  
  // Discipline Over Dopamine - should match on 'discipline', 'consistency', 'emotional', 'dopamine', 'choice'
  {
    topic: 'Choosing Discipline Over Dopamine',
    contentType: 'power-statements',
    platform: 'twitter',
    expectedPillar: 'Discipline Over Dopamine'
  },
  {
    topic: 'Consistency vs Emotional Trading',
    contentType: 'pov-scenarios',
    platform: 'instagram',
    expectedPillar: 'Discipline Over Dopamine'
  },
  {
    topic: 'Making Better Trading Choices',
    contentType: 'power-statements',
    platform: 'linkedin',
    expectedPillar: 'Discipline Over Dopamine'
  },
  
  // Systems vs Reactive Trading - should match on 'amateur', 'professional', 'systematic', 'reactive', 'execution'
  {
    topic: 'Amateur vs Professional Trading',
    contentType: 'comparison-charts',
    platform: 'instagram',
    expectedPillar: 'Systems vs Reactive Trading'
  },
  {
    topic: 'Systematic Trading Approach',
    contentType: 'deep-educational',
    platform: 'linkedin',
    expectedPillar: 'Systems vs Reactive Trading'
  },
  {
    topic: 'Reactive Trading Mistakes',
    contentType: 'deep-educational',
    platform: 'twitter',
    expectedPillar: 'Systems vs Reactive Trading'
  },
  {
    topic: 'Professional Execution Methods',
    contentType: 'comparison-charts',
    platform: 'instagram',
    expectedPillar: 'Systems vs Reactive Trading'
  },
  
  // Edge cases and combinations
  {
    topic: 'revenge trading',  // Special case from task requirement
    contentType: 'deep-educational',
    platform: 'instagram', 
    expectedPillar: 'Internal Operating System' // Should default since no direct triggers
  },
  {
    topic: 'Risk Management Psychology', // Should match Psychology due to 'psychology' trigger
    contentType: 'deep-educational',
    platform: 'linkedin',
    expectedPillar: 'Psychology Over Strategy'
  },
  {
    topic: 'Developing Systematic Discipline', // Multiple triggers - should match highest count
    contentType: 'power-statements',
    platform: 'twitter',
    expectedPillar: 'Discipline Over Dopamine' // discipline appears in this pillar
  },
  {
    topic: 'Market Analysis Fundamentals', // No triggers - should default
    contentType: 'deep-educational',
    platform: 'instagram',
    expectedPillar: 'Internal Operating System'
  },
  {
    topic: 'Professional Mindset Development', // professional + mindset
    contentType: 'pov-scenarios',
    platform: 'linkedin',
    expectedPillar: 'Psychology Over Strategy' // mindset should win over professional
  },
  {
    topic: 'Emotional Consistency in Trading', // emotional + consistency
    contentType: 'power-statements',
    platform: 'instagram',
    expectedPillar: 'Discipline Over Dopamine' // Both triggers appear here
  }
];

// Test Suite
console.log('🧪 TOPIC ANALYSIS UNIT TESTS');
console.log('==============================\n');

let passed = 0;
let failed = 0;
const results = [];

testCases.forEach((testCase, index) => {
  const result = analyzeTopicForBrandPillar(
    testCase.topic, 
    testCase.contentType, 
    testCase.platform
  );
  
  const isCorrect = result.brandPillar === testCase.expectedPillar;
  const status = isCorrect ? '✅ PASS' : '❌ FAIL';
  
  if (isCorrect) {
    passed++;
  } else {
    failed++;
  }
  
  results.push({
    test: index + 1,
    topic: testCase.topic,
    expected: testCase.expectedPillar,
    actual: result.brandPillar,
    status: isCorrect,
    patterns: result.recommendedPatterns,
    contentType: result.contentType
  });
  
  console.log(`Test ${index + 1}/20: ${status}`);
  console.log(`  Topic: "${testCase.topic}"`);
  console.log(`  Expected Pillar: ${testCase.expectedPillar}`);
  console.log(`  Actual Pillar: ${result.brandPillar}`);
  if (!isCorrect) {
    console.log(`  ⚠️  MISMATCH DETECTED`);
  }
  console.log(`  Recommended Patterns: [${result.recommendedPatterns.join(', ')}]`);
  console.log('');
});

// Summary
console.log('TEST SUMMARY');
console.log('============');
console.log(`✅ Passed: ${passed}/20 (${Math.round(passed/20*100)}%)`);
console.log(`❌ Failed: ${failed}/20 (${Math.round(failed/20*100)}%)`);
console.log('');

// Detailed failure analysis
if (failed > 0) {
  console.log('FAILURE ANALYSIS');
  console.log('=================');
  const failedTests = results.filter(r => !r.status);
  failedTests.forEach(test => {
    console.log(`❌ Test ${test.test}: "${test.topic}"`);
    console.log(`   Expected: ${test.expected} | Got: ${test.actual}`);
  });
  console.log('');
}

// Export results for further analysis if needed
const testReport = {
  timestamp: new Date().toISOString(),
  totalTests: testCases.length,
  passed,
  failed,
  passRate: Math.round(passed/testCases.length*100),
  results,
  tkBrandPillars // Include pillars config for reference
};

// Save test report
require('fs').writeFileSync(
  'tests/results/topic-analysis-test-results.json', 
  JSON.stringify(testReport, null, 2)
);

console.log('✅ Test results saved to: tests/results/topic-analysis-test-results.json');
console.log(`🎯 Overall Success Rate: ${testReport.passRate}%`);

// Exit with appropriate code
process.exit(failed > 0 ? 1 : 0);

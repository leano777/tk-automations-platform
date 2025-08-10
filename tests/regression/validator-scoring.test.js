// Validator Scoring Regression Tests
// Ensures validation thresholds remain consistent and catch content quality issues

const crypto = require('crypto');

// Mock Validator Logic - Based on content quality assessment patterns
class TKContentValidator {
  constructor() {
    // Validation thresholds - these are the regression test targets
    this.thresholds = {
      minOverallScore: 7.0,        // Content must score 7/10 to auto-approve
      minBrandVoiceScore: 6.0,     // Brand voice alignment minimum
      minClarityScore: 6.5,        // Content clarity minimum  
      minEngagementScore: 6.0,     // Predicted engagement minimum
      minTechnicalScore: 5.0,      // Technical quality minimum
      maxContentLength: 2000,      // Character limit
      minContentLength: 50         // Minimum useful content length
    };
  }

  // Main validation function that should maintain consistent scoring
  validate(content, enhancedTopic) {
    const scores = {
      brand_voice: this.scoreBrandVoice(content, enhancedTopic),
      clarity: this.scoreClarity(content),
      engagement: this.scoreEngagement(content, enhancedTopic),
      technical: this.scoreTechnical(content),
      length: this.scoreLength(content)
    };

    // Calculate overall score (weighted average)
    const weights = {
      brand_voice: 0.3,
      clarity: 0.25,
      engagement: 0.25,  
      technical: 0.1,
      length: 0.1
    };

    scores.overall = Object.keys(weights).reduce((sum, key) => {
      return sum + (scores[key] * weights[key]);
    }, 0);

    // Generate feedback based on low scores
    const feedback = this.generateFeedback(scores, content, enhancedTopic);
    
    // Auto-approval logic
    const approved = scores.overall >= this.thresholds.minOverallScore &&
                     scores.brand_voice >= this.thresholds.minBrandVoiceScore &&
                     scores.clarity >= this.thresholds.minClarityScore &&
                     scores.engagement >= this.thresholds.minEngagementScore;

    return {
      approved,
      scores: {
        ...scores,
        overall: Math.round(scores.overall * 10) / 10 // Round to 1 decimal
      },
      feedback,
      validation_timestamp: new Date().toISOString()
    };
  }

  scoreBrandVoice(content, enhancedTopic) {
    let score = 5.0; // Base score
    const contentLower = content.toLowerCase();
    
    // TK Brand Voice patterns
    const patterns = {
      contrarian_truth: ['you think', 'reality:', 'truth is'],
      internal_systems: ['your system', 'internal', 'results are outputs'],
      choice_statements: ['i choose', 'choose', 'over'],
      tough_love: ['stop', 'enough', 'time to', 'reality check'],
      psychology_focus: ['mental', 'psychology', 'mindset', 'emotional'],
      anti_hype: true // Penalize hype words
    };

    // Positive brand voice indicators
    patterns.contrarian_truth.forEach(phrase => {
      if (contentLower.includes(phrase)) score += 0.8;
    });
    patterns.internal_systems.forEach(phrase => {
      if (contentLower.includes(phrase)) score += 0.7;
    });
    patterns.choice_statements.forEach(phrase => {
      if (contentLower.includes(phrase)) score += 0.6;
    });
    patterns.tough_love.forEach(phrase => {
      if (contentLower.includes(phrase)) score += 0.5;
    });
    patterns.psychology_focus.forEach(phrase => {
      if (contentLower.includes(phrase)) score += 0.4;
    });

    // Negative indicators (hype/salesy language)
    const hypeWords = ['amazing', 'incredible', 'guaranteed', 'secret', 'hack', 'trick'];
    hypeWords.forEach(word => {
      if (contentLower.includes(word)) score -= 1.0;
    });

    return Math.max(0, Math.min(10, score));
  }

  scoreClarity(content) {
    let score = 5.0;
    
    // Length factors
    if (content.length < 100) score -= 2;
    if (content.length > 1500) score += 1;
    
    // Structure indicators
    const sentences = content.split('.').length - 1;
    if (sentences < 3) score -= 1;
    if (sentences > 10) score += 0.5;
    
    // Clear language patterns
    const clarityIndicators = [
      'here\'s why', 'the truth', 'simply put', 'here\'s what', 'bottom line'
    ];
    clarityIndicators.forEach(phrase => {
      if (content.toLowerCase().includes(phrase)) score += 0.3;
    });

    return Math.max(0, Math.min(10, score));
  }

  scoreEngagement(content, enhancedTopic) {
    let score = 5.0;
    
    // Platform-specific adjustments
    if (enhancedTopic.platform === 'instagram') {
      if (content.length > 2200) score -= 2; // Instagram limit consideration
      if (content.includes('POV:')) score += 1; // Instagram-friendly format
    }
    
    // Engagement patterns
    const engagementIndicators = [
      { pattern: '\\?', weight: 0.2 }, // Questions engage (escaped question mark)
      { pattern: 'you', weight: 0.2 }, // Direct address
      { pattern: 'your', weight: 0.2 }, // Direct address
      { pattern: 'stop', weight: 0.2 }, // Action words
      { pattern: 'start', weight: 0.2 }, // Action words
      { pattern: 'think about', weight: 0.2 },
      { pattern: 'imagine', weight: 0.2 },
      { pattern: 'consider', weight: 0.2 }
    ];
    
    engagementIndicators.forEach(({ pattern, weight }) => {
      const occurrences = (content.toLowerCase().match(new RegExp(pattern, 'g')) || []).length;
      score += occurrences * weight;
    });

    return Math.max(0, Math.min(10, score));
  }

  scoreTechnical(content) {
    let score = 8.0; // Start high, deduct for issues
    
    // Technical quality checks
    if (content.length < this.thresholds.minContentLength) score -= 3;
    if (content.length > this.thresholds.maxContentLength) score -= 2;
    
    // Grammar/structure penalties (basic checks)
    const doubleSpaces = (content.match(/  /g) || []).length;
    score -= doubleSpaces * 0.1;
    
    // Check for proper capitalization
    const sentences = content.split('.').filter(s => s.trim().length > 0);
    const properlyCapitalized = sentences.filter(s => /^[A-Z]/.test(s.trim())).length;
    if (properlyCapitalized / sentences.length < 0.8) score -= 1;

    return Math.max(0, Math.min(10, score));
  }

  scoreLength(content) {
    const length = content.length;
    
    if (length < this.thresholds.minContentLength) return 0;
    if (length > this.thresholds.maxContentLength) return 3;
    
    // Sweet spot: 300-800 characters
    if (length >= 300 && length <= 800) return 10;
    if (length >= 150 && length <= 1200) return 8;
    if (length >= 100 && length <= 1500) return 6;
    
    return 4;
  }

  generateFeedback(scores, content, enhancedTopic) {
    const feedback = [];
    
    if (scores.brand_voice < this.thresholds.minBrandVoiceScore) {
      feedback.push('Content lacks authentic Tradekeep brand voice patterns');
    }
    if (scores.clarity < this.thresholds.minClarityScore) {
      feedback.push('Content could be clearer and more direct');
    }
    if (scores.engagement < this.thresholds.minEngagementScore) {
      feedback.push('Content needs more engaging elements (questions, direct address)');
    }
    if (scores.technical < this.thresholds.minTechnicalScore) {
      feedback.push('Technical quality issues detected (length, formatting, grammar)');
    }
    if (scores.overall < this.thresholds.minOverallScore) {
      feedback.push('Overall content quality below auto-approval threshold');
    }
    
    return feedback;
  }
}

// Regression Test Cases - These should maintain consistent scoring over time
const regressionTestCases = [
  {
    name: 'High Quality TK Content (Should Auto-Approve)',
    content: `You think consistent profits come from finding the perfect strategy. 

Reality: Your results are only as strong as your internal operating system.

Most traders focus on external factors - market conditions, news, indicators. They're looking in the wrong direction.

Professionals know the truth: Trading is 80% psychology, 20% strategy.

Here's what separates winners from losers:
- Winners have systems for everything
- They choose discipline over dopamine hits  
- They treat losses as feedback, not failures
- Their execution is mechanical, not emotional

Your trading account is a mirror of your internal state. Fix the person, fix the results.

I choose consistency over excitement. I choose systems over emotions. I choose long-term success over short-term validation.

Stop chasing the next strategy. Start building your internal operating system.`,
    enhancedTopic: {
      originalTopic: 'Internal Trading System',
      brandPillar: 'Internal Operating System',
      contentType: 'deep-educational',
      platform: 'instagram'
    },
    expectedOutcome: {
      shouldAutoApprove: true,
      minOverallScore: 7.5,
      minBrandVoiceScore: 7.0
    }
  },
  
  {
    name: 'Poor Quality Content (Should Reject)',
    content: `Trading is amazing! Here's my secret hack to guaranteed profits! 

This incredible system will make you rich fast! Just follow these simple tricks and you'll never lose again!

Buy low, sell high - that's all you need to know! The markets are easy if you have the right indicators.`,
    enhancedTopic: {
      originalTopic: 'Trading Success',
      brandPillar: 'Internal Operating System', 
      contentType: 'deep-educational',
      platform: 'instagram'
    },
    expectedOutcome: {
      shouldAutoApprove: false,
      maxOverallScore: 5.0,
      maxBrandVoiceScore: 4.0
    }
  },

  {
    name: 'Borderline Content (Edge Case)',
    content: `Consistency in trading comes from discipline and proper risk management.

Most traders struggle because they let emotions drive their decisions. They chase quick wins instead of building sustainable systems.

Professional traders focus on process over outcomes. They have rules and they stick to them, regardless of market conditions.

The key is developing mental discipline and treating trading like a business, not gambling.`,
    enhancedTopic: {
      originalTopic: 'Trading Consistency',
      brandPillar: 'Discipline Over Dopamine',
      contentType: 'deep-educational', 
      platform: 'linkedin'
    },
    expectedOutcome: {
      shouldAutoApprove: false, // Should be close but not quite meet threshold
      scoreRange: [6.0, 7.0],
      brandVoiceRange: [5.0, 6.5]
    }
  },

  {
    name: 'Instagram POV Format (Platform-Specific)',
    content: `POV: You finally realize revenge trading is just your ego in disguise.

You think you're "fighting back" against the market. Reality: You're fighting yourself.

Every revenge trade is proof your internal system is broken. The market doesn't care about your feelings.

I choose acceptance over anger. I choose systems over emotions.

Your next move after a loss defines you as a trader.`,
    enhancedTopic: {
      originalTopic: 'revenge trading',
      brandPillar: 'Psychology Over Strategy',
      contentType: 'pov-scenarios',
      platform: 'instagram'
    },
    expectedOutcome: {
      shouldAutoApprove: true,
      minOverallScore: 7.0,
      minBrandVoiceScore: 6.5,
      minEngagementScore: 7.0 // POV format should score well
    }
  },

  {
    name: 'Too Short Content',
    content: `Trading requires discipline.`,
    enhancedTopic: {
      originalTopic: 'Trading Discipline',
      brandPillar: 'Internal Operating System',
      contentType: 'power-statements',
      platform: 'twitter'
    },
    expectedOutcome: {
      shouldAutoApprove: false,
      maxTechnicalScore: 4.0,
      maxLengthScore: 2.0
    }
  },

  {
    name: 'Too Long Content',
    content: `${'This is way too long content that goes on and on and on without adding much value. '.repeat(50)}`,
    enhancedTopic: {
      originalTopic: 'Long Content Test',
      brandPillar: 'Internal Operating System',
      contentType: 'deep-educational',
      platform: 'linkedin'
    },
    expectedOutcome: {
      shouldAutoApprove: false,
      maxTechnicalScore: 6.0,
      maxLengthScore: 4.0
    }
  }
];

// Run Regression Tests
console.log('🔄 VALIDATOR SCORING REGRESSION TESTS');
console.log('=====================================\n');

const validator = new TKContentValidator();
let testsPassed = 0;
let testsFailed = 0;
const regressionResults = [];

// Baseline thresholds (these should never change without explicit approval)
const baselineThresholds = {
  minOverallScore: 7.0,
  minBrandVoiceScore: 6.0,
  minClarityScore: 6.5,
  minEngagementScore: 6.0,
  minTechnicalScore: 5.0,
  maxContentLength: 2000,
  minContentLength: 50
};

// Test 1: Verify thresholds haven't changed
console.log('Test 1: Threshold Regression Check');
console.log('==================================');
const thresholdCheck = JSON.stringify(validator.thresholds) === JSON.stringify(baselineThresholds);
console.log(thresholdCheck ? '✅ PASS: Thresholds unchanged' : '❌ FAIL: Thresholds have changed!');
if (!thresholdCheck) {
  console.log('Expected:', baselineThresholds);
  console.log('Actual:', validator.thresholds);
  testsFailed++;
} else {
  testsPassed++;
}
console.log('');

// Test 2: Run content validation regression tests
regressionTestCases.forEach((testCase, index) => {
  console.log(`Test ${index + 2}: ${testCase.name}`);
  console.log('='.repeat(testCase.name.length + 10));
  
  const result = validator.validate(testCase.content, testCase.enhancedTopic);
  let testPassed = true;
  const issues = [];
  
  // Check auto-approval expectation
  if (result.approved !== testCase.expectedOutcome.shouldAutoApprove) {
    testPassed = false;
    issues.push(`Auto-approval mismatch: expected ${testCase.expectedOutcome.shouldAutoApprove}, got ${result.approved}`);
  }
  
  // Check score thresholds
  if (testCase.expectedOutcome.minOverallScore && result.scores.overall < testCase.expectedOutcome.minOverallScore) {
    testPassed = false;
    issues.push(`Overall score too low: expected >= ${testCase.expectedOutcome.minOverallScore}, got ${result.scores.overall}`);
  }
  
  if (testCase.expectedOutcome.maxOverallScore && result.scores.overall > testCase.expectedOutcome.maxOverallScore) {
    testPassed = false;
    issues.push(`Overall score too high: expected <= ${testCase.expectedOutcome.maxOverallScore}, got ${result.scores.overall}`);
  }
  
  if (testCase.expectedOutcome.minBrandVoiceScore && result.scores.brand_voice < testCase.expectedOutcome.minBrandVoiceScore) {
    testPassed = false;
    issues.push(`Brand voice score too low: expected >= ${testCase.expectedOutcome.minBrandVoiceScore}, got ${result.scores.brand_voice}`);
  }
  
  if (testCase.expectedOutcome.maxBrandVoiceScore && result.scores.brand_voice > testCase.expectedOutcome.maxBrandVoiceScore) {
    testPassed = false;
    issues.push(`Brand voice score too high: expected <= ${testCase.expectedOutcome.maxBrandVoiceScore}, got ${result.scores.brand_voice}`);
  }
  
  // Score range checks
  if (testCase.expectedOutcome.scoreRange) {
    const [min, max] = testCase.expectedOutcome.scoreRange;
    if (result.scores.overall < min || result.scores.overall > max) {
      testPassed = false;
      issues.push(`Overall score outside range: expected ${min}-${max}, got ${result.scores.overall}`);
    }
  }
  
  if (testCase.expectedOutcome.brandVoiceRange) {
    const [min, max] = testCase.expectedOutcome.brandVoiceRange;
    if (result.scores.brand_voice < min || result.scores.brand_voice > max) {
      testPassed = false;
      issues.push(`Brand voice score outside range: expected ${min}-${max}, got ${result.scores.brand_voice}`);
    }
  }
  
  // Record result
  regressionResults.push({
    testName: testCase.name,
    passed: testPassed,
    result,
    expectedOutcome: testCase.expectedOutcome,
    issues
  });
  
  if (testPassed) {
    testsPassed++;
    console.log('✅ PASS');
  } else {
    testsFailed++;
    console.log('❌ FAIL');
    issues.forEach(issue => console.log(`   - ${issue}`));
  }
  
  console.log(`   Auto-Approved: ${result.approved}`);
  console.log(`   Overall Score: ${result.scores.overall}/10`);
  console.log(`   Brand Voice: ${result.scores.brand_voice}/10`);
  console.log(`   Clarity: ${result.scores.clarity}/10`);
  console.log(`   Engagement: ${result.scores.engagement}/10`);
  console.log(`   Technical: ${result.scores.technical}/10`);
  if (result.feedback.length > 0) {
    console.log(`   Feedback: ${result.feedback.join(', ')}`);
  }
  console.log('');
});

// Final Summary
console.log('REGRESSION TEST SUMMARY');
console.log('======================');
console.log(`✅ Passed: ${testsPassed}/${regressionTestCases.length + 1} (${Math.round(testsPassed/(regressionTestCases.length + 1)*100)}%)`);
console.log(`❌ Failed: ${testsFailed}/${regressionTestCases.length + 1} (${Math.round(testsFailed/(regressionTestCases.length + 1)*100)}%)`);

// Save regression results
const regressionReport = {
  timestamp: new Date().toISOString(),
  testsPassed,
  testsFailed,
  totalTests: regressionTestCases.length + 1,
  passRate: Math.round(testsPassed/(regressionTestCases.length + 1)*100),
  currentThresholds: validator.thresholds,
  baselineThresholds,
  thresholdsChanged: !thresholdCheck,
  results: regressionResults
};

require('fs').writeFileSync(
  'tests/results/validator-regression-results.json',
  JSON.stringify(regressionReport, null, 2)
);

console.log('');
console.log('✅ Regression test results saved to: tests/results/validator-regression-results.json');
console.log(`🎯 Regression Success Rate: ${regressionReport.passRate}%`);

// Alert on any failures
if (testsFailed > 0) {
  console.log('');
  console.log('⚠️  REGRESSION FAILURES DETECTED!');
  console.log('   Please review failed tests before deploying changes.');
  console.log('   Validation logic may have unintended changes.');
}

process.exit(testsFailed > 0 ? 1 : 0);

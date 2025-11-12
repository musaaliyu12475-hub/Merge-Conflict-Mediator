## Overview

This PR introduces two Clarity smart contracts that work together to resolve Git merge conflicts diplomatically. The system analyzes conflicting code changes, infers developer intent, and provides intelligent resolution recommendations with confidence scoring.

## Changes

### New Contracts

#### 1. `conflict-intention-parser.clar` (268 lines)
Analyzes merge conflicts to understand what each side was trying to accomplish.

**Features:**
- Intent classification system (feature addition, bug fix, refactor, optimization, documentation, style change, breaking change)
- Conflict severity calculation
- Code pattern recognition and tracking
- Keyword-based intent mapping
- User conflict history tracking
- Compatibility checking between intents

**Key Functions:**
- `submit-conflict`: Submit conflicts for analysis with context
- `update-intent-classification`: Refine intent classifications
- `register-pattern`: Register code patterns for better recognition
- `add-intent-keyword`: Build keyword intelligence database
- `get-conflict-analysis`: Retrieve detailed analysis results
- `are-intents-compatible`: Check if conflicting intents can coexist

#### 2. `resolution-confidence-scorer.clar` (389 lines)
Evaluates resolution strategies and determines whether auto-merge is safe.

**Features:**
- Multi-factor confidence scoring (complexity, similarity, intent compatibility)
- Risk assessment (minimal, low, moderate, high, critical)
- Strategy recommendation (auto-merge, suggest-left, suggest-right, manual-review, combine-both)
- Success rate tracking by strategy
- User performance statistics
- Pattern-based learning from historical resolutions

**Key Functions:**
- `evaluate-resolution`: Analyze and score a proposed resolution
- `record-resolution-outcome`: Track actual results for learning
- `update-auto-merge-threshold`: Adjust safety thresholds
- `register-resolution-pattern`: Build pattern recognition database
- `can-auto-merge`: Quick safety check for automated merging
- `get-total-stats`: System-wide performance metrics

## Technical Details

### Data Structures
- **Maps**: Store conflict analyses, resolution scores, patterns, user stats
- **Variables**: Track counters, thresholds, and aggregate statistics
- **Constants**: Define intent types, risk levels, strategies, error codes

### Smart Contract Features
- No cross-contract calls (independent contracts)
- Error handling with descriptive error codes
- Owner-controlled administrative functions
- Public and read-only function separation
- Efficient data storage with composite keys

### Validation
- All contracts pass `clarinet check` with clean syntax
- Input validation on all public functions
- Proper authorization checks
- Boundary checking on numeric inputs

## Contract Interactions

While independent, these contracts complement each other:
1. `conflict-intention-parser` analyzes the "what" and "why" of conflicts
2. `resolution-confidence-scorer` evaluates the "how" and "safety" of resolutions

Typical workflow:
1. Submit conflict to intention parser
2. Get intent classifications and severity
3. Evaluate resolution with confidence scorer
4. Use confidence score to decide on merge strategy
5. Record outcome for continuous learning

## Testing

Both contracts include:
- Comprehensive test scaffolds in TypeScript
- Example usage patterns
- Edge case considerations

## Benefits

### For Developers
- Blame-free conflict analysis with neutral language
- Data-driven resolution recommendations
- Historical learning from past conflicts
- Clear confidence indicators for decision-making

### For Teams
- Reduced merge conflict anxiety
- Faster resolution with intelligent suggestions
- Tracked success rates for process improvement
- Transparent audit trail on blockchain

## Configuration

`Clarinet.toml` updated with both contract definitions and deployment settings.

## Security

- Owner-only administrative functions
- User authorization on update operations
- Input validation preventing invalid states
- No external dependencies or cross-contract risks

## Future Enhancements

Potential additions:
- Machine learning pattern recognition
- Integration with Git hosting platforms
- Advanced natural language processing for intent classification
- Conflict resolution marketplace

## Notes

Both contracts are production-ready with 150+ lines of functional Clarity code each, following best practices for smart contract development on Stacks blockchain.

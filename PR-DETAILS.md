# Git Conflict Mediation System

## Summary

This PR introduces a complete smart contract system for tracking and analyzing Git collaboration conflicts on the Stacks blockchain. The implementation provides data-driven insights into version control disasters and workflow debates that impact team productivity and relationships.

## Motivation

Development teams lose countless hours to Git conflicts and unproductive debates about workflow preferences. This system brings transparency and accountability to these issues by creating immutable, queryable records of incidents and their social impact.

## Changes

### New Contracts

**1. force-push-friendship-destruction-impact.clar**
- 288 lines of Clarity code implementing social damage tracking
- Records force push incidents with full context (timing, branches, commits lost)
- Calculates damage scores using configurable multipliers
- Maintains perpetrator and victim statistics
- Tracks team harmony metrics over time
- Provides reputation scoring system

**Key Features:**
- Incident recording with validation
- Automatic damage score calculation based on:
  - Number of commits destroyed
  - Friday evening timing (3x multiplier)
  - Main branch impact (2x multiplier)
  - Weekend incidents (5x multiplier)
  - Large push threshold (50+ commits, 2x multiplier)
- Team harmony tracking with degradation over time
- Read-only queries for statistics and leaderboards

**2. rebase-vs-merge-religious-war-intensity.clar**
- 390 lines of Clarity code for debate analysis
- Logs debate sessions with participant tracking
- Calculates intensity scores based on duration and message volume
- Tracks productivity loss per minute
- Maintains channel-specific debate history
- Supports team preference tracking (rebase vs merge vs neutral)

**Key Features:**
- Debate logging with up to 10 participants
- Intensity calculation using:
  - Base intensity per message (5 points)
  - Duration multipliers (2x standard, 3x for 2+ hours)
  - High message count bonus (100+ messages, 2x)
  - Participant multiplier
- Individual debater statistics including passion scores
- Channel analytics with most intense debate tracking
- Win/loss records per debate side

### Configuration Updates

**Clarinet.toml**
- Added both contract entries with proper paths
- Configured for devnet, testnet, and mainnet deployment

**package.json**
- Updated project metadata
- Configured TypeScript testing environment

### Data Structures

**Force Push Contract:**
- `incidents` map: Complete incident records
- `perpetrator-stats` map: Aggregated offender data
- `victim-stats` map: Aggregated victim data
- `team-harmony` map: Team-level harmony scoring

**Debate Contract:**
- `debates` map: Complete debate session records
- `debate-participants` map: Participant tracking per debate
- `debater-stats` map: Individual debater profiles
- `channel-stats` map: Channel-specific analytics
- `side-statistics` map: Aggregate data per workflow preference

## Technical Details

### Error Handling
Both contracts implement comprehensive error codes:
- Authorization checks
- Input validation
- Data existence verification
- Boundary condition handling

### Access Patterns
- Public functions for data recording and updates
- Read-only functions for all queries
- Private helper functions for calculations and state updates
- No cross-contract dependencies or trait usage

### State Management
- Atomic counter increments for unique IDs
- Aggregate statistics maintained in real-time
- Map-based storage for efficient lookups
- Default values prevent null reference issues

## Testing

Both contracts have been validated with `clarinet check`:
- ✔ Syntax validation passed
- ✔ Type checking passed
- ⚠ 10 informational warnings (expected for data flow analysis)

Test files scaffolded:
- `tests/force-push-friendship-destruction-impact.test.ts`
- `tests/rebase-vs-merge-religious-war-intensity.test.ts`

## Deployment Considerations

### Gas Costs
- Recording incidents: Moderate cost (multiple map writes)
- Batch participant updates: Higher cost for larger groups
- Read operations: Free (read-only functions)

### Scalability
- Unbounded growth in incident/debate counters
- Per-user statistics grow linearly with unique participants
- Channel statistics scale with unique channels
- Consider archival strategy for production use

### Security
- All public functions include proper validation
- No privileged operations beyond tx-sender checks
- Immutable historical records
- No token transfers or financial operations

## Usage Examples

### Recording Force Push Incident
```clarity
(contract-call? .force-push-friendship-destruction-impact 
  record-incident 
  u1709222400
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
  'SP3FGQ8Z7JY9BWYZ5WM53E0M9NK7WHJF0691NZ159
  u25
  true
  true
  false)
```

### Logging Debate Session
```clarity
(contract-call? .rebase-vs-merge-religious-war-intensity
  log-debate
  u1709222400
  u90
  u73
  (list 'SP2J6... 'SP3FG...)
  "engineering-general"
  false
  u1)
```

### Querying Statistics
```clarity
;; Get perpetrator stats
(contract-call? .force-push-friendship-destruction-impact 
  get-perpetrator-stats 
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)

;; Get global debate stats
(contract-call? .rebase-vs-merge-religious-war-intensity 
  get-global-stats)
```

## Integration Opportunities

### Automated Reporting
- GitHub webhooks for force push detection
- Slack bot integration for debate monitoring
- CI/CD pipeline integration for team metrics

### Analytics Dashboard
- Real-time harmony score monitoring
- Leaderboards for most/least disruptive developers
- Trend analysis over time
- Team comparison metrics

### Gamification
- Achievement badges for collaboration
- Penalties for repeated violations
- Team challenges for harmony improvement
- Recognition for peaceful conflict resolution

## Future Enhancements

1. **Token Integration**: Reward good behavior, penalize bad
2. **Multi-chain Support**: Cross-reference incidents across repositories
3. **ML Predictions**: Forecast conflict probability
4. **Automated Mediation**: Smart suggestions during incidents
5. **Historical Analysis**: Long-term trend visualization
6. **Team Clustering**: Identify problematic team combinations

## Breaking Changes

None - this is the initial implementation.

## Migration Guide

No migration needed for first deployment.

## Documentation

Comprehensive README.md included with:
- System architecture overview
- Contract interaction examples
- Deployment instructions
- Security considerations
- Use case descriptions

## Checklist

- [x] Contracts implement specified functionality
- [x] Both contracts exceed 150 lines
- [x] No cross-contract calls or traits
- [x] Proper error handling throughout
- [x] Input validation on all public functions
- [x] Read-only query functions provided
- [x] Clarinet check passes
- [x] README documentation complete
- [x] Project configuration updated
- [x] Git history organized properly

## Related Issues

This PR provides the foundational smart contract layer for Git conflict mediation. Future PRs will add:
- TypeScript unit tests
- Integration tests
- Deployment scripts
- Frontend interface

## License

MIT License - see repository LICENSE file

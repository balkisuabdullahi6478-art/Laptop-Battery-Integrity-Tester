## Overview

This PR introduces two blockchain-based smart contracts that expose the harsh reality of laptop battery performance: when your battery claims 100%, it really means 37% under real-world conditions.

## Changes

### Chrome Tab Thermodynamics Contract

**Purpose**: Tracks the conversion of browser tabs into thermal energy with mathematical precision.

**Features**:
- Records tab opening events with metadata (URL, memory usage, CPU percentage)
- Calculates heat generation based on tab characteristics (video, scripts, memory)
- Tracks user statistics across multiple tab sessions
- Provides daily heat generation records
- Computes battery drain from accumulated heat

**Key Functions**:
- `record-tab-opening`: Creates immutable records of tab events
- `update-tab-heat`: Accumulates heat generation over time
- `calculate-battery-drain`: Converts heat to battery percentage loss
- `get-efficiency-ratio`: Reveals the true cost of tab hoarding

**Contract Size**: 244 lines of production-ready Clarity code

### Sleep Mode Insomniac Contract

**Purpose**: Documents the paradox that "sleep mode" is more of a suggestion than a command.

**Features**:
- Tracks sleep session initiation and termination
- Records wake activities during alleged "sleep" periods
- Calculates sleep integrity scores (lower = more fake sleep)
- Monitors process activity logs during sleep
- Compares expected vs. actual battery drain

**Key Functions**:
- `record-sleep-event`: Initiates sleep monitoring session
- `record-wake-activity`: Documents background activity during sleep
- `end-sleep-event`: Calculates final integrity score
- `log-process-activity`: Tracks which processes refuse to sleep
- `calculate-drain-rate`: Computes battery drain per time unit

**Contract Size**: 325 lines of production-ready Clarity code

## Technical Implementation

### Data Structures

**Chrome Tab Thermodynamics**:
- Comprehensive tab metadata storage (URL, timestamps, heat metrics)
- User-level statistics aggregation
- Daily heat records for trend analysis
- Heat calculation using multipliers for video/script content

**Sleep Mode Insomniac**:
- Sleep event tracking with battery measurements
- Wake activity logs with detailed metadata
- Process activity monitoring for repeat offenders
- Integrity scoring algorithm with penalty calculation

### Constants & Calculations

**Heat Generation** (Chrome Tabs):
- Base tab heat: 150 milliwatts
- Video multiplier: 8x base heat
- Script multiplier: 5x base heat
- Memory-based heat: usage / 100

**Battery Drain** (Sleep Mode):
- Normal sleep drain: 2% per hour
- Update activity: 5% per hour
- Indexing operations: 8% per hour
- Backup processes: 12% per hour
- Full wake: 25% per hour

## Testing

Both contracts pass `clarinet check` with valid syntax. The contracts include:
- Error handling for invalid inputs
- Authorization checks for admin functions
- Data validation for all public functions
- Read-only functions for safe data access

## Benefits

1. **Transparency**: Users can now prove their battery claims with blockchain evidence
2. **Accountability**: Hardware manufacturers can't hide behind vague metrics
3. **Research**: Provides real-world data for battery performance studies
4. **Awareness**: Exposes the true cost of browser tab addiction and fake sleep mode

## Breaking Changes

None - this is a new feature set with no impact on existing systems.

## Security Considerations

- Contract owner restrictions on administrative functions
- Input validation on all public functions
- Safe arithmetic operations with overflow prevention
- No cross-contract dependencies to minimize attack surface

## Next Steps

- Deploy to devnet for initial testing
- Create comprehensive TypeScript test suite
- Document integration examples for developers
- Consider adding visualization dashboard for metrics

---

**The blockchain doesn't lie about battery performance.**

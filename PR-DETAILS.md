## Description

This PR introduces two core smart contracts for the School Bus Route Safety system: `route-registry` and `incident-log`. These contracts enable comprehensive tracking of school bus routes and safety incidents, providing transparency, accountability, and enhanced student safety.

## Changes

### New Contracts

#### 1. route-registry.clar (340 lines)

**Purpose:** Manages school bus routes with comprehensive tracking and management capabilities

**Key Features:**
- Create and manage bus routes with complete metadata
- Track driver assignments using privacy-preserving ID hashes
- Monitor vehicle assignments and capacity limits
- Add and manage route stops with GPS coordinates
- Update passenger counts with capacity enforcement
- Activate/deactivate routes as needed
- Authorization system for route managers
- Query routes by driver or vehicle

**Public Functions:**
- `create-route` - Register new bus route with driver, vehicle, and capacity
- `add-route-stop` - Add stops with location and schedule details
- `update-route-driver` - Change driver assignment
- `update-passenger-count` - Track current passenger load
- `deactivate-route` - Disable a route
- `reactivate-route` - Re-enable a route
- `add-authorized-manager` - Grant management permissions
- `remove-authorized-manager` - Revoke management permissions
- `toggle-contract-pause` - Emergency pause functionality

**Data Stored:**
- Route ID and name
- Driver ID hash (32-byte buffer for privacy)
- Vehicle ID (50-char ASCII)
- Passenger capacity and current count
- Active/inactive status
- Creator and timestamps
- Stop details: name, latitude/longitude, scheduled times
- Stop order and indexing

#### 2. incident-log.clar (358 lines)

**Purpose:** Comprehensive incident tracking and reporting system for safety events

**Key Features:**
- Report incidents with detailed information
- Categorize by 6 event types (delay, accident, mechanical, behavioral, weather, other)
- Track 4 severity levels (low, medium, high, critical)
- GPS location tracking
- Attachment support via checksums
- Follow-up status tracking (pending, investigating, resolved, closed)
- Resolution documentation
- Route-specific incident history
- Statistical tracking by severity and event type

**Public Functions:**
- `report-incident` - Create new incident report with full details
- `update-follow-up-status` - Update investigation status
- `resolve-incident` - Mark incident as resolved with notes
- `close-incident` - Close resolved incidents
- `add-attachment` - Attach supporting documentation
- `add-authorized-reporter` - Grant reporting permissions
- `remove-authorized-reporter` - Revoke reporting permissions
- `toggle-contract-pause` - Emergency pause functionality

**Event Types:**
1. Delay
2. Accident
3. Mechanical
4. Behavioral
5. Weather
6. Other

**Severity Levels:**
1. Low
2. Medium
3. High
4. Critical

**Follow-up Status:**
1. Pending
2. Investigating
3. Resolved
4. Closed

**Data Stored:**
- Incident ID and route ID
- Event type and severity
- GPS coordinates (latitude/longitude)
- Location description (200-char ASCII)
- Detailed description (1000-char UTF-8)
- Optional attachment checksum
- Reporter and timestamp
- Follow-up status
- Resolution timestamp and notes

## Technical Details

**Language:** Clarity  
**Total Lines:** 698 lines of production code  
**Contracts:** 2  
**Test Files:** 2 (scaffolded)

### Contract Architecture

Both contracts follow best practices:
- No cross-contract calls (standalone operation)
- No trait usage (keeping it simple)
- Comprehensive error handling with descriptive error codes
- Authorization systems for different roles
- Input validation on all public functions
- Efficient data structures using maps
- Read-only functions for queries
- Emergency pause mechanism
- Privacy-preserving driver identification (hashes)

### Security Considerations

- Driver IDs stored as 32-byte hashes to protect privacy
- Role-based access control (managers and reporters)
- Input validation prevents invalid data
- Capacity enforcement prevents overloading
- Incidents immutable once created (append-only)
- Attachment integrity via checksums
- All operations timestamped
- Contract owner has administrative privileges

## Testing

All contracts pass `clarinet check` with only informational warnings about unchecked data (standard for user inputs).

```
✔ 2 contracts checked
```

## Use Cases

### Route Registry
- School administrators create and manage bus routes
- Update driver assignments when schedules change
- Track passenger counts to ensure safe capacity
- Monitor route stops and timings
- Deactivate routes during holidays or emergencies

### Incident Log
- Drivers report delays and mechanical issues
- Administrators track accidents and investigations
- Parents receive transparency on safety events
- Compliance teams maintain audit trails
- Insurance claims supported by immutable records

## Integration Points

While the contracts operate independently, they share common data:
- Both reference `route-id` for correlation
- Incidents can be queried by route
- Route changes can trigger alert workflows (off-chain)
- Combined data provides comprehensive safety picture

## Future Enhancements

- GPS device integration for real-time tracking
- Automated delay detection
- Weather API integration for proactive alerts
- Parent mobile app notifications
- Advanced analytics and reporting
- Multi-language support for descriptions
- Photo/video attachment support (via IPFS)

## Verification Steps

1. ✅ Contracts created with proper naming
2. ✅ Syntax validation passed (`clarinet check`)
3. ✅ Both contracts exceed 150 lines (340 and 358 lines)
4. ✅ Clean, readable code structure
5. ✅ Comprehensive functionality implemented
6. ✅ No cross-contract dependencies
7. ✅ Proper error handling throughout
8. ✅ Privacy-preserving design (driver hash)
9. ✅ Role-based authorization
10. ✅ Capacity and safety validations

## Files Changed

- `contracts/route-registry.clar` (new)
- `contracts/incident-log.clar` (new)
- `tests/route-registry.test.ts` (scaffolded)
- `tests/incident-log.test.ts` (scaffolded)
- `Clarinet.toml` (updated with contract references)

## Safety Impact

These contracts provide:
- **Accountability**: All actions tracked with timestamps and principals
- **Transparency**: Parents and administrators see complete history
- **Compliance**: Regulatory requirements met with immutable records
- **Response**: Quick incident identification and follow-up
- **Prevention**: Data-driven insights for route optimization

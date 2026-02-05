# Analysis: Ticket #019 - Ring de Despertar Funcional (Mínimo 5 min)

## Current State Analysis

### Existing Ring System
- **`start_ring()`**: Inicia sesión de ring con configuración básica
- **`reply()`**: Procesa respuesta del usuario y genera siguiente acción
- **Ring Session Model**: `SleepCoachRingSession` con:
  - `attempt_count`: Número de intentos
  - `max_attempts`: Límite configurable (default 10)
  - `tolerance_score`: Puntuación de tolerancia
  - `status`: Active/Resolved
  - `outcome`: Woke/Snoozed/GaveUp/Missed

### Missing Features (Ticket Requirements)
1. **Minimum 5-minute conversation**: No hay control de tiempo mínimo
2. **Snooze limits**: No hay límite específico de snoozes
3. **Sick day function**: No hay mecanismo para días de enfermedad
4. **Wake-up confirmation**: No hay verificación de que usuario realmente se levantó
5. **Post-wake follow-up**: No hay seguimiento después del despertar

## Implementation Plan

### 1. Minimum 5-Minute Conversation
**Approach**: Track conversation duration and enforce minimum time

**Changes needed**:
- Add `started_at` and `minimum_duration_minutes` to ring session
- Add validation in `reply()` to check if minimum time has passed
- Add `can_complete_ring()` method to check if minimum time elapsed

**Database schema update**:
```sql
ALTER TABLE sleep_coach_ring_sessions 
ADD COLUMN started_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
ADD COLUMN minimum_duration_minutes INTEGER DEFAULT 5;
```

### 2. Snooze Limits
**Approach**: Track snooze count and enforce limits

**Changes needed**:
- Add `snooze_count` to ring session
- Add `max_snoozes` configuration (default 3)
- Update `RecommendedAction::Snooze` to check limits
- Add `can_snooze()` method

**Database schema update**:
```sql
ALTER TABLE sleep_coach_ring_sessions 
ADD COLUMN snooze_count INTEGER DEFAULT 0,
ADD COLUMN max_snoozes INTEGER DEFAULT 3;
```

### 3. Sick Day Function
**Approach**: Allow temporary override of requirements

**Changes needed**:
- Add `sick_day` flag to ring session
- When `sick_day = true`:
  - Reduce minimum duration (e.g., 1 minute)
  - Increase snooze limits (e.g., unlimited)
  - Different prompt context
- Add API to mark ring as sick day

**Database schema update**:
```sql
ALTER TABLE sleep_coach_ring_sessions 
ADD COLUMN sick_day BOOLEAN DEFAULT false;
```

### 4. Wake-up Confirmation
**Approach**: Verify user is actually awake

**Changes needed**:
- Add `wake_confirmed` flag to ring session
- Add confirmation step after user says they woke up
- Require specific confirmation (e.g., "I'm standing up", "I'm making coffee")
- Add timeout for confirmation

**Database schema update**:
```sql
ALTER TABLE sleep_coach_ring_sessions 
ADD COLUMN wake_confirmed BOOLEAN DEFAULT false,
ADD COLUMN confirmation_requested_at TIMESTAMPTZ;
```

### 5. Post-Wake Follow-up
**Approach**: Check in after wake-up

**Changes needed**:
- Add `follow_up_sent` flag
- Schedule follow-up message 15-30 minutes after wake-up
- Ask about morning routine completion
- Update success patterns based on follow-up

**Database schema update**:
```sql
ALTER TABLE sleep_coach_ring_sessions 
ADD COLUMN follow_up_sent BOOLEAN DEFAULT false,
ADD COLUMN follow_up_scheduled_at TIMESTAMPTZ;
```

## API Changes

### New Endpoints
1. **`POST /api/sleepcoach/v1/ring/:id/sick_day`**: Mark ring as sick day
2. **`POST /api/sleepcoach/v1/ring/:id/confirm_wake`**: Confirm wake-up
3. **`GET /api/sleepcoach/v1/ring/:id/can_complete`**: Check if minimum time elapsed

### Modified Endpoints
1. **`POST /api/sleepcoach/v1/ring/start`**: Add `minimum_duration_minutes`, `max_snoozes` parameters
2. **`POST /api/sleepcoach/v1/ring/:id/reply`**: Enforce time/snooze limits, handle confirmation

## Frontend Changes

### New Components
1. **`SickDayToggle`**: Button to mark ring as sick day
2. **`WakeConfirmation`**: Modal for wake-up confirmation
3. **`RingTimer`**: Display time elapsed vs minimum required
4. **`SnoozeCounter`**: Display snooze count vs limit

### Service Updates
1. **`alarmService.ts`**: Add methods for sick day, confirmation
2. **`chatService.ts`**: Handle confirmation flow in chat
3. **`notificationService.ts`**: Schedule follow-up notifications

## Migration Strategy

### Phase 1: Database Schema
1. Create migration for new columns
2. Update models (`ring_models.rs`)
3. Update service methods to use new fields

### Phase 2: Backend Logic
1. Implement time tracking and validation
2. Add snooze limit enforcement
3. Implement sick day logic
4. Add wake-up confirmation flow

### Phase 3: Frontend Integration
1. Update ring start with new parameters
2. Add UI components for new features
3. Implement confirmation flow
4. Add follow-up notifications

### Phase 4: Testing
1. Unit tests for new logic
2. Integration tests for complete flow
3. Performance testing with time constraints
4. User acceptance testing

## Risk Assessment

### High Risk
- **Time tracking accuracy**: Need precise timing across devices
- **User experience**: Adding confirmation steps may frustrate users
- **Database migration**: Adding columns to existing table

### Medium Risk
- **Snooze limit enforcement**: Users may find limits too restrictive
- **Sick day abuse**: Users may mark every day as sick day
- **Follow-up timing**: Need to balance usefulness vs annoyance

### Low Risk
- **API changes**: Backward compatible with defaults
- **Frontend components**: Can be added incrementally
- **Testing**: Comprehensive test suite mitigates risks

## Success Metrics

### Primary Metrics
1. **Minimum time compliance**: % of rings that meet 5-minute minimum
2. **Snooze reduction**: Average snoozes per ring (target: < 3)
3. **Wake confirmation rate**: % of rings with confirmed wake-up
4. **Sick day usage**: % of rings marked as sick day (target: < 10%)

### Secondary Metrics
1. **User satisfaction**: Survey ratings for new features
2. **Completion rate**: % of rings successfully completed
3. **Follow-up engagement**: % of users responding to follow-up
4. **Performance impact**: No degradation in ring start/reply times

## Timeline Estimate

### Backend (2 hours)
- Database migration: 30 minutes
- Service logic: 60 minutes
- API endpoints: 30 minutes

### Frontend (2 hours)
- Components: 60 minutes
- Service integration: 30 minutes
- UI/UX polish: 30 minutes

### Testing (1 hour)
- Unit tests: 30 minutes
- Integration tests: 30 minutes

**Total**: ~5 hours

## Next Steps
1. Create database migration
2. Update ring models with new fields
3. Implement backend validation logic
4. Create frontend components
5. Test complete flow
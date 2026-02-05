#!/bin/bash
echo "🔧 Applying database migration for Ticket #019"
echo "=============================================="

# Check if psql is available
if ! command -v psql &> /dev/null; then
    echo "❌ psql command not found"
    exit 1
fi

# Try to apply migration
echo "📋 Applying migration: migrations/015_ring_enhancements.sql"
psql -h localhost -U postgres -d identity_engine -f migrations/015_ring_enhancements.sql 2>&1

if [ $? -eq 0 ]; then
    echo "✅ Migration applied successfully"
    
    # Verify the migration
    echo "🔍 Verifying migration..."
    psql -h localhost -U postgres -d identity_engine -c "
        SELECT 
            column_name,
            data_type,
            is_nullable
        FROM information_schema.columns 
        WHERE table_name = 'alarm_ring_sessions' 
        AND column_name IN (
            'minimum_duration_minutes',
            'snooze_count',
            'max_snoozes',
            'sick_day',
            'wake_confirmed',
            'confirmation_requested_at',
            'follow_up_sent',
            'follow_up_scheduled_at'
        )
        ORDER BY column_name;
    " 2>&1
    
    echo "=============================================="
    echo "🎉 Database migration complete for Ticket #019"
else
    echo "❌ Migration failed"
    exit 1
fi
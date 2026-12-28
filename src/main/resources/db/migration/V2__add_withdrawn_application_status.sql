-- Existing databases are baselined at version 1. Fresh databases have no
-- application table yet; Hibernate creates it with the current check constraint afterwards.
DO $$
DECLARE
constraint_rec RECORD;
    has_withdrawn BOOLEAN := FALSE;
BEGIN
    -- Only run if the application table exists
    IF EXISTS (
        SELECT 1
        FROM information_schema.tables
        WHERE table_schema = current_schema()
          AND table_name = 'application'
    ) THEN
        -- Check if any existing check constraint on status already includes WITHDRAWN
SELECT EXISTS (
    SELECT 1
    FROM pg_constraint c
             JOIN pg_class t ON c.conrelid = t.oid
             JOIN pg_namespace n ON t.relnamespace = n.oid
    WHERE n.nspname = current_schema()
      AND t.relname = 'application'
      AND c.contype = 'c'
      AND pg_get_constraintdef(c.oid) ILIKE '%status%'
        AND pg_get_constraintdef(c.oid) ILIKE '%WITHDRAWN%'
) INTO has_withdrawn;

IF NOT has_withdrawn THEN
            -- Drop existing check constraints on the status column
            FOR constraint_rec IN
SELECT c.conname
FROM pg_constraint c
         JOIN pg_class t ON c.conrelid = t.oid
         JOIN pg_namespace n ON t.relnamespace = n.oid
WHERE n.nspname = current_schema()
  AND t.relname = 'application'
  AND c.contype = 'c'
  AND pg_get_constraintdef(c.oid) ILIKE '%status%'
            LOOP
                EXECUTE format('ALTER TABLE application DROP CONSTRAINT %I', constraint_rec.conname);
END LOOP;

            -- Ensure status is VARCHAR(255) and add the updated check constraint
ALTER TABLE application
ALTER COLUMN status TYPE VARCHAR(255),
                ALTER COLUMN status DROP NOT NULL,
                ALTER COLUMN status SET DEFAULT NULL,
                ADD CONSTRAINT application_status_check
                    CHECK (status IN ('ACCEPTED', 'PENDING', 'REJECTED', 'SHORTLISTED', 'WITHDRAWN'));
END IF;
END IF;
END $$;

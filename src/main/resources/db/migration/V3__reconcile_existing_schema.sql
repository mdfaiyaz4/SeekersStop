-- Apply the approved disposition only when job 1 is not already active.
-- This data correction must precede the active NOT NULL constraint below.
UPDATE job
SET active = TRUE
WHERE id = 1
  AND (active IS NULL OR active <> TRUE);

-- Tighten nullable columns only where the existing schema still allows NULL.
DO $$
BEGIN
    IF (SELECT is_nullable FROM information_schema.columns
        WHERE table_schema = current_schema() AND table_name = 'user' AND column_name = 'username') = 'YES' THEN
ALTER TABLE "user" ALTER COLUMN username SET NOT NULL;
END IF;

    IF (SELECT is_nullable FROM information_schema.columns
        WHERE table_schema = current_schema() AND table_name = 'user' AND column_name = 'password') = 'YES' THEN
ALTER TABLE "user" ALTER COLUMN password SET NOT NULL;
END IF;

    IF (SELECT is_nullable FROM information_schema.columns
        WHERE table_schema = current_schema() AND table_name = 'user' AND column_name = 'role') = 'YES' THEN
ALTER TABLE "user" ALTER COLUMN role SET NOT NULL;
END IF;

    IF (SELECT is_nullable FROM information_schema.columns
        WHERE table_schema = current_schema() AND table_name = 'job' AND column_name = 'active') = 'YES' THEN
ALTER TABLE job ALTER COLUMN active SET NOT NULL;
END IF;

    IF (SELECT is_nullable FROM information_schema.columns
        WHERE table_schema = current_schema() AND table_name = 'job_seeker' AND column_name = 'user_id') = 'YES' THEN
ALTER TABLE job_seeker ALTER COLUMN user_id SET NOT NULL;
END IF;

    IF (SELECT is_nullable FROM information_schema.columns
        WHERE table_schema = current_schema() AND table_name = 'recruiter' AND column_name = 'user_id') = 'YES' THEN
ALTER TABLE recruiter ALTER COLUMN user_id SET NOT NULL;
END IF;

    IF (SELECT is_nullable FROM information_schema.columns
        WHERE table_schema = current_schema() AND table_name = 'application' AND column_name = 'job_id') = 'YES' THEN
ALTER TABLE application ALTER COLUMN job_id SET NOT NULL;
END IF;

    IF (SELECT is_nullable FROM information_schema.columns
        WHERE table_schema = current_schema() AND table_name = 'application' AND column_name = 'job_seeker_id') = 'YES' THEN
ALTER TABLE application ALTER COLUMN job_seeker_id SET NOT NULL;
END IF;
END $$;

-- Add each unique key only if an equivalent unique index is absent.
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_index i
        JOIN pg_class t ON t.oid = i.indrelid
        JOIN pg_namespace n ON n.oid = t.relnamespace
        WHERE n.nspname = current_schema()
          AND t.relname = 'user'
          AND i.indisunique
          AND (SELECT array_agg(a.attname::text ORDER BY k.ord)
               FROM unnest(i.indkey) WITH ORDINALITY AS k(attnum, ord)
               JOIN pg_attribute a ON a.attrelid = t.oid AND a.attnum = k.attnum) = ARRAY['username']
    ) THEN
ALTER TABLE "user" ADD CONSTRAINT UK_user_username UNIQUE (username);
END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_index i
        JOIN pg_class t ON t.oid = i.indrelid
        JOIN pg_namespace n ON n.oid = t.relnamespace
        WHERE n.nspname = current_schema()
          AND t.relname = 'job_seeker'
          AND i.indisunique
          AND (SELECT array_agg(a.attname::text ORDER BY k.ord)
               FROM unnest(i.indkey) WITH ORDINALITY AS k(attnum, ord)
               JOIN pg_attribute a ON a.attrelid = t.oid AND a.attnum = k.attnum) = ARRAY['user_id']
    ) THEN
ALTER TABLE job_seeker ADD CONSTRAINT UK_job_seeker_user_id UNIQUE (user_id);
END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_index i
        JOIN pg_class t ON t.oid = i.indrelid
        JOIN pg_namespace n ON n.oid = t.relnamespace
        WHERE n.nspname = current_schema()
          AND t.relname = 'recruiter'
          AND i.indisunique
          AND (SELECT array_agg(a.attname::text ORDER BY k.ord)
               FROM unnest(i.indkey) WITH ORDINALITY AS k(attnum, ord)
               JOIN pg_attribute a ON a.attrelid = t.oid AND a.attnum = k.attnum) = ARRAY['user_id']
    ) THEN
ALTER TABLE recruiter ADD CONSTRAINT UK_recruiter_user_id UNIQUE (user_id);
END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_index i
        JOIN pg_class t ON t.oid = i.indrelid
        JOIN pg_namespace n ON n.oid = t.relnamespace
        WHERE n.nspname = current_schema()
          AND t.relname = 'application'
          AND i.indisunique
          AND (SELECT array_agg(a.attname::text ORDER BY k.ord)
               FROM unnest(i.indkey) WITH ORDINALITY AS k(attnum, ord)
               JOIN pg_attribute a ON a.attrelid = t.oid AND a.attnum = k.attnum) = ARRAY['job_id', 'job_seeker_id']
    ) THEN
ALTER TABLE application ADD CONSTRAINT UK_application_job_job_seeker UNIQUE (job_id, job_seeker_id);
END IF;
END $$;

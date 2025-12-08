-- Cleanup script: Remove schemas and roles created by init-db.sql
-- Safe for Clever Cloud addon - does NOT drop database

-- Drop schemas CASCADE (removes all tables, types, functions)
DROP SCHEMA IF EXISTS auth CASCADE;
DROP SCHEMA IF EXISTS storage CASCADE;
DROP SCHEMA IF EXISTS realtime CASCADE;
DROP SCHEMA IF EXISTS extensions CASCADE;
DROP SCHEMA IF EXISTS graphql CASCADE;
DROP SCHEMA IF EXISTS graphql_public CASCADE;

-- Drop replication slot if exists
SELECT pg_drop_replication_slot('supabase_realtime_rls')
WHERE EXISTS (SELECT 1 FROM pg_replication_slots WHERE slot_name = 'supabase_realtime_rls');

-- Drop publication if exists
DROP PUBLICATION IF EXISTS supabase_realtime;

-- Drop types in public schema created by GoTrue migrations
DROP TYPE IF EXISTS public.factor_type CASCADE;
DROP TYPE IF EXISTS public.factor_status CASCADE;
DROP TYPE IF EXISTS public.aal_level CASCADE;
DROP TYPE IF EXISTS public.code_challenge_method CASCADE;

-- Drop roles created by init-db.sql (ONLY if they exist and are not system roles)
DO $$
DECLARE
    role_name text;
BEGIN
    FOR role_name IN SELECT rolname FROM pg_roles
        WHERE rolname IN ('anon', 'authenticated', 'service_role', 'authenticator', 'supabase_admin')
        AND rolname NOT IN ('postgres', 'pg_monitor', 'pg_read_all_settings', 'pg_read_all_stats', 'pg_stat_scan_tables')
    LOOP
        EXECUTE format('DROP ROLE IF EXISTS %I', role_name);
        RAISE NOTICE 'Dropped role: %', role_name;
    END LOOP;
END
$$;

-- Success message
DO $$
BEGIN
    RAISE NOTICE 'Cleanup completed successfully - database ready for fresh initialization';
END
$$;

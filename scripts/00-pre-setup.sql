-- Pre-setup: Create role aliases for Clever Cloud PostgreSQL addon compatibility
-- This script creates role aliases mapping Supabase standard roles to the addon user

-- Create supabase_admin role as alias to addon user
DO $$
BEGIN
    -- Create supabase_admin role if it doesn't exist
    IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'supabase_admin') THEN
        CREATE ROLE supabase_admin SUPERUSER CREATEDB CREATEROLE REPLICATION BYPASSRLS;
        RAISE NOTICE 'Created role supabase_admin';
    END IF;

    -- Grant supabase_admin to addon user for compatibility
    EXECUTE format('GRANT supabase_admin TO %I', current_user);
    RAISE NOTICE 'Granted supabase_admin to current user: %', current_user;
END
$$;

-- Success message
DO $$
BEGIN
    RAISE NOTICE 'Pre-setup completed: Role aliases created successfully';
END
$$;

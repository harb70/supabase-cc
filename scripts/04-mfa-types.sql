-- Create all auth enum types required by GoTrue
-- These types are normally embedded in supabase/postgres Docker image
-- Creating them in auth schema for Clever Cloud PostgreSQL addon compatibility

-- Create factor_type enum
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_type t JOIN pg_namespace n ON t.typnamespace = n.oid
                   WHERE n.nspname = 'auth' AND t.typname = 'factor_type') THEN
        CREATE TYPE auth.factor_type AS ENUM ('totp', 'webauthn', 'phone');
        RAISE NOTICE 'Created type auth.factor_type';
    END IF;
END
$$;

-- Create factor_status enum
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_type t JOIN pg_namespace n ON t.typnamespace = n.oid
                   WHERE n.nspname = 'auth' AND t.typname = 'factor_status') THEN
        CREATE TYPE auth.factor_status AS ENUM ('unverified', 'verified');
        RAISE NOTICE 'Created type auth.factor_status';
    END IF;
END
$$;

-- Create aal_level enum
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_type t JOIN pg_namespace n ON t.typnamespace = n.oid
                   WHERE n.nspname = 'auth' AND t.typname = 'aal_level') THEN
        CREATE TYPE auth.aal_level AS ENUM ('aal1', 'aal2', 'aal3');
        RAISE NOTICE 'Created type auth.aal_level';
    END IF;
END
$$;

-- Create code_challenge_method enum
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_type t JOIN pg_namespace n ON t.typnamespace = n.oid
                   WHERE n.nspname = 'auth' AND t.typname = 'code_challenge_method') THEN
        CREATE TYPE auth.code_challenge_method AS ENUM ('plain', 'S256');
        RAISE NOTICE 'Created type auth.code_challenge_method';
    END IF;
END
$$;

-- Create oauth_authorization_status enum
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_type t JOIN pg_namespace n ON t.typnamespace = n.oid
                   WHERE n.nspname = 'auth' AND t.typname = 'oauth_authorization_status') THEN
        CREATE TYPE auth.oauth_authorization_status AS ENUM ('pending', 'approved', 'denied');
        RAISE NOTICE 'Created type auth.oauth_authorization_status';
    END IF;
END
$$;

-- Create oauth_client_type enum
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_type t JOIN pg_namespace n ON t.typnamespace = n.oid
                   WHERE n.nspname = 'auth' AND t.typname = 'oauth_client_type') THEN
        CREATE TYPE auth.oauth_client_type AS ENUM ('confidential', 'public');
        RAISE NOTICE 'Created type auth.oauth_client_type';
    END IF;
END
$$;

-- Create oauth_registration_type enum
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_type t JOIN pg_namespace n ON t.typnamespace = n.oid
                   WHERE n.nspname = 'auth' AND t.typname = 'oauth_registration_type') THEN
        CREATE TYPE auth.oauth_registration_type AS ENUM ('dynamic', 'static');
        RAISE NOTICE 'Created type auth.oauth_registration_type';
    END IF;
END
$$;

-- Create oauth_response_type enum
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_type t JOIN pg_namespace n ON t.typnamespace = n.oid
                   WHERE n.nspname = 'auth' AND t.typname = 'oauth_response_type') THEN
        CREATE TYPE auth.oauth_response_type AS ENUM ('code', 'token');
        RAISE NOTICE 'Created type auth.oauth_response_type';
    END IF;
END
$$;

-- Create one_time_token_type enum
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_type t JOIN pg_namespace n ON t.typnamespace = n.oid
                   WHERE n.nspname = 'auth' AND t.typname = 'one_time_token_type') THEN
        CREATE TYPE auth.one_time_token_type AS ENUM (
            'confirmation_token',
            'reauthentication_token',
            'recovery_token',
            'email_change_token_new',
            'email_change_token_current',
            'phone_change_token'
        );
        RAISE NOTICE 'Created type auth.one_time_token_type';
    END IF;
END
$$;

-- Success message
DO $$
BEGIN
    RAISE NOTICE 'Auth types setup completed successfully - 9 types created in auth schema';
END
$$;

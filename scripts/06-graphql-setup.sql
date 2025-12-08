-- migrate:up
-- GraphQL Public Schema Setup for Supabase
-- This script creates the graphql_public schema with the wrapper function
-- required to expose pg_graphql via PostgREST

-- Create graphql_public schema if not exists
CREATE SCHEMA IF NOT EXISTS graphql_public;

-- Grant usage on graphql_public schema to API roles
GRANT USAGE ON SCHEMA graphql_public TO postgres, anon, authenticated, service_role;

-- Create the graphql wrapper function in graphql_public schema
-- This function wraps graphql.resolve() and is exposed via PostgREST
CREATE OR REPLACE FUNCTION graphql_public.graphql(
    "operationName" text DEFAULT NULL,
    query text DEFAULT NULL,
    variables jsonb DEFAULT NULL,
    extensions jsonb DEFAULT NULL
)
RETURNS jsonb
LANGUAGE sql
STABLE
AS $$
    SELECT graphql.resolve(
        query := query,
        variables := coalesce(variables, '{}'::jsonb),
        "operationName" := "operationName",
        extensions := extensions
    );
$$;

-- Grant execute on the graphql function to API roles
GRANT EXECUTE ON FUNCTION graphql_public.graphql(text, text, jsonb, jsonb) TO postgres, anon, authenticated, service_role;

-- Comment for documentation
COMMENT ON FUNCTION graphql_public.graphql IS 'GraphQL endpoint wrapper for PostgREST. Exposes pg_graphql via /rest/v1/rpc/graphql or /graphql/v1';
COMMENT ON SCHEMA graphql_public IS 'Schema containing GraphQL wrapper functions for PostgREST exposure';

-- Ensure graphql schema permissions are set correctly
GRANT USAGE ON SCHEMA graphql TO postgres, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION graphql.resolve TO postgres, anon, authenticated, service_role;

-- migrate:down
-- DROP FUNCTION IF EXISTS graphql_public.graphql(text, text, jsonb, jsonb);
-- DROP SCHEMA IF EXISTS graphql_public;

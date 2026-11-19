-- Add a CHECK constraint that enforces the allowed values for
-- `antigravity_connection_status`. The column was introduced as plain TEXT in
-- migration 20261113150828_antigravity_cli_provider; this constraint locks it
-- down at the database level so a future code path cannot silently store an
-- unknown status.
--
-- The four values match the TypeScript union in the application:
--   "disconnected" | "connected" | "auth_required" | "error"
--
-- NOT VALID skips a full-table scan on deployment (the application never
-- writes outside the allowed set) and VALIDATE makes the constraint trusted
-- without locking the table for a long scan.
-- @retry-on-lock-timeout

DO $migration$
BEGIN
    PERFORM set_config('lock_timeout', '5s', true);

    ALTER TABLE "users"
        ADD CONSTRAINT "users_antigravity_connection_status_check"
        CHECK ("antigravity_connection_status" IN (
            'disconnected',
            'connected',
            'auth_required',
            'error'
        )) NOT VALID;
END
$migration$;

-- Validate outside the transaction so it does not hold a lock while scanning.
ALTER TABLE "users"
    VALIDATE CONSTRAINT "users_antigravity_connection_status_check";

-- GreenShield Authentication service — initial schema.
-- Applied manually / via migration runner in Sprint 2; a proper TypeORM
-- migration-generation workflow (`typeorm migration:generate`) replaces
-- hand-written SQL starting Sprint 3, once the entities stabilize.

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

CREATE TABLE IF NOT EXISTS users (
    id                    UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email                 VARCHAR(320) UNIQUE,
    auth_provider         VARCHAR(32) NOT NULL,
    provider_subject      VARCHAR(255),
    deletion_requested_at TIMESTAMPTZ,
    created_at            TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at            TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS sessions (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    jti         VARCHAR(36) NOT NULL UNIQUE,
    user_id     UUID REFERENCES users(id) ON DELETE CASCADE,
    session_type VARCHAR(16) NOT NULL CHECK (session_type IN ('guest', 'account')),
    expires_at  TIMESTAMPTZ NOT NULL,
    revoked_at  TIMESTAMPTZ,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_sessions_user_id ON sessions(user_id);
CREATE INDEX IF NOT EXISTS idx_sessions_expires_at ON sessions(expires_at);

-- Note: no message/photo/contact content is ever stored by this service —
-- those never leave the device by default (see Privacy Impact Assessment
-- §1 Data Inventory). This schema intentionally holds only account and
-- session metadata.

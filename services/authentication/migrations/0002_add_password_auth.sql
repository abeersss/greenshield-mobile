-- Sprint 3: adds password storage for email/password sign-in.
--
-- password_hash is nullable because federated accounts (Apple/Google) never
-- have one — GreenShield never stores a credential for a provider it did not
-- issue itself. Only a salted bcrypt hash is ever stored here, never
-- plaintext or a reversible encryption of the password (see user.entity.ts).

ALTER TABLE users
    ADD COLUMN IF NOT EXISTS password_hash VARCHAR(255);

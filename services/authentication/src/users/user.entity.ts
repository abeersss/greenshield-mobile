import { Column, CreateDateColumn, Entity, PrimaryGeneratedColumn, UpdateDateColumn } from "typeorm";

/**
 * A GreenShield account. Guest sessions do NOT create a row here — guest
 * mode is deliberately account-less (see Phase 0 §5 MVP Scope: "no account
 * required for local cleaning" and the brief's account-design requirement
 * that account creation is not required for basic local features).
 *
 * This entity only backs signed-in accounts (Email/Apple/Google/Passkey).
 *
 * Column names are explicitly mapped to snake_case to match
 * migrations/0001_init.sql exactly — see the note in ../sessions/session.entity.ts
 * for why this mapping is written explicitly rather than left implicit.
 */
@Entity({ name: "users" })
export class UserEntity {
  @PrimaryGeneratedColumn("uuid")
  id!: string;

  @Column({ type: "varchar", length: 320, unique: true, nullable: true })
  email!: string | null;

  @Column({ name: "auth_provider", type: "varchar", length: 32 })
  authProvider!: "email" | "apple" | "google" | "passkey";

  // Provider-specific subject identifier (e.g., Apple's `sub`), never a raw
  // credential/password — GreenShield does not store passwords directly for
  // any federated provider, and email/password auth (if added later) must
  // store only a salted hash, never plaintext.
  @Column({ name: "provider_subject", type: "varchar", length: 255, nullable: true })
  providerSubject!: string | null;

  // Set only for authProvider === "email". A bcrypt hash — never plaintext,
  // never a reversible encryption. Null for every federated provider.
  @Column({ name: "password_hash", type: "varchar", length: 255, nullable: true })
  passwordHash!: string | null;

  @Column({ name: "deletion_requested_at", type: "timestamptz", nullable: true })
  deletionRequestedAt!: Date | null;

  @CreateDateColumn({ name: "created_at", type: "timestamptz" })
  createdAt!: Date;

  @UpdateDateColumn({ name: "updated_at", type: "timestamptz" })
  updatedAt!: Date;
}

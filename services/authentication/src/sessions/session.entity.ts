import { Column, CreateDateColumn, Entity, Index, PrimaryGeneratedColumn } from "typeorm";

/**
 * Tracks issued sessions (guest and signed-in) so they can be individually
 * revoked — required by the brief's "session revocation" account-design
 * requirement. The JWT itself carries no server-side-revocable state on its
 * own, so every issued token's jti is recorded here and checked on
 * validation; revoking a session means marking this row revoked, which
 * invalidates that token immediately without waiting for expiry.
 *
 * Column names are explicitly mapped to snake_case to match
 * migrations/0001_init.sql exactly — TypeORM's default naming strategy
 * keeps camelCase property names as-is, which silently diverges from a
 * hand-written snake_case SQL schema if not mapped explicitly. (Caught live
 * in Sprint 2 testing: see docs/product/sprint-log.md.)
 */
@Entity({ name: "sessions" })
export class SessionEntity {
  @PrimaryGeneratedColumn("uuid")
  id!: string;

  // JWT ID (jti claim) — links a specific issued token to this row.
  @Index({ unique: true })
  @Column({ type: "varchar", length: 36 })
  jti!: string;

  // Null for guest sessions (no account exists to reference).
  @Column({ name: "user_id", type: "uuid", nullable: true })
  userId!: string | null;

  @Column({ name: "session_type", type: "varchar", length: 16 })
  sessionType!: "guest" | "account";

  @Column({ name: "expires_at", type: "timestamptz" })
  expiresAt!: Date;

  @Column({ name: "revoked_at", type: "timestamptz", nullable: true })
  revokedAt!: Date | null;

  @CreateDateColumn({ name: "created_at", type: "timestamptz" })
  createdAt!: Date;
}

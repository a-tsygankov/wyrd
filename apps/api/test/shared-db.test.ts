/**
 * wyrd lives in the shared feedme2-db next to other apps' tables (Dec 2026
 * consolidation). Everything wyrd creates there must carry the wyrd_
 * prefix, or it could collide with (or be mistaken for) another app's.
 */
import { env } from "cloudflare:test";
import { beforeAll, describe, expect, it } from "vitest";
import { MIGRATIONS, applyAllMigrations } from "./helpers/migrate.ts";

describe("shared feedme2-db schema", () => {
    beforeAll(applyAllMigrations);

    it("prefixes every table, index and trigger with wyrd_", async () => {
        const rows = (
            await env.DB.prepare(
                "SELECT type, name FROM sqlite_master WHERE name NOT LIKE 'sqlite_%' AND name NOT LIKE '_cf_%'"
            ).all<{ type: string; name: string }>()
        ).results;
        expect(rows.length).toBeGreaterThan(0);
        expect(rows.filter(r => !r.name.startsWith("wyrd_"))).toEqual([]);
    });

    it("keeps the app tables and the import marker", async () => {
        const names = (
            await env.DB.prepare("SELECT name FROM sqlite_master WHERE type = 'table'").all<{ name: string }>()
        ).results.map(r => r.name);
        for (const t of ["wyrd_telemetry_events", "wyrd_duel_log", "wyrd_legacy_import", "wyrd_d1_migrations"]) {
            expect(names).toContain(t);
        }
    });

    it("applies only the top-level migrations, never migrations/legacy/", () => {
        // The baseline is the first migration on the shared DB; later ones follow it.
        expect(MIGRATIONS[0]!.name).toBe("0006_shared_db_baseline.sql");
    });
});

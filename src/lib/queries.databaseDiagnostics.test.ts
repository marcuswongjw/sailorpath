import { afterAll, beforeEach, describe, expect, it, vi } from "vitest";

const fixtures = vi.hoisted(() => {
  const names = ["sailorpathPgPool", "sailorpathDatabaseContext", "sailorpathDatabaseDiagnostics", "sailorpathDatabaseInstanceId"];
  const previous = names.map(name => [name, Object.getOwnPropertyDescriptor(globalThis, name)] as const);
  for (const name of names) Reflect.deleteProperty(globalThis, name);
  return { read: vi.fn(), schema: vi.fn(), previous };
});
// Actual error classification/constructor, but no pg sockets or Drizzle queries.
vi.mock("pg", () => ({ Pool: class {
  waitingCount = 0;
  totalCount = 0;
  idleCount = 0;
  on() { return this; }
} }));
vi.mock("drizzle-orm/node-postgres", () => ({ drizzle: () => ({}) }));
vi.mock("next/cache", () => ({ unstable_cache: (fn: unknown) => fn }));
vi.mock("@/db", async () => {
  const client = await import("@/db/client");
  return {
    db: {}, withDatabaseRetry: fixtures.read, ensureCoreSchema: fixtures.schema,
    DbUnavailableError: client.DbUnavailableError,
    extractDatabaseDiagnostic: client.extractDatabaseDiagnostic,
    formatDbError: client.formatDbError,
    isMissingDatabaseSchemaError: client.isMissingDatabaseSchemaError,
    isRetryableDatabaseConnectionError: client.isRetryableDatabaseConnectionError,
  };
});
import { DbUnavailableError } from "@/db/client";
import { ensureProfileForUser, getResultsForSailor, getSailorByHandle, listRegattas, listSailors } from "./queries";

beforeEach(() => { fixtures.read.mockReset(); fixtures.schema.mockReset(); });
afterAll(() => {
  for (const [name, descriptor] of fixtures.previous) {
    if (descriptor) Object.defineProperty(globalThis, name, descriptor);
    else Reflect.deleteProperty(globalThis, name);
  }
});

describe("public query database diagnostics boundary", () => {
  it("preserves safe nested failure classification without forwarding SQL, notes, or raw causes", async () => {
    const inner = Object.assign(new Error("Query read timeout"), { code: "ETIMEDOUT", databasePhase: "active-query" });
    const outer = new Error("Failed query: select private_note = 'private-fixture-note'; params: fixture-token", { cause: inner });
    fixtures.read.mockRejectedValueOnce(outer);
    const error = await listSailors().catch(value => value);
    expect(error).toBeInstanceOf(DbUnavailableError);
    expect(error).toMatchObject({ status: 503, message: "Database unavailable", databaseDiagnostic: { category: "query-read-timeout", code: "ETIMEDOUT", phase: "active-query" } });
    expect(error).not.toHaveProperty("cause");
    expect(Object.isFrozen(error.databaseDiagnostic)).toBe(true);
    const logged = `${String(error)} ${error.stack} ${JSON.stringify(error)}`;
    for (const privateValue of ["private-fixture-note", "fixture-token", "select private_note", "params:"]) expect(logged).not.toContain(privateValue);
    expect(fixtures.schema).not.toHaveBeenCalled();
  });

  it("preserves diagnostics from the final schema-recovery failure rather than the first error", async () => {
    fixtures.read.mockRejectedValueOnce(Object.assign(new Error("relation fixture does not exist"), { code: "42P01" }));
    fixtures.read.mockRejectedValueOnce(Object.assign(new Error("DB_OPERATION_TIMEOUT"), { databasePhase: "post-query" }));
    const error = await listSailors().catch(value => value);
    expect(error).toMatchObject({ message: "Database unavailable", databaseDiagnostic: { category: "operation-timeout", phase: "post-query" } });
    expect(fixtures.schema).toHaveBeenCalledTimes(1);
    expect(fixtures.read).toHaveBeenCalledTimes(2);
    expect(fixtures.read.mock.calls.map(call => call[1])).toEqual([{ label: "public.sailors.list" }, { label: "public.sailors.list" }]);
  });

  it("retains successful schema-recovery behavior without adding work or changing the retry budget", async () => {
    fixtures.read.mockRejectedValueOnce(Object.assign(new Error("column fixture does not exist"), { code: "42703" }));
    fixtures.read.mockResolvedValueOnce([]);
    await expect(listSailors()).resolves.toEqual([]);
    expect(fixtures.schema).toHaveBeenCalledTimes(1);
    expect(fixtures.read).toHaveBeenCalledTimes(2);
    expect(fixtures.read.mock.calls.every(call => Object.keys(call[1]).join() === "label")).toBe(true);
  });

  it("uses fixed operation labels rather than sailor identifiers or account metadata", async () => {
    fixtures.read.mockResolvedValue(undefined);
    await listSailors();
    await getSailorByHandle("private-fixture-handle");
    await listRegattas();
    await getResultsForSailor("00000000-0000-4000-8000-000000000001");
    await ensureProfileForUser({ id: "private-fixture-user", email: "fixture@example.invalid", user_metadata: { note: "private-fixture-note" } });
    expect(fixtures.read.mock.calls.map(call => call[1])).toEqual([
      { label: "public.sailors.list" }, { label: "public.sailor.lookup" },
      { label: "public.regattas.list" }, { label: "public.sailor.results" },
      { label: "auth.ensure-profile" },
    ]);
  });
});

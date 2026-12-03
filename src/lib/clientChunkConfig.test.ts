import type { NextConfig } from "next";
import { describe, expect, it } from "vitest";
import config from "../../next.config";

type WebpackOptions = Parameters<NonNullable<NextConfig["webpack"]>>[1];
const options = (dev: boolean, isServer: boolean) => ({ dev, isServer }) as WebpackOptions;

function splittingConfig() {
  return {
    optimization: {
      splitChunks: {
        chunks: (chunk: { name: string }) => !/^(polyfills|main|pages\/_app)$/.test(chunk.name),
        cacheGroups: { framework: { enforce: true }, lib: { priority: 30 } },
        minSize: 20_000,
        maxInitialRequests: 25,
      },
      runtimeChunk: { name: "webpack" },
    },
  };
}

describe("production client shared chunks", () => {
  it("deduplicates smaller helpers without replacing Next's groups, runtime, or exclusions", () => {
    const input = splittingConfig();
    const split = input.optimization.splitChunks;
    const groups = split.cacheGroups;
    const chunks = split.chunks;
    const runtime = input.optimization.runtimeChunk;

    expect(config.webpack!(input, options(false, false))).toBe(input);
    expect(split.minSize).toBe(4_000);
    expect(split.cacheGroups).toBe(groups);
    expect(split.chunks).toBe(chunks);
    expect(input.optimization.runtimeChunk).toBe(runtime);
    expect(split.maxInitialRequests).toBe(25);
    for (const name of ["polyfills", "main", "pages/_app"]) expect(chunks({ name })).toBe(false);
    expect(chunks({ name: "app/logbook/page" })).toBe(true);
  });

  it.each([[true, false], [false, true], [true, true]])(
    "does not alter dev=%s / isServer=%s compilations",
    (dev, isServer) => {
      const input = splittingConfig();
      const before = { ...input.optimization.splitChunks };
      expect(config.webpack!(input, options(dev, isServer))).toBe(input);
      expect(input.optimization.splitChunks).toEqual(before);
    },
  );

  it("preserves explicitly disabled or missing splitting configurations", () => {
    for (const input of [{}, { optimization: {} }, { optimization: { splitChunks: false } }]) {
      const before = structuredClone(input);
      expect(config.webpack!(input, options(false, false))).toBe(input);
      expect(input).toEqual(before);
    }
  });
});

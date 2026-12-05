import { expect, test } from "bun:test";
import { greeting } from "./greeting.ts";

test("greeting", () => {
  expect(greeting("Nix")).toBe("Hello, Nix!");
});

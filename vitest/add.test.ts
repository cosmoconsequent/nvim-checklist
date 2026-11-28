import { expect, test } from "vitest";
import { add } from "./add";

test("adds", () => {
  expect(add(2, 2)).toBe(4);
});

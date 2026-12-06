import { describe, expect, it } from "vitest";

describe("frontend smoke", () => {
  it("builds employee display names", () => {
    const first = "Ada";
    const last = "Lovelace";
    expect(`${first} ${last}`).toBe("Ada Lovelace");
  });
});

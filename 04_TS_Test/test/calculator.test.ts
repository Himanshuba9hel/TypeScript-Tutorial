import { describe, expect, it } from "@jest/globals";
import { add, divide } from "../src/calculator.js";

describe("calculator", () => {
  describe("add", () => {
    it("adds two positive numbers", () => {
      expect(add(2, 3)).toBe(5);
    });

    it("handles negative numbers", () => {
      expect(add(-4, 7)).toBe(3);
    });
  });

  describe("divide", () => {
    it("divides two numbers cleanly", () => {
      expect(divide(10, 2)).toBe(5);
    });

    it("throws an error when dividing by zero", () => {
      expect(() => divide(10, 0)).toThrow("Cannot divide by zero");
    });
  });
});
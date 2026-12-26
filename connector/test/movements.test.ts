import { describe, expect, it } from "vitest";
import { checkMovement, type Catalog } from "../src/movements";

const NOW = Date.parse("2026-03-10T12:00:00Z");

const CATALOG: Catalog = {
  cuentas: [
    { nombre: "Efectivo", moneda: "USD" },
    { nombre: "Ahorro", moneda: "USD" },
    { nombre: "ahorro", moneda: "VES" },
  ],
  categorias: [
    { nombre: "Salario", tipo: "ingreso", padre: null },
    { nombre: "Varios", tipo: "ambos", padre: null },
  ],
};

const row = (extra: Record<string, unknown> = {}) => ({
  tipo: "gasto",
  importe: 5,
  moneda: "usd",
  fecha: "2026-03-10",
  ...extra,
});

const errorsOf = (input: unknown, catalog: Catalog | null = CATALOG) => {
  const checked = checkMovement(input, catalog, NOW);
  return "errors" in checked ? checked.errors.join(" | ") : "";
};

const movementOf = (input: unknown, catalog: Catalog | null = CATALOG) => {
  const checked = checkMovement(input, catalog, NOW);
  if ("errors" in checked) throw new Error(checked.errors.join(" | "));
  return checked;
};

describe("rows", () => {
  it("are completed with nulls", () => {
    expect(movementOf(row()).movement).toEqual({
      tipo: "gasto",
      importe: 5,
      moneda: "USD",
      fecha: "2026-03-10",
      concepto: null,
      cuenta: null,
      categoria: null,
      cuenta_destino: null,
      importe_destino: null,
      nota: null,
    });
  });

  it.each([
    ["no amount", { importe: undefined }, "importe"],
    ["a zero", { importe: 0 }, "importe"],
    ["a negative amount", { importe: -1 }, "importe"],
    ["an amount as text", { importe: "5,00" }, "importe"],
    ["an endless amount", { importe: Infinity }, "importe"],
    ["an absurd amount", { importe: 1e13 }, "importe"],
    ["a symbol as currency", { moneda: "$" }, "moneda"],
    ["Bs as currency", { moneda: "Bs" }, "moneda"],
    ["a date with time", { fecha: "2026-03-10T10:00:00" }, "AAAA-MM-DD"],
    ["a date that does not exist", { fecha: "2026-02-30" }, "no existe"],
    ["a month that does not exist", { fecha: "2026-13-01" }, "no existe"],
    ["a future date", { fecha: "2026-03-12" }, "futura"],
    ["a very old date", { fecha: "1999-12-31" }, "antigua"],
    ["an unknown type", { tipo: "compra" }, "tipo"],
    ["an unknown field", { category: "Varios" }, "category"],
    ["a long concept", { concepto: "x".repeat(201) }, "concepto"],
    ["a concept that is not text", { concepto: 3 }, "concepto"],
    ["a destination in an expense", { cuenta_destino: "Efectivo" }, "transferencias"],
    ["an account that is not shared", { cuenta: "Banco" }, "Banco"],
    ["an ambiguous account", { cuenta: "AHORRO" }, "AHORRO"],
    ["a category of another type", { categoria: "Salario" }, "es de ingreso"],
  ])("are refused with %s", (_, extra, message) => {
    expect(errorsOf(row(extra))).toContain(message);
  });

  it("are refused when they are not objects", () => {
    for (const input of [null, 3, "gasto", []]) expect(errorsOf(input)).toContain("objeto");
  });

  it("allow today in the time zones ahead of UTC, and no more", () => {
    // At 12:00 UTC it is already the 11th in UTC+14
    expect(errorsOf(row({ fecha: "2026-03-11" }))).toBe("");
    const early = Date.parse("2026-03-10T09:00:00Z");
    expect(checkMovement(row({ fecha: "2026-03-11" }), null, early)).toHaveProperty("errors");
  });

  it("write the names as in the catalog", () => {
    const { movement, warnings } = movementOf(
      row({ cuenta: "  EFECTIVO ", categoria: "varios", concepto: "\u202e gas\u0007 " }),
    );
    expect(movement).toMatchObject({ cuenta: "Efectivo", categoria: "Varios", concepto: "gas" });
    expect(warnings).toEqual([]);
    expect(movementOf(row({ cuenta: "ahorro" })).movement.cuenta).toBe("ahorro");
  });

  it("keep the names as sent with no catalog", () => {
    const { movement } = movementOf(row({ cuenta: "Banco", categoria: "Comida" }), null);
    expect(movement).toMatchObject({ cuenta: "Banco", categoria: "Comida" });
  });

  it("warn about another currency than the one of the account", () => {
    const { warnings } = movementOf(row({ moneda: "VES", cuenta: "Efectivo" }));
    expect(warnings[0]).toContain("la moneda (VES)");
  });

  it("check the transfers", () => {
    const transfer = (extra: Record<string, unknown>) =>
      row({ tipo: "transferencia", cuenta: "Efectivo", ...extra });
    expect(errorsOf(transfer({ cuenta_destino: "efectivo" }))).toContain("otra cuenta");
    expect(errorsOf(transfer({ cuenta_destino: "Ahorro", categoria: "Varios" }))).toContain(
      "categoria",
    );
    expect(errorsOf(transfer({ cuenta_destino: "Ahorro", importe_destino: -1 }))).toContain(
      "importe_destino",
    );
    expect(movementOf(transfer({})).warnings).toEqual([
      "sin cuenta_destino: habrá que elegirla en la app",
    ]);
    expect(movementOf(transfer({ cuenta_destino: "Ahorro" })).warnings).toEqual([]);
    const other = movementOf(transfer({ cuenta_destino: "ahorro", importe_destino: 180 }));
    expect(other).toMatchObject({ movement: { importe_destino: 180 }, warnings: [] });
    // Two accounts whose names only differ in the case are two accounts
    expect(errorsOf(transfer({ cuenta: "Ahorro", cuenta_destino: "ahorro" }))).toBe("");
    const loose = transfer({ cuenta: "Caja", cuenta_destino: "caja " });
    expect(errorsOf(loose, null)).toContain("otra cuenta");
  });
});

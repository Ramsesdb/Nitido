import { runDurableObjectAlarm, runInDurableObject } from "cloudflare:test";
import { describe, expect, it } from "vitest";
import { appJson, connect, expense, mailbox, tool, travel, uploadCatalog } from "./helpers";

const stored = () =>
  runInDurableObject(mailbox(), async (_, state) => ({
    proposals: state.storage.sql.exec("SELECT status, data FROM proposals").toArray(),
    catalogs: state.storage.sql.exec("SELECT * FROM catalog").toArray().length,
    alarm: await state.storage.getAlarm(),
  }));

async function proposeOne() {
  const client = await connect();
  await tool(client, "proponer_movimientos", { movimientos: [expense()] });
  return client;
}

describe("expiry", () => {
  it("keeps a proposal for 30 days and then loses its data", async () => {
    const client = await proposeOne();
    travel(29);
    expect((await appJson("/app/propuestas")).propuestas).toHaveLength(1);
    travel(2);
    expect((await appJson("/app/propuestas")).propuestas).toHaveLength(0);
    expect((await stored()).proposals).toEqual([{ status: "caducada", data: null }]);
    const { data } = await tool(client, "ver_propuestas");
    expect(data).toMatchObject({ esperando_a_la_app: 0, caducadas: 1 });
    expect(await appJson("/app/estado")).toMatchObject({ pendientes: 0, caducadas: 1 });
  });

  it("forgets the catalog after 30 days", async () => {
    await uploadCatalog();
    const client = await connect();
    travel(31);
    const { data } = await tool(client, "ver_catalogo");
    expect(data.catalogo).toBeNull();
    expect((await stored()).catalogs).toBe(0);
  });

  it("deletes by itself, with no request at all", async () => {
    await uploadCatalog();
    await proposeOne();
    const { alarm } = await stored();
    expect(alarm! - Date.now()).toBeLessThanOrEqual(30 * 86_400_000);

    travel(31);
    expect(await runDurableObjectAlarm(mailbox())).toBe(true);
    const expired = await stored();
    expect(expired.proposals).toEqual([{ status: "caducada", data: null }]);
    expect(expired.catalogs).toBe(0);

    // The mark goes too, and no alarm is left
    travel(8);
    expect(await runDurableObjectAlarm(mailbox())).toBe(true);
    expect(await stored()).toEqual({ proposals: [], catalogs: 0, alarm: null });
  });

  it("tells the app what it lost, however late it comes", async () => {
    const client = await connect();
    await tool(client, "proponer_movimientos", {
      movimientos: [expense(), expense({ importe: 7 })],
    });
    travel(30.1);
    expect(await runDurableObjectAlarm(mailbox())).toBe(true);
    travel(7.1);
    expect(await runDurableObjectAlarm(mailbox())).toBe(true);
    expect((await stored()).proposals).toEqual([]);
    travel(100);
    expect(await appJson("/app/estado")).toMatchObject({ pendientes: 0, caducadas: 2 });

    await appJson("/app/buzon", { method: "DELETE" });
    expect(await appJson("/app/estado")).toMatchObject({ caducadas: 0 });
  });

  it("does not count as lost what the app collects just after it expired", async () => {
    await proposeOne();
    const [{ id }] = (await appJson("/app/propuestas")).propuestas;
    travel(30.1);
    expect(await appJson("/app/estado")).toMatchObject({ caducadas: 1 });
    const confirm = () =>
      appJson("/app/propuestas/recogidas", { method: "POST", body: { ids: [id] } });
    expect(await confirm()).toEqual({ recogidas: 1, ignoradas: 0 });
    expect(await confirm()).toEqual({ recogidas: 0, ignoradas: 1 });
    expect(await appJson("/app/estado")).toMatchObject({ caducadas: 0 });
  });

  it("takes an equal row for a retry only for a few minutes, even once collected", async () => {
    const client = await connect();
    const coffee = expense({ importe: 2, concepto: "Café" });
    const send = () => tool(client, "proponer_movimientos", { movimientos: [coffee] });
    await send();
    const [{ id }] = (await appJson("/app/propuestas")).propuestas;
    await appJson("/app/propuestas/recogidas", { method: "POST", body: { ids: [id] } });

    travel(9 / 1440);
    const retry = await send();
    expect(retry.data).toMatchObject({ recibidos: 0, repetidos: 1 });
    expect(retry.data.notas.join(" ")).toMatch(/10 minutos.*proponerlos de nuevo.*son_nuevos/);

    // The second coffee of the day
    travel(2 / 1440);
    expect((await send()).data.recibidos).toBe(1);
    expect((await appJson("/app/propuestas")).propuestas).toHaveLength(1);
  });
});

// The app is built against README.md: its examples have to stay true
import { expect, it } from "vitest";
import readme from "../README.md?raw";
import { appJson, connect, tool } from "./helpers";

it("the JSON examples of the README work as written", async () => {
  const blocks = [...readme.matchAll(/```json\n([\s\S]*?)```/g)].map((match) => JSON.parse(match[1]));
  const [state, catalog, proposals] = blocks;
  const example = proposals.propuestas[0];

  await appJson("/app/catalogo", { method: "PUT", body: catalog });
  const client = await connect();
  const { data } = await tool(client, "proponer_movimientos", { movimientos: [example.movimiento] });
  await client.close();
  expect(data.filas).toEqual([{ fila: 1, estado: "recibido", id: expect.any(String) }]);

  const pending = await appJson("/app/propuestas");
  expect(pending.propuestas[0].movimiento).toEqual(example.movimiento);
  expect(Object.keys(pending.propuestas[0])).toEqual(Object.keys(example));
  expect(Object.keys(pending)).toEqual(Object.keys(proposals));
  const real = await appJson("/app/estado");
  expect(Object.keys(real)).toEqual(Object.keys(state));
  expect(Object.keys(real.catalogo)).toEqual(Object.keys(state.catalogo));
});

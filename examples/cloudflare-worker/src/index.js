const JSON_HEADERS = { "content-type": "application/json; charset=utf-8" };

function json(data, status = 200) {
  return new Response(JSON.stringify(data), {
    status,
    headers: JSON_HEADERS,
  });
}

function parseId(pathname) {
  const match = pathname.match(/^\/api\/estudiantes\/(\d+)$/);
  if (!match) return null;

  const id = Number(match[1]);
  return Number.isSafeInteger(id) && id > 0 ? id : null;
}

async function readJson(request) {
  try {
    return await request.json();
  } catch {
    return null;
  }
}

function validateEstudiante(data, partial = false) {
  if (!data || typeof data !== "object" || Array.isArray(data)) {
    return "El cuerpo debe ser JSON.";
  }

  if (!partial || "nombre" in data) {
    if (typeof data.nombre !== "string" || !data.nombre.trim()) {
      return "nombre es obligatorio.";
    }
  }

  if (!partial || "carnet" in data) {
    if (typeof data.carnet !== "string" || !data.carnet.trim()) {
      return "carnet es obligatorio.";
    }
  }

  if ("fecha" in data && data.fecha !== null && typeof data.fecha !== "string") {
    return "fecha debe ser texto o null.";
  }

  if (
    "presente" in data &&
    typeof data.presente !== "boolean" &&
    data.presente !== 0 &&
    data.presente !== 1
  ) {
    return "presente debe ser booleano.";
  }

  if (
    "foto_url" in data &&
    data.foto_url !== null &&
    typeof data.foto_url !== "string"
  ) {
    return "foto_url debe ser texto o null.";
  }

  return null;
}

async function getEstudiante(db, id) {
  return db
    .prepare(
      `SELECT id, nombre, carnet, fecha, presente, foto_url
       FROM estudiantes
       WHERE id = ?`,
    )
    .bind(id)
    .first();
}

async function handleEstudiantes(request, env, pathname) {
  const id = parseId(pathname);

  if (request.method === "GET" && pathname === "/api/estudiantes") {
    const { results } = await env.DB.prepare(
      `SELECT id, nombre, carnet, fecha, presente, foto_url
       FROM estudiantes
       ORDER BY fecha DESC, id DESC`,
    ).all();
    return json(results);
  }

  if (request.method === "GET" && id) {
    const estudiante = await getEstudiante(env.DB, id);
    return estudiante
      ? json(estudiante)
      : json({ error: "Estudiante no encontrado." }, 404);
  }

  if (request.method === "POST" && pathname === "/api/estudiantes") {
    const data = await readJson(request);
    const error = validateEstudiante(data);
    if (error) return json({ error }, 400);

    const estudiante = await env.DB.prepare(
      `INSERT INTO estudiantes (nombre, carnet, fecha, presente, foto_url)
       VALUES (?, ?, ?, ?, ?)
       RETURNING id, nombre, carnet, fecha, presente, foto_url`,
    )
      .bind(
        data.nombre.trim(),
        data.carnet.trim(),
        data.fecha ?? null,
        data.presente ? 1 : 0,
        data.foto_url ?? null,
      )
      .first();

    return json(estudiante, 201);
  }

  if ((request.method === "PUT" || request.method === "PATCH") && id) {
    const actual = await getEstudiante(env.DB, id);
    if (!actual) return json({ error: "Estudiante no encontrado." }, 404);

    const data = await readJson(request);
    const error = validateEstudiante(data, request.method === "PATCH");
    if (error) return json({ error }, 400);

    const actualizado = {
      nombre: data.nombre ?? actual.nombre,
      carnet: data.carnet ?? actual.carnet,
      fecha: "fecha" in data ? data.fecha : actual.fecha,
      presente: "presente" in data ? data.presente : actual.presente,
      foto_url: "foto_url" in data ? data.foto_url : actual.foto_url,
    };

    const estudiante = await env.DB.prepare(
      `UPDATE estudiantes
       SET nombre = ?, carnet = ?, fecha = ?, presente = ?, foto_url = ?
       WHERE id = ?
       RETURNING id, nombre, carnet, fecha, presente, foto_url`,
    )
      .bind(
        actualizado.nombre.trim(),
        actualizado.carnet.trim(),
        actualizado.fecha,
        actualizado.presente ? 1 : 0,
        actualizado.foto_url,
        id,
      )
      .first();

    return json(estudiante);
  }

  if (request.method === "DELETE" && id) {
    const result = await env.DB.prepare(
      "DELETE FROM estudiantes WHERE id = ?",
    )
      .bind(id)
      .run();

    return result.meta.changes > 0
      ? new Response(null, { status: 204 })
      : json({ error: "Estudiante no encontrado." }, 404);
  }

  return json({ error: "Ruta o método no permitido." }, 405);
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);

    try {
      if (url.pathname === "/api/info" && request.method === "GET") {
        return json({
          nube: env.CLOUD,
          region: request.cf?.colo ?? "local",
          version: env.APP_VERSION,
        });
      }

      if (url.pathname.startsWith("/api/estudiantes")) {
        return await handleEstudiantes(request, env, url.pathname);
      }

      if (url.pathname.startsWith("/api/")) {
        return json({ error: "Ruta no encontrada." }, 404);
      }

      return env.ASSETS.fetch(request);
    } catch (error) {
      // Evita exponer detalles internos.
      console.error("Error procesando solicitud", error);
      return json({ error: "Error interno." }, 500);
    }
  },

  async scheduled(_event, _env, ctx) {
    // Punto de entrada del cron diario.
    ctx.waitUntil(Promise.resolve());
  },
};

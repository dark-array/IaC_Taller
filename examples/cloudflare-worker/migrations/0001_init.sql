CREATE TABLE IF NOT EXISTS estudiantes (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    nombre TEXT NOT NULL,
    carnet TEXT NOT NULL UNIQUE,
    fecha TEXT,
    presente INTEGER NOT NULL DEFAULT 0 CHECK (presente IN (0, 1)),
    foto_url TEXT
);

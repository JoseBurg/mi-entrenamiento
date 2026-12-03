-- Mi entrenamiento: esquema inicial para un proyecto Supabase nuevo.
-- No contiene credenciales ni elimina tablas existentes.
-- Si las tablas ya existen, no ejecutar sin revisar su estructura.
BEGIN;

-- Catalogo de los 34 puestos de la rutina semanal (IDs de la app original).
CREATE TABLE public.rutina_ejercicios (
  id smallint PRIMARY KEY,
  dia_semana smallint NOT NULL CHECK (dia_semana BETWEEN 1 AND 7),
  sesion text NOT NULL,
  nombre text NOT NULL,
  tipo text NOT NULL CHECK (tipo IN ('fuerza', 'cardio')),
  series_objetivo smallint CHECK (series_objetivo > 0),
  objetivo text NOT NULL
);

INSERT INTO public.rutina_ejercicios
  (id, dia_semana, sesion, nombre, tipo, series_objetivo, objetivo)
VALUES
  (1, 1, 'Empuje', 'Press inclinado con mancuernas', 'fuerza', 3, '8-10'),
  (2, 1, 'Empuje', 'Press plano de pecho', 'fuerza', 3, '8-12'),
  (3, 1, 'Empuje', 'Press militar', 'fuerza', 3, '8-10'),
  (4, 1, 'Empuje', 'Elevaciones laterales', 'fuerza', 3, '12-15'),
  (5, 1, 'Empuje', 'Extensión de tríceps en polea', 'fuerza', 3, '10-12'),
  (6, 1, 'Empuje', 'Extensión de tríceps sobre la cabeza', 'fuerza', 3, '10-12'),
  (7, 2, 'Tracción', 'Jalón al pecho', 'fuerza', 3, '8-12'),
  (8, 2, 'Tracción', 'Remo sentado en polea', 'fuerza', 3, '8-12'),
  (9, 2, 'Tracción', 'Remo unilateral con mancuerna', 'fuerza', 3, '10-12'),
  (10, 2, 'Tracción', 'Aperturas posteriores en máquina', 'fuerza', 3, '12-15'),
  (11, 2, 'Tracción', 'Curl de bíceps con barra Z', 'fuerza', 3, '10-12'),
  (12, 2, 'Tracción', 'Curl martillo', 'fuerza', 3, '10-12'),
  (13, 3, 'Piernas', 'Sentadilla hack', 'fuerza', 3, '8-10'),
  (14, 3, 'Piernas', 'Extensión de cuádriceps', 'fuerza', 3, '12-15'),
  (15, 3, 'Piernas', 'Peso muerto rumano', 'fuerza', 3, '8-10'),
  (16, 3, 'Piernas', 'Curl femoral sentado', 'fuerza', 3, '10-12'),
  (17, 3, 'Piernas', 'Aductores en máquina', 'fuerza', 3, '12-15'),
  (18, 3, 'Piernas', 'Elevaciones de gemelos', 'fuerza', 3, '15-20'),
  (19, 4, 'Cardio', 'Running o cardio · zona 2', 'cardio', NULL, '30-45 min'),
  (20, 5, 'Tren superior', 'Press inclinado en máquina', 'fuerza', 3, '8-12'),
  (21, 5, 'Tren superior', 'Aperturas de pecho en polea', 'fuerza', 3, '12-15'),
  (22, 5, 'Tren superior', 'Jalón con agarre neutro', 'fuerza', 3, '10-12'),
  (23, 5, 'Tren superior', 'Remo en máquina', 'fuerza', 3, '10-12'),
  (24, 5, 'Tren superior', 'Elevaciones laterales', 'fuerza', 3, '12-15'),
  (25, 5, 'Tren superior', 'Face pull', 'fuerza', 3, '12-15'),
  (26, 5, 'Tren superior', 'Curl de bíceps en banco predicador', 'fuerza', 3, '10-12'),
  (27, 5, 'Tren superior', 'Extensión de tríceps con cuerda', 'fuerza', 3, '10-12'),
  (28, 6, 'Tren inferior', 'Prensa de piernas', 'fuerza', 2, '10-12'),
  (29, 6, 'Tren inferior', 'Extensión de cuádriceps', 'fuerza', 2, '12-15'),
  (30, 6, 'Tren inferior', 'Curl femoral acostado', 'fuerza', 2, '10-12'),
  (31, 6, 'Tren inferior', 'Peso muerto rumano', 'fuerza', 2, '10-12'),
  (32, 6, 'Tren inferior', 'Hip thrust', 'fuerza', 2, '10-12'),
  (33, 6, 'Tren inferior', 'Crunch abdominal en polea', 'fuerza', 3, '15-20'),
  (34, 7, 'Running', 'Rodaje suave · zona 2', 'cardio', NULL, '6-8 km');

-- Una fila por usuario, fecha programada y puesto de la rutina.
-- Los registros viejos conservan su peso y repeticiones originales en texto.
-- Para nuevos registros, peso_kg permite comparar cargas en una unidad comun.
CREATE TABLE public.registros_entrenamiento (
  usuario_id uuid NOT NULL DEFAULT auth.uid()
    REFERENCES auth.users(id) ON DELETE CASCADE,
  fecha date NOT NULL,
  ejercicio_id smallint NOT NULL REFERENCES public.rutina_ejercicios(id),
  estado text NOT NULL DEFAULT 'pending'
    CHECK (estado IN ('pending', 'done', 'skip')),
  peso_kg numeric(10,3) CHECK (peso_kg >= 0),
  peso_original text,
  repeticiones text,
  series_realizadas smallint CHECK (series_realizadas >= 0),
  minutos numeric(10,3) CHECK (minutos >= 0),
  distancia_km numeric(10,3) CHECK (distancia_km >= 0),
  modalidad text,
  observaciones text,
  actualizado_en timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (usuario_id, fecha, ejercicio_id)
);

CREATE FUNCTION public.actualizar_fecha_registro()
RETURNS trigger LANGUAGE plpgsql SET search_path = '' AS $$
BEGIN
  NEW.actualizado_en = now();
  RETURN NEW;
END;
$$;

CREATE TRIGGER actualizar_registro
BEFORE UPDATE ON public.registros_entrenamiento
FOR EACH ROW EXECUTE FUNCTION public.actualizar_fecha_registro();

-- Acceso explicitamente restringido a usuarios autenticados.
ALTER TABLE public.rutina_ejercicios ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.registros_entrenamiento ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON public.rutina_ejercicios FROM PUBLIC, anon, authenticated;
REVOKE ALL ON public.registros_entrenamiento FROM PUBLIC, anon, authenticated;
GRANT SELECT ON public.rutina_ejercicios TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.registros_entrenamiento TO authenticated;

CREATE POLICY leer_rutina ON public.rutina_ejercicios
  FOR SELECT TO authenticated USING (true);

CREATE POLICY registros_propios ON public.registros_entrenamiento
  FOR ALL TO authenticated
  USING ((SELECT auth.uid()) = usuario_id)
  WITH CHECK ((SELECT auth.uid()) = usuario_id);

COMMIT;

-- Verificacion del catalogo (34 actividades, 32 fuerza y 2 cardio).
SELECT dia_semana, count(*) AS actividades
FROM public.rutina_ejercicios
GROUP BY dia_semana ORDER BY dia_semana;

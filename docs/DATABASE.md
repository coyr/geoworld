# GeoWorld — Schema de Base de Datos (Supabase)

## Extensiones requeridas
```sql
CREATE EXTENSION IF NOT EXISTS postgis;
CREATE EXTENSION IF NOT EXISTS h3;
```

---

## Tablas

### users (perfil público)
```sql
CREATE TABLE users (
  id UUID PRIMARY KEY REFERENCES auth.users(id),
  username TEXT UNIQUE NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  
  -- XP Conocimiento acumulado
  xp_total INTEGER DEFAULT 0,
  xp_by_country JSONB DEFAULT '{}', -- { "BR": 1200, "AR": 400 }
  
  -- Puntos de Presencia (check-in físico)
  presence_points INTEGER DEFAULT 0,
  
  -- Preferencias
  last_transport_mode TEXT DEFAULT 'walking' -- walking | bike | vehicle | plane
);
```

### sessions (cada vez que el jugador juega)
```sql
CREATE TABLE sessions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES users(id),
  started_at TIMESTAMPTZ DEFAULT NOW(),
  ended_at TIMESTAMPTZ,
  transport_mode TEXT NOT NULL, -- walking | bike | vehicle | plane
  distance_meters FLOAT DEFAULT 0,
  xp_earned INTEGER DEFAULT 0,
  city TEXT, -- 'rio_de_janeiro'
  country_code TEXT -- 'BR'
);
```

### movements (cada paso/movimiento entre imágenes Mapillary)
```sql
CREATE TABLE movements (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  session_id UUID REFERENCES sessions(id),
  user_id UUID REFERENCES users(id),
  
  -- Coordenadas
  lat FLOAT NOT NULL,
  lng FLOAT NOT NULL,
  
  -- Imagen Mapillary actual
  mapillary_image_id TEXT,
  captured_at TIMESTAMPTZ, -- fecha de la foto en Mapillary
  
  -- Territorio H3
  h3_neighborhood TEXT, -- resolución 8
  h3_city TEXT,         -- resolución 5
  country_code TEXT,    -- 'BR'
  
  -- Puntos otorgados en este movimiento
  distance_meters FLOAT,
  xp_earned INTEGER,
  transport_mode TEXT,
  
  created_at TIMESTAMPTZ DEFAULT NOW()
);
```

### territory_visits (zonas visitadas por usuario)
```sql
CREATE TABLE territory_visits (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES users(id),
  
  -- Identificador del territorio H3
  h3_index TEXT NOT NULL, -- hex index de H3
  h3_resolution INTEGER,  -- 8 = barrio, 5 = ciudad
  territory_name TEXT,    -- nombre del barrio/ciudad si disponible
  country_code TEXT,
  
  -- XP acumulado en este territorio
  xp_accumulated INTEGER DEFAULT 0,
  
  -- Visita física
  physically_visited BOOLEAN DEFAULT FALSE,
  first_physical_visit_at TIMESTAMPTZ,
  
  first_visited_at TIMESTAMPTZ DEFAULT NOW(),
  last_visited_at TIMESTAMPTZ DEFAULT NOW(),
  
  UNIQUE(user_id, h3_index)
);
```

### checkins (check-ins físicos verificados por GPS)
```sql
CREATE TABLE checkins (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES users(id),
  
  -- Coordenadas GPS del dispositivo
  lat FLOAT NOT NULL,
  lng FLOAT NOT NULL,
  
  -- Territorio verificado
  h3_index TEXT,
  territory_name TEXT,
  country_code TEXT,
  
  -- Puntos otorgados
  presence_points_earned INTEGER DEFAULT 10,
  
  created_at TIMESTAMPTZ DEFAULT NOW()
);
```

### photo_discoveries (fotos más recientes descubiertas)
```sql
CREATE TABLE photo_discoveries (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES users(id),
  mapillary_image_id TEXT NOT NULL,
  captured_at TIMESTAMPTZ, -- fecha de la foto
  lat FLOAT,
  lng FLOAT,
  xp_earned INTEGER DEFAULT 5,
  discovered_at TIMESTAMPTZ DEFAULT NOW(),
  
  UNIQUE(user_id, mapillary_image_id)
);
```

---

## Índices importantes
```sql
-- Búsqueda de movimientos por sesión
CREATE INDEX idx_movements_session ON movements(session_id);

-- Búsqueda de territorios por usuario
CREATE INDEX idx_territory_visits_user ON territory_visits(user_id);

-- Búsqueda de checkins por usuario
CREATE INDEX idx_checkins_user ON checkins(user_id);

-- Rankings por XP
CREATE INDEX idx_users_xp_total ON users(xp_total DESC);
CREATE INDEX idx_users_presence ON users(presence_points DESC);
```

---

## Vistas para Rankings

### Ranking conocimiento virtual
```sql
CREATE VIEW ranking_virtual AS
SELECT 
  username,
  xp_total,
  RANK() OVER (ORDER BY xp_total DESC) as rank
FROM users
ORDER BY xp_total DESC;
```

### Ranking exploradores reales
```sql
CREATE VIEW ranking_real AS
SELECT 
  username,
  presence_points,
  RANK() OVER (ORDER BY presence_points DESC) as rank
FROM users
ORDER BY presence_points DESC;
```

---

## Notas
- `h3_index` se calcula en el frontend con `h3-js` antes de enviar a Supabase
- Los puntos se calculan en el frontend y se verifican en Edge Functions para evitar trampa
- `xp_by_country` es JSONB para no crear una tabla extra en MVP — migrar si escala

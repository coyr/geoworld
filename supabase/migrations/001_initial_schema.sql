-- GeoWorld — Schema inicial
-- Ejecutar en Supabase SQL Editor

CREATE EXTENSION IF NOT EXISTS postgis;
-- Nota: la extensión h3 requiere instalación manual en Supabase:
-- https://supabase.com/docs/guides/database/extensions

-- ============================================================
-- TABLAS
-- ============================================================

CREATE TABLE IF NOT EXISTS users (
  id UUID PRIMARY KEY REFERENCES auth.users(id),
  username TEXT UNIQUE NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  xp_total INTEGER DEFAULT 0,
  xp_by_country JSONB DEFAULT '{}',
  presence_points INTEGER DEFAULT 0,
  last_transport_mode TEXT DEFAULT 'walking'
);

CREATE TABLE IF NOT EXISTS sessions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES users(id),
  started_at TIMESTAMPTZ DEFAULT NOW(),
  ended_at TIMESTAMPTZ,
  transport_mode TEXT NOT NULL,
  distance_meters FLOAT DEFAULT 0,
  xp_earned INTEGER DEFAULT 0,
  city TEXT,
  country_code TEXT
);

CREATE TABLE IF NOT EXISTS movements (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  session_id UUID REFERENCES sessions(id),
  user_id UUID REFERENCES users(id),
  lat FLOAT NOT NULL,
  lng FLOAT NOT NULL,
  mapillary_image_id TEXT,
  captured_at TIMESTAMPTZ,
  h3_neighborhood TEXT,
  h3_city TEXT,
  country_code TEXT,
  distance_meters FLOAT,
  xp_earned INTEGER,
  transport_mode TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS territory_visits (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES users(id),
  h3_index TEXT NOT NULL,
  h3_resolution INTEGER,
  territory_name TEXT,
  country_code TEXT,
  xp_accumulated INTEGER DEFAULT 0,
  physically_visited BOOLEAN DEFAULT FALSE,
  first_physical_visit_at TIMESTAMPTZ,
  first_visited_at TIMESTAMPTZ DEFAULT NOW(),
  last_visited_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id, h3_index)
);

CREATE TABLE IF NOT EXISTS checkins (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES users(id),
  lat FLOAT NOT NULL,
  lng FLOAT NOT NULL,
  h3_index TEXT,
  territory_name TEXT,
  country_code TEXT,
  presence_points_earned INTEGER DEFAULT 10,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS photo_discoveries (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES users(id),
  mapillary_image_id TEXT NOT NULL,
  captured_at TIMESTAMPTZ,
  lat FLOAT,
  lng FLOAT,
  xp_earned INTEGER DEFAULT 5,
  discovered_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id, mapillary_image_id)
);

-- ============================================================
-- ÍNDICES
-- ============================================================

CREATE INDEX IF NOT EXISTS idx_movements_session ON movements(session_id);
CREATE INDEX IF NOT EXISTS idx_territory_visits_user ON territory_visits(user_id);
CREATE INDEX IF NOT EXISTS idx_checkins_user ON checkins(user_id);
CREATE INDEX IF NOT EXISTS idx_users_xp_total ON users(xp_total DESC);
CREATE INDEX IF NOT EXISTS idx_users_presence ON users(presence_points DESC);

-- ============================================================
-- VISTAS PARA RANKINGS
-- ============================================================

CREATE OR REPLACE VIEW ranking_virtual AS
SELECT
  username,
  xp_total,
  RANK() OVER (ORDER BY xp_total DESC) AS rank
FROM users
ORDER BY xp_total DESC;

CREATE OR REPLACE VIEW ranking_real AS
SELECT
  username,
  presence_points,
  RANK() OVER (ORDER BY presence_points DESC) AS rank
FROM users
ORDER BY presence_points DESC;

-- ============================================================
-- ROW LEVEL SECURITY (RLS)
-- ============================================================

ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE movements ENABLE ROW LEVEL SECURITY;
ALTER TABLE territory_visits ENABLE ROW LEVEL SECURITY;
ALTER TABLE checkins ENABLE ROW LEVEL SECURITY;
ALTER TABLE photo_discoveries ENABLE ROW LEVEL SECURITY;

-- users: perfil propio editable, perfiles públicos legibles
CREATE POLICY "Users can view all profiles" ON users FOR SELECT USING (true);
CREATE POLICY "Users can update own profile" ON users FOR UPDATE USING (auth.uid() = id);
CREATE POLICY "Users can insert own profile" ON users FOR INSERT WITH CHECK (auth.uid() = id);

-- sessions: solo el dueño
CREATE POLICY "Own sessions only" ON sessions USING (auth.uid() = user_id);

-- movements: solo el dueño
CREATE POLICY "Own movements only" ON movements USING (auth.uid() = user_id);

-- territory_visits: solo el dueño
CREATE POLICY "Own territory visits only" ON territory_visits USING (auth.uid() = user_id);

-- checkins: solo el dueño
CREATE POLICY "Own checkins only" ON checkins USING (auth.uid() = user_id);

-- photo_discoveries: solo el dueño
CREATE POLICY "Own photo discoveries only" ON photo_discoveries USING (auth.uid() = user_id);

# GeoWorld — Stack Tecnológico

## Resumen
JAMstack a $0 de hosting. Sin servidor propio. Todo serverless.

---

## Frontend
**React + Vite**
- Framework principal
- Vite para dev server rápido y build optimizado
- Deploy en Vercel (free tier, ilimitado)

## Renderizado 360°
**Three.js**
- Renderiza imágenes 360° de Mapillary como texturas en esfera
- Interpolación suave entre frames al moverse (crossfade + movimiento de cámara)
- Cambia la capa visual según modo de transporte:
  - Caminando/bici → esfera 360°
  - Moto/carro → vista 2D animada
  - Avión → vista satélite

## Datos Geográficos y 360°
**Mapillary API (gratuita)**
- Fuente de imágenes 360° del mundo real
- Coordenadas en latitud/longitud (grados decimales)
- Campo `captured_at` para detectar foto más reciente de un punto
- Secuencias de imágenes para navegación continua

## Sistema de Territorios
**H3 de Uber (open source)**
- Sistema de grilla hexagonal sobre el mapa
- Resolución 8 → barrio
- Resolución 5 → ciudad
- Código ISO → país
- Generación automática desde coordenadas geográficas

## Distancia y Cálculo de Movimiento
**Fórmula Haversine**
- Convierte diferencia de lat/lng a metros reales
- Metros × multiplicador de modo = XP otorgado

## Backend / Base de Datos
**Supabase (free tier)**
- PostgreSQL con extensión PostGIS para datos geográficos
- Auth incluido (email + OAuth)
- Realtime para rankings en vivo
- Edge Functions para lógica serverless
- Límites free tier: 500MB DB, 50k usuarios activos/mes

## Hosting
**Vercel (free tier)**
- Deploy automático desde GitHub
- CDN global incluido
- Sin configuración de servidor

---

## Costo Total MVP
**$0/mes** hasta escalar más allá de los límites del free tier.

---

## Librerías Clave

| Librería | Uso |
|---|---|
| `three` | Renderizado 360° y escena 3D |
| `h3-js` | Cálculo de hexágonos territoriales |
| `@supabase/supabase-js` | Cliente DB + Auth + Realtime |
| `mapillary-js` | Viewer oficial de Mapillary (opcional, evaluar) |

---

## Lo que NO se usa y por qué
- **Firebase** — NoSQL es doloroso con datos geográficos
- **PocketBase** — requiere VPS propio, rompe el $0
- **Google Street View API** — de pago, Mapillary es gratis
- **DreamHost shared hosting** — no soporta procesos persistentes

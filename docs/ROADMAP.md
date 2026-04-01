# GeoWorld — Roadmap

## Fase 0 — Setup (Antes de codificar)
- [ ] Crear repo en GitHub
- [ ] Crear proyecto en Supabase
- [ ] Obtener API key de Mapillary
- [ ] Configurar proyecto React + Vite
- [ ] Deploy inicial vacío en Vercel conectado al repo
- [ ] Ejecutar migrations de DB (schema completo)

---

## Fase 1 — MVP (Ciudad: Río de Janeiro)

### Navegación
- [ ] Viewer 360° con Three.js usando imágenes de Mapillary
- [ ] Movimiento con WASD + mouse (estilo Roblox primera persona)
- [ ] Interpolación suave entre imágenes consecutivas
- [ ] Selector de modo de transporte (caminar, bici, moto/carro, avión)
- [ ] Vista 2D para moto/carro y satélite para avión

### Sistema de puntos
- [ ] Cálculo de distancia con Haversine entre coordenadas Mapillary
- [ ] XP Conocimiento con multiplicadores por modo de transporte
- [ ] Anti-trampa por velocidad máxima permitida
- [ ] XP por barrio, ciudad y país (H3)
- [ ] Bonus por foto más reciente de un punto (`captured_at`)

### Check-in físico
- [ ] Botón de check-in que activa GPS del navegador
- [ ] Verificación de proximidad (radio 50m)
- [ ] Otorgar Puntos de Presencia
- [ ] Sello de verificación en territorio visitado

### Perfil y Rankings
- [ ] Auth con Supabase (email)
- [ ] Perfil público con username
- [ ] Ranking conocimiento virtual
- [ ] Ranking exploradores reales

---

## Fase 2 — Expansión

- [ ] Más ciudades disponibles
- [ ] Misiones atadas a eventos reales (APIs de eventos públicos)
- [ ] Contenido exclusivo desbloqueado con Puntos de Presencia
- [ ] Soporte móvil completo (touch controls)
- [ ] OAuth (Google, GitHub)

---

## Fase 3 — Monetización

- [ ] Negocios locales como zonas de bonus (B2B)
- [ ] Plan premium para jugadores
- [ ] API para terceros

---

## Decisiones técnicas pendientes
- Evaluar `mapillary-js` (viewer oficial) vs Three.js custom — el viewer oficial puede ahorrar semanas de trabajo pero tiene menos control
- Definir si los puntos se validan solo en frontend o también en Edge Functions de Supabase

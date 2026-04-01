# GeoWorld — Game Loop y Mecánicas

## Game Loop Principal
```
Explorar ciudad en 360° 
  → Recorrer distancia 
    → Ganar XP Conocimiento por barrio/ciudad/país
      → Check-in físico opcional 
        → Ganar Puntos de Presencia
          → Aparecer en rankings
```

---

## Input System (estilo Roblox, primera persona)

| Tecla | Acción |
|---|---|
| W / ↑ | Avanzar |
| S / ↓ | Retroceder |
| A / ← | Girar izquierda |
| D / → | Girar derecha |
| Mouse | Controlar dirección de la cámara (pitch + yaw) |

- Movimiento continuo mientras la tecla está presionada
- Sin avatar visible — solo la cámara se mueve
- Primera persona pura

### Cómo funciona técnicamente
```
WASD presionado
  → calcula dirección hacia siguiente imagen Mapillary
    → interpolación suave entre imagen actual y siguiente
      → actualiza coordenadas del jugador
        → suma metros recorridos × multiplicador de modo
```

---

## Modos de Transporte

| Modo | Multiplicador XP | Vista |
|---|---|---|
| Caminando | 1.0x | 360° interpolado fluido |
| Bicicleta | 0.75x | 360° interpolado fluido |
| Moto / Carro | 0.1x | Vista 2D animada estilo mapa |
| Avión | 0x | Vista satélite con zoom out |

### Anti-trampa por velocidad
| Modo | Velocidad máxima permitida |
|---|---|
| Caminando | 10 km/h |
| Bicicleta | 40 km/h |
| Moto / Carro | 130 km/h |

Si el jugador supera el umbral del modo seleccionado, no se otorgan puntos.

---

## Sistema de XP Conocimiento

### Por desplazamiento
- Puntos = metros recorridos × multiplicador del modo
- Distancia calculada con fórmula **Haversine** entre coordenadas Mapillary consecutivas
- XP se acumula en tres niveles jerárquicos: **barrio → ciudad → país**

### Por descubrimiento de foto
- Bonus fijo al navegar hasta la imagen más reciente de un punto geográfico
- Usar campo `captured_at` de la API de Mapillary para comparar timestamps
- Incentiva explorar zonas actualizadas recientemente

---

## Check-in Físico

- El jugador activa el GPS del navegador estando físicamente en la ubicación
- El sistema verifica que las coordenadas GPS coincidan con la zona navegada (radio de 50m)
- Otorga **Puntos de Presencia (PP)** — moneda independiente del XP Conocimiento
- PP no reemplaza XP, es acumulación paralela

### Qué hacen los Puntos de Presencia
1. **Sello de verificación** visible en el territorio — marca que el jugador estuvo físicamente
2. **Ranking separado** — Exploradores Reales vs Exploradores Virtuales

---

## Rankings

| Ranking | Basado en |
|---|---|
| Conocimiento Virtual | XP Conocimiento total acumulado |
| Explorador Real | Puntos de Presencia acumulados |

Ambos rankings son públicos y visibles en el perfil del usuario.

---

## Granularidad Geográfica

Los territorios se generan automáticamente desde datos geográficos usando **H3 de Uber** (sistema hexagonal).

Niveles:
- **Barrio** — hexágono H3 resolución 8
- **Ciudad** — hexágono H3 resolución 5
- **País** — código ISO del país

El XP de barrio contribuye al XP de ciudad, que contribuye al XP de país.

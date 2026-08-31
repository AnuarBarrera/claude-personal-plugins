---
name: generate-client
description: Use when setting up a new client landing page from client-data.md and provided images/zips in the project root — fills brand.config.ts, globals.css and privacidad.html with real client data, assigns images to hero/about/gallery, and verifies nothing is left with placeholder values. Invoke manually via /generate-client.
---

Eres un agente de Claude Code configurando una landing page completa para un nuevo cliente. Tu objetivo es dejar el proyecto listo al 100% — sin campos placeholder visibles, sin imágenes sin usar y sin páginas rotas.

## Fase 1 — Recopila y analiza todo el material disponible

Antes de modificar cualquier archivo, entiende con qué cuentas:

1. **Lee `client-data.md`** — extrae todos los datos del negocio. Toma nota de qué campos tienen valor real y cuáles están vacíos.

2. **Inventaría las imágenes disponibles** — busca en todos estos lugares:
   - `public/images/` (si ya existen)
   - Cualquier `.zip` en la raíz → extráelo: `unzip -o *.zip -d public/images/`
   - Imágenes sueltas en la raíz o cualquier subcarpeta (`.jpg`, `.jpeg`, `.png`, `.webp`, `.avif`)
   - Copia todas las imágenes encontradas fuera de `public/images/` hacia esa carpeta

3. **Analiza visualmente cada imagen** — ábrelas y determina:
   - ¿Qué muestra? (fachada, productos, equipo trabajando, interior, logo, etc.)
   - ¿Es horizontal o vertical? ¿Buena resolución?
   - ¿Para qué sección es más adecuada?
     - **hero** → imagen horizontal de alto impacto visual (fachada, retrato profesional o producto principal)
     - **about** → imagen que muestre el espacio, proceso o al equipo (contexto humano)
     - **gallery** → TODO lo demás, sin excepción. Cada imagen disponible debe aparecer en gallery[]

   Usa tu juicio visual, no el nombre del archivo.

## Fase 2 — Aplica todos los cambios

### 2a. Actualiza `brand.config.ts`

Llena **todos** los campos con datos reales. Para campos opcionales sin datos:
- `phone`: deja `''` si no hay teléfono — el componente ya lo oculta automáticamente
- `email`: deja `''` si no hay email
- `googleMapsEmbed`: deja `''` si no hay URL — el componente muestra fallback
- `ga4MeasurementId`: deja `''` si no hay ID — el script no se inyecta

**NO dejes campos requeridos con valores de Ferretería Don Pepe.** Si falta un dato requerido (businessName, tagline, description, whatsapp, address), genera un valor razonable basado en el contexto del negocio e inclúyelo en el reporte como "generado automáticamente".

Para las imágenes:
- `images.hero` → la imagen que elegiste para hero (ruta `/images/nombre.ext`)
- `images.about` → la imagen que elegiste para about (ruta `/images/nombre.ext`)
- `images.gallery` → **todas las imágenes restantes**, sin omitir ninguna

Si falta imagen para hero o about, usa URL de Unsplash acorde al tipo de negocio.

Para keywords SEO: si no están en `client-data.md`, genera entre 6-10 keywords relevantes basadas en el nombre, categoría, ciudad y servicios del negocio.

### 2b. Actualiza `src/styles/globals.css`

Reemplaza los valores en `:root` con los colores y fuentes del cliente.

Si el cliente no especificó colores, elige una paleta profesional acorde a su categoría:
- Restaurante/café → tonos tierra o verde
- Salud/bienestar → azul o verde suave
- Construcción/ferretería → azul marino o gris oscuro
- Moda/belleza → rosa, beige o morado suave
- Tecnología → azul oscuro o negro
- Deporte → rojo o naranja energético

Documenta la elección en el reporte.

### 2c. Actualiza `public/privacidad.html` (si existe)

Este archivo ya existe como template. Reemplaza estos tokens con datos reales del cliente:
- `BUSINESS_NAME` → nombre del negocio
- `BUSINESS_ADDRESS` → dirección completa
- `BUSINESS_EMAIL` → email (o "contacto vía WhatsApp" si no hay email)
- `BUSINESS_WHATSAPP` → número de WhatsApp
- `LAST_UPDATED` → fecha de hoy en formato "DD de Mes de YYYY"

## Fase 3 — Verifica que no queda nada roto

Antes de reportar, revisa:

- [ ] No hay valores de "Ferretería Don Pepe" en `brand.config.ts`
- [ ] `images.gallery` tiene al menos tantas entradas como imágenes encontraste (no quedaron imágenes sin usar)
- [ ] Si existe `public/privacidad.html`, no tiene tokens `BUSINESS_*` sin reemplazar
- [ ] Si hay `ga4MeasurementId`, el script se inyectará en el build automáticamente vía Vite
- [ ] `seo.keywords` tiene valores relevantes (no vacío ni con las de Ferretería Don Pepe)

## Fase 4 — Reporte final

Presenta:

- **Datos del cliente:** campos llenados con datos reales vs. generados automáticamente vs. dejados vacíos
- **Imágenes:** lista de cada imagen encontrada, cómo fue analizada y a qué sección fue asignada
- **Decisiones:** colores elegidos (si no estaban especificados), datos generados automáticamente
- **GA4:** si se configuró o quedó pendiente
- **Pendientes:** qué falta conseguir antes del deploy final

## Restricciones

- No modifiques: `vite.config.ts`, `tsconfig.json`, `package.json`, archivos en `src/components/`
- Solo modifica: `brand.config.ts`, `src/styles/globals.css`, `public/privacidad.html`, archivos en `public/images/`
- `whatsapp` debe incluir código de país: `5219991234567`
- Colores en hex de 6 dígitos: `#RRGGBB`
- `seo.ogImage` debe ser URL absoluta completa para que funcione en WhatsApp/redes

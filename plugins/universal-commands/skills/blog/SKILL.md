---
name: blog
description: Use when publishing a new post for the Tu Web MX blog from a blog.md draft and optional images.zip in the project root — converts images to WebP, writes the HTML post body, registers it in blogPosts.js, and updates sitemap.xml. Invoke manually via /blog.
---

# Crear nuevo post de blog para Tu Web MX

Genera un nuevo post completo para el blog siguiendo este flujo:

## 1. Leer el contenido

Lee el archivo `blog.md` en la raíz del proyecto. Contiene el texto del nuevo post.
Si hay un archivo `images.zip` en la raíz, extráelo a `/tmp/blog_images/`.

## 2. Analizar las imágenes

Lee visualmente cada imagen del zip para entender su contenido y asignarlas al post correctamente.

## 3. Definir el slug y nombres de archivos

A partir del título del post, genera un slug: minúsculas, palabras separadas por guiones, sin acentos ni caracteres especiales (3-5 palabras clave).

Nombra las imágenes así:
- `{slug}-portada.webp` → imagen principal / thumbnail (primera imagen o la más representativa)
- `{slug}-1.webp`, `{slug}-2.webp`, etc. → resto de imágenes

## 4. Convertir imágenes a WebP

Usa `cwebp` para convertir cada PNG a WebP con calidad 80 y guardarlas en `public/images/blog/`:

```bash
cwebp -q 80 /tmp/blog_images/nombre.png -o public/images/blog/{slug}-portada.webp
```

## 5. Escribir el post en HTML

Transforma el contenido de `blog.md` a HTML estructurado con:
- Mínimo 800 palabras (expande con contexto relevante si el texto original es más corto)
- Secciones con `<h2>` y subsecciones con `<h3>`
- Imágenes distribuidas a lo largo del contenido con `alt` descriptivo en español
- Al menos 2 enlaces internos (ej. `<a href="/servicios">`)
- Blockquotes para citas o puntos clave
- CTA al final con un bloque destacado que enlace a `/servicios`. El botón debe decir **"Conoce más"**

## 6. Agregar el post a blogPosts.js

Abre `src/config/blogPosts.js` y agrega un nuevo objeto al array `BLOG_POSTS` **antes del cierre `]`**, con esta estructura:

```javascript
{
  id: 'slug-del-post',
  slug: 'slug-del-post',
  title: 'Título del Post (50-60 chars)',
  excerpt: 'Resumen de 150-160 caracteres que incluye el gancho principal...',
  content: `
    <h2>...</h2>
    <p>...</p>
    <img src="/images/blog/{slug}-portada.webp" alt="..." />
    ...
  `,
  category: 'negocios', // diseno | seo | marketing | negocios
  thumbnail: '/images/blog/{slug}-portada.webp',
  date: 'YYYY-MM-DD',   // fecha de hoy
  author: 'Tu Web MX',
  readTime: 'X min',    // palabras ÷ 200
  featured: false,
  tags: ['tag1', 'tag2', 'tag3'],
  metaDescription: 'Meta SEO 150-160 chars, diferente al excerpt, incluye CTA.',
  keywords: 'keyword principal, keyword 2, keyword 3, long-tail 1, long-tail 2'
}
```

El bloque CTA final debe seguir este patrón exacto (enlace y texto del botón son obligatorios):

```html
<div style="background: var(--color-surface, #f8fafc); border-left: 4px solid var(--color-primary, #2563eb); padding: 1.5rem 2rem; border-radius: 0 8px 8px 0; margin: 2rem 0;">
  <p style="margin: 0 0 0.5rem; font-weight: 700; font-size: 1.1rem;">Título del CTA</p>
  <p style="margin: 0 0 1rem;">Descripción breve del valor.</p>
  <a href="/servicios" style="display: inline-block; padding: 0.75rem 1.5rem; background: var(--color-primary, #2563eb); color: #fff; border-radius: 6px; text-decoration: none; font-weight: 600;">Conoce más</a>
</div>
```

**Categorías disponibles:** `diseno`, `seo`, `marketing`, `negocios`

## 7. Actualizar el sitemap

Abre `public/sitemap.xml` y:
- Actualiza el `<lastmod>` de `https://tuwebmx.com/blog` a la fecha de hoy
- Agrega una nueva entrada `<url>` para el post nuevo después de las entradas de blog existentes:

```xml
<url>
  <loc>https://tuwebmx.com/blog/{slug}</loc>
  <lastmod>YYYY-MM-DD</lastmod>
  <changefreq>monthly</changefreq>
  <priority>0.7</priority>
</url>
```

## 8. Verificar el build

Ejecuta `npm run build` y confirma que no hay errores.

## 9. Resumen final

Muestra al usuario:
- Slug y URL del nuevo post
- Imágenes generadas con su peso en KB
- Confirmación de sitemap actualizado
- Resultado del build

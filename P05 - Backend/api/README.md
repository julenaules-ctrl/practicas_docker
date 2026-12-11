
  Las responsabilidades serán:
- ArtistsRepository / PaintingsRepository: operaciones SQL sobre public.artists y public.paintings.
- ArtistsService / PaintingsService: validación y lógica de artistas y cuadros.

Aquí vamos a establecer una diferencia fundamental: los repositorios ejecutan operaciones sobre las bases de datos; los servicios deciden qué operaciones se pueden realizar y qué validaciones deben cumplirse.
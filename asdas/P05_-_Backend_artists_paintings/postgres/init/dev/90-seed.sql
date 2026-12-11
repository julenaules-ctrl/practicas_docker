-- Insertar artistas de demostración.
INSERT INTO public.artists (name, nationality, birth_date, death_date)
VALUES
    ('Pablo Picasso', 'Española', '1881-10-25', '1973-04-08'),
    ('Vincent van Gogh', 'Neerlandesa', '1853-03-30', '1890-07-29'),
    ('Frida Kahlo', 'Mexicana', '1907-07-06', '1954-07-13')

ON CONFLICT (name) DO NOTHING;

-- Insertar cuadros de demostración (el artista se busca por nombre).
INSERT INTO public.paintings (title, year, technique, artist_id)
SELECT v.title, v.year, v.technique, a.id
FROM (
    VALUES
        ('Guernica', 1937, 'Óleo sobre lienzo', 'Pablo Picasso'),
        ('Las señoritas de Aviñón', 1907, 'Óleo sobre lienzo', 'Pablo Picasso'),
        ('La noche estrellada', 1889, 'Óleo sobre lienzo', 'Vincent van Gogh'),
        ('Los girasoles', 1888, 'Óleo sobre lienzo', 'Vincent van Gogh'),
        ('Las dos Fridas', 1939, 'Óleo sobre lienzo', 'Frida Kahlo')
) AS v (title, year, technique, artist_name)
JOIN public.artists a ON a.name = v.artist_name

ON CONFLICT (artist_id, title) DO NOTHING;
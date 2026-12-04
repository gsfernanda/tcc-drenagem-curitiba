-- SQL
-- Criar a tabela de declividade

CREATE TABLE public.tcc_fernanda_declividade AS
SELECT 
    b.id,
    b.geom_3857,
    c0.elevation AS cota_proxima,
    ROUND(c0.dist::numeric, 2) AS dist_curva_1,
    c1.elevation AS cota_vizinha,
    ROUND(c1.dist::numeric, 2) AS dist_curva_2,
    ROUND(
        CASE 
            WHEN (c0.dist + c1.dist) <= 0.5 THEN 0.0
            ELSE 100.0 * ABS(c1.elevation - c0.elevation) / (c0.dist + c1.dist)
        END::numeric, 2
    ) AS declividade_pct
FROM public.mestrado_roberlei_limpeza_bueiro b
CROSS JOIN LATERAL (
    SELECT cn.elevation, 
           ST_Distance(
               ST_SetSRID(ST_Transform(b.geom_3857, 31982), 4326), 
               cn.geom
           ) AS dist
    FROM altimetria.alt_curva_de_nivel cn
    ORDER BY cn.geom <-> ST_SetSRID(ST_Transform(b.geom_3857, 31982), 4326)
    LIMIT 1
) c0
CROSS JOIN LATERAL (
    SELECT cn2.elevation, 
           ST_Distance(
               ST_SetSRID(ST_Transform(b.geom_3857, 31982), 4326), 
               cn2.geom
           ) AS dist
    FROM altimetria.alt_curva_de_nivel cn2
    WHERE cn2.elevation <> c0.elevation
    ORDER BY cn2.geom <-> ST_SetSRID(ST_Transform(b.geom_3857, 31982), 4326)
    LIMIT 1
) c1
WHERE b.geom_3857 IS NOT NULL;

CREATE INDEX idx_tcc_declividade_id ON public.tcc_fernanda_declividade(id);
CREATE INDEX idx_tcc_declividade_geom ON public.tcc_fernanda_declividade USING GIST(geom_3857);

-- SQL
-- Criar a tabela para explorar
CREATE TABLE public.tcc_fernanda_explorar AS
SELECT
    b.id,
    b.bairro,
    b.subdivisao,
    
    -- 1. Grandeza Física: Declividade (%)
    COALESCE(d.declividade_pct, 0) AS declividade_pct,
    
    -- 2. Grandeza Hídrica: Distância até o Rio mais próximo (metros)
    COALESCE((SELECT ROUND(ST_Distance(ST_SetSRID(ST_Transform(b.geom_3857, 31982), 4326), r.geom)::numeric, 2)
              FROM hidrografia.hidro_rios_ln r 
              ORDER BY ST_SetSRID(ST_Transform(b.geom_3857, 31982), 4326) <-> r.geom LIMIT 1), 0) AS dist_rio_m,
              
    -- 3. Grandezas Sociais: Distância até as Escolas (metros)
    COALESCE((SELECT ROUND(ST_Distance(ST_SetSRID(ST_Transform(b.geom_3857, 31982), 4326), c.geom)::numeric, 2)
              FROM educacao.cmei c 
              ORDER BY ST_SetSRID(ST_Transform(b.geom_3857, 31982), 4326) <-> c.geom LIMIT 1), 0) AS dist_cmei_m,
              
    COALESCE((SELECT ROUND(ST_Distance(ST_SetSRID(ST_Transform(b.geom_3857, 31982), 4326), m.geom)::numeric, 2)
              FROM educacao.escola_municipal m 
              ORDER BY ST_SetSRID(ST_Transform(b.geom_3857, 31982), 4326) <-> m.geom LIMIT 1), 0) AS dist_mun_m,
              
    COALESCE((SELECT ROUND(ST_Distance(ST_SetSRID(ST_Transform(b.geom_3857, 31982), 4326), e.geom)::numeric, 2)
              FROM educacao.escola_estadual e 
              ORDER BY ST_SetSRID(ST_Transform(b.geom_3857, 31982), 4326) <-> e.geom LIMIT 1), 0) AS dist_est_m

FROM public.mestrado_roberlei_limpeza_bueiro b
LEFT JOIN public.tcc_fernanda_declividade d ON b.id = d.id
WHERE b.geom_3857 IS NOT NULL;

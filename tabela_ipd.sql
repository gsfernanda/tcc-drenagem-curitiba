DROP TABLE IF EXISTS public.tcc_fernanda_prioridade_drenagem CASCADE;

CREATE TABLE public.tcc_fernanda_prioridade_drenagem AS
WITH base_filtrada AS (
    
    SELECT
        e.id,
        b.geom_3857 AS geom,
        e.bairro,
        LN(e.declividade_pct + 1) AS log_declividade,
        LN(e.dist_rio_m + 1) AS log_rio,
        LN(e.dist_cmei_m + 1) AS log_cmei,
        LN(e.dist_mun_m + 1) AS log_mun,
        LN(e.dist_est_m + 1) AS log_est
    FROM public.tcc_fernanda_explorar e
    JOIN public.mestrado_roberlei_limpeza_bueiro b ON e.id = b.id
    -- Filtro de outliers
    WHERE e.declividade_pct <= 22.53
      AND e.dist_rio_m <= 2455.37
      AND e.dist_cmei_m <= 1723.97
      AND e.dist_mun_m <= 1325.94
      AND e.dist_est_m <= 1447.41
),
limites_min_max AS (
 
    SELECT 
        MAX(log_declividade) AS max_d, MIN(log_declividade) AS min_d,
        MAX(log_rio) AS max_r, MIN(log_rio) AS min_r,
        MAX(log_cmei) AS max_c, MIN(log_cmei) AS min_c,
        MAX(log_mun) AS max_m, MIN(log_mun) AS min_m,
        MAX(log_est) AS max_e, MIN(log_est) AS min_e
    FROM base_filtrada
),
normalizacao AS (
    -- Min-Max Scaling Invertido
    SELECT 
        bf.id,
        bf.bairro,
        bf.geom,
        ROUND(((lm.max_d - bf.log_declividade) / NULLIF(lm.max_d - lm.min_d, 0))::numeric, 4) AS declividade_norm,
        ROUND(((lm.max_r - bf.log_rio) / NULLIF(lm.max_r - lm.min_r, 0))::numeric, 4) AS rios_norm,
        ROUND(((lm.max_c - bf.log_cmei) / NULLIF(lm.max_c - lm.min_c, 0))::numeric, 4) AS cmei_norm,
        ROUND(((lm.max_m - bf.log_mun) / NULLIF(lm.max_m - lm.min_m, 0))::numeric, 4) AS esc_mun_norm,
        ROUND(((lm.max_e - bf.log_est) / NULLIF(lm.max_e - lm.min_e, 0))::numeric, 4) AS esc_est_norm
    FROM base_filtrada bf
    CROSS JOIN limites_min_max lm
),
composicao_indice AS (
 
    SELECT 
        n.id,
        n.bairro,
        n.declividade_norm,
        n.rios_norm,
        n.cmei_norm,
        n.esc_mun_norm,
        n.esc_est_norm,
        
        -- IV: Rios (0.67) + Declividade (0.33)
        ROUND(( (n.rios_norm * 0.67) + (n.declividade_norm * 0.33) ), 4) AS indice_vulnerabilidade,
        
        -- Eq: CMEI (0.54) + Mun (0.30) + Est (0.16)
        ROUND(( (n.cmei_norm * 0.54) + (n.esc_mun_norm * 0.30) + (n.esc_est_norm * 0.16) ), 4) AS fator_equipamentos,
        
        -- IPD Final
        ROUND(( 
            ( ((n.rios_norm * 0.67) + (n.declividade_norm * 0.33)) * 0.60 ) + 
            ( ((n.cmei_norm * 0.54) + (n.esc_mun_norm * 0.30) + (n.esc_est_norm * 0.16)) * 0.40 ) 
        ), 4) AS ipd_final,
        
        n.geom
    FROM normalizacao n
),
ranqueamento AS (

    SELECT 
        *,
        PERCENT_RANK() OVER (ORDER BY ipd_final DESC) AS percentil
    FROM composicao_indice
)

-- Classificação dos níveis de prioridade
SELECT 
    id,
    bairro,
    declividade_norm,
    rios_norm,
    cmei_norm,
    esc_mun_norm,
    esc_est_norm,
    indice_vulnerabilidade,
    fator_equipamentos,
    ipd_final,
    CASE 
        WHEN percentil <= 0.10 THEN 'Alta Prioridade'
        WHEN percentil <= 0.30 THEN 'Média Prioridade'
        ELSE 'Baixa Prioridade'
    END AS prioridade_categorica,
    geom
FROM ranqueamento;

CREATE INDEX idx_prioridade_drenagem_geom ON public.tcc_fernanda_prioridade_drenagem USING GIST (geom);

-- Amostra da tabela gerada
SELECT 
    id,
    bairro,
    declividade_norm,
    rios_norm,
    cmei_norm,
    esc_mun_norm,
    esc_est_norm,
    indice_vulnerabilidade,
    fator_equipamentos,
    ipd_final,
    prioridade_categorica
FROM public.tcc_fernanda_prioridade_drenagem
ORDER BY ipd_final DESC
LIMIT 5;

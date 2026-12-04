# Índice de Prioridade de Drenagem ($I_{pd}$) — Curitiba

Repositório com os scripts desenvolvidos para o Trabalho de Conclusão de Curso (TCC) sobre a análise espacial multicritério e priorização de manutenção na infraestrutura de microdrenagem de Curitiba.

**Autora:** Fernanda  
**Orientação:** Profª Nádia (UTFPR)

## Ordem de Execução dos Scripts

1. `tabela_declividade.sql`: Cálculo da declividade percentual local a partir das curvas de nível.
2. `tabela_explorar.sql`: Integração espacial das ocorrências da Central 156 com declividade, rios e equipamentos educacionais (CMEIs, escolas municipais e estaduais).
3. `aed.py`: Análise Exploratória de Dados (AED) em Python para geração de boxplots, histogramas (escalas bruta e logarítmica) e matriz de correlação.
4. `tabela_ipd.sql`: Filtragem de *outliers* (método IQR), transformação logarítmica, normalização *Min-Max* invertida, ponderação via AHP e cálculo final do $I_{pd}$ com classificação de prioridade.

## Tecnologias Utilizadas

* **Banco de Dados:** PostgreSQL 16 com extensão espacial PostGIS
* **Análise Estatística:** Python 3.11 (`pandas`, `numpy`, `matplotlib`, `seaborn`)
* **Cartografia:** QGIS 3.34

## Fonte dos Dados

Os dados brutos não estão versionados neste repositório devido ao tamanho dos arquivos. As bases utilizadas são provenientes do **Portal de Dados Abertos da Prefeitura de Curitiba** (Central 156) e do banco de dados espacial `postgiscwb` hospedado no servidor do **C3SL/UFPR** (altimetria, hidrografia e equipamentos de educação).

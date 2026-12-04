import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
import seaborn as sns

sns.set_theme(style="ticks")
plt.rcParams.update({'font.size': 11})

df = pd.read_csv('tcc_fernanda_explorar.csv')

# Ocorrências por bairro
volume_bairros = df['bairro'].value_counts().reset_index()
volume_bairros.columns = ['Bairro', 'Qtd_Chamados']

# Escala Bruta
fig, axes = plt.subplots(1, 3, figsize=(16, 5))
sns.barplot(x='Qtd_Chamados', y='Bairro', data=volume_bairros.head(10), ax=axes[0], palette='Reds_r', hue='Bairro', legend=False)
axes[0].set_title('Top 10 Bairros')
axes[0].set_ylabel('')

sns.boxplot(x=volume_bairros['Qtd_Chamados'], ax=axes[1], color='lightcoral')
axes[1].set_title('Boxplot - Ocorrências por Bairro')
axes[1].set_xlabel('Quantidade de Chamados')

sns.histplot(volume_bairros['Qtd_Chamados'], kde=True, ax=axes[2], color='lightcoral', bins=15)
axes[2].set_title('Histograma - Ocorrências por Bairro')
axes[2].set_xlabel('Quantidade de Chamados')
axes[2].set_ylabel('Frequência (Nº de Bairros)')

plt.tight_layout()
plt.savefig('aed_ocorrencias_bairro.png', dpi=300, bbox_inches='tight')
plt.close()

# Escala Logarítmica
volume_bairros['Qtd_Chamados_log'] = np.log1p(volume_bairros['Qtd_Chamados'])

fig, axes = plt.subplots(1, 2, figsize=(11, 4.5))
sns.boxplot(x=volume_bairros['Qtd_Chamados_log'], ax=axes[0], color='mediumseagreen')
axes[0].set_title('Boxplot Log - Ocorrências por Bairro')
axes[0].set_xlabel('ln(Qtd_Chamados + 1)')

sns.histplot(volume_bairros['Qtd_Chamados_log'], kde=True, ax=axes[1], color='mediumseagreen', edgecolor='black', bins=15)
axes[1].set_title('Histograma Log - Ocorrências por Bairro')
axes[1].set_xlabel('ln(Qtd_Chamados + 1)')
axes[1].set_ylabel('Frequência (Nº de Bairros)')

plt.tight_layout()
plt.savefig('aed_log_ocorrencias_bairro.png', dpi=300, bbox_inches='tight')
plt.close()

variaveis_fisicas = [
    ('declividade_pct', 'Declividade', 'declividade'),
    ('dist_rio_m', 'Rios', 'rios')
]

colunas_log = []

for col_original, titulo_limpo, nome_arquivo in variaveis_fisicas:
    dados_brutos = df[col_original].dropna()
    
    # Escala Bruta
    fig, axes = plt.subplots(1, 2, figsize=(11, 4.5))
    sns.boxplot(x=dados_brutos, ax=axes[0], color='#2b5c8f')
    axes[0].set_title(f"Boxplot - {titulo_limpo}")
    axes[0].set_xlabel(titulo_limpo)
    
    sns.histplot(dados_brutos, kde=True, ax=axes[1], color='#2b5c8f', edgecolor='black')
    axes[1].set_title(f"Histograma - {titulo_limpo}")
    axes[1].set_xlabel(titulo_limpo)
    axes[1].set_ylabel("Frequência")
    
    plt.tight_layout()
    plt.savefig(f'aed_{nome_arquivo}.png', dpi=300, bbox_inches='tight')
    plt.close()
    
    # Escala Logarítmica
    col_log = f"{col_original}_log"
    colunas_log.append(col_log)
    df[col_log] = np.log1p(dados_brutos)
    dados_log = df[col_log].dropna()
    
    fig, axes = plt.subplots(1, 2, figsize=(11, 4.5))
    sns.boxplot(x=dados_log, ax=axes[0], color='mediumseagreen')
    axes[0].set_title(f"Boxplot Log - {titulo_limpo}")
    axes[0].set_xlabel(f"ln({titulo_limpo} + 1)")
    
    sns.histplot(dados_log, kde=True, ax=axes[1], color='mediumseagreen', edgecolor='black')
    axes[1].set_title(f"Histograma Log - {titulo_limpo}")
    axes[1].set_xlabel(f"ln({titulo_limpo} + 1)")
    axes[1].set_ylabel("Frequência")
    
    plt.tight_layout()
    plt.savefig(f'aed_log_{nome_arquivo}.png', dpi=300, bbox_inches='tight')
    plt.close()

# Matriz de correlação
plt.figure(figsize=(6, 5))
sns.heatmap(df[colunas_log].corr(), annot=True, cmap='coolwarm', fmt=".2f", linewidths=0.5, vmin=-1, vmax=1)
plt.title("Correlação (Log)")
plt.tight_layout()
plt.savefig('aed_correlacao.png', dpi=300, bbox_inches='tight')
plt.close()

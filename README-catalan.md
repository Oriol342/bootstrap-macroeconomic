# Anàlisi Bootstrap d'indicadors macroeconòmics

*[Read it in English](README.md)*

Es pot explicar la **taxa d'atur** d'un país a partir del seu **PIB per càpita**
i de la seva **taxa d'inflació**? Aquest projecte ajusta una regressió lineal
amb dades del World Bank per a 132 països l'any 2019. Després avalua la
robustesa dels coeficients estimats amb **Bootstrap no paramètric** i
**paramètric** (5000 rèpliques cadascun).

$$
\text{atur} = \beta_0 + \beta_1\,\text{PIB per càpita} + \beta_2\,\text{inflació} + \varepsilon
$$

Projecte desenvolupat originalment per a l'assignatura *Anàlisi de Dades
Complexes* del Grau en Matemàtica Computacional i Analítica de Dades (Universitat
Autònoma de Barcelona, curs 2025–2026).

📄 **[Informe complet (R Markdown, en anglès)](analysis/report.md)**

## Resultats principals

| Mètode | Terme | Estimació | Biaix | Error estàndard | IC 95% |
|---|---|--:|--:|--:|---|
| No paramètric | PIB per càpita, milers $ (β₁) | −0.0437 | 0.0009 | 0.0132 | [−0.0693, −0.0179] |
| No paramètric | Inflació (β₂) | 0.0048 | 0.0351 | 0.0650 | [−0.0052, 0.2129] |
| Paramètric | PIB per càpita, milers $ (β₁) | −0.0437 | 0.0002 | 0.0163 | [−0.0750, −0.0116] |
| Paramètric | Inflació (β₂) | 0.0048 | 0.0003 | 0.0195 | [−0.0330, 0.0433] |

- **El PIB per càpita té una relació negativa i robusta amb l'atur.** Cada
  1000 dòlars internacionals més per persona s'associen a aproximadament entre
  0.01 i 0.07 punts percentuals menys d'atur, i cap dels dos intervals bootstrap
  conté el zero.
- **La inflació no té un efecte detectable.** Els dos intervals contenen el
  zero. La distribució del Bootstrap no paramètric és bimodal perquè una única
  observació extrema (Zimbabwe, amb un 255% d'inflació) condiciona el pendent
  segons si entra o no a la mostra.
- **El model explica poc** (R² ajustat ≈ 0.04): l'atur depèn de molts altres
  factors a part d'aquests dos indicadors.

![Distribucions bootstrap](results/figures/bootstrap_distributions.png)

![Intervals de confiança bootstrap](results/figures/confidence_intervals.png)

## Metodologia

- **Bootstrap no paramètric (remostreig de casos):** es remostregen països amb
  reemplaçament i es torna a ajustar el model. No fa cap supòsit sobre la
  distribució, i cada país manté la seva tupla (PIB, atur, inflació).
- **Bootstrap paramètric:** es mantenen fixos els predictors i se simulen noves
  respostes com a valors ajustats + errors N(0, σ̂²), i es torna a ajustar.
- Per a cada coeficient es calculen el biaix, l'error estàndard i l'interval
  de confiança percentil del 95%.

## Estructura del projecte

```
├── R/                     # funcions reutilitzables
│   ├── data.R             #   lectura i transformació dels CSV del World Bank
│   ├── bootstrap.R        #   bootstrap no paramètric / paramètric i resums
│   └── plots.R            #   gràfics amb ggplot2
├── analysis/
│   ├── main.R             # pipeline complet -> results/
│   ├── report.Rmd         # codi font de l'informe
│   └── report.md          # informe renderitzat (visible a GitHub)
├── data/raw/              # descàrregues originals del World Bank (sense modificar)
│   ├── gdp/
│   ├── inflation/
│   └── unemployment/
├── results/
│   ├── figures/           # figures PNG
│   └── tables/            # dataset, coeficients MCO i resum bootstrap (CSV)
├── renv.lock              # versions dels paquets fixades
└── bootstrap-macroeconomic.Rproj
```

## Reproduir l'anàlisi

Requisits: R ≥ 4.1 i, per renderitzar l'informe,
[pandoc](https://pandoc.org/installing.html) (inclòs amb RStudio).

```r
# 1. Instal·lar les versions exactes dels paquets (des de l'arrel del projecte)
install.packages("renv")
renv::restore()
```

```bash
# 2. Executar el pipeline: escriu taules i figures a results/
Rscript analysis/main.R

# 3. Renderitzar l'informe a analysis/report.md
Rscript -e 'rmarkdown::render("analysis/report.Rmd")'
```

Tota l'aleatorietat té llavor fixada (`set.seed(123)`), de manera que els
resultats són reproduïbles.

## Dades

World Bank, *World Development Indicators* (descarregades el desembre de 2026):

- [GDP per capita, PPP (constant 2021 international $)](https://data.worldbank.org/indicator/NY.GDP.PCAP.PP.KD) — `NY.GDP.PCAP.PP.KD`
- [Unemployment, total (% of total labor force) (national estimate)](https://data.worldbank.org/indicator/SL.UEM.TOTL.NE.ZS) — `SL.UEM.TOTL.NE.ZS`
- [Inflation, consumer prices (annual %)](https://data.worldbank.org/indicator/FP.CPI.TOTL.ZG) — `FP.CPI.TOTL.ZG`

S'utilitza l'any 2019 perquè és recent, té una bona cobertura de països i és
anterior a la COVID-19. S'eliminen els agregats regionals i per nivell
d'ingressos ("World", "Euro area", …) i els països amb algun valor buit.

Les dades tenen llicència [CC BY 4.0](https://datacatalog.worldbank.org/public-licenses#cc-by)
de The World Bank.

## Autors

- Oriol Figueras Ollé
- Miguel Arlindo Correia Salgueiro

## Llicència

El codi es publica sota la [llicència MIT](LICENSE). Les dades mantenen la seva
llicència original CC BY 4.0.

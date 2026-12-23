<div align="center">

# Systematic Reviews and Meta-Analysis

**A two-session introduction for predoctoral researchers, with examples from physical activity and health**

![Sessions](https://img.shields.io/badge/sessions-2_×_1.5_h-1F4E58?style=flat-square)
![Level](https://img.shields.io/badge/level-introductory-AD4B28?style=flat-square)
![R](https://img.shields.io/badge/R-meta_8.5--0-5B584F?style=flat-square&logo=r&logoColor=white)

[Session 1](#session-1--systematic-literature-reviews) ·
[Session 2](#session-2--meta-analysis) ·
[Run the analysis](#run-the-analysis) ·
[The data](#the-data) ·
[Sources](#sources)

</div>

---

One question runs through the whole course:

> **Does physical activity improve quality of life in people with asthma?**

In session 1 we turn it into a review that others can check. In session 2 we combine the results of 13 trials and ask how far to trust the answer.

## Session 1 · Systematic literature reviews

| Section | Topics |
|:--|:--|
| **1. Foundations** | What a systematic review is · Question (PICO) and protocol |
| **2. Finding the studies** | Searching · Selecting |
| **3. Working with the studies** | Extracting data · Assessing risk of bias (RoB 2) |
| **4. Reaching a conclusion** | Synthesis · Certainty (GRADE) and reporting |

A PRISMA flow diagram accounts for every record, from the search to the synthesis:

<p align="center">
  <img src="figures/prisma_flow.svg" width="820" alt="PRISMA flow diagram with invented numbers: 2,450 records identified, 610 duplicates removed, 1,840 screened, 1,752 excluded, 88 reports sought, 3 not retrieved, 85 assessed, 68 excluded with reasons, and 15 studies included, described in 17 reports.">
</p>

<p align="center"><sub>The numbers are invented for teaching. Layout adapted from PRISMA 2020 (Page et al., <a href="https://doi.org/10.1136/bmj.n71">BMJ 2021;372:n71</a>), CC BY 4.0.</sub></p>

## Session 2 · Meta-analysis

| Section | Topics |
|:--|:--|
| **1. Foundations** | What meta-analysis does · Effect measures |
| **2. Pooling the results** | Weighting studies · Fixed and random effects · Reading a forest plot |
| **3. Heterogeneity** | Measuring it · Exploring it |
| **4. Beyond the pooled estimate** | Missing evidence · Meta-analysis in R · Network meta-analysis: a first look |

A forest plot shows each trial, the average effect and how much the results vary:

<p align="center">
  <img src="figures/forest_plot.svg" width="820" alt="Forest plot of 13 trials of physical activity and quality of life in asthma. The random-effects average is a standardised mean difference of 0.68, 95% confidence interval 0.26 to 1.10. The 95% prediction interval runs from minus 0.51 to 1.87.">
</p>

**How to read it.** The average favours physical activity: SMD 0.68, 95% CI 0.26 to 1.10. The prediction interval, −0.51 to 1.87, is much wider and includes zero, so the effect in a new setting could be large, small or even slightly negative.

## Run the analysis

You need [R](https://cran.r-project.org/) and the `meta` package. The scripts were tested with R 4.6.2 and `meta` 8.5-0; some arguments have different names in older versions.

```bash
git clone https://github.com/dgalgom/slr-ma-course.git
cd slr-ma-course
Rscript -e 'install.packages("meta", repos = "https://cloud.r-project.org")'
Rscript R/asthma_meta_analysis.R
```

In RStudio, open the script and set the working directory to the root of the repository first.

| File | What it does |
|:--|:--|
| [`R/asthma_meta_analysis.R`](R/asthma_meta_analysis.R) | Main analysis, fixed-effect comparison, subgroups, sensitivity analyses and funnel plot |
| [`R/readme_figures.R`](R/readme_figures.R) | Draws the two figures on this page |
| [`data/asthma_qol.csv`](data/asthma_qol.csv) | One row per trial, 13 trials, 609 participants |

## The data

| Column | Meaning |
|:--|:--|
| `study` | First author and year |
| `n_e`, `mean_e`, `sd_e` | Physical activity group: participants, mean and SD of the quality-of-life score after the intervention |
| `n_c`, `mean_c`, `sd_c` | The same for the control group |
| `intervention` | `aerobic` or `combined` training |
| `weeks` | Length of the programme |
| `age_group` | `children` or `adults` |
| `measure` | Quality-of-life instrument |

> [!NOTE]
> In every row, a higher score means better quality of life. Mendes 2010 used a scale on which lower is better, so its means are stored with a minus sign.

> [!IMPORTANT]
> This is a teaching dataset, not a finished systematic review. Check the values against the original publications before using them for anything else.

## Sources

- Higgins JPT, Thomas J, et al., editors. [Cochrane Handbook for Systematic Reviews of Interventions](https://www.cochrane.org/authors/handbooks-and-manuals/handbook/current), version 6.5, 2024.
- NICE Decision Support Unit. [Technical Support Documents](https://sheffield.ac.uk/nice-dsu/tsds/full-list).
- Page MJ, et al. The PRISMA 2020 statement. [BMJ 2021;372:n71](https://doi.org/10.1136/bmj.n71).

---

<div align="center">

**Daniel Gallardo Gómez** · [@dgalgom](https://github.com/dgalgom)

<sub>The course slides will be added here.</sub>

</div>

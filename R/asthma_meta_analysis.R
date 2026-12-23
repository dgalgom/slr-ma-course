# Physical activity and quality of life in asthma: teaching example
# Needs: install.packages("meta")  (written for meta 8.5-0)
#
# Run from the root of the repository, so that the path to the data works.
#
# data/asthma_qol.csv has one row per trial. In every row a higher score means better
# quality of life: Mendes 2010 used a scale where lower is better, so its means
# are stored with a minus sign.

library(meta)

d <- read.csv("data/asthma_qol.csv")

# 1. Main analysis: Hedges' g, random effects, REML, Hartung-Knapp interval ----
fit <- function(data) {
  metacont(
    n.e = n_e, mean.e = mean_e, sd.e = sd_e,
    n.c = n_c, mean.c = mean_c, sd.c = sd_c,
    studlab = study, data = data,
    sm = "SMD",
    common = FALSE, random = TRUE,
    method.tau = "REML",
    method.random.ci = "HK",
    prediction = TRUE
  )
}
m <- fit(d)
summary(m)
forest(m, sortvar = TE, label.left = "Favours control",
       label.right = "Favours physical activity")

# 2. Fixed-effect model, for comparison ---------------------------------------
print(update(m, common = TRUE, random = FALSE, prediction = FALSE))

# 3. Subgroups: children and adults, separate tau^2 in each group --------------
print(update(m, subgroup = age_group, tau.common = FALSE))

# 4. Sensitivity analyses ------------------------------------------------------
print(update(m, method.tau = "DL"))
print(update(m, subset = study != "Andrade 2014"))
print(update(m, subset = !study %in% c("Andrade 2014", "Fanelli 2007")))
print(metainf(m, pooled = "random"))          # leave one trial out at a time

# 5. What if Andrade 2014 reported standard errors instead of SDs? -------------
# This is a hypothetical check. Verify it in the original paper.
d2 <- d
i <- d2$study == "Andrade 2014"
d2$sd_e[i] <- d2$sd_e[i] * sqrt(d2$n_e[i])
d2$sd_c[i] <- d2$sd_c[i] * sqrt(d2$n_c[i])
print(fit(d2))

# 6. Missing evidence ----------------------------------------------------------
funnel(m)
print(metabias(m, method.bias = "Pustejovsky"))

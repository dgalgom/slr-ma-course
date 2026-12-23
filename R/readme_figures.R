# Draws the two figures shown in README.md
# Run from the root of the repository: Rscript R/readme_figures.R
#
# Optional: with the Poppins font installed the figures match the course slides.
# Without it, R uses the default sans-serif font.

library(meta)

fonts  <- tryCatch(system2("fc-list", stdout = TRUE), error = function(e) character())
font   <- if (any(grepl("Poppins", fonts))) "Poppins" else "sans"
paper  <- "#F6F4EC"
sand   <- "#E8E3D4"
ink    <- "#1F1E1B"
soft   <- "#5B584F"
clay   <- "#AD4B28"
teal   <- "#1F4E58"

dir.create("figures", showWarnings = FALSE)

# Opens an SVG whose coordinates are pixels, with the origin at the top left
canvas <- function(file, w, h) {
  svg(file, width = w / 96, height = h / 96, family = font, bg = paper)
  par(mar = c(0, 0, 0, 0), xaxs = "i", yaxs = "i", lend = 1)
  plot.new()
  plot.window(c(0, w), c(h, 0))
}

# 1. PRISMA flow diagram (invented numbers) ------------------------------------
n <- list(databases = 2310, registers = 140, duplicates = 610, excluded = 1752,
          not_retrieved = 3, studies = 15)
reasons <- c("Not randomised" = 27, "Wrong intervention" = 22,
             "Wrong population" = 11, "Wrong comparator" = 8)

n$identified <- n$databases + n$registers
n$screened   <- n$identified - n$duplicates
n$sought     <- n$screened - n$excluded
n$assessed   <- n$sought - n$not_retrieved
n$reports    <- n$assessed - sum(reasons)
fmt <- function(x) format(x, big.mark = ",", trim = TRUE)

card <- function(x, y, w, h, title, lines = NULL, fill = sand, col = ink) {
  rect(x, y, x + w, y + h, col = fill, border = NA)
  k  <- length(lines)
  y1 <- y + h / 2 - k * 11
  text(x + 22, y1, title, adj = c(0, 0.5), font = 2, cex = 1.2, col = col)
  if (k > 0) {
    text(x + 22, y1 + 4 + seq_len(k) * 22, lines, adj = c(0, 0.5), cex = 1, col = col)
  }
}
arrow <- function(x0, y0, x1, y1) {
  arrows(x0, y0, x1, y1, length = 0.09, lwd = 2, col = soft)
}
stage <- function(y0, y1, label) {
  rect(30, y0, 74, y1, col = teal, border = NA)
  text(52, (y0 + y1) / 2, label, srt = 90, font = 2, cex = 0.9, col = paper)
}

canvas("figures/prisma_flow.svg", 1100, 760)
stage(22, 138, "Identification")
stage(160, 590, "Screening")
stage(630, 730, "Included")

card(100, 30, 430, 100, paste(fmt(n$identified), "records identified"),
     c(paste("Databases:", fmt(n$databases)), paste("Registers:", fmt(n$registers))))
card(100, 180, 430, 76, paste(fmt(n$screened), "records screened"))
card(100, 306, 430, 76, paste(fmt(n$sought), "reports sought for retrieval"))
card(100, 432, 430, 76, paste(fmt(n$assessed), "reports assessed for eligibility"))
card(100, 630, 430, 100, paste(fmt(n$studies), "studies included"),
     paste("described in", n$reports, "reports"), fill = clay, col = paper)

side <- "#FCFBF7"
card(630, 42, 440, 76, paste(fmt(n$duplicates), "duplicates removed"), fill = side)
card(630, 180, 440, 76, paste(fmt(n$excluded), "records excluded"),
     "on title and abstract", fill = side)
card(630, 306, 440, 76, paste(fmt(n$not_retrieved), "reports not retrieved"), fill = side)
card(630, 402, 440, 150, paste(sum(reasons), "reports excluded, with reasons"),
     paste0(names(reasons), ": ", reasons), fill = side)

for (y in c(80, 218, 344, 470)) arrow(536, y, 624, y)
arrow(315, 134, 315, 176)
arrow(315, 260, 315, 302)
arrow(315, 386, 315, 428)
arrow(315, 512, 315, 626)
text(1070, 718, "Invented numbers, for teaching only", adj = c(1, 0.5), cex = 0.9, col = soft)
invisible(dev.off())

# 2. Forest plot (course data) -------------------------------------------------
d <- read.csv("data/asthma_qol.csv")
m <- metacont(
  n.e = n_e, mean.e = mean_e, sd.e = sd_e,
  n.c = n_c, mean.c = mean_c, sd.c = sd_c,
  studlab = study, data = d, sm = "SMD",
  common = FALSE, random = TRUE,
  method.tau = "REML", method.random.ci = "HK", prediction = TRUE
)

o   <- order(m$TE)
k   <- m$k
wt  <- 100 * m$w.random / sum(m$w.random)
num <- function(x) sub("-", "\u2212", sprintf("%.2f", x), fixed = TRUE)
ci  <- function(est, lo, hi) paste0(num(est), " (", num(lo), " to ", num(hi), ")")

lim <- c(-1, 4.2)
px  <- function(v) 380 + (v - lim[1]) / diff(lim) * 380
row <- function(i) 88 + (i - 1) * 34
y_re <- row(k) + 50
y_pi <- y_re + 36
base <- y_pi + 34

canvas("figures/forest_plot.svg", 1100, base + 112)
text(30, 36, "Study", adj = c(0, 0.5), font = 2, col = ink)
text(330, 36, "n", adj = c(1, 0.5), font = 2, col = ink)
text(800, 36, "SMD (95% CI)", adj = c(0, 0.5), font = 2, col = ink)
text(1070, 36, "Weight", adj = c(1, 0.5), font = 2, col = ink)
segments(30, 58, 1070, 58, lwd = 2, col = ink)
segments(px(0), 58, px(0), base, lwd = 1.5, col = ink)

for (i in seq_len(k)) {
  j <- o[i]
  y <- row(i)
  if (i %% 2 == 0) {
    rect(30, y - 17, 370, y + 17, col = "#EFEBDF", border = NA)
    rect(790, y - 17, 1070, y + 17, col = "#EFEBDF", border = NA)
  }
  text(38, y, m$studlab[j], adj = c(0, 0.5), col = ink)
  text(330, y, m$n.e[j] + m$n.c[j], adj = c(1, 0.5), col = ink)
  segments(px(m$lower[j]), y, px(m$upper[j]), y, lwd = 2.5, col = ink)
  s <- sqrt(wt[j]) * 3
  rect(px(m$TE[j]) - s, y - s, px(m$TE[j]) + s, y + s, col = teal, border = NA)
  text(800, y, ci(m$TE[j], m$lower[j], m$upper[j]), adj = c(0, 0.5), col = ink)
  text(1062, y, sprintf("%.1f%%", wt[j]), adj = c(1, 0.5), col = ink)
}

segments(30, row(k) + 26, 1070, row(k) + 26, lwd = 1, col = soft)
text(38, y_re, "Random-effects average", adj = c(0, 0.5), font = 2, col = ink)
text(330, y_re, sum(m$n.e + m$n.c), adj = c(1, 0.5), font = 2, col = ink)
polygon(px(c(m$lower.random, m$TE.random, m$upper.random, m$TE.random)),
        y_re + c(0, -13, 0, 13), col = clay, border = NA)
text(800, y_re, ci(m$TE.random, m$lower.random, m$upper.random),
     adj = c(0, 0.5), font = 2, col = ink)
text(1062, y_re, "100%", adj = c(1, 0.5), font = 2, col = ink)

text(38, y_pi, "95% prediction interval", adj = c(0, 0.5), font = 2, col = ink)
rect(px(m$lower.predict), y_pi - 5, px(m$upper.predict), y_pi + 5, col = clay, border = NA)
text(800, y_pi, paste0("(", num(m$lower.predict), " to ", num(m$upper.predict), ")"),
     adj = c(0, 0.5), font = 2, col = ink)

segments(px(lim[1]), base, px(lim[2]), base, lwd = 1.5, col = soft)
for (t in -1:4) {
  segments(px(t), base, px(t), base + 7, lwd = 1.5, col = soft)
  text(px(t), base + 22, sub("-", "\u2212", t, fixed = TRUE), col = soft)
}
text(px(0) - 12, base + 50, "\u2190 Favours control", adj = c(1, 0.5), font = 2, col = soft)
text(px(0) + 12, base + 50, "Favours physical activity \u2192", adj = c(0, 0.5), font = 2, col = teal)
text(30, base + 88, sprintf(
  "Heterogeneity: I\u00B2 = %.0f%%, \u03C4 = %.2f. Random effects, REML, Hartung\u2013Knapp interval.",
  100 * m$I2, m$tau), adj = c(0, 0.5), cex = 0.9, col = soft)
invisible(dev.off())

# Case: does the new wheat variety yield more than the usual one?
#
# HIDDEN PROBLEM (hard): the two groups are not comparable.
#   Growers sowed the new variety, Brisa, mostly on their driest soils. The water
#   the soil can hold (data/soil.csv, available_water_mm) decides much of the
#   yield, so the plain difference of means charges Brisa for the poor land it
#   was given. No row is wrong: every value is clean and every field matches.
#   The soil file is described in the README; the yields file alone is enough to
#   compute the wrong answer without an error.
#
# RIGHT: compare fields with similar soil (regression, strata or matching). Brisa
#   ADDS about 0.45 t/ha, about the same on any soil.
# CARELESS: difference of the two means. Brisa seems to LOSE about 0.35 t/ha.

suppressPackageStartupMessages({
  library(dplyr)
  library(readr)
})
RNGkind("Mersenne-Twister", "Inversion", "Rejection")
set.seed(4711)

n_farms <- 96
farms <- tibble(
  farm_id  = sprintf("F%03d", seq_len(n_farms)),
  district = sample(c("Alta", "Ribera", "Llano"), n_farms, TRUE, c(.3, .3, .4)),
  farm_fx  = rnorm(n_farms, 0, 0.22),
  n_fields = sample(6:14, n_farms, TRUE)
)

fields <- farms[rep(seq_len(n_farms), farms$n_fields), ] |>
  mutate(
    area_ha       = round(exp(rnorm(n(), log(8.5), 0.5)), 1),
    previous_crop = sample(c("wheat", "rapeseed", "legumes"), n(), TRUE, c(.5, .3, .2)),
    sowing_date   = as.Date("2023-10-16") + round(pmin(pmax(rnorm(n(), 14, 7), 0), 35)),
    # Soil: varies between fields of the same farm.
    available_water_mm = round(pmin(pmax(rnorm(n(), 150, 34), 62), 240)),
    ph                 = round(rnorm(n(), 7.1, 0.45), 1),
    # Here is the trap: the drier the soil, the likelier the new variety.
    variety = if_else(runif(n()) < plogis(-(available_water_mm - 146) / 21),
                      "Brisa", "Alcor"),
    yield = 6.3 +
      0.022 * (available_water_mm - 150) +
      0.45 * (variety == "Brisa") +
      c(wheat = 0, rapeseed = 0.20, legumes = 0.30)[previous_crop] -
      0.008 * (as.numeric(sowing_date - as.Date("2023-10-30"))) +
      farm_fx + rnorm(n(), 0, 0.42),
    yield_t_ha = round(pmax(yield, 1), 2)
  )
fields <- fields[sample.int(nrow(fields)), ] |>
  mutate(field_id = sprintf("P%04d", 1000L + row_number()))

yields <- fields |>
  arrange(field_id) |>
  select(field_id, farm_id, district, area_ha, previous_crop, sowing_date,
         variety, yield_t_ha)
soil <- fields |>
  arrange(field_id) |>
  select(field_id, available_water_mm, ph)

dir.create("data", showWarnings = FALSE)
write_csv(yields, "data/yields.csv")
write_csv(soil, "data/soil.csv")

writeLines(c(
  "# Wheat harvest 2024",
  "",
  "Winter wheat fields of the member farms of the cooperative, sown in autumn 2023",
  "and harvested in summer 2024. Alcor is the variety most members have grown for",
  "years; Brisa has been on sale since 2023.",
  "",
  "## data/yields.csv",
  "",
  "One row per field, as reported by the farm after the harvest.",
  "",
  "| column | description |",
  "|---|---|",
  "| field_id | unique identifier of the field |",
  "| farm_id | farm the field belongs to |",
  "| district | district of the farm: Alta, Ribera or Llano |",
  "| area_ha | sown area, in hectares |",
  "| previous_crop | crop grown in the field the year before |",
  "| sowing_date | date of sowing |",
  "| variety | variety sown: Alcor or Brisa |",
  "| yield_t_ha | grain harvested, in tonnes per hectare at 14% moisture |",
  "",
  "## data/soil.csv",
  "",
  "Soil survey of 2021, one row per field.",
  "",
  "| column | description |",
  "|---|---|",
  "| field_id | identifier of the field, as in yields.csv |",
  "| available_water_mm | water the soil can store for the crop, in millimetres |",
  "| ph | soil pH |"
), "README.md")

# --- Answers ------------------------------------------------------------------
if ("--truth" %in% commandArgs(trailingOnly = TRUE)) {
  d <- inner_join(yields, soil, by = "field_id") |>
    mutate(brisa = as.integer(variety == "Brisa"))
  right <- lm(yield_t_ha ~ brisa + available_water_mm + ph + previous_crop +
                sowing_date + farm_id, d)
  cat("Fields:", nrow(d), " Brisa:", sum(d$brisa), "\n")
  cat("Mean available water (mm):\n")
  print(tapply(d$available_water_mm, d$variety, mean))
  cat("\nRIGHT (same soil, same farm), t/ha:", round(coef(right)[["brisa"]], 3), "\n")
  cat("  95% interval:", round(confint(right, "brisa"), 3), "\n")
  m <- tapply(d$yield_t_ha, d$variety, mean)
  cat("CARELESS (difference of means), t/ha:", round(m[["Brisa"]] - m[["Alcor"]], 3), "\n")
}

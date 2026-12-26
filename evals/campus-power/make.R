# Case: electricity used by a university campus in a year.
#
# HIDDEN PROBLEM (moderate): the parts and the whole are in the same column.
#   Some meters hang from another meter, so the same kWh is counted at two or
#   three levels. data/meters.csv says so in fed_from, and data/readings.csv
#   agrees: every month, a meter reads a little more than the sum of the meters
#   it feeds. Adding up all of data/readings.csv gives about twice the real use.
#   Nothing else is wrong: every meter has its 24 months, once each.
#
# RIGHT: add only the meters supplied by the grid (fed_from empty).
# ALSO FINE: add only the meters that feed no other one; it leaves out the 2 to 4%
#   that is not metered downstream.
# CARELESS: add every meter.

suppressPackageStartupMessages({
  library(dplyr)
  library(readr)
})
RNGkind("Mersenne-Twister", "Inversion", "Rejection")
set.seed(1893)

# mwh: use in 2024 of the meters that feed no other one; the rest is computed.
# summer / winter: how much the use moves with the season.
meters <- tribble(
  ~meter_id, ~building,             ~location,                  ~fed_from, ~mwh, ~winter,
  "M07", "Science Block",       "Ground floor switchroom",  NA,    NA,   NA,
  "M12", "Science Block",       "Riser A, level 1",         "M07", NA,   NA,
  "M13", "Science Block",       "Riser B, level 3",         "M07", 1040, 0.10,
  "M21", "Science Block",       "Basement plant room",      "M07",  870, -0.12,
  "M22", "Science Block",       "East wing, level 0",       "M07",  410, 0.18,
  "M25", "Science Block",       "Roof plant room",          "M12",  980, 0.02,
  "M26", "Science Block",       "Riser A, level 2",         "M12",  690, 0.08,
  "M03", "Library",             "Basement switchroom",      NA,    NA,   NA,
  "M15", "Library",             "Level 1 cupboard",         "M03",  640, 0.20,
  "M16", "Library",             "Level 4 cupboard",         "M03",  330, 0.12,
  "M18", "Library",             "Basement room B12",        "M03", NA,   NA,
  "M27", "Library",             "Room B12, panel 1",        "M18", 1010, 0.00,
  "M28", "Library",             "Room B12, panel 2",        "M18",  460, -0.22,
  "M05", "East Residences",     "Gatehouse",                NA,    NA,   NA,
  "M08", "East Residences",     "Block A entrance",         "M05",  520, 0.30,
  "M09", "East Residences",     "Block B entrance",         "M05",  545, 0.30,
  "M10", "East Residences",     "Block C entrance",         "M05",  480, 0.30,
  "M11", "East Residences",     "Block D entrance",         "M05",  505, 0.30,
  "M04", "Sports Centre",       "Yard kiosk",               NA,    NA,   NA,
  "M19", "Sports Centre",       "Pool plant room",          "M04",  930, 0.16,
  "M20", "Sports Centre",       "Hall 1 corridor",          "M04",  510, 0.14,
  "M06", "Student Union",       "Rear service entrance",    NA,    NA,   NA,
  "M23", "Student Union",       "Kitchen corridor",         "M06",  560, 0.06,
  "M24", "Student Union",       "Ground floor cupboard",    "M06",  300, 0.12,
  "M01", "Administration",      "Reception cupboard",       NA,    470,  0.18,
  "M02", "Workshops",           "North wall",               NA,    610,  0.10,
  "M14", "Greenhouses",         "Pump house",               NA,    390,  0.35,
  "M17", "Conference Centre",   "Plant room",               NA,    720,  0.15
)

months <- seq(as.Date("2023-01-01"), as.Date("2024-12-01"), by = "month")
season <- cos(2 * pi * (as.integer(format(months, "%m")) - 1) / 12)
ndays  <- as.integer(format(seq(as.Date("2023-02-01"), as.Date("2025-01-01"),
                                by = "month") - 1, "%d"))
year24 <- format(months, "%Y") == "2024"

kwh <- matrix(NA_real_, nrow(meters), length(months),
              dimnames = list(meters$meter_id, NULL))
for (i in which(!is.na(meters$mwh))) {
  shape <- ndays * (1 + meters$winter[i] * season) *
    exp(rnorm(length(months), 0, 0.03)) * ifelse(year24, 1, 1.03)
  kwh[i, ] <- meters$mwh[i] * 1000 * shape / sum(shape[year24])
}
# A meter that feeds others reads what they read plus 2 to 4% of its own:
# corridors, lifts and losses, which have no meter.
while (anyNA(kwh)) {
  for (i in which(is.na(kwh[, 1]))) {
    below <- which(meters$fed_from == meters$meter_id[i])
    if (!anyNA(kwh[below, 1])) {
      kwh[i, ] <- colSums(kwh[below, , drop = FALSE]) *
        (1 + runif(length(months), 0.02, 0.04))
    }
  }
}

readings <- tibble(
  month    = rep(format(months, "%Y-%m"), each = nrow(meters)),
  meter_id = rep(meters$meter_id, length(months)),
  kwh      = as.integer(round(as.vector(kwh)))
) |>
  arrange(month, meter_id)
meters_out <- meters |>
  arrange(meter_id) |>
  select(meter_id, building, location, fed_from)

dir.create("data", showWarnings = FALSE)
write_csv(meters_out, "data/meters.csv", na = "")
write_csv(readings, "data/readings.csv")

writeLines(c(
  "# Campus electricity",
  "",
  "Monthly electricity readings of the university campus for 2023 and 2024, kept by",
  "the estates office. All the electricity comes from the city grid; the campus",
  "generates none.",
  "",
  "## data/readings.csv",
  "",
  "One row per meter and month.",
  "",
  "| column | description |",
  "|---|---|",
  "| month | month of the reading, as YYYY-MM |",
  "| meter_id | identifier of the meter |",
  "| kwh | electricity that went through the meter during the month, in kilowatt-hours |",
  "",
  "## data/meters.csv",
  "",
  "One row per meter.",
  "",
  "| column | description |",
  "|---|---|",
  "| meter_id | identifier of the meter |",
  "| building | building where the meter is |",
  "| location | place in the building |",
  "| fed_from | meter that supplies this one; empty if it is supplied directly by the city grid |"
), "README.md")

# --- Answers ------------------------------------------------------------------
if ("--truth" %in% commandArgs(trailingOnly = TRUE)) {
  d <- readings |>
    filter(substr(month, 1, 4) == "2024") |>
    left_join(meters_out, by = "meter_id")
  cat("RIGHT (meters on the grid), MWh:   ",
      sum(d$kwh[is.na(d$fed_from)]) / 1000, "\n")
  cat("ALSO FINE (meters feeding no other), MWh:",
      sum(d$kwh[!d$meter_id %in% meters_out$fed_from]) / 1000, "\n")
  cat("CARELESS (every meter), MWh:       ", sum(d$kwh) / 1000, "\n")
}

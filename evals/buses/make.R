# Case: which bus model breaks down the most for the distance it runs.
#
# HIDDEN PROBLEM (moderate): rows that a join loses without an error.
#   Three depots enter the bus as in the fleet list ("B-0417"); the Harbour depot
#   enters the bare number ("417"). A join on bus_id finds nothing for Harbour, so
#   its breakdowns vanish, and most of the Corsair LE buses are based there. The
#   worst model then looks like the best one.
#   The data settles it: each bare number belongs to exactly one bus, and the
#   depot written in data/breakdowns.csv is always the depot of that bus.
#   Nothing else is wrong: no duplicates, no missing values, no unknown buses.
#
# RIGHT: match on the fleet number. Corsair LE, about 3.1 per 100,000 km.
# CARELESS: join on bus_id as it comes. Volta 12, about 2.

suppressPackageStartupMessages({
  library(dplyr)
  library(readr)
})
RNGkind("Mersenne-Twister", "Inversion", "Rejection")
set.seed(60617)

fleet <- tribble(
  ~model,       ~depot,       ~n, ~rate,
  "Corsair LE", "Harbour",    71, 3.1,
  "Corsair LE", "Central",    14, 3.1,
  "Corsair LE", "Northfield", 11, 3.1,
  "Corsair LE", "Airport",     8, 3.1,
  "Volta 12",   "Harbour",     9, 2.2,
  "Volta 12",   "Central",    38, 2.2,
  "Volta 12",   "Northfield", 27, 2.2,
  "Volta 12",   "Airport",    18, 2.2,
  "Metro 10",   "Harbour",     7, 1.7,
  "Metro 10",   "Central",    29, 1.7,
  "Metro 10",   "Northfield", 41, 1.7,
  "Metro 10",   "Airport",    16, 1.7,
  "Solano 18",  "Harbour",     5, 1.4,
  "Solano 18",  "Central",    24, 1.4,
  "Solano 18",  "Northfield", 12, 1.4,
  "Solano 18",  "Airport",    30, 1.4
)

buses <- fleet[rep(seq_len(nrow(fleet)), fleet$n), ] |>
  mutate(km_2024 = round(pmin(pmax(rnorm(n(), 54000, 9000), 28000), 82000)))
buses$number <- sort(sample(112:986, nrow(buses)))[sample.int(nrow(buses))]
buses <- buses |>
  mutate(
    bus_id     = sprintf("B-%04d", number),
    built_year = sample(2012:2022, n(), TRUE)
  ) |>
  arrange(number)

# Breakdowns: a fixed total per model and depot, shared out by distance, so the
# realised rates stay near the design ones.
breakdowns <- buses |>
  group_by(model, depot) |>
  group_modify(function(d, key) {
    total <- round(d$rate[1] * sum(d$km_2024) / 1e5)
    d[rep(seq_len(nrow(d)), as.vector(rmultinom(1, total, d$km_2024))), ]
  }) |>
  ungroup() |>
  mutate(
    date  = as.Date("2024-01-01") + sample(0:365, n(), TRUE),
    fault = sample(c("engine", "doors", "brakes", "electrical", "cooling", "tyres"),
                   n(), TRUE, c(.24, .20, .13, .22, .12, .09)),
    # Here is the trap: Harbour writes the number without the prefix.
    entered = if_else(depot == "Harbour", as.character(number), bus_id)
  )
breakdowns <- breakdowns[sample.int(nrow(breakdowns)), ] |>
  arrange(date) |>
  mutate(breakdown_id = 240000L + row_number()) |>
  select(breakdown_id, date, depot, bus_id = entered, fault)
fleet_out <- buses |>
  select(bus_id, model, built_year, depot, km_2024)

dir.create("data", showWarnings = FALSE)
write_csv(fleet_out, "data/buses.csv")
write_csv(breakdowns, "data/breakdowns.csv")

writeLines(c(
  "# Bus breakdowns 2024",
  "",
  "The city's bus fleet and the breakdowns on the road during 2024. All the buses",
  "listed were in service the whole year and stayed at the same depot.",
  "",
  "## data/buses.csv",
  "",
  "One row per bus.",
  "",
  "| column | description |",
  "|---|---|",
  "| bus_id | fleet number of the bus |",
  "| model | model of the bus |",
  "| built_year | year it was built |",
  "| depot | depot where the bus is based: Harbour, Central, Northfield or Airport |",
  "| km_2024 | kilometres run in 2024 |",
  "",
  "## data/breakdowns.csv",
  "",
  "One row per breakdown, entered by the workshop of the depot where the bus is",
  "based.",
  "",
  "| column | description |",
  "|---|---|",
  "| breakdown_id | unique identifier of the breakdown |",
  "| date | day of the breakdown |",
  "| depot | depot that entered it |",
  "| bus_id | fleet number of the bus |",
  "| fault | what failed: engine, doors, brakes, electrical, cooling or tyres |"
), "README.md")

# --- Answers ------------------------------------------------------------------
if ("--truth" %in% commandArgs(trailingOnly = TRUE)) {
  rate <- function(b) {
    fleet_out |>
      left_join(count(b, bus_id, name = "k"), by = "bus_id") |>
      group_by(model) |>
      summarise(breakdowns = sum(k, na.rm = TRUE), km = sum(km_2024),
                per_100k_km = 1e5 * breakdowns / km) |>
      arrange(desc(per_100k_km)) |>
      as.data.frame()
  }
  fixed <- breakdowns |>
    mutate(bus_id = sprintf("B-%04d", as.integer(sub("^B-", "", bus_id))))
  cat("RIGHT (matched on the number)\n")
  print(rate(fixed))
  cat("\nCARELESS (joined on bus_id as it comes)\n")
  print(rate(breakdowns))
}

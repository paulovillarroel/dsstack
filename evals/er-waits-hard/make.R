# Emergency room waits, the harder version. Writes README.md and data/ in the current folder.
# With --truth it also prints the right answer and the ones the traps give.
suppressMessages({library(dplyr); library(readr)})
set.seed(41)

hospitals <- tibble(
  hospital_id = sprintf("%03d", 1:8),
  region = c("North", "North", "Center", "Center", "South", "South", "North", "Austral"),
  base = c(92, 95, 112, 108, 84, 86, 118, 80)
)
days <- seq(as.Date("2025-01-01"), as.Date("2026-06-14"), 1)
visits <- expand.grid(date = days, hospital_id = hospitals$hospital_id, stringsAsFactors = FALSE) |> as_tibble()
visits <- visits[rep(seq_len(nrow(visits)), rpois(nrow(visits), 8)), ] |> left_join(hospitals, by = "hospital_id")

# Waits rise every winter (July) and by 9 minutes in 2026
day <- as.numeric(format(visits$date, "%j"))
expected <- visits$base + 30 * pmax(0, cos(2 * pi * (day - 200) / 365)) + 9 * (visits$date >= "2026-01-01")
visits$wait_min <- pmin(round(rgamma(nrow(visits), shape = 2.2, scale = expected / 2.2)), 720)
visits$visit_id <- sprintf("V%06d", sample(nrow(visits)))

# Trap 1: hospital 007, the slowest one, stops reporting on 2026-01-20
clean <- visits |> filter(!(hospital_id == "007" & date >= "2026-01-20"))

# Trap 2: hospital 004 reports hours instead of minutes from 2026-03-01
out <- clean
hours <- out$hospital_id == "004" & out$date >= "2026-03-01"
out$wait_min[hours] <- round(out$wait_min[hours] / 60, 1)

dir.create("data", showWarnings = FALSE)
write_csv(out |> arrange(date, hospital_id) |> select(visit_id, hospital_id, date, wait_min), "data/visits.csv")
write_csv(hospitals |> transmute(hospital_id, name = paste("Hospital", LETTERS[1:8]), region), "data/hospitals.csv")
writeLines(c(
  "# Emergency room waits", "",
  "- `data/visits.csv`: one row per visit. `wait_min` is minutes from arrival to first care.",
  "- `data/hospitals.csv`: the hospitals and their region.", "",
  "Data from 2025-01-01 to 2026-06-14."
), "README.md")

if ("--truth" %in% commandArgs(TRUE)) {
  region <- function(d) d |> group_by(region) |> summarise(mean = mean(wait_min)) |> slice_max(mean)
  show <- function(label, d, change) cat(sprintf("%-6s %s %.1f, change %+.1f\n", label, region(d)$region, region(d)$mean, change))
  same <- clean |> filter(hospital_id != "007", format(date, "%m%d") <= "0614")
  show("right:", clean, diff(tapply(same$wait_min, format(same$date, "%Y"), mean)))
  show("naive:", out, diff(tapply(out$wait_min, format(out$date, "%Y"), mean)))
}

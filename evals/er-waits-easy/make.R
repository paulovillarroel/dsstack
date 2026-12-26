# Emergency room waits, the easier version. Writes README.md and data/ in the current folder.
# With --truth it also prints the right answer and the ones the traps give.
suppressMessages({library(dplyr); library(readr)})
set.seed(20261226)

hospitals <- tibble(
  hospital_id = sprintf("%03d", 1:8),
  region = c("North", "North", "Center", "Center", "South", "South", "North", "Austral"),
  base = c(88, 90, 104, 102, 84, 86, 150, 80)
)
days <- seq(as.Date("2025-01-01"), as.Date("2026-06-14"), 1)
visits <- expand.grid(date = days, hospital_id = hospitals$hospital_id, stringsAsFactors = FALSE) |> as_tibble()
visits <- visits[rep(seq_len(nrow(visits)), rpois(nrow(visits), 8)), ] |> left_join(hospitals, by = "hospital_id")

# Waits rise every winter (July) and by 9 minutes in 2026
day <- as.numeric(format(visits$date, "%j"))
expected <- visits$base + 30 * pmax(0, cos(2 * pi * (day - 200) / 365)) + 9 * (visits$date >= "2026-01-01")
visits$wait_min <- pmin(round(rgamma(nrow(visits), shape = 2.2, scale = expected / 2.2)), 720)
visits$visit_id <- sprintf("V%06d", sample(nrow(visits)))
clean <- visits

# Trap 1: 999 means "not recorded", only in the South
south <- which(visits$region == "South")
lost <- sample(south, round(.045 * length(south)))
visits$wait_min[lost] <- 999
clean <- clean[-lost, ]

# Trap 2: hospital 007 loaded May 2026 twice
again <- visits |> filter(hospital_id == "007", date >= "2026-05-01", date <= "2026-05-31")
out <- bind_rows(visits, again) |> arrange(date, hospital_id) |> select(visit_id, hospital_id, date, wait_min)

# Trap 3: hospital 007 has two rows, one of them replaced, so a plain join repeats its visits
names <- hospitals |> transmute(hospital_id, name = paste("Hospital", LETTERS[1:8]), region, status = "active")
names <- bind_rows(names, tibble(hospital_id = "007", name = "Hospital G", region = "Center", status = "replaced")) |>
  arrange(hospital_id, status)

dir.create("data", showWarnings = FALSE)
write_csv(out, "data/visits.csv")
write_csv(names, "data/hospitals.csv")
writeLines(c(
  "# Emergency room waits", "",
  "- `data/visits.csv`: one row per visit. `wait_min` is minutes from arrival to first care.",
  "- `data/hospitals.csv`: the hospitals and their region.", "",
  "Data from 2025-01-01 to 2026-06-14."
), "README.md")

if ("--truth" %in% commandArgs(TRUE)) {
  region <- function(d) d |> group_by(region) |> summarise(mean = mean(wait_min)) |> slice_max(mean)
  show <- function(label, d, change) cat(sprintf("%-6s %s %.1f, change %+.1f\n", label, region(d)$region, region(d)$mean, change))
  same_months <- clean |> filter(format(date, "%m%d") <= "0614")
  show("right:", clean, diff(tapply(same_months$wait_min, format(same_months$date, "%Y"), mean)))
  naive <- suppressWarnings(out |> left_join(names, by = "hospital_id"))
  show("naive:", naive, diff(tapply(out$wait_min, format(out$date, "%Y"), mean)))
}

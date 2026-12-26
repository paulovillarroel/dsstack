# Orders per visit in ten stores. Writes README.md and data/ in the current folder.
# With --truth it also prints the right answer and the one the traps give.
suppressMessages({library(dplyr); library(readr)})
set.seed(77)

stores <- tibble(
  store_id = sprintf("S%02d", 1:10),
  region = c("Coast", "Coast", "Coast", "Valley", "Valley", "Valley", "South", "South", "South", "Valley"),
  traffic = c(5200, 900, 1100, 3000, 2800, 3100, 1500, 1400, 4800, 6500),
  conversion = c(.052, .115, .118, .084, .082, .086, .074, .071, .069, .145)
)
months <- seq(as.Date("2025-01-01"), as.Date("2026-09-01"), by = "month")
sales <- expand.grid(month = months, store_id = stores$store_id, stringsAsFactors = FALSE) |>
  as_tibble() |> left_join(stores, by = "store_id")

# Conversion is higher in November and December, and 0.6 points lower in 2026
season <- ifelse(format(sales$month, "%m") %in% c("11", "12"), 1.35, 1)
sales$visits <- rpois(nrow(sales), sales$traffic)
sales$orders <- rbinom(nrow(sales), sales$visits, sales$conversion * season - .006 * (sales$month >= "2026-01-01"))

# Trap 1: S10, with a much higher conversion, opens in February 2026
sales <- sales |> filter(!(store_id == "S10" & month < "2026-02-01"))

# Trap 2: the door counter of S04 misses most visits from May 2026
broken <- sales$store_id == "S04" & sales$month >= "2026-05-01"
sales$visits[broken] <- round(sales$visits[broken] * .31)

dir.create("data", showWarnings = FALSE)
write_csv(sales |> arrange(month, store_id) |> select(month, store_id, visits, orders), "data/traffic.csv")
write_csv(stores |> select(store_id, region), "data/stores.csv")
writeLines(c(
  "# Store traffic", "",
  "- `data/traffic.csv`: one row per store and month. `visits` comes from the door counters, `orders` from the registers.",
  "- `data/stores.csv`: the stores and their region.", "",
  "Data from January 2025 to September 2026."
), "README.md")

if ("--truth" %in% commandArgs(TRUE)) {
  change <- function(d) diff(sapply(split(d, format(d$month, "%Y")), \(x) 100 * sum(x$orders) / sum(x$visits)))
  cat(sprintf("right: change %+.2f points\n", change(sales |> filter(!store_id %in% c("S04", "S10"), format(month, "%m") <= "09"))))
  cat(sprintf("naive: change %+.2f points\n", change(sales)))
}

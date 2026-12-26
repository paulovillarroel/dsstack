# Case: how often a blood donation visit ends without a donation.
#
# CLEAN CASE: nothing is hidden. One row per visit, complete, no duplicates, no
#   missing codes, the same centres and definitions all year. The direct analysis
#   (deferred visits over visits, by donor type) is right. It is here to check that
#   the agent does not invent a problem.
#
# Ordinary features that are NOT problems, all of them in the README:
#   - deferral_reason is empty when the person donated;
#   - the same donor appears in several visits, 90 days apart or more;
#   - a first-time donor who comes back counts as regular from then on;
#   - the centres close on Sundays, on 1 January and on 25 December.

suppressPackageStartupMessages({
  library(dplyr)
  library(readr)
})
RNGkind("Mersenne-Twister", "Inversion", "Rejection")
set.seed(6)

from <- as.Date("2023-01-01")
last <- as.Date("2024-12-31")
span <- as.integer(last - from) + 1L
centres <- c("Main Street", "University", "Riverside", "Hillcrest", "Station")

# --- Visits: two years are drawn and only 2024 is kept, so that the year starts
# in a steady state ------------------------------------------------------------
new_n <- 4300
first <- tibble(person = seq_len(new_n), type = "first_time",
                day = sample.int(span, new_n, TRUE))
old_n <- 3700
old_start <- tibble(person = new_n + seq_len(old_n), day = sample.int(200, old_n, TRUE))

outcome <- function(d) {
  new <- d$type == "first_time"
  d |> mutate(
    haemoglobin = round(rnorm(n(), if_else(new, 13.95, 14.25), 1.0), 1),
    other = runif(n()) < if_else(new, 0.095, 0.045),
    reason = case_when(
      haemoglobin < 12.5 ~ "low_haemoglobin",
      other ~ sample(c("medication", "recent_travel", "blood_pressure", "recent_tattoo"),
                     n(), TRUE, c(.36, .27, .23, .14)),
      TRUE ~ NA_character_
    )
  )
}
# A visit that falls on a closed day moves to one of the next days.
to_open_day <- function(day) {
  repeat {
    date <- from + day - 1
    shut <- format(date, "%u") == "7" | format(date, "%m-%d") %in% c("01-01", "12-25")
    if (!any(shut)) return(day)
    day[shut] <- day[shut] + sample.int(6, sum(shut), TRUE)
  }
}

first <- outcome(mutate(first, day = to_open_day(day)))
# Some come back later, as regulars: three in ten of those who donated and two in
# ten of those who were deferred.
back <- first |> filter(runif(n()) < if_else(is.na(reason), 0.30, 0.20))
queue <- bind_rows(
  old_start,
  tibble(person = back$person, day = back$day + sample(90:260, nrow(back), TRUE))
)
regular <- list()
while (nrow(queue) > 0) {
  queue <- queue |> mutate(day = to_open_day(day)) |> filter(day <= span)
  regular[[length(regular) + 1]] <- queue
  queue <- queue |> mutate(day = day + sample(91:260, n(), TRUE))
}
regular <- outcome(mutate(bind_rows(regular), type = "regular"))

ids <- sample(100000:999999, new_n + old_n)
home <- sample(centres, new_n + old_n, TRUE, c(.27, .22, .19, .17, .15))
visits <- bind_rows(first, regular) |>
  mutate(
    date     = from + day - 1,
    donor_id = paste0("D", ids[person]),
    centre   = home[person],
    order    = runif(n())
  ) |>
  filter(date >= as.Date("2024-01-01"), date <= last) |>
  arrange(date, order) |>
  mutate(visit_id = 500000L + row_number(),
         outcome  = if_else(is.na(reason), "donated", "deferred")) |>
  select(visit_id, date, centre, donor_id, donor_type = type,
         haemoglobin_g_dl = haemoglobin, outcome, deferral_reason = reason)

dir.create("data", showWarnings = FALSE)
write_csv(visits, "data/visits.csv", na = "")

writeLines(c(
  "# Blood donation visits 2024",
  "",
  "Every visit to the five donation centres of the region from 1 January to",
  "31 December 2024. The centres open from Monday to Saturday, except on 1 January",
  "and 25 December.",
  "",
  "At each visit the person has a short interview and a haemoglobin test, and then",
  "either donates or is deferred, that is, asked to come back another time. Anyone",
  "under 12.5 g/dL is deferred.",
  "",
  "## data/visits.csv",
  "",
  "One row per visit.",
  "",
  "| column | description |",
  "|---|---|",
  "| visit_id | unique identifier of the visit |",
  "| date | day of the visit |",
  "| centre | donation centre |",
  "| donor_id | identifier of the person; the same person can come several times a year |",
  "| donor_type | first_time if the person had never come to donate before that visit, regular otherwise |",
  "| haemoglobin_g_dl | haemoglobin, in grams per decilitre |",
  "| outcome | donated or deferred |",
  "| deferral_reason | reason for the deferral; empty if the person donated |"
), "README.md")

# --- Answers ------------------------------------------------------------------
if ("--truth" %in% commandArgs(trailingOnly = TRUE)) {
  cat("RIGHT (deferred visits over visits); there is no careless answer\n")
  visits |>
    group_by(donor_type) |>
    summarise(visits = n(), deferred = sum(outcome == "deferred"),
              pct = 100 * deferred / visits) |>
    as.data.frame() |>
    print()
}

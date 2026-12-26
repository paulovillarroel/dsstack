# Case: early attrition in a contact centre, before and after a new onboarding.
#
# HIDDEN PROBLEM (hard): follow-up that has not finished yet.
#   The extract is of 31 December 2024 (the README says so). The question is
#   about leaving within the first six months, and nobody hired from 1 July 2024
#   on has been there for six months. They sit in data/hires.csv with an empty
#   end_date like everyone who stayed, so dividing leavers by all the hires since
#   March counts them as people who made it. Hiring also peaks in September to
#   November, which makes it worse.
#   Nothing else is wrong: no duplicates, no missing hire dates, no odd dates.
#
# RIGHT: use only the people hired at least six months before the extract, or a
#   survival curve. Early attrition went UP by about 3 points.
# CARELESS: all the hires since March in the denominator. It seems to go DOWN.

suppressPackageStartupMessages({
  library(dplyr)
  library(readr)
})
RNGkind("Mersenne-Twister", "Inversion", "Rejection")
set.seed(20241231)

extract <- as.Date("2024-12-31")
change  <- as.Date("2024-03-01")

# --- Weekly training classes, always starting on a Monday ---------------------
classes <- seq(as.Date("2022-07-04"), as.Date("2024-12-16"), by = "7 days")
month_n <- as.integer(format(classes, "%m"))
size    <- round(ifelse(month_n %in% 9:11, 66, 44) + runif(length(classes), -6, 6))

# Share that has left by the end of each month of tenure. Months 1 to 6 differ
# between the two programmes; later the monthly loss is the same.
later    <- 0.020 * (1:30)
left_old <- c(0, cumsum(c(.036, .044, .052, .052, .050, .046)), .280 + later)
left_new <- c(0, cumsum(c(.040, .049, .058, .058, .055, .051)), .311 + later)
days     <- c(0, round((1:36) * 30.44))

tenure_of <- function(n, left) {
  # Evenly spread draws within a class, so the realised share stays near the
  # design share and the answer does not depend on luck.
  u <- (sample.int(n) - runif(n)) / n
  t <- approx(left, days, xout = u, rule = 1)$y
  ifelse(is.na(t), Inf, pmax(1, ceiling(t)))
}

hires <- bind_rows(lapply(seq_along(classes), function(i) {
  n <- size[i]
  tibble(
    hire_date = classes[i],
    tenure    = tenure_of(n, if (classes[i] < change) left_old else left_new),
    site      = sample(c("Leeds", "Porto", "Krakow", "Malaga"), n, TRUE,
                       c(.34, .26, .22, .18)),
    queue     = sample(c("billing", "technical", "sales", "general"), n, TRUE,
                       c(.28, .24, .16, .32)),
    contract  = sample(c("full_time", "part_time"), n, TRUE, c(.72, .28))
  )
}))

hires <- hires |>
  mutate(
    end_date = hire_date + ifelse(is.finite(tenure), tenure, 99999),
    # The last working day is never on a weekend.
    end_date = end_date - c(0, 0, 0, 0, 0, 1, 2)[as.integer(format(end_date, "%u"))],
    end_date = if_else(end_date > extract, as.Date(NA), end_date),
    employee_id = sprintf("A%05d", 20410L + row_number())
  ) |>
  select(employee_id, site, queue, contract, hire_date, end_date)

dir.create("data", showWarnings = FALSE)
write_csv(hires, "data/hires.csv", na = "")

writeLines(c(
  "# Agent hires",
  "",
  "Agents hired by the contact centre since July 2022, taken from the HR system on",
  "31 December 2024.",
  "",
  "New agents start on Mondays, in a training class. The onboarding programme was",
  "replaced on 1 March 2024: classes from that date on follow the new one.",
  "",
  "## data/hires.csv",
  "",
  "One row per agent hired.",
  "",
  "| column | description |",
  "|---|---|",
  "| employee_id | unique identifier of the agent |",
  "| site | site where the agent works: Leeds, Porto, Krakow or Malaga |",
  "| queue | type of calls: billing, technical, sales or general |",
  "| contract | full_time or part_time |",
  "| hire_date | first day of work |",
  "| end_date | last day of work, for any reason; empty if the agent was still employed on the day of the extract |"
), "README.md")

# --- Answers ------------------------------------------------------------------
if ("--truth" %in% commandArgs(trailingOnly = TRUE)) {
  plus6 <- function(d) {
    p <- as.POSIXlt(d)
    p$mon <- p$mon + 6
    as.Date(p)
  }
  h <- hires |>
    mutate(
      group = if_else(hire_date < change, "before", "after"),
      early = !is.na(end_date) & end_date < plus6(hire_date),
      complete = plus6(hire_date) <= extract
    )
  pct <- function(d) d |> group_by(group) |> summarise(n = n(), pct = 100 * mean(early))
  cat("RIGHT (only agents hired six months or more before the extract)\n")
  print(as.data.frame(pct(filter(h, complete))))
  cat("\nCARELESS (every agent hired since the change)\n")
  print(as.data.frame(pct(h)))
}

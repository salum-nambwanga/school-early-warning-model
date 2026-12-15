# Creates SYNTHETIC student records. No real student or school data is used.
set.seed(2026)

make_cohort <- function(year, n) {
  ability    <- rnorm(n)                       # hidden, never used by the model
  prior      <- pmin(pmax(round(48 + 13 * ability + rnorm(n, 0, 7)), 0), 100)
  attendance <- pmin(pmax(round(84 + 5 * ability + rnorm(n, 0, 10)), 30), 100)
  ca         <- pmin(pmax(round(47 + 11 * ability + 0.20 * (attendance - 84) +
                                  rnorm(n, 0, 8)), 0), 100)
  assignments <- pmin(pmax(round(75 + 7 * ability + rnorm(n, 0, 15)), 0), 100)
  final      <- 46 + 11 * ability + 0.25 * (attendance - 84) +
                0.08 * (assignments - 75) + rnorm(n, 0, 8)
  data.frame(
    student_id = sprintf("S%d-%03d", year, seq_len(n)),
    year, prior_score = prior, attendance_pct = attendance,
    ca_score = ca, assignment_pct = assignments,
    struggled = as.integer(final < 40)         # end-of-term average below 40
  )
}

students <- rbind(make_cohort(2024, 400), make_cohort(2025, 400))
write.csv(students, "data/synthetic_students.csv", row.names = FALSE)

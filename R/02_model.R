# Train on the 2024 cohort, test on the 2025 cohort (as a school would use it).
students <- read.csv("data/synthetic_students.csv")

# Basic data checks
stopifnot(!anyNA(students), !anyDuplicated(students$student_id))
stopifnot(all(students$attendance_pct >= 0 & students$attendance_pct <= 100))

train <- subset(students, year == 2024)
test  <- subset(students, year == 2025)

baseline <- glm(struggled ~ prior_score, family = binomial, data = train)
full     <- glm(struggled ~ prior_score + attendance_pct + ca_score + assignment_pct,
                family = binomial, data = train)

# A school can only support a limited number of students: flag the riskiest 20%
evaluate <- function(model, name, share = 0.20) {
  risk    <- predict(model, newdata = test, type = "response")
  flagged <- rank(-risk, ties.method = "first") <= round(share * nrow(test))
  y       <- test$struggled
  hits    <- sum(flagged & y == 1)
  # AUC from the rank-sum statistic
  r   <- rank(risk)
  n1  <- sum(y == 1); n0 <- sum(y == 0)
  auc <- (sum(r[y == 1]) - n1 * (n1 + 1) / 2) / (n1 * n0)
  data.frame(model = name, flagged = sum(flagged), struggled = n1,
             correctly_flagged = hits,
             recall = round(hits / n1, 2),
             precision = round(hits / sum(flagged), 2),
             auc = round(auc, 3))
}

results <- rbind(evaluate(baseline, "Prior score only"),
                 evaluate(full, "All four indicators"))
print(results, row.names = FALSE)
write.csv(results, "output/results.csv", row.names = FALSE)

print(round(summary(full)$coefficients, 3))

png("output/calibration.png", width = 1400, height = 1100, res = 200)
risk  <- predict(full, newdata = test, type = "response")
group <- cut(rank(risk, ties.method = "first"), 5, labels = FALSE)
pred  <- tapply(risk, group, mean)
obs   <- tapply(test$struggled, group, mean)
plot(pred, obs, xlim = c(0, 1), ylim = c(0, 1), pch = 19,
     xlab = "Predicted risk", ylab = "Share who struggled",
     main = "Calibration on 2025 cohort (synthetic data)")
abline(0, 1, lty = 2)
invisible(dev.off())

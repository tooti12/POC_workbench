# Simple R Hello World Script
# This demonstrates R is working in Posit Workbench

# Print a greeting
print("Hello from R!")
print("========================================")

# Show R version
cat("R Version:", R.version.string, "\n")

# Simple calculation
result <- 2 + 2
cat("2 + 2 =", result, "\n")

# Create a simple vector
numbers <- c(1, 2, 3, 4, 5)
cat("Sum of 1-5:", sum(numbers), "\n")

# Create a simple data frame
df <- data.frame(
  name = c("Alice", "Bob", "Charlie"),
  age = c(25, 30, 35),
  score = c(85, 90, 95)
)

print("Sample Data Frame:")
print(df)

# Simple plot (if you run this interactively)
cat("\n========================================\n")
cat("✓ R environment is working!\n")
cat("Try running: plot(1:10, 1:10)\n")

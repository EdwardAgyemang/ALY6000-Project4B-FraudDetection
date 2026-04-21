# ============================================================
# PROJECT 4B — Credit Card Fraud Detection
# Author: Edward Agyemang
# Course: ALY 6000 | Northeastern University, Vancouver
# Date: October 2024
# Dataset: creditcard.csv (284,807 rows × 31 columns)
# ============================================================

# Reset environment — clears all previous variables
rm(list = ls())

# Set working directory
setwd("C:/Users/elitebook folio/Documents/EDWARD PROJECTS/ALY6000/Project 4/Project 4B")

# Load required packages
library(pacman)
p_load(tidyverse, janitor, ggplot2, scales, dplyr, corrplot)

# ============================================================
# SECTION 2 — Load & Inspect the Dataset
# ============================================================

# Load the dataset — adjust path to match your folder
creditcard <- read.csv("C:/Users/elitebook folio/Documents/EDWARD PROJECTS/ALY6000/Project 4/Project 4B/creditcard.csv")

# Check dimensions — should be 284,807 rows and 31 columns
dim(creditcard)

# Preview first 6 rows
head(creditcard)

# Column names
names(creditcard)

# Check for missing values — should be zero
sum(is.na(creditcard))

# Summary of key columns only
summary(creditcard[, c("Time", "Amount", "Class")])

# Check class distribution
table(creditcard$Class)

# ============================================================
# SECTION 3 — Data Cleaning & Wrangling
# ============================================================

# STEP 1: Label the Class column — 0 = Legitimate, 1 = Fraud
creditcard$Class <- ifelse(creditcard$Class == 1, "Fraud", "Legitimate")

# Convert Class to a factor (categorical variable)
creditcard$Class <- as.factor(creditcard$Class)

# STEP 2: Convert Time from seconds to hours
# The dataset covers 48 hours — dividing by 3600 gives us the hour of day
creditcard$Hour <- (creditcard$Time / 3600) %% 24

# STEP 3: Categorize transaction amounts into Small, Medium, Large
creditcard$AmountCategory <- cut(
  creditcard$Amount,
  breaks = c(-Inf, 50, 500, Inf),
  labels = c("Small (< $50)", "Medium ($50–$500)", "Large (> $500)")
)

# STEP 4: Sample the dataset to stay within 6,000 rows
# Keep ALL fraud cases (492) + sample 5,000 legitimate cases
set.seed(42)
fraud_cases <- creditcard %>% filter(Class == "Fraud")         # All 492 fraud
legit_cases <- creditcard %>% filter(Class == "Legitimate") %>%
  sample_n(5000)                                   # 5,000 legitimate
creditcard_sample <- bind_rows(fraud_cases, legit_cases)        # 5,492 total

# Confirm new dimensions
dim(creditcard_sample)

# Confirm class balance in sample
table(creditcard_sample$Class)

# Quick summary of sampled data
summary(creditcard_sample[, c("Amount", "Hour", "Class", "AmountCategory")])

# ============================================================
# SECTION 4 — VISUALIZATION 1: Class Imbalance
# ============================================================

# Count transactions by class in the FULL dataset (before sampling)
class_counts <- creditcard %>%
  group_by(Class) %>%
  summarise(Count = n()) %>%
  mutate(Percentage = round(Count / sum(Count) * 100, 2))

# Print the counts and percentages
print(class_counts)

# ============================================================
# VISUALIZATION 1 — FIXED v3: Separate labels per class
# ============================================================

class_counts <- creditcard %>%
  group_by(Class) %>%
  summarise(Count = n()) %>%
  mutate(Percentage = round(Count / sum(Count) * 100, 2))

viz1 <- ggplot(class_counts, aes(x = Class, y = Count, fill = Class)) +
  geom_bar(stat = "identity", width = 0.5) +
  
  # Fraud label — ABOVE the bar, in red
  geom_text(data = class_counts %>% filter(Class == "Fraud"),
            aes(label = paste0(Percentage, "%\n(", comma(Count), ")")),
            vjust = -0.4, size = 4.5, fontface = "bold", color = "#C0392B") +
  
  # Legitimate label — INSIDE the bar, in white
  geom_text(data = class_counts %>% filter(Class == "Legitimate"),
            aes(label = paste0(Percentage, "%\n(", comma(Count), ")")),
            vjust = 1.5, size = 5, fontface = "bold", color = "white") +
  
  scale_fill_manual(values = c("Fraud" = "#C0392B", "Legitimate" = "#2C3E50")) +
  scale_y_continuous(labels = comma,
                     expand = expansion(mult = c(0, 0.12))) +  # Extra room above fraud bar
  labs(
    title = "Credit Card Transaction Class Distribution",
    subtitle = "Fraud represents only 0.17% of all 284,807 transactions",
    x = "Transaction Class",
    y = "Number of Transactions",
    caption = "Source: Kaggle — Credit Card Fraud Detection Dataset"
  ) +
  theme_minimal(base_size = 13) +
  theme(
    legend.position = "none",
    plot.title = element_text(face = "bold"),
    panel.grid.major.x = element_blank()
  )

print(viz1)

ggsave("viz1_class_imbalance.png", plot = viz1, width = 8, height = 5,
       dpi = 300, bg = "white")
cat("Viz 1 saved!\n")

# ============================================================
# SECTION 5 — VISUALIZATION 2: Transaction Amount by Class
# ============================================================

# Summary stats for amount by class — using sampled data
amount_summary <- creditcard_sample %>%
  group_by(Class) %>%
  summarise(
    Mean_Amount   = round(mean(Amount), 2),
    Median_Amount = round(median(Amount), 2),
    Max_Amount    = round(max(Amount), 2),
    Min_Amount    = round(min(Amount), 2)
  )

print(amount_summary)

# Boxplot of transaction amounts by class
viz2 <- ggplot(creditcard_sample, aes(x = Class, y = Amount, fill = Class)) +
  geom_boxplot(outlier.alpha = 0.3, outlier.size = 1) +
  scale_fill_manual(values = c("Fraud" = "#C0392B", "Legitimate" = "#2C3E50")) +
  scale_y_continuous(labels = dollar_format()) +
  coord_cartesian(ylim = c(0, 1000)) +
  labs(
    title = "Transaction Amount Distribution by Class",
    subtitle = "Fraud transactions tend to be lower in value than expected",
    x = "Transaction Class",
    y = "Transaction Amount (USD)",
    caption = "Source: Kaggle — Credit Card Fraud Detection Dataset\nSampled: 492 Fraud + 5,000 Legitimate"
  ) +
  theme_minimal(base_size = 13) +
  theme(
    legend.position = "none",
    plot.title = element_text(face = "bold"),
    panel.grid.major.x = element_blank()
  )

print(viz2)

ggsave("viz2_amount_by_class.png", plot = viz2, width = 8, height = 5, 
       dpi = 300, bg = "white")
cat("Viz 2 saved!\n")

# ============================================================
# SECTION 6 — VISUALIZATION 3: Fraud Rate by Hour of Day
# ============================================================

# Count fraud and legitimate by hour — using sampled data
hourly <- creditcard_sample %>%
  group_by(Hour = round(Hour), Class) %>%
  summarise(Count = n(), .groups = "drop")

print(hourly, n = 30)

# Line chart showing fraud vs legitimate by hour
viz3 <- ggplot(hourly, aes(x = Hour, y = Count, color = Class, group = Class)) +
  geom_line(linewidth = 1.2) +
  geom_point(size = 2) +
  scale_color_manual(values = c("Fraud" = "#C0392B", "Legitimate" = "#2C3E50")) +
  scale_x_continuous(breaks = seq(0, 23, 2)) +
  labs(
    title = "Transaction Volume by Hour of Day",
    subtitle = "Comparing fraud vs legitimate transaction patterns across 24 hours",
    x = "Hour of Day (0 = Midnight, 12 = Noon)",
    y = "Number of Transactions",
    color = "Class",
    caption = "Source: Kaggle — Credit Card Fraud Detection Dataset"
  ) +
  theme_minimal(base_size = 13) +
  theme(
    plot.title = element_text(face = "bold"),
    legend.position = "top"
  )

print(viz3)

ggsave("viz3_fraud_by_hour.png", plot = viz3, width = 9, height = 5, 
       dpi = 300, bg = "white")
cat("Viz 3 saved!\n")

# ============================================================
# SECTION 7 — VISUALIZATION 4: Fraud Rate by Amount Category
# ============================================================

# Calculate fraud rate within each amount category
amount_cat <- creditcard_sample %>%
  group_by(AmountCategory, Class) %>%
  summarise(Count = n(), .groups = "drop") %>%
  group_by(AmountCategory) %>%
  mutate(
    Total = sum(Count),
    FraudRate = round(Count / Total * 100, 2)
  ) %>%
  filter(Class == "Fraud")

print(amount_cat)

# Stacked bar by amount category
viz4 <- ggplot(creditcard_sample %>% filter(!is.na(AmountCategory)),
               aes(x = AmountCategory, fill = Class)) +
  geom_bar(position = "fill") +
  scale_fill_manual(values = c("Fraud" = "#C0392B", "Legitimate" = "#2C3E50")) +
  scale_y_continuous(labels = percent_format()) +
  labs(
    title = "Transaction Class Composition by Amount Category",
    subtitle = "What percentage of small, medium, and large transactions are fraudulent?",
    x = "Transaction Amount Category",
    y = "Proportion of Transactions",
    fill = "Class",
    caption = "Source: Kaggle — Credit Card Fraud Detection Dataset"
  ) +
  theme_minimal(base_size = 13) +
  theme(
    plot.title = element_text(face = "bold"),
    legend.position = "top"
  )

print(viz4)

ggsave("viz4_fraud_by_amount_category.png", plot = viz4, width = 8, height = 5, 
       dpi = 300, bg = "white")
cat("Viz 4 saved!\n")

# ============================================================
# VISUALIZATION 5 — Fraud Exposure Heatmap: Hour × Amount Category
# ============================================================

# Build heatmap data — fraud cases only
viz5 <- ggplot(heatmap_data, aes(x = HourBin, y = AmountCategory, fill = TotalExposure)) +
  geom_tile(color = "white", linewidth = 0.8) +
  geom_text(aes(label = paste0(FraudCount, " cases\n$", round(TotalExposure, 0))),
            size = 3.2, fontface = "bold", color = "white") +
  scale_fill_gradient(low = "#F4A460", high = "#8B0000",
                      labels = dollar_format(), name = "Total $ Exposure") +
  labs(
    title = "Fraud Exposure Heatmap: When and How Much?",
    subtitle = "Number of fraud cases and total dollar exposure by time of day and transaction size",
    x = "Time of Day",
    y = "Transaction Amount Category",
    caption = "Source: Kaggle — Credit Card Fraud Detection Dataset"
  ) +
  theme_minimal(base_size = 13) +
  theme(
    plot.title = element_text(face = "bold", size = 14),
    axis.text.x = element_text(angle = 30, hjust = 1, size = 12),  # bigger x labels
    axis.text.y = element_text(size = 12, face = "bold"),           # << THIS IS THE FIX
    axis.title.y = element_text(size = 12, face = "bold"),
    axis.title.x = element_text(size = 12, face = "bold"),
    panel.grid = element_blank()
  )

print(viz5)

ggsave("viz5_fraud_exposure_heatmap.png", plot = viz5, width = 10, height = 5,
       dpi = 300, bg = "white")
cat("Viz 5 saved!\n")

# ============================================================
# VISUALIZATION 6 — Top V-Features: Fraud vs Legitimate Violin Plot
# ============================================================

# Select the 5 most discriminating features (proven in research)
top_features <- creditcard_sample %>%
  select(Class, V4, V11, V12, V14, V17) %>%
  pivot_longer(cols = -Class, names_to = "Feature", values_to = "Value")

viz6 <- ggplot(top_features, aes(x = Feature, y = Value, fill = Class)) +
  geom_violin(trim = TRUE, alpha = 0.8, position = position_dodge(0.8)) +
  geom_boxplot(width = 0.1, position = position_dodge(0.8),
               outlier.shape = NA, color = "white") +
  scale_fill_manual(values = c("Fraud" = "#C0392B", "Legitimate" = "#2C3E50")) +
  coord_cartesian(ylim = c(-10, 10)) +
  labs(
    title = "Key PCA Features: Fraud vs Legitimate Transaction Profiles",
    subtitle = "Features V4, V11, V12, V14, V17 show the strongest separation between classes",
    x = "PCA Feature",
    y = "Feature Value",
    fill = "Class",
    caption = "Source: Kaggle — Credit Card Fraud Detection Dataset"
  ) +
  theme_minimal(base_size = 13) +
  theme(
    plot.title = element_text(face = "bold"),
    legend.position = "top"
  )

print(viz6)

ggsave("viz6_vfeature_violin.png", plot = viz6, width = 10, height = 5,
       dpi = 300, bg = "white")
cat("Viz 6 saved!\n")

# ============================================================
# VISUALIZATION 7 — Cumulative Fraud Dollar Loss Over Time
# ============================================================

# Use FULL dataset for this — need all 492 fraud cases for real $$ figures
fraud_only <- creditcard %>%
  filter(Class == "Fraud") %>%
  arrange(Time) %>%
  mutate(
    Hour_Elapsed = Time / 3600,
    Cumulative_Loss = cumsum(Amount)
  )

# Print total fraud dollar exposure
cat("Total fraud dollar exposure across 48 hours: $",
    round(sum(fraud_only$Amount), 2), "\n")
cat("Number of fraud transactions:", nrow(fraud_only), "\n")
cat("Average fraud transaction: $", round(mean(fraud_only$Amount), 2), "\n")

viz7 <- ggplot(fraud_only, aes(x = Hour_Elapsed, y = Cumulative_Loss)) +
  geom_area(fill = "#C0392B", alpha = 0.25) +
  geom_line(color = "#8B0000", linewidth = 1.2) +
  scale_y_continuous(labels = dollar_format()) +
  scale_x_continuous(breaks = seq(0, 48, 6),
                     labels = paste0(seq(0, 48, 6), "h")) +
  annotate("text",
           x = max(fraud_only$Hour_Elapsed) * 0.6,
           y = max(fraud_only$Cumulative_Loss) * 0.85,
           label = paste0("Total Exposure:\n$",
                          round(sum(fraud_only$Amount), 2)),
           fontface = "bold", size = 4.5, color = "#8B0000") +
  labs(
    title = "Cumulative Fraud Dollar Loss Over 48-Hour Period",
    subtitle = "Every spike represents a burst of fraudulent activity — losses accumulate continuously",
    x = "Hours Elapsed",
    y = "Cumulative Dollar Loss (USD)",
    caption = "Source: Kaggle — Credit Card Fraud Detection Dataset | Full 492 fraud transactions used"
  ) +
  theme_minimal(base_size = 13) +
  theme(
    plot.title = element_text(face = "bold"),
    panel.grid.minor = element_blank()
  )

print(viz7)

ggsave("viz7_cumulative_fraud_loss.png", plot = viz7, width = 10, height = 5,
       dpi = 300, bg = "white")
cat("Viz 7 saved!\n")

# ============================================================
# VISUALIZATION 8 — Fraud Fingerprint Scatter: V14 vs V17
# ============================================================

# Use sampled data — plot V14 vs V17 colored by class
# Plot legitimate first so fraud dots appear on top
plot_data <- creditcard_sample %>%
  arrange(desc(Class))  # Puts Legitimate first, Fraud on top

viz8 <- ggplot(plot_data, aes(x = V14, y = V17, color = Class, alpha = Class)) +
  geom_point(size = 1.2) +
  scale_color_manual(values = c("Fraud" = "#C0392B", "Legitimate" = "#BDC3C7")) +
  scale_alpha_manual(values = c("Fraud" = 1.0, "Legitimate" = 0.3)) +
  coord_cartesian(xlim = c(-20, 10), ylim = c(-20, 10)) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "gray50", linewidth = 0.5) +
  geom_vline(xintercept = 0, linetype = "dashed", color = "gray50", linewidth = 0.5) +
  labs(
    title = "Fraud Transaction Fingerprint: Feature V14 vs V17",
    subtitle = "Fraudulent transactions (red) cluster away from legitimate ones — revealing a detectable pattern",
    x = "PCA Feature V14",
    y = "PCA Feature V17",
    color = "Class",
    caption = "Source: Kaggle — Credit Card Fraud Detection Dataset"
  ) +
  theme_minimal(base_size = 13) +
  theme(
    plot.title = element_text(face = "bold"),
    legend.position = "top",
    panel.grid.minor = element_blank()
  ) +
  guides(alpha = "none")

print(viz8)

ggsave("viz8_fraud_fingerprint_scatter.png", plot = viz8, width = 9, height = 7,
       dpi = 300, bg = "white")
cat("Viz 8 saved!\n")
library(ggplot2)
library(tidyverse)
library(dplyr)


data <- read.csv("data/zipcheckup-water-quality.csv")

data <- data %>%
  filter(water_data_available != "false")

## Chemical Related

chems <- data %>% 
  select(water_source, pwsid, total_violations, lead_level_mg_l,
         radon_zone, contaminant_count, health_contaminant_names, city) %>%
  distinct(pwsid, .keep_all = TRUE)

lead <- chems %>% 
  filter(!is.na(lead_level_mg_l), lead_level_mg_l != 0) %>%
  ggplot(aes(log(lead_level_mg_l), total_violations)) +
  geom_point(alpha = 0.5) +
  labs(x="Log Lead level (mg/l)", y="Total violations", title="Lead level v. Total Violations")

contam <- chems %>%
  ggplot(aes(factor(contaminant_count),total_violations)) +
  geom_boxplot() +
  geom_text(aes(label = ifelse(total_violations>1000, as.character(city),'')),
            hjust = 0,vjust = 0) +
  labs(x="Contaminants in Water", y="Total Violations", title="Contaminant Count v. Total Violations")




ggsave("vis/lead.png", plot = lead, width = 6, height = 4, dpi = 300)
ggsave("vis/contam.png", plot = contam, width = 6, height = 4, dpi = 300)




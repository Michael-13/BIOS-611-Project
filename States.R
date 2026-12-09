library(ggplot2)
library(tidyverse)
library(dplyr)


data <- read.csv("data/zipcheckup-water-quality.csv")

data <- data %>%
  filter(water_data_available != "false")


## Worst States

vios_by_state <- data %>% select(state, total_violations) %>%
  group_by(state) %>%
  summarise(
    n = sum(total_violations)
  ) %>% ungroup()


zips <- data %>% select(state, zip) %>%
  group_by(state) %>%
  summarise(
    count = n()
  )

vbs_zpro <- vios_by_state %>%
  left_join(
    zips,
    by = "state"
  ) %>%
  mutate(
    prop = n/count
  )


p <- vbs_zpro %>% ggplot(aes(x=reorder(state, -prop),y=prop)) +
  geom_col() +
  theme(axis.text.x = element_text(angle = 90)) +
  labs(x="State",y="Total Violations per Zipcode",title = "Health Violations per State")


### State Group
northeast <- c(
  "MA", "RI", "NH", "ME", "VT", "CT",
  "NY", "NJ", "PA", "MI", "OH", "IN",
  "IL", "WI"
)

southeast <- c(
  "DE", "DC", "MD", "VA", "WV",
  "NC", "SC", "GA", "FL", "LA",
  "AL", "TN", "MS", "KY", "MO", 
  "AR"
)

northwest <- c(
  "WA", "IA", "MN", "OR", "AK",
  "SD", "ND", "MT", "NE", "ID"
)

southwest <- c(
  "OK", "TX", "CO", "WY", "UT", 
  "AZ", "NM", "NV", "CA", "HI",
  "KS"
)


labeled <- data %>%
  mutate(
    state_group = case_when(
      state %in% northeast ~ "NE",
      state %in% northwest ~ "NW",
      state %in% southwest ~ "SW",
      state %in% southeast ~ "SE"
    )
  )


vios_by_state <- labeled %>% select(state_group, total_violations) %>%
  group_by(state_group) %>%
  summarise(
    n = sum(total_violations)
  ) %>% ungroup()


zips <- labeled %>% select(state_group, zip) %>%
  group_by(state_group) %>%
  summarise(
    count = n()
  )

vbs_zpro <- vios_by_state %>%
  left_join(
    zips,
    by = "state_group"
  ) %>%
  mutate(
    prop = n/count
  )



sg <- vbs_zpro %>%
  filter(!is.na(state_group)) %>%
  ggplot(aes(x=reorder(state_group, -prop),y=prop,fill=state_group)) +
  geom_col() +
  theme(axis.text.x = element_text(angle = 90)) +
  guides(fill = "none") + 
  scale_fill_manual(values = c(
    "SW" = "blue",
    "SE" = "blue",
    "NE" = "blue",
    "NW" = "blue"
  )) +
  labs(x="Region",y="Total Violations per Zipcode",title = "Health Violations by State Group")


## Contaminants by regions

helper <- function(v) {
  tmp <- data %>% select(health_contaminant_names, state) %>%
    filter(state %in% v)
  
  tmp2 <- tmp %>%
    separate_rows(
      health_contaminant_names,
      sep = ";"
    ) %>%
    mutate(
      health_contaminant_names = str_trim(health_contaminant_names)
    ) %>%
    filter(!grepl("Stage",health_contaminant_names) &
             !grepl("Consumer",health_contaminant_names))
  
  
  contaminants <- tmp2 %>% select(health_contaminant_names) %>%
    filter(health_contaminant_names != "") %>%
    group_by(health_contaminant_names) %>%
    summarise(
      count = n()
    ) %>%
    arrange(desc(count))
  
  return(contaminants)
}

ne_con <- helper(northeast)
nw_con <- helper(northwest)
se_con <- helper(southeast)
sw_con <- helper(southwest)

ne_con <- ne_con %>% 
  mutate(rank = min_rank(desc(count)))

nw_con <- nw_con %>% 
  mutate(rank = min_rank(desc(count)))

se_con <- se_con %>% 
  mutate(rank = min_rank(desc(count)))

sw_con <- sw_con %>% 
  mutate(rank = min_rank(desc(count)))

combined <- bind_rows(SW = sw_con, SE = se_con,
                      NE = ne_con, NW = nw_con, .id = "group") %>%
  select(health_contaminant_names, rank, group) %>%
  filter(rank <= 5) %>%
  mutate(
    health_contaminant_names = factor(health_contaminant_names)
  )

c <- combined %>% 
  ggplot(aes(group,rank)) +
  geom_tile(aes(fill=health_contaminant_names), width = 0.8) +
  geom_text(aes(label=health_contaminant_names), size =1.8) +
  guides(fill = "none") +
  scale_y_reverse(breaks = c(1,2,3,4,5))+
  scale_x_discrete(limits = c("SW","SE","NE","NW")) +
  labs(x="Region", y="Contaminant Rank", title="Contaminant Ranking by Region")


## Save plots
ggsave("vis/states.png", plot = p, width = 6, height = 4, dpi = 300)
ggsave("vis/state_group.png", plot = sg, width = 6, height = 4, dpi = 300)
ggsave("vis/contam_region.png", plot = c, width = 6, height = 4, dpi = 300)



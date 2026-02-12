#This script is Step 3 in the analysis: Visualization

######## Workflow ################
#Step 1 prepared the data:
# Download the data using the following files:
# download_submit_daily_precip.sh OR download_submit_daily_temp.sh
# They will call download_slurm_daily_precip.sh or download_slurm_daily_maxtemp.sh
# Which in turn calls extract_daily_maxtemp_loc.py
# The contents of which are from here: https://cds.climate.copernicus.eu/datasets/seasonal-original-single-levels?tab=download
# Once it is downloaded, preprocess by taking monthly maxes
# Using these scripts: processtempMonthly.sh processprecipMonthly.sh
# To make the obs datasets match, use extractareaCHIRPS.sh extractareaERA5.sh extractareaMERRA2.sh
# Finally, split the data into chunks using distgrid in cdo
# distgridpieces.sh

#Step 2 analyzed the data:
# We do the UNSEEN analysis for each gridbox for each of the distgrid chunks in parallel
# Use this script to send the job in parallel: submit_sittingducksR.sh
# Which calls the R script distgridanalysisR450v2.R
# Then it will save the results in two rds files
# And in this script we can open and plot the rds results

#Step 3 visualizes the data:
# The script seasbygridbox_distgrid.R opens the rds results and plots them
# This contains main figure plots, PAGASA analysis, and other diagnostic plots at the bottom

######## Open Packages ################
#Load packages
require(maps)
require(purrr)
require(lubridate)
require(data.table)
require(dplyr)
require(tidyr)
require(ggplot2)
require(extRemes)
require(ggpubr)
require(raster)
require(UNSEEN)
require(viridis)
require(ncdf4)


######## Main Figure plots #####################
#The first set were files of the sitting duck analysis sittingduckstrue
files_duck<-list.files("/cluster/tufts/coughlanlab/ecough02/SEAS5/classfiles/",
                       pattern = "SouthAsia_sittingduckstrue_tempMERRA2.*\\.rds$", full.names = TRUE)
files_duck<-list.files("/cluster/tufts/coughlanlab/ecough02/SEAS5/classfiles/",
                       pattern = "SouthAsia_sittingduckstrue_tempera5.*\\.rds$", full.names = TRUE)
files_duck<-list.files("/cluster/tufts/coughlanlab/ecough02/SEAS5/classfiles/",
                       pattern = "SEAsia_sittingduckstrue_precip.*\\.rds$", full.names = TRUE)
files_duck<-list.files("/cluster/tufts/coughlanlab/ecough02/SEAS5/classfiles/",
                       pattern = "SAF_big_sittingduckstrue_precip.*\\.rds$", full.names = TRUE)
files_duck
#files_duck<-"/cluster/tufts/coughlanlab/ecough02/SEAS5/classfiles/SouthAsia_sittingduckstrue_temp00010.rds"

#The second set are the GEV fits
files_gev<- list.files("/cluster/tufts/coughlanlab/ecough02/SEAS5/classfiles/", 
                       pattern = "SouthAsia_geveverywhere_tempMERRA2.*\\.rds$", full.names = TRUE)
files_gev<- list.files("/cluster/tufts/coughlanlab/ecough02/SEAS5/classfiles/", 
                       pattern = "SouthAsia_geveverywhere_tempera5.*\\.rds$", full.names = TRUE)
files_gev<- list.files("/cluster/tufts/coughlanlab/ecough02/SEAS5/classfiles/", 
                       pattern = "SEAsia_geveverywhere_precipCHIRPS.*\\.rds$", full.names = TRUE)
files_gev<- list.files("/cluster/tufts/coughlanlab/ecough02/SEAS5/classfiles/", 
                       pattern = "SAF_big_geveverywhere_precipCHIRPS.*\\.rds$", full.names = TRUE)
files_gev
#files_gev<-"/cluster/tufts/coughlanlab/ecough02/SEAS5/classfiles/SouthAsia_geveverywhere_tempMERRA200010.rds"

#Let's open them all
SouthAsiaduck_open <- purrr::map_dfr(files_duck, readRDS)
head(SouthAsiaduck_open)
SouthAsiaduck_open$fcst
sittingducksplot<-SouthAsiaduck_open
head(sittingducksplot)
SouthAsiagev_open <- purrr::map_dfr(files_gev, readRDS)
head(SouthAsiagev_open)
which(SouthAsiagev_open$loc=="60 27")

#Post-process the gev fits to make them numeric
gev_everywhere_numeric<-SouthAsiagev_open %>%
  mutate(RP_Old100_now=
           as.numeric(gsub("-year level", "", RP_Old100_now)))%>%
  mutate(RP_Record_now=
           as.numeric(gsub("-year level", "", RP_Record_now)))%>%
  mutate(RP_Recordever_now=
           as.numeric(gsub("-year level", "", RP_Recordever_now)))


#Separate the location for ease of mapping
gev_everywhere_numeric <- gev_everywhere_numeric %>%
  separate(loc, c("x", "y")," ")
gev_everywhere_numeric$x<-as.numeric(gev_everywhere_numeric$x)
gev_everywhere_numeric$y<-as.numeric(gev_everywhere_numeric$y)
head(gev_everywhere_numeric)
plot(rasterFromXYZ(gev_everywhere_numeric %>%
                     dplyr::filter(month==6) %>%
                     dplyr::select(x,y,RP_Old100_now)))


#Let's plot the change in return periods
#FIGURE PLOT
#First let's make a column with the month name to make the plot look nice
gev_everywhere_numeric$monthname <- factor(
  gev_everywhere_numeric$month,
  levels = 1:12,
  labels = month.name
)

head(gev_everywhere_numeric)

#Figure plot for South Asia paper on heat return periods
#This was the original Figure 4 for the original submission:
ggplot() +
  geom_tile(data = gev_everywhere_numeric %>%
              dplyr::filter(month %in% c(3:8)) %>%
              dplyr::select(x,y,monthname,RP_Old100_now), 
            aes(x = x, y = y, fill = RP_Old100_now)) +  # Raster data
  borders("world",colour="black")+
  coord_fixed(ylim=c(min(gev_everywhere_numeric$y),max(gev_everywhere_numeric$y)),
              xlim=c(min(gev_everywhere_numeric$x),max(gev_everywhere_numeric$x)))+
  scale_fill_gradient2(
    low = "red",      # values < 100
    mid = "white",    # 100 exactly
    high = "green",   # values > 100
    midpoint = 100,
    limits = c(0, 200),
    name = "Years",
  ) +  
  facet_wrap(~ monthname, ncol = 3) + 
  theme_void() #+
  #ggtitle("Current return period of what was the 1-in-100-year event")


#Based on reviewer comments, we were asked to make this into a discrete
#color scale, and we also calculated whether the new return period
#was significantly different from 1981, so I want to make that adjusted plot
names(gev_everywhere_numeric)

#First, we bin the data:
gev_plot <- gev_everywhere_numeric %>%
  #filter(month %in% 3:8) %>%
  mutate(
    RP_bin = cut(
      RP_Old100_now,
      breaks = c(0, 25, 50, 75, 125, 150, 175, Inf),
      labels = c(
        "<25",
        "25–50",
        "50–75",
        "75–125",
        "125–150",
        "150–175",
        ">175"
      ),
      right = FALSE
    )
  )

#Let's make a color scale that should work for colorblind people
cb_red_green_7 <- c(
  "<25"      = "#8E0152",  # dark red-purple
  "25–50"    = "#C51B7D",  # red-magenta
  "50–75"    = "#DE77AE",  # light red
  "75–125"   = "#F7F7F7",  # neutral
  "125–150"  = "#B8E186",  # light green
  "150–175"  = "#7FBC41",  # green
  ">175"     = "#1B7837",   # dark teal-green
  "Not significant" = "grey80"
  )


#Let's also show where the results are not significant changes
gev_plot <- gev_plot %>%
  mutate(
    RP_bin_plot = case_when(
      RP100_sig == 0 ~ "Not significant",
      TRUE ~ as.character(RP_bin)
    ),
    RP_bin_plot = factor(RP_bin_plot, levels = names(cb_red_green_7))
  )  

#Now we plot this for the figure using the bins
ggplot() +
  geom_tile(
    data = gev_plot,
    aes(x = x, y = y, fill = RP_bin_plot)
  ) +
  borders("world", colour = "black", linewidth = 0.3) +
  coord_fixed(
    ylim = range(gev_everywhere_numeric$y),
    xlim = range(gev_everywhere_numeric$x)
  ) +
  scale_fill_manual(
    values = cb_red_green_7,
    drop = FALSE,
    name = "Return period (years)"
  ) +
  facet_wrap(~ monthname, ncol = 4) +
  theme_void() +
  #Here I also want to force the legend to be only one row so easier to read
  theme(
    legend.position = "bottom",
    legend.key.width = unit(1.2, "cm")
  )+
  guides(
    fill = guide_legend(nrow = 1, byrow = TRUE)
  ) +
  theme(
    legend.position = "bottom"
  )



#Let's plot the percent of the unseen ensemble greater than the max observed
#but first need to mask gridpoints that have some months not passing fidelity tests
head(gev_everywhere_numeric)
which(is.na(gev_everywhere_numeric$RV_100_2020))

#Figure plot!
#Adding a plot of the historical max itself for reviewer comment
head(sittingducksplot)
a<-ggplot() +
  geom_tile(data = sittingducksplot, aes(x = x, y = y, fill = obs)) +  # Raster data
  borders("world",colour="white")+
  coord_fixed(ylim=c(min(sittingducksplot$y),max(sittingducksplot$y)), 
              xlim=c(min(sittingducksplot$x),max(sittingducksplot$x)))+
  scale_fill_viridis_c(option = "magma",name="mm",direction= -1)+#, limits=c(0,0.025))+
  theme_void()+
  ggtitle("Observational record")

#How does the UNSEEN ensemble compare to the historical max?
b<-ggplot() +
  geom_tile(data = sittingducksplot, aes(x = x, y = y, fill = count_exceeding)) +  # Raster data
  borders("world",colour="white")+
  coord_fixed(ylim=c(min(sittingducksplot$y),max(sittingducksplot$y)), 
              xlim=c(min(sittingducksplot$x),max(sittingducksplot$x)))+
  scale_fill_viridis_c(option = "magma",name="%",direction= -1, limits=c(0,0.025))+
  theme_void()+
  ggtitle("Ensemble members > max observed")

#Let's make a map of the highest simulation as a percent of highest observed
c<-ggplot() +
  geom_tile(data = sittingducksplot, aes(x = x, y = y, fill = fcst.final/obs*100)) +  # Raster data
  borders("world",colour="white")+
  coord_fixed(ylim=c(min(sittingducksplot$y),max(sittingducksplot$y)), 
              xlim=c(min(sittingducksplot$x),max(sittingducksplot$x)))+
  scale_fill_viridis_b(
    option = "magma",
    name = "% of obs record",
    direction= -1,
    breaks = seq(0, 600, 100),
    limits = c(0, 600))+
  theme_void()+
  ggtitle("Highest precipitation simulated")
#SAF labels
ggarrange(a,b,c,labels="auto",nrow=1)
#SEAsia labels
#ggarrange(a,b,c,labels=c("d","e","f"),nrow=1)

#UNSEENRainfall_Fig5rev_SEAsiadef.pdf


#Figure plot!
#Probability plot of having a record-breaking event in any given year
#Make this binned:
gev_binned <- gev_everywhere_numeric %>%
#SEAsia months:
    dplyr::filter(month %in% (c(7:12))) %>%
#SAF months:
#    dplyr::filter(month %in% (c(11,12,1,2,3,4))) %>%
  mutate(
    # Convert to % 
    prob_percent = 100 * (1 / RP_Recordever_now),
    # Bin: 0-1, 1-2, ..., 9-10, >10
    prob_bin = cut(
      prob_percent,
      breaks = c(seq(0, 10, by = 1), Inf),
      labels = c(paste0(0:9, "-", 1:10, "%"), ">10%")
    )
  )

#ONLY for SAF
#Because rainy season spans two years
#Need to put the months in order before plotting
gev_binned <- gev_binned %>%
  dplyr::filter(month %in% c(11,12,1,2,3,4)) %>%
  mutate(
    monthname = factor(monthname, 
                       levels = c("November","December","January","February","March","April"))
  )

ggplot() +
  geom_tile(data = gev_binned,
            aes(x = x, y = y, fill = prob_bin)) +  # Use factor
  borders("world", colour = "white") +
  coord_fixed(
    ylim = c(min(gev_binned$y), max(gev_binned$y)),
    xlim = c(min(gev_binned$x), max(gev_binned$x))
  ) +
  scale_fill_viridis_d(option = "mako", direction = -1, name = "") +
  facet_wrap(~ monthname, ncol = 3) +
  theme_void()


# #SEAsia old version not binned
# ggplot() +
#   geom_tile(data = gev_everywhere_numeric %>%
#               dplyr::filter(month %in% (c(7:12))),
#             aes(x = x, y = y, fill = 1/RP_Recordever_now)) +  # Raster data
#   borders("world",colour="white")+
#   coord_fixed(ylim=c(min(gev_everywhere_numeric$y),max(gev_everywhere_numeric$y)),
#               xlim=c(min(gev_everywhere_numeric$x),max(gev_everywhere_numeric$x)))+
#   scale_fill_viridis_c(option = "mako",name="",direction=-1)+
#   facet_wrap(~ monthname, ncol = 3) +
#   theme_void()

#SouthAsia
ggplot() +
  geom_tile(data = gev_everywhere_numeric %>%
              dplyr::filter(month %in% (c(3:8))),
            aes(x = x, y = y, fill = 1/RP_Recordever_now)) +  # Raster data
  borders("world",colour="white")+
  coord_fixed(ylim=c(min(gev_everywhere_numeric$y),max(gev_everywhere_numeric$y)),
              xlim=c(min(gev_everywhere_numeric$x),max(gev_everywhere_numeric$x)))+
  scale_fill_viridis_c(option = "mako",name="",direction=-1)+
  facet_wrap(~ monthname, ncol = 3) +
  theme_void()

#  ggtitle("Current return period of worst event on record")
b<-ggplot() +
  geom_tile(data = gev_everywhere_numeric %>%
              dplyr::filter(month==1),
            aes(x = x, y = y, fill = 1/RP_Recordever_now)) +  # Raster data
  borders("world",colour="white")+
  coord_fixed(ylim=c(min(gev_everywhere_numeric$y),max(gev_everywhere_numeric$y)),
              xlim=c(min(gev_everywhere_numeric$x),max(gev_everywhere_numeric$x)))+
  scale_fill_viridis_c(option = "magma",name="")+
  theme_void()+
  ggtitle("Jan")
ggarrange(a,b,labels="auto",common.legend = T)

######## Sitting ducks categorical plots #####
dim(gev_everywhere_numeric)
gev_everywhere_numeric$duck<-NA
gev_everywhere_numeric$duck[which(
  gev_everywhere_numeric$RP_Old100_now<95 & 
    gev_everywhere_numeric$RP_Recordever_now<95)]<-"Sitting Duck"
gev_everywhere_numeric$duck[which(
  gev_everywhere_numeric$RP_Old100_now>105 & 
    gev_everywhere_numeric$RP_Recordever_now<95)]<-"Fading Memory"
gev_everywhere_numeric$duck[which(
  gev_everywhere_numeric$RP_Old100_now<95 & 
    gev_everywhere_numeric$RP_Recordever_now>105)]<-"Living Memory"
gev_everywhere_numeric$duck[which(
  gev_everywhere_numeric$RP_Old100_now>105 & 
    gev_everywhere_numeric$RP_Recordever_now>105)]<-"Recent Rarity"
gev_everywhere_numeric$duck[which(
  95<=gev_everywhere_numeric$RP_Old100_now &
    gev_everywhere_numeric$RP_Old100_now<=105 |
    95<=gev_everywhere_numeric$RP_Recordever_now &
    gev_everywhere_numeric$RP_Recordever_now<=105)]<-"Middle Road"
#View(gev_everywhere_numeric)


#Can you make a plot of how many months for each pixel would have been sitting ducks
#using the abs value event
#View(gev_everywhere_numeric)
totalducks<-gev_everywhere_numeric%>%
  group_by(x,y)%>%
  summarise(ducksum=sum(duck=="Sitting Duck",na.rm=T))

#To plot SAF and SEAsia in the same figure, need to run one, save, then run other one
#totalducks_SAF<-totalducks

a<-ggplot() +
  geom_tile(data = totalducks_SAF,
            aes(x = x, y = y, fill = ducksum)) +  # Raster data
  borders("world",colour="black")+
  coord_fixed(ylim=c(min(totalducks_SAF$y),max(totalducks_SAF$y)),
              xlim=c(min(totalducks_SAF$x),max(totalducks_SAF$x)))+
  scale_fill_gradient(low = "white", high = "red", name = "",limits=c(0,6))+
  theme_void()+
  labs(fill="")#+

b<-ggplot() +
  geom_tile(data = totalducks,
            aes(x = x, y = y, fill = ducksum)) +  # Raster data
  borders("world",colour="black")+
  coord_fixed(ylim=c(min(gev_everywhere_numeric$y),max(gev_everywhere_numeric$y)),
              xlim=c(min(gev_everywhere_numeric$x),max(gev_everywhere_numeric$x)))+
  scale_fill_gradient(low = "white", high = "red", name = "",limits=c(0,6))+
  theme_void()+
  labs(fill="")#+
b  
#ggtitle("Number of months with sitting duck: increased frequency and abs value frequency high")
ggarrange(a,b,labels="auto",common.legend = T)


#For South Asia, plot each month separately for sitting ducks
ggplot() +
  geom_tile(data = gev_everywhere_numeric %>%
              dplyr::filter(month %in% (c(3:8))),
            aes(x = x, y = y, fill = duck=="Sitting Duck")) +  # Raster data
  borders("world",colour="black")+
  coord_fixed(ylim=c(min(gev_everywhere_numeric$y),max(gev_everywhere_numeric$y)),
              xlim=c(min(gev_everywhere_numeric$x),max(gev_everywhere_numeric$x)))+
  facet_wrap(~ monthname, ncol = 3) +
  scale_fill_manual(
    values = c("TRUE" = "red", "FALSE" = "white"),
    labels = c("TRUE" = "Sitting Duck", "FALSE" = ""),  # label only TRUE
    name = ""
  ) +
  theme_void()

a


######## Plots of trends in UNSEEN ################
#This is for a reviewer request
files_trend<-list.files("/cluster/tufts/coughlanlab/ecough02/SEAS5/classfiles/",
                       pattern = "SouthAsia_trend_results_temp.*\\.rds$", full.names = TRUE)
SouthAsiatrend_open <- purrr::map_dfr(files_trend, readRDS)
head(SouthAsiatrend_open)

#Separate the location for ease of mapping
SouthAsiatrend_open <- SouthAsiatrend_open %>%
  separate(loc, c("x", "y")," ")
SouthAsiatrend_open$x<-as.numeric(SouthAsiatrend_open$x)
SouthAsiatrend_open$y<-as.numeric(SouthAsiatrend_open$y)
head(SouthAsiatrend_open)

#let's mask the places without a significant trend
SouthAsiatrend_open$mask<-SouthAsiatrend_open$trend_p<0.05
SouthAsiatrend_open$trend_mask<-SouthAsiatrend_open$trend *
  SouthAsiatrend_open$mask
plot(rasterFromXYZ(SouthAsiatrend_open %>%
                     dplyr::filter(month==6) %>%
                     dplyr::select(x,y,trend_mask)))

#Plot this with ggplot for each month
SouthAsiatrend_open %>%
  mutate(month = factor(month, levels = 1:12,
                        labels = month.abb)) %>%
  ggplot(aes(x = x, y = y, fill = trend_mask)) +
  geom_raster() +
  coord_equal() +
  facet_wrap(~ month, ncol = 4) +
  scale_fill_gradient2(
    low = "blue",
    mid = "white",
    high = "red",
    midpoint = 0,
    name = "Trend"
  ) +
  theme_minimal() +
  theme(
    panel.grid = element_blank(),
    axis.text = element_blank(),
    axis.title = element_blank()
  )


######## Other Diagnostic plots ######
ggplot() +
  geom_tile(data = gev_everywhere_numeric %>%
              dplyr::filter(month==10) %>%
              dplyr::select(x,y,RP_Recordever_now), 
            aes(x = x, y = y, fill = RP_Recordever_now)) +  # Raster data
  borders("world",colour="white")+
  coord_fixed(ylim=c(min(gev_everywhere_numeric$y),max(gev_everywhere_numeric$y)),
              xlim=c(min(gev_everywhere_numeric$x),max(gev_everywhere_numeric$x)))+
  scale_fill_viridis_c(option = "magma",name="Years")+
  theme_void()+
  ggtitle("Current return period of what was the record event")


ggplot() +
  geom_tile(data = sittingducksplot, aes(x = x, y = y, fill = diff)) +  # Raster data
  borders("world",colour="white")+
  coord_fixed(ylim=c(min(sittingducksplot$y),max(sittingducksplot$y)), 
              xlim=c(min(sittingducksplot$x),max(sittingducksplot$x)))+
  scale_fill_viridis_c(name="mm") +
  theme_void()+
  ggtitle("Difference Max UNSEEN and Max Observed")

head(sittingducksplot)

names(sittingducksplot)
ggplot() +
  geom_tile(data = sittingducksplot, aes(x = x, y = y, fill = obs)) +  # Raster data
  borders("world",colour="white")+
  coord_fixed(ylim=c(min(sittingducksplot$y),max(sittingducksplot$y)), 
              xlim=c(min(sittingducksplot$x),max(sittingducksplot$x)))+
  scale_fill_viridis_c(option = "magma",name="mm")+
  theme_void()+
  ggtitle("Highest precip on record in one day")

ggplot() +
  geom_tile(data = sittingducksplot, aes(x = x, y = y, fill = fcst.final)) +  # Raster data
  borders("world",colour="white")+
  coord_fixed(ylim=c(min(sittingducksplot$y),max(sittingducksplot$y)), 
              xlim=c(min(sittingducksplot$x),max(sittingducksplot$x)))+
  scale_fill_viridis_c(option = "magma",name="mm")+
  theme_void()+
  ggtitle("Highest precip simulated in one day")


#Let's make a map of the highest simulation as a percent of highest observed
ggplot() +
  geom_tile(data = sittingducksplot, aes(x = x, y = y, fill = fcst.final/obs*100)) +  # Raster data
  borders("world",colour="white")+
  coord_fixed(ylim=c(min(sittingducksplot$y),max(sittingducksplot$y)), 
              xlim=c(min(sittingducksplot$x),max(sittingducksplot$x)))+
  scale_fill_viridis_c(option = "magma",name="Percent",limits=c(0,600))+
  theme_void()+
  ggtitle("Highest precipitation simulated in one day compared to highest observed")



a<-ggplot() +
  geom_tile(data = gev_everywhere_numeric %>%
              dplyr::filter(month==12),
            aes(x = x, y = y, fill = RP_Old100_now<100)) +  # Raster data
  borders("world",colour="black")+
  coord_fixed(ylim=c(min(gev_everywhere_numeric$y),max(gev_everywhere_numeric$y)),
              xlim=c(min(gev_everywhere_numeric$x),max(gev_everywhere_numeric$x)))+
  theme_void()+
  scale_fill_manual(
    values = c("FALSE" = "white", "TRUE" = "brown3"),
    labels = c("FALSE" = "No", "TRUE" = "Yes"))+
  labs(fill="Extremes are wetter")+
  ggtitle("Dec")

b<-ggplot() +
  geom_tile(data = gev_everywhere_numeric %>%
              dplyr::filter(month==1),
            aes(x = x, y = y, fill = RP_Old100_now<100)) +  # Raster data
  borders("world",colour="black")+
  coord_fixed(ylim=c(min(gev_everywhere_numeric$y),max(gev_everywhere_numeric$y)),
              xlim=c(min(gev_everywhere_numeric$x),max(gev_everywhere_numeric$x)))+
  theme_void()+
  scale_fill_manual(
    values = c("FALSE" = "white", "TRUE" = "brown3"),
    labels = c("FALSE" = "No", "TRUE" = "Yes"))+
  labs(fill="Extremes are wetter")+
  ggtitle("Jan")

ggarrange(a,b,labels="auto",common.legend = T)

ggplot() +
  geom_tile(data = gev_everywhere_numeric %>%
              dplyr::filter(month==10),
            aes(x = x, y = y, fill = RP_Old100_now<100)) +  # Raster data
  borders("world",colour="white")+
  coord_fixed(ylim=c(min(gev_everywhere_numeric$y),max(gev_everywhere_numeric$y)),
              xlim=c(min(gev_everywhere_numeric$x),max(gev_everywhere_numeric$x)))+
  theme_void()+
  labs(fill="Extremes are wetter")+
  ggtitle("Change in return period 1981-2024")



ggplot() +
  geom_tile(data = gev_everywhere_numeric %>%
              dplyr::filter(month==8),
            aes(x = x, y = y, fill = recordeventever_year)) +  # Raster data
  borders("world",colour="white")+
  coord_fixed(ylim=c(min(gev_everywhere_numeric$y),max(gev_everywhere_numeric$y)),
              xlim=c(min(gev_everywhere_numeric$x),max(gev_everywhere_numeric$x)))+
  scale_fill_viridis_c(option = "magma",name="")+
  theme_void()+
  ggtitle("How long ago was the record event?")



a<-ggplot() +
  geom_tile(data = gev_everywhere_numeric %>%
              dplyr::filter(month==7),
            aes(x = x, y = y, fill = RV_100_1981)) +  # Raster data
  borders("world",colour="white")+
  coord_fixed(ylim=c(min(gev_everywhere_numeric$y),max(gev_everywhere_numeric$y)),
              xlim=c(min(gev_everywhere_numeric$x),max(gev_everywhere_numeric$x)))+
  scale_fill_viridis_c(option = "magma",name="mm",
                       limits=c(0,800))+
  theme_void()+
  ggtitle("What was the 1-in-100-year event in 1981?")
a

b<-ggplot() +
  geom_tile(data = gev_everywhere_numeric %>%
              dplyr::filter(month==12),
            aes(x = x, y = y, fill = RV_100_2020)) +  # Raster data
  borders("world",colour="white")+
  coord_fixed(ylim=c(min(gev_everywhere_numeric$y),max(gev_everywhere_numeric$y)),
              xlim=c(min(gev_everywhere_numeric$x),max(gev_everywhere_numeric$x)))+
  scale_fill_viridis_c(option = "magma",name="mm",
                       limits=c(0,800))+
  theme_void()+
  ggtitle("What is the 1-in-100-year event in 2024?")

ggarrange(a,b,common.legend = T,legend = "right")



#Sitting ducks
# Find the global range of "duck"
duck_limits <- levels(factor(gev_everywhere_numeric$duck))
duck_limits
a<-ggplot() +
  geom_tile(data = gev_everywhere_numeric %>%
              dplyr::filter(month==2),
            aes(x = x, y = y, fill = duck)) +  # Raster data
  borders("world",colour="white")+
  coord_fixed(ylim=c(min(gev_everywhere_numeric$y),max(gev_everywhere_numeric$y)),
              xlim=c(min(gev_everywhere_numeric$x),max(gev_everywhere_numeric$x)))+
  scale_fill_viridis_d(option = "plasma",name="", limits = duck_limits)+
  theme_void()+
  labs(fill="")+
  ggtitle("12")

b<-ggplot() +
  geom_tile(data = gev_everywhere_numeric %>%
              dplyr::filter(month==3),
            aes(x = x, y = y, fill = duck)) +  # Raster data
  borders("world",colour="white")+
  coord_fixed(ylim=c(min(gev_everywhere_numeric$y),max(gev_everywhere_numeric$y)),
              xlim=c(min(gev_everywhere_numeric$x),max(gev_everywhere_numeric$x)))+
  scale_fill_viridis_d(option = "plasma",name="", limits = duck_limits)+
  theme_void()+
  labs(fill="")+
  ggtitle("1")
b
ggarrange(a,b,labels="auto",common.legend = T)
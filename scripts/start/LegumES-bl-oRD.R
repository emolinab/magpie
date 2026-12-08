# |  (C) 2008-2025 Potsdam Institute for Climate Impact Research (PIK)
# |  authors, and contributors see CITATION.cff file. This file is part
# |  of MAgPIE and licensed under AGPL-3.0-or-later. Under Section 7 of
# |  AGPL-3.0, you are granted additional permissions described in the
# |  MAgPIE License Exception, version 1.0 (see LICENSE file).
# |  Contact: magpie@pik-potsdam.de




# -----------------------------------------------------------------------
# description: Start a set of baseline scenarios for the LegumES project
# -----------------------------------------------------------------------


library(gms)


source("scripts/start_functions.R")
source("config/default.cfg")


cfg$results_folder <- "output/:title::date:"
cfg$output <- c("output_check", "extra/disaggregation","extra/rds_report_aggr_region") #,"rds_report_eu_h16", "rds_report"
cfg$force_download <- TRUE
cfg$recalc_npi_ndc <- TRUE
cfg$gms$c_timesteps <- "5year"
cfg$recalibrate_landconversion_cost <- FALSE
cfg$qos <- "standby_highMem" 

  cfg$input['cellular'] <- "rev4.138mbacca-2026-11-05T152340_5ee184cf_582d657c_cellularmagpie_c200_MRI-ESM2-0-ssp245_lpjml-8e6c5eb1_clusterweight-ba4466a8.tgz"
  cfg$input['regional'] <- "rev4.138mbacca-2026-11-05T152340_5ee184cf_magpie.tgz"
  cfg$input['validation'] <- "rev4.138mbacca-2026-11-05T152340_5ee184cf_c9f905aa_validation.tgz"
  cfg$input['calibration'] <- "calibration_H16EU-Leg-T4_12Nov26.tgz"

cfg_base <- cfg  


scenarios <- c( "SSP2","DietEAT","DietLivRep","TradeCapSD-0","AgroEcoRot") # "SSP2","DietEAT","DietLivRep","TradeCapSD-0", "SSP2","DietEAT","DietLivRep","LegRot","TradeCap","NPrice", "AgroEcoRot","TradeCapSD-0", "SSP2","DietEAT","DietLivRep","TradeCap"



# ###### Calibration run #######


# cfg$title <- "LegumES-calib-H16EU-T4"


# output_folder <- paste0("output/", cfg$title)
# if(dir.exists(output_folder)) {
# message("Removing existing output folder: ", output_folder)
# unlink(output_folder, recursive = TRUE)
# }


# cfg$recalibrate_landconversion_cost <- TRUE
# cfg$calib_maxiter_landconversion_cost <- 20
# cfg$best_calib_landconversion_cost <- TRUE
# cfg$calib_accuracy_landconversion_cost <- 0.01    
# cfg$gms$c_timesteps <- "calib"
# cfg$force_replace <- TRUE
# cfg$qos <- "priority"
# cfg$level_gradient_mix  <- 0.7 
# cfg <- setScenario(cfg, "SSP2", scenario_config = "config/projects/scenario_legumes_P.csv")
# #cfg$input["patch"] <- "AddFile.tgz"


# start_run(cfg,codeCheck=FALSE)
# magpie4::submitCalibration("H16EU-Leg-T4")


# ###############################






####### Scenarios runs ########


for(sce in scenarios){


 cfg <- cfg_base 


  cfg$title <- paste0("LegumES-Paper-T6-TrPhaseIn-",sce)  
  #cfg$input['calibration'] <- "calibration_BotImp-H16EU-T1_06Nov26.tgz"

  cfg <- setScenario(cfg=cfg, scenario=sce, scenario_config = "config/projects/scenario_legumes_P.csv")
  

  start_run(cfg = cfg, codeCheck = FALSE) 



}


#############################


scenarios <- c("Processing","Nfix", "Combined-AgT","Combined") # "Processing","NitEff","Combined", "Combined-AgT","Processing","Nfix")


for(sce in scenarios){
  cfg <- cfg_base 
 # cfg$input['calibration'] <- "calibration_BotImp-H16EU-T1_06Nov26.tgz"

  cfg$force_download <- TRUE
  cfg$title <- paste0("LegumES-Paper-T6-TrPhaseIn-",sce)
  

  if(sce == "Nfix"){
    cfg <- setScenario(cfg=cfg, scenario="SSP2", scenario_config = "config/projects/scenario_legumes_P.csv")
    # file.copy(from = "/p/projects/landuse/users/mbacca/Collaborations/LegumES/Patch/f50_ndfa.cs4", 
    #           to = "/modules/50_nr_soil_budget/input/")
    cfg$input["patch"] <- "Patch_NitEff.tgz"
 }else if(sce == "Processing"){
    cfg <- setScenario(cfg=cfg, scenario="SSP2", scenario_config = "config/projects/scenario_legumes_P.csv")
    # file.copy(from = "/p/projects/landuse/users/mbacca/Collaborations/LegumES/Patch/f50_ndfa.cs4", 
    #           to = "/modules/50_nr_soil_budget/input/")
    cfg$input["patch"] <- "Patch_BioEnergy.tgz"
 }else if(sce %in% c("Combined-AgT","Combined")){
  cfg <- setScenario(cfg=cfg, scenario=sce, scenario_config = "config/projects/scenario_legumes_P.csv")
  cfg$input["patch1"] <- "Patch_NitEff.tgz"
  cfg$input["patch2"] <- "Patch_BioEnergy.tgz"
 }




  start_run(cfg = cfg, codeCheck = FALSE) 


}
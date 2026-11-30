#' Calculate estimate of oxygen-18 enrichment of animal body water based on
#' flux of oxygen input and outputs.
#'
#' This function combines the Species, Inputs, and Outputs functions to generate estimates of oxygen-18 enrichment of animal body water, enamel-phosphate,
#'  and enamel-carbonate.
#'
#' @param outputs Data frame of oxygen output data, as returned by
#'   [Outputs()]. Must carry the columns listed below.
#'    \describe{
#'     \item{MolesO2Air}{Numeric. Moles of oxygen from air.}
#'     \item{d18Oairtakenup}{Numeric. d18O of atmospheric oxygen taken up (per mil).}
#'     \item{WV}{Numeric. Atmospheric water vapor (moles H2O).}
#'     \item{dairH2OSW}{Numeric. Difference between air water vapor and surface water d18O (per mil).}
#'     \item{dfoodO2SW}{Numeric. d18O of food oxygen relative to surface water (per mil).}
#'     \item{dryOinflux}{Numeric. Dry oxygen influx from food (moles O2).}
#'     \item{dfoodH2Osw}{Numeric. d18O of food water relative to surface water (per mil).}
#'     \item{WaterinFood}{Numeric. Water vapor from food (moles H2O).}
#'     \item{DrinkingWater}{Numeric. Drinking water vapor (moles H2O).}
#'     \item{WVCO2}{Numeric. Oxygen lost as exhaled CO2 (moles).}
#'     \item{WVNose}{Numeric. Water vapor lost through nasal respiration (moles H2O).}
#'     \item{WVMouth}{Numeric. Water vapor lost through oral respiration and panting (moles H2O).}
#'     \item{WVSkin}{Numeric. Water vapor lost through the skin (moles H2O).}
#'     \item{WVSweat}{Numeric. Water vapor lost through sweat (moles H2O).}
#'     \item{WVUrine}{Numeric. Water vapor lost in urine (moles H2O).}
#'     \item{WVFecal}{Numeric. Water vapor lost in feces (moles H2O).}
#'     \item{Urea}{Numeric. Oxygen lost in urea.}
#'     \item{d18Osw}{Numeric. d18O of surface water (per mil VSMOW).}
#'     }
#'
#' @return Data frame with estimated d18Obw, d18Oenamel-phosphate, and d18Oenamel-carbonate.
#'
#' @examples
#' # One row of oxygen fluxes, as Outputs() would return
#' herbivore_data <- data.frame(
#'   MolesO2Air = 0.42, d18Oairtakenup = 12, WV = 3, dairH2OSW = 2,
#'   dfoodO2SW = 10, dryOinflux = 0.08, dfoodH2Osw = 5, WaterinFood = 1,
#'   DrinkingWater = 2, WVCO2 = 0.1, WVNose = 0.3, WVMouth = 0.5,
#'   WVSkin = 1.5, WVSweat = 0, WVUrine = 1.6, WVFecal = 0.4,
#'   Urea = 0.2, d18Osw = -8
#' )
#'
#' d18Obw_Estimation(outputs = herbivore_data)
#'
#' @export
### SET d18OBODYWATER FUNCTION
d18Obw_Estimation <- function(outputs = 0) {
  if (nrow(outputs) == 0) {
    stop("outputs cannot be empty")
  }

  ## 0. PREPPING DATAFRAME FOR OUTPUTS ===========================================
  # Width = number of variables from  OUTPUTS dataframe + the three d180 computed here
  # Length = number of rows from OUTPUTS dataframe
  DF_outputs <- outputs
  DF_outputs_temp <- matrix(data = 0, nrow = nrow(outputs), ncol = 3)
  colnames(DF_outputs_temp) <- c("d18Obw", "d18Ophos", "d18Ocarb")
  DF_outputs_temp <- as.data.frame(DF_outputs_temp)
  DF_outputs <- cbind(DF_outputs, DF_outputs_temp)


  # d18Obw <- ((MolesO2Air * d18Oairtakenup + WV * dairH2OSW + dfoodO2SW * dryOinflux + dfoodH2Osw * WaterinFood + DrinkingWater * 0) - (WVCO2 * 38.6 + WVMouth * -8.2 + WVNose * -17 + WVSkin * -18 + WVSweat * 0 + WVUrine * 0 + WVFecal * 0)) / (((WVCO2 + WVMouth + WVNose + WVSkin + WVSweat + WVUrine + WVFecal + Urea)+(DrinkingWater *d18Osw + WV * d18Osw + WaterinFood * d18Osw + dryOinflux * d18Osw))/(WVCO2 + WVMouth + WVNose + WVSkin + WVSweat + WVUrine + WVFecal + 0.2))
  for (i in seq_len(nrow(DF_outputs))) {
    DF_outputs$d18Obw[i] <- ((DF_outputs$MolesO2Air[i] * DF_outputs$d18Oairtakenup[i] + DF_outputs$WV[i] * DF_outputs$dairH2OSW[i] + DF_outputs$dfoodO2SW[i] * DF_outputs$dryOinflux[i] + DF_outputs$dfoodH2Osw[i] * DF_outputs$WaterinFood[i] + DF_outputs$DrinkingWater[i] * 0) - (DF_outputs$WVCO2[i] * 38.6 + DF_outputs$WVMouth[i] * -8.2 + DF_outputs$WVNose[i] * -17 + DF_outputs$WVSkin[i] * -18 + DF_outputs$WVSweat[i] * 0 + DF_outputs$WVUrine[i] * 0 + DF_outputs$WVFecal[i] * 0)) / (DF_outputs$WVCO2[i] + DF_outputs$WVMouth[i] + DF_outputs$WVNose[i] + DF_outputs$WVSkin[i] + DF_outputs$WVSweat[i] + DF_outputs$WVUrine[i] + DF_outputs$WVFecal[i] + DF_outputs$Urea[i]) + (DF_outputs$DrinkingWater[i] * DF_outputs$d18Osw[i] + DF_outputs$WV[i] * DF_outputs$d18Osw[i] + DF_outputs$WaterinFood[i] * DF_outputs$d18Osw[i] + DF_outputs$dryOinflux[i] * DF_outputs$d18Osw[i]) / (DF_outputs$WVCO2[i] + DF_outputs$WVMouth[i] + DF_outputs$WVNose[i] + DF_outputs$WVSkin[i] + DF_outputs$WVSweat[i] + DF_outputs$WVUrine[i] + DF_outputs$WVFecal[i] + DF_outputs$Urea[i])

    # d18Ophosphate = d18Obw + 25.9 - 37 / 4.38
    DF_outputs$d18Ophos[i] <- DF_outputs$d18Obw[i] + 25.9 - 37 / 4.38

    # d18Ocarbonate = d18Ophosphate + 8.5
    DF_outputs$d18Ocarb[i] <- DF_outputs$d18Ophos[i] + 8.5
  }

  return(DF_outputs)
}

#' Estimates relative humidity from measured oxygen-18 enrichment of tooth
#' enamel carbonate.
#'
#' This function combines the RH_Estimation_d18O, Species, Food,
#' RH_Estimation_Environment, RH_Estimation_Inputs, Outputs, and RH_Estimation
#' functions to run the oxygen mass balance model in reverse: given a measured
#' d18O of enamel carbonate (converted to d18O of body water), it estimates the
#' relative humidity consistent with the animal's physiology, diet, and
#' environment. With `PlotRange = TRUE`, it also plots relative humidity against
#' each argument given more than one value.
#'
#' @param sampled_d18Ocarbonate Numeric. Measured d18O of enamel carbonate
#'   (per mil VSMOW). Required.
#' @param model_air_temperature Numeric. Air temperature in deg C. Zero and
#'   negative values are valid.
#'   If omitted, the Herbivore Standard value (15 deg C) is used.
#' @param model_d18O_surfacewater Numeric. d18O of local surface water
#'   (per mil VSMOW). Zero and negative values are valid.
#'   If omitted, the Herbivore Standard value (-3.25 per mil) is used.
#' @param model_Digestibility_of_food Numeric. Digestible organic matter as a
#'   proportion of ingested matter, greater than 0 and at most 1.
#'   If omitted, the Herbivore Standard value (0.7) is used.
#' @param model_Carbohydrate_Content Numeric. Proportion of carbohydrate in the
#'   diet, between 0 and 1. Carbohydrate, protein, and fat content must sum to 1.
#'   If omitted, the Herbivore Standard value (0.85) is used.
#' @param model_Protein_Content Numeric. Proportion of protein in the diet,
#'   between 0 and 1.
#'   If omitted, the Herbivore Standard value (0.1) is used.
#' @param model_Fat_Content Numeric. Proportion of fat in the diet, between
#'   0 and 1.
#'   If omitted, the Herbivore Standard value (0.05) is used.
#' @param model_Free_Water_Content_Food Numeric. Proportion of free water in
#'   food, between 0 and 1.
#'   If omitted, the Herbivore Standard value (0.65) is used.
#' @param model_bodymass Numeric. Body mass in kg. Must be greater than 0.
#'   If omitted, the Herbivore Standard value (30 kg) is used.
#' @param model_WaterEconomyIndex Numeric. Water economy index (ml/kJ). Must be
#'   greater than 0; values between 0.05 and 0.6 are typical.
#'   If omitted, the Herbivore Standard value (0.25) is used.
#' @param changeConstant Logical. If TRUE, prompts for values overriding the
#'   model constants (interactive sessions only). Defaults to FALSE.
#' @param sweating_species Logical. Whether the species sweats. Defaults to FALSE.
#' @param PlotRange Logical. If TRUE, plots relative humidity against any
#'   argument given more than one value. Defaults to TRUE.
#' @param printinfo Logical. If TRUE, reports the computed humidity values as a
#'   message.
#'
#' @details
#' Any model argument left out (`NULL`, the default) is replaced with the
#' corresponding Herbivore Standard value, a self-consistent reference animal:
#' body mass 30 kg, WEI 0.25, carbohydrate 0.85, protein 0.1, fat 0.05,
#' digestibility 0.7, free water content of food 0.65, air temperature 15 deg C,
#' d18Osw -3.25 per mil. The function reports which arguments it substituted.
#'
#' The Herbivore Standard is the "average herbivore" of Kohn (1996, Appendix C),
#' with the water economy index after Nagy and Peterson (1988) and surface water
#' d18O calculated from Kohn's (1996) Eq. 3 at 15 deg C. Unlike Kohn's average
#' herbivore, which both sweats and pants, oxyproxy assumes a non-sweating
#' species unless `sweating_species = TRUE`.
#'
#' The standard also fixes a relative humidity of 0.75. Running
#' [OxyProxy()] on the same parameters and feeding the resulting
#' d18Ocarb back through this function recovers that value.
#'
#' Estimated humidity is not constrained to 0-1. Values outside this range mean
#' no humidity reproduces the sampled d18O with the given inputs; the function
#' warns when this happens and marks those estimates in red on the plots.
#'
#' @references
#' Kohn, Matthew J. "Predicting Animal \eqn{\delta^{18}}{d18}O: Accounting for
#'   Diet and Physiological Adaptation." Geochimica et Cosmochimica Acta 60,
#'   no. 23 (1996): 4811-29. \doi{10.1016/S0016-7037(96)00240-2}
#'
#' Nagy, K.A., and Peterson, C.C. (1988). Scaling of Water Flux Rate in
#'   Animals. University of California Press, Berkeley.
#'
#' @return Data frame of relative humidity estimates (column `Humidity`, as a
#'   proportion) and all intermediate values, for every combination of the
#'   supplied arguments.
#'
#' @examples
#' # Estimate relative humidity from a measured enamel carbonate value
#' RH_Estimation_OxyProxy(
#'   sampled_d18Ocarbonate = 20,
#'   model_air_temperature = 4,
#'   model_d18O_surfacewater = -8,
#'   model_Digestibility_of_food = 0.6,
#'   model_Carbohydrate_Content = 0.8,
#'   model_Protein_Content = 0.15,
#'   model_Fat_Content = 0.05,
#'   model_Free_Water_Content_Food = 0.5,
#'   model_bodymass = 500,
#'   model_WaterEconomyIndex = 0.4,
#'   PlotRange = FALSE
#' )
#'
#' # The Herbivore Standard animal (all model arguments left out)
#' RH_Estimation_OxyProxy(sampled_d18Ocarbonate = 26.05, PlotRange = FALSE)$Humidity
#'
#' @export
### Inverse model: computes relative humidity from measured d18O of enamel carbonate.
### Combines the humidity-free versions of Environment and Inputs, the base Food,
### Species and Outputs functions, and the two inverse-only functions
### (RH_Estimation_d18O as the first layer, RH_Estimation as the last).

RH_Estimation_OxyProxy <- function(sampled_d18Ocarbonate, model_air_temperature = NULL, model_d18O_surfacewater = NULL,
                                   model_Digestibility_of_food = NULL, model_Carbohydrate_Content = NULL, model_Protein_Content = NULL,
                                   model_Fat_Content = NULL, model_Free_Water_Content_Food = NULL, model_bodymass = NULL,
                                   model_WaterEconomyIndex = NULL, changeConstant = FALSE, sweating_species = FALSE, PlotRange = TRUE, printinfo = FALSE) {
  if (missing(sampled_d18Ocarbonate) || is.null(sampled_d18Ocarbonate)) {
    stop("Enter sampled_d18Ocarbonate, the measured d18O of enamel carbonate (per mil VSMOW)")
  }

  ### First layer : d18O enamel ==================================================
  d18Result <- RH_Estimation_d18O(d18O_carbonate = sampled_d18Ocarbonate)

  #### Second layer : Herbivore Standard values for any omitted argument =========
  args <- fill_herbivore_standard(list(
    model_air_temperature = model_air_temperature,
    model_d18O_surfacewater = model_d18O_surfacewater,
    model_Digestibility_of_food = model_Digestibility_of_food,
    model_Carbohydrate_Content = model_Carbohydrate_Content,
    model_Protein_Content = model_Protein_Content,
    model_Fat_Content = model_Fat_Content,
    model_Free_Water_Content_Food = model_Free_Water_Content_Food,
    model_bodymass = model_bodymass,
    model_WaterEconomyIndex = model_WaterEconomyIndex
  ))
  model_air_temperature <- args$model_air_temperature
  model_d18O_surfacewater <- args$model_d18O_surfacewater
  model_Digestibility_of_food <- args$model_Digestibility_of_food
  model_Carbohydrate_Content <- args$model_Carbohydrate_Content
  model_Protein_Content <- args$model_Protein_Content
  model_Fat_Content <- args$model_Fat_Content
  model_Free_Water_Content_Food <- args$model_Free_Water_Content_Food
  model_bodymass <- args$model_bodymass
  model_WaterEconomyIndex <- args$model_WaterEconomyIndex

  # Environment function modified from the base version to exclude any calculation based on Humidity
  OEM <- RH_Estimation_Environment(air_temperature = model_air_temperature, d18O_surface_water = model_d18O_surfacewater)

  # Food function (unmodified from base function)
  OF <- Food(
    digestibility_of_food = model_Digestibility_of_food, Carbohydrate_Content = model_Carbohydrate_Content,
    Protein_Content = model_Protein_Content, Fat_Content = model_Fat_Content, Free_Water_Content_Food = model_Free_Water_Content_Food,
    changeConstant = changeConstant
  )

  # Species function (unmodified from base function)
  OS <- Species(body_mass = model_bodymass, water_economy_index = model_WaterEconomyIndex, changeConstant = changeConstant)

  ### Third layer : Inputs fed with first layer values then Inputs results are used in Outputs function ========
  # What is going in (e.g. drinking water, food, leaf water content, etc...)
  OI <- RH_Estimation_Inputs(species = OS, food = OF, environment = OEM)

  # What is going out (e.g. feces, pee, sweat, etc...)
  OOM <- Outputs(inputs = OI, sweating_species = sweating_species)

  ### Final layer : Computation of the relative humidity =========================
  # RH_Estimation() warns if any estimate falls outside 0-1
  RH <- RH_Estimation(rh_estimation_d18O = d18Result, outputs = OOM, printinfo = printinfo)

  ### Potential plots if PlotRange == TRUE =======================================
  if (isTRUE(PlotRange) && nrow(RH) > 1) {
    message("Variables with more than one values are compared to relative humidity, all plots can be redone and improved from function outputs")

    # Plots humidity against one variable. Dashed lines mark 0% and 100%;
    # points outside that range (physically impossible) are shown in red.
    plot_rh <- function(x, xlab) {
      y <- RH$Humidity * 100
      plot(y ~ x,
        xlab = xlab, ylab = "Relative Humidity (%)", pch = 16,
        ylim = range(c(0, 100, y), na.rm = TRUE),
        col = ifelse(y < 0 | y > 100, "red", "black")
      )
      graphics::abline(h = c(0, 100), lty = 2, col = "grey50")
    }

    if (length(model_bodymass) > 1) plot_rh(RH$Bodymass, "Body mass (in Kg)")
    if (length(model_WaterEconomyIndex) > 1) plot_rh(RH$WEI, "Water Economy Index")
    if (length(model_Digestibility_of_food) > 1) plot_rh(RH$Digestibility, "Digestibility")
    if (length(model_Carbohydrate_Content) > 1) plot_rh(RH$foodcarbcontent, "Carbohydrate content in food")
    if (length(model_Protein_Content) > 1) plot_rh(RH$foodproteincontent, "Protein content in food")
    if (length(model_Fat_Content) > 1) plot_rh(RH$foodfatcontent, "Fat content in food")
    if (length(model_Free_Water_Content_Food) > 1) plot_rh(RH$freeH20food, "Free water content in food")
    if (length(model_air_temperature) > 1) plot_rh(RH$airtemp, "Air temperature")
    if (length(model_d18O_surfacewater) > 1) plot_rh(RH$d18Osw, "d18 O surface water")
    if (length(sampled_d18Ocarbonate) > 1) plot_rh(RH$d18Ocarbonate, "d18 O Carbonate")
  }

  # Return of RH_Estimation_OxyProxy(), large dataset could be returned ===============
  return(RH)
}

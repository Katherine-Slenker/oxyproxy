#' Estimates oxygen-18 enrichment of animal body water and tooth enamel from
#' fluxes of oxygen inputs and outputs.
#'
#' This function combines the Species, Food, Environment, Inputs, Outputs, and
#' d18Obw_Estimation functions to estimate oxygen-18 enrichment of animal body
#' water, enamel phosphate, and enamel carbonate. Any argument can be a vector,
#' in which case the model is evaluated for every combination of values, and
#' (with `PlotRange = TRUE`) d18Obw is plotted against each varying argument.
#'
#' @param model_bodymass Numeric. Body mass in kg. Must be greater than 0.
#'   If omitted, the Herbivore Standard value (30 kg) is used.
#' @param model_WaterEconomyIndex Numeric. Water economy index (ml/kJ). Must be
#'   greater than 0; values between 0.05 and 0.6 are typical.
#'   If omitted, the Herbivore Standard value (0.25) is used.
#' @param model_Digestibility_of_food Numeric. Digestible organic matter as a
#'   proportion of ingested matter. Must be greater than 0 and at most 1.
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
#' @param model_air_temperature Numeric. Air temperature in deg C. Zero and
#'   negative values are valid.
#'   If omitted, the Herbivore Standard value (15 deg C) is used.
#' @param model_Relative_Humidity Numeric. Relative humidity as a proportion
#'   between 0 and 1.
#'   If omitted, the Herbivore Standard value (0.75) is used.
#' @param model_d18O_surfacewater Numeric. d18O of local surface water
#'   (per mil VSMOW). Zero and negative values are valid.
#'   If omitted, the Herbivore Standard value (-3.25 per mil) is used.
#' @param changeConstant Logical. If TRUE, prompts for values overriding the
#'   model constants (interactive sessions only). Defaults to FALSE.
#' @param sweating_species Logical. Whether the species sweats. Defaults to FALSE.
#' @param PlotRange Logical. If TRUE, plots d18Obw against any argument given
#'   more than one value. Defaults to TRUE.
#'
#' @details
#' Any model argument left out (`NULL`, the default) is replaced with the
#' corresponding Herbivore Standard value, a self-consistent reference animal:
#' body mass 30 kg, WEI 0.25, carbohydrate 0.85, protein 0.1, fat 0.05,
#' digestibility 0.7, free water content of food 0.65, air temperature 15 deg C,
#' relative humidity 0.75, d18Osw -3.25 per mil. The function reports which
#' arguments it substituted.
#'
#' The Herbivore Standard is the "average herbivore" of Kohn (1996, Appendix C),
#' with the water economy index after Nagy and Peterson (1988) and surface water
#' d18O calculated from Kohn's (1996) Eq. 3 at 15 deg C. Unlike Kohn's average
#' herbivore, which both sweats and pants, oxyproxy assumes a non-sweating
#' species unless `sweating_species = TRUE`.
#'
#' @references
#' Kohn, Matthew J. "Predicting Animal \eqn{\delta^{18}}{d18}O: Accounting for
#'   Diet and Physiological Adaptation." Geochimica et Cosmochimica Acta 60,
#'   no. 23 (1996): 4811-29. \doi{10.1016/S0016-7037(96)00240-2}
#'
#' Nagy, K.A., and Peterson, C.C. (1988). Scaling of Water Flux Rate in
#'   Animals. University of California Press, Berkeley.
#'
#' @return Data frame of d18Obw, d18Ophos, and d18Ocarb estimates (with all
#'   intermediate values) for every combination of the supplied arguments.
#'
#' @examples
#' # Single set of parameters for a herbivore
#' OxyProxy(
#'   model_bodymass = 600,
#'   model_WaterEconomyIndex = 0.4,
#'   model_Digestibility_of_food = 0.6,
#'   model_Carbohydrate_Content = 0.8,
#'   model_Protein_Content = 0.1,
#'   model_Fat_Content = 0.1,
#'   model_Free_Water_Content_Food = 0.55,
#'   model_air_temperature = 4,
#'   model_Relative_Humidity = 0.67,
#'   model_d18O_surfacewater = -10,
#'   sweating_species = FALSE,
#'   PlotRange = FALSE
#' )
#'
#' # The Herbivore Standard animal (all model arguments left out)
#' OxyProxy(PlotRange = FALSE)
#'
#' @export
OxyProxy <- function(model_bodymass = NULL, model_WaterEconomyIndex = NULL, model_Digestibility_of_food = NULL,
                     model_Carbohydrate_Content = NULL, model_Protein_Content = NULL,
                     model_Fat_Content = NULL, model_Free_Water_Content_Food = NULL, model_air_temperature = NULL,
                     model_Relative_Humidity = NULL, model_d18O_surfacewater = NULL, changeConstant = FALSE,
                     sweating_species = FALSE, PlotRange = TRUE) {
  ## Herbivore Standard values for any omitted argument
  args <- fill_herbivore_standard(list(
    model_bodymass = model_bodymass,
    model_WaterEconomyIndex = model_WaterEconomyIndex,
    model_Digestibility_of_food = model_Digestibility_of_food,
    model_Carbohydrate_Content = model_Carbohydrate_Content,
    model_Protein_Content = model_Protein_Content,
    model_Fat_Content = model_Fat_Content,
    model_Free_Water_Content_Food = model_Free_Water_Content_Food,
    model_air_temperature = model_air_temperature,
    model_Relative_Humidity = model_Relative_Humidity,
    model_d18O_surfacewater = model_d18O_surfacewater
  ))
  model_bodymass <- args$model_bodymass
  model_WaterEconomyIndex <- args$model_WaterEconomyIndex
  model_Digestibility_of_food <- args$model_Digestibility_of_food
  model_Carbohydrate_Content <- args$model_Carbohydrate_Content
  model_Protein_Content <- args$model_Protein_Content
  model_Fat_Content <- args$model_Fat_Content
  model_Free_Water_Content_Food <- args$model_Free_Water_Content_Food
  model_air_temperature <- args$model_air_temperature
  model_Relative_Humidity <- args$model_Relative_Humidity
  model_d18O_surfacewater <- args$model_d18O_surfacewater

  ## Species
  OS <- Species(body_mass = model_bodymass, water_economy_index = model_WaterEconomyIndex, changeConstant = changeConstant)

  ## Food
  OF <- Food(
    digestibility_of_food = model_Digestibility_of_food, Carbohydrate_Content = model_Carbohydrate_Content, Protein_Content = model_Protein_Content,
    Fat_Content = model_Fat_Content, Free_Water_Content_Food = model_Free_Water_Content_Food, changeConstant = changeConstant
  )

  ## Environment
  OE <- Environment(air_temperature = model_air_temperature, relative_humidity = model_Relative_Humidity, d18O_surface_water = model_d18O_surfacewater)

  ## Oxygen Inputs
  OI <- Inputs(species = OS, food = OF, environment = OE)

  ## Oxygen Outputs
  OO <- Outputs(inputs = OI, sweating_species = sweating_species)

  ## d18O values
  d18O <- d18Obw_Estimation(outputs = OO)

  ### Priting default plots if arguments are ranges of values (i.e. more than 1 value in any argument) ==========
  if (isTRUE(PlotRange) && nrow(d18O) > 1) {
    if (length(model_bodymass) > 1) {
      plot(d18O$d18Obw ~ d18O$Bodymass, xlab = "Body mass (in Kg)", ylab = "d18O body water", pch = 16)
    }
    if (length(model_WaterEconomyIndex) > 1) {
      plot(d18O$d18Obw ~ d18O$WEI, xlab = "Water Economy Index", ylab = "d18O body water", pch = 16)
    }
    if (length(model_Digestibility_of_food) > 1) {
      plot(d18O$d18Obw ~ d18O$Digestibility, xlab = "Digestibility", ylab = "d18O body water", pch = 16)
    }
    if (length(model_Carbohydrate_Content) > 1) {
      plot(d18O$d18Obw ~ d18O$foodcarbcontent, xlab = "Carbohydrate content in food", ylab = "d18O body water", pch = 16)
    }
    if (length(model_Protein_Content) > 1) {
      plot(d18O$d18Obw ~ d18O$foodproteincontent, xlab = "Protein content in food", ylab = "d18O body water", pch = 16)
    }
    if (length(model_Fat_Content) > 1) {
      plot(d18O$d18Obw ~ d18O$foodfatcontent, xlab = "Fat content in food", ylab = "d18O body water", pch = 16)
    }
    if (length(model_Free_Water_Content_Food) > 1) {
      plot(d18O$d18Obw ~ d18O$freeH20food, xlab = "Free water content in food", ylab = "d18O body water", pch = 16)
    }
    if (length(model_air_temperature) > 1) {
      plot(d18O$d18Obw ~ d18O$airtemp, xlab = "Air temperature", ylab = "d18O body water", pch = 16)
    }
    if (length(model_Relative_Humidity) > 1) {
      plot(d18O$d18Obw ~ d18O$Humidity, xlab = "Humidity", ylab = "d18O body water", pch = 16)
    }
    if (length(model_d18O_surfacewater) > 1) {
      plot(d18O$d18Obw ~ d18O$d18Osw, xlab = "d18 O surface water", ylab = "d18O body water", pch = 16)
    }
  }

  # Output of OxyProxy() ========
  return(d18O)
}

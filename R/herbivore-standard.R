#' Herbivore Standard reference values
#'
#' The self-consistent reference animal that [OxyProxy()] and
#' [RH_Estimation_OxyProxy()] use for any argument left out (`NULL`): the
#' "average herbivore" of Kohn (1996, Appendix C), with the water economy index
#' after Nagy and Peterson (1988).
#'
#' @return Named list of Herbivore Standard values, keyed by argument name.
#' @keywords internal
herbivore_standard_values <- function() {
  list(
    model_bodymass                = 30,
    model_WaterEconomyIndex       = 0.25,
    model_Digestibility_of_food   = 0.7,
    model_Carbohydrate_Content    = 0.85,
    model_Protein_Content         = 0.1,
    model_Fat_Content             = 0.05,
    model_Free_Water_Content_Food = 0.65,
    model_air_temperature         = 15,
    model_Relative_Humidity       = 0.75,
    model_d18O_surfacewater       = -3.25
  )
}

#' Replace omitted (NULL) arguments with Herbivore Standard values
#'
#' @param args Named list of argument values; `NULL` marks an omitted argument.
#' @return `args` with every `NULL` replaced by its Herbivore Standard value.
#'   Reports the substituted argument names with [message()].
#' @keywords internal
fill_herbivore_standard <- function(args) {
  standard <- herbivore_standard_values()
  omitted <- names(args)[vapply(args, is.null, logical(1))]
  for (nm in omitted) {
    args[[nm]] <- standard[[nm]]
  }
  if (length(omitted) > 0) {
    message(
      "Herbivore Standard values substituted for ", length(omitted), " argument(s): ",
      paste(omitted, collapse = ", ")
    )
  }
  args
}

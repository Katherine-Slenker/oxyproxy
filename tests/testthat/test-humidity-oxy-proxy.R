describe("RH_Estimation_OxyProxy()", {
  it("reports which arguments had Herbivore Standard values substituted", {
    expect_message(
      RH_Estimation_OxyProxy(
        sampled_d18Ocarbonate = 20, model_air_temperature = 4, model_d18O_surfacewater = -8,
        model_Digestibility_of_food = 0.6, model_Protein_Content = 0.1,
        model_Fat_Content = 0.05, model_Free_Water_Content_Food = 0.5, model_bodymass = 500,
        model_WaterEconomyIndex = 0.4, PlotRange = FALSE
      ),
      "model_Carbohydrate_Content"
    )
  })

  it("names every substituted argument, not just the first", {
    expect_message(
      RH_Estimation_OxyProxy(
        sampled_d18Ocarbonate = 20, model_air_temperature = 4, model_d18O_surfacewater = -8,
        model_Digestibility_of_food = 0.6,
        model_Fat_Content = 0.05, model_Free_Water_Content_Food = 0.5, model_bodymass = 500,
        model_WaterEconomyIndex = 0.4, PlotRange = FALSE
      ),
      "model_Carbohydrate_Content.*model_Protein_Content"
    )
  })

  it("reports nothing when every argument is supplied", {
    expect_no_message(
      RH_Estimation_OxyProxy(
        sampled_d18Ocarbonate = 20, model_air_temperature = 4, model_d18O_surfacewater = -8,
        model_Digestibility_of_food = 0.6, model_Carbohydrate_Content = 0.8, model_Protein_Content = 0.1,
        model_Fat_Content = 0.1, model_Free_Water_Content_Food = 0.5, model_bodymass = 500,
        model_WaterEconomyIndex = 0.4, PlotRange = FALSE
      ),
      message = "model_"
    )
  })

  it("runs the full inverse pipeline end-to-end and returns Humidity estimates", {
    out <- RH_Estimation_OxyProxy(
      sampled_d18Ocarbonate = 20, model_air_temperature = 4, model_d18O_surfacewater = -8,
      model_Digestibility_of_food = 0.6, model_Carbohydrate_Content = 0.8, model_Protein_Content = 0.1,
      model_Fat_Content = 0.1, model_Free_Water_Content_Food = 0.5, model_bodymass = 500,
      model_WaterEconomyIndex = 0.4, changeConstant = FALSE, sweating_species = FALSE, PlotRange = FALSE
    )

    expect_s3_class(out, "data.frame")
    expect_true("Humidity" %in% names(out))
  })

  it("runs for a sweating species and yields a different Humidity than non-sweating", {
    args <- list(
      sampled_d18Ocarbonate = 20, model_air_temperature = 4, model_d18O_surfacewater = -8,
      model_Digestibility_of_food = 0.6, model_Carbohydrate_Content = 0.8, model_Protein_Content = 0.1,
      model_Fat_Content = 0.1, model_Free_Water_Content_Food = 0.5, model_bodymass = 500,
      model_WaterEconomyIndex = 0.4, changeConstant = FALSE, PlotRange = FALSE
    )
    sweating <- do.call(RH_Estimation_OxyProxy, c(args, sweating_species = TRUE))
    non_sweating <- do.call(RH_Estimation_OxyProxy, c(args, sweating_species = FALSE))

    expect_false(sweating$Humidity == non_sweating$Humidity)
  })

  it("runs with vector inputs and PlotRange = TRUE without erroring", {
    pdf(NULL)
    on.exit(dev.off(), add = TRUE)

    out <- RH_Estimation_OxyProxy(
      sampled_d18Ocarbonate = c(20, 22), model_air_temperature = 4, model_d18O_surfacewater = -8,
      model_Digestibility_of_food = 0.6, model_Carbohydrate_Content = 0.8, model_Protein_Content = 0.1,
      model_Fat_Content = 0.1, model_Free_Water_Content_Food = 0.5, model_bodymass = 500,
      model_WaterEconomyIndex = 0.4, changeConstant = FALSE, sweating_species = FALSE, PlotRange = TRUE
    )

    expect_equal(nrow(out), 2)
  })

  it("substitutes the Herbivore Standard when a model argument is NULL", {
    expect_message(
      out <- RH_Estimation_OxyProxy(
        sampled_d18Ocarbonate = 20, model_air_temperature = NULL, model_d18O_surfacewater = -8,
        model_Digestibility_of_food = 0.6, model_Carbohydrate_Content = 0.8, model_Protein_Content = 0.15,
        model_Fat_Content = 0.05, model_Free_Water_Content_Food = 0.5, model_bodymass = 500,
        model_WaterEconomyIndex = 0.4, PlotRange = FALSE
      ),
      "model_air_temperature"
    )
    expect_equal(out$airtemp, 15)
  })

  it("keeps zero as a real value for air temperature and surface water", {
    # These inputs give an out-of-range humidity; only the inputs are checked here.
    out <- suppressWarnings(suppressMessages(RH_Estimation_OxyProxy(
      sampled_d18Ocarbonate = 20, model_air_temperature = 0, model_d18O_surfacewater = 0,
      model_Digestibility_of_food = 0.6, model_Carbohydrate_Content = 0.8, model_Protein_Content = 0.15,
      model_Fat_Content = 0.05, model_Free_Water_Content_Food = 0.5, model_bodymass = 500,
      model_WaterEconomyIndex = 0.4, PlotRange = FALSE
    )))
    expect_equal(out$airtemp, 0)
    expect_equal(out$d18Osw, 0)
  })

  it("errors when sampled_d18Ocarbonate is missing", {
    expect_error(RH_Estimation_OxyProxy(PlotRange = FALSE), "sampled_d18Ocarbonate")
  })

  it("treats a non-scalar PlotRange as FALSE instead of crashing", {
    expect_no_error(
      RH_Estimation_OxyProxy(
        sampled_d18Ocarbonate = 20, model_air_temperature = c(4, 10), model_d18O_surfacewater = -8,
        model_Digestibility_of_food = 0.6, model_Carbohydrate_Content = 0.8, model_Protein_Content = 0.1,
        model_Fat_Content = 0.1, model_Free_Water_Content_Food = 0.5, model_bodymass = 500,
        model_WaterEconomyIndex = 0.4, changeConstant = FALSE, sweating_species = FALSE,
        PlotRange = c(TRUE, TRUE)
      )
    )
  })
})

# oxyproxy 0.1.0

First release.

## Changes from the development version on GitHub

If you were running the development version from GitHub, these changes will
break existing scripts:

* Functions were renamed to match the manuscript:

  | Old name | New name |
  |---|---|
  | `oxy_proxy_function()` | `OxyProxy()` |
  | `humidity_oxy_proxy()` | `RH_Estimation_OxyProxy()` |
  | `species_function()` | `Species()` |
  | `food_function()` | `Food()` |
  | `environment_function()` | `Environment()` |
  | `input_function()` | `Inputs()` |
  | `outputs_function()` | `Outputs()` |
  | `d18_obw_function()` | `d18Obw_Estimation()` |
  | `d18O_enamel()` | `RH_Estimation_d18O()` |
  | `rh_estimation_environment_function()` | `RH_Estimation_Environment()` |
  | `inverse_input_function()` | `RH_Estimation_Inputs()` |
  | `rh_function()` | `RH_Estimation()` |

* Arguments of `OxyProxy()` and `RH_Estimation_OxyProxy()` now match each other
  and the manuscript: `model_digestibility_of_food` became
  `model_Digestibility_of_food`, `SweatingSpecies` became `sweating_species`,
  `model_Air_temperature` became `model_air_temperature`, and in
  `RH_Estimation_OxyProxy()`, `model_Body_mass` became `model_bodymass` and
  `model_d18O_Surfacewater` became `model_d18O_surfacewater`.

* Only the 12 documented functions are exported. Internal helpers such as
  `with_column()`, `combine_inputs()` and the `calculate_*` family are no
  longer part of the public API.

* In `OxyProxy()` and `RH_Estimation_OxyProxy()`, any model argument left out
  is replaced with the Herbivore Standard reference animal's value, and the
  functions report which arguments they substituted. Previously
  `RH_Estimation_OxyProxy()` substituted for arguments set to 0, so 0 deg C and
  0 per mil could not be used; 0 is now always treated as a real value.
  `sampled_d18Ocarbonate` is now required.

* `changeConstant = TRUE` now stops with an error outside an interactive R
  session, instead of silently turning the model constants into `NA`.
  `RH_Estimation_OxyProxy()` now passes `changeConstant` on to `Species()` and
  `Food()`, as `OxyProxy()` already did.

## New features

* `RH_Estimation()` warns when an estimated relative humidity falls outside
  0-1, or when an estimate implies negative drinking water intake. Neither is
  physically possible; they indicate that no humidity reproduces the sampled
  d18O with the given inputs.

* `RH_Estimation_OxyProxy()` plots now always show the 0-100% range, with
  dashed reference lines at 0% and 100% and out-of-range estimates in red.

* `Food()` warns when carbohydrate, protein and fat content do not sum to 1.

* New vignette, "OxyProxy: Estimating Relative Humidity". The two existing
  vignettes now use the Herbivore Standard values.

## Minor improvements and fixes

* `d18Obw_Estimation()` no longer prints its results every time it runs.
  `RH_Estimation(printinfo = TRUE)` reports humidity with `message()`.

* `RH_Estimation_d18O()` documentation now correctly gives the input scale as
  VSMOW (it previously said VPDB).

* Corrected the default value shown in the `changeConstant` prompt for the
  hydrogen content of fat (60, not 6).

* Documentation corrections: return values of `OxyProxy()` and
  `RH_Estimation_OxyProxy()`, the title of `Outputs()`, column descriptions for
  `d18Obw_Estimation()`, a runnable example for `RH_Estimation()`, and typos.

#' OVCCallejero: Get province codes
#'
#' @description
#' Query the OVCCallejero
#' [ConsultaProvincia](`r ovcurl("prov")`) service to retrieve provinces and
#' their INE codes. Only provinces within the jurisdiction of the Directorate
#' General for Cadastre are included.
#'
#' @inheritParams catr_ovc_get_cpmrc
#'
#' @returns A [tibble][tibble::tbl_df] with province names and codes. Returns
#'   [`NULL`][base::NULL] if the request fails.
#'
#' @references
#' [ConsultaProvincia](`r ovcurl("prov")`).
#'
#' @seealso
#' [catr_ovc_get_cod_munic()] uses a province code as `cpro` to look up
#' municipality codes.
#'
#' @family search_tools
#' @family ovc_services
#' @concept ovccallejero_services
#'
#' @encoding UTF-8
#' @export
#'
#' @examplesIf run_example()
#' \donttest{
#' catr_ovc_get_cod_provinces()
#' }
catr_ovc_get_cod_provinces <- function(verbose = FALSE) {
  # Build the query URL.
  api_entry <- ovc_base_url(
    "/ovcswlocalizacionrc/ovccallejerocodigos.asmx/ConsultaProvincia?"
  )

  # Extract results.
  content_list <- ovc_get_xml(api_entry, verbose = verbose)
  if (is.null(content_list)) {
    return(NULL)
  }

  res <- content_list[["consulta_provinciero"]][["provinciero"]]
  ovc_as_tibble_rows(res)
}

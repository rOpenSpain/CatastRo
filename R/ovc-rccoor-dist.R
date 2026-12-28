#' OVCCoordenadas: Find cadastral references near coordinates
#'
#' @description
#' Query the OVCCoordenadas
#' [Consulta RCCOOR Distancia](`r ovcurl("RCCOORD")`) service to retrieve
#' cadastral references near a pair of coordinates. If no exact match is found,
#' the API searches a square with sides of 50 meters, centered on the requested
#' coordinates.
#'
#' @details
#' `r ovc_coordinate_details(include_ine = TRUE)`
#'
#' @param lat Y coordinate for the query, expressed in the SRS/CRS defined by
#'   `srs`. For geographic coordinates, this is the latitude.
#' @param lon X coordinate for the query, expressed in the SRS/CRS defined by
#'   `srs`. For geographic coordinates, this is the longitude.
#' @inheritParams catr_ovc_get_cpmrc
#'
#' @inherit catr_ovc_get_cpmrc return
#'
#' @references
#' [Consulta RCCOOR Distancia](`r ovcurl("RCCOORD")`).
#'
#' @inherit catr_ovc_get_cpmrc seealso
#'
#' @seealso
#' [catr_ovc_get_rccoor()] looks up the cadastral reference at the exact
#' coordinates.
#' [catr_wfs_get_parcels_parcel()] retrieves parcel geometries using the
#' returned cadastral references.
#'
#' @family cadastral_references
#' @family ovc_services
#' @concept ovccoordenadas_services
#'
#' @encoding UTF-8
#' @export
#'
#' @examplesIf run_example()
#' \donttest{
#' catr_ovc_get_rccoor_distancia(
#'   lat = 40.963200,
#'   lon = -5.671420,
#'   srs = 4326
#' )
#' }
catr_ovc_get_rccoor_distancia <- function(
  lat,
  lon,
  srs = 4326,
  verbose = FALSE
) {
  # Validate arguments.
  lat <- validate_coordinate_arg(lat)
  lon <- validate_coordinate_arg(lon)

  srs <- ovc_validate_srs(srs)

  # Build the query URL.
  api_entry <- ovc_base_url(paste0(
    "OVCSWLocalizacionRC/OVCCoordenadas.asmx/Consulta_RCCOOR_Distancia?",
    "SRS=&Coordenada_X=&Coordenada_Y="
  ))

  api_entry <- httr2::url_modify_query(
    api_entry,
    SRS = srs,
    Coordenada_X = lon,
    Coordenada_Y = lat
  )

  # Extract results.
  content_list <- ovc_get_xml(api_entry, verbose = verbose)
  if (is.null(content_list)) {
    return(NULL)
  }

  # Check for API-level errors.
  err <- content_list[["consulta_coordenadas_distancias"]]
  if (ovc_has_error(err)) {
    ovc_report_error(err)
    return(dplyr::tibble(
      geo.xcen = lon,
      geo.ycen = lat,
      geo.srs = srs
    ))
  }

  # nolint start
  res <- content_list[["consulta_coordenadas_distancias"]][[
    "coordenadas_distancias"
  ]][["coordd"]]
  # nolint end

  # Extract overall query information.
  overall <- unlist(res["geo"])
  overall <- ovc_as_tibble_row(overall)

  # Extract cadastral reference information.
  rc <- res[["lpcd"]]

  if (is.null(rc)) {
    cli::cli_alert_warning("The query returned no cadastral references.")
    return(overall)
  }

  rc_all <- ovc_as_tibble_rows(rc)

  # Build additional cadastral reference, address and municipality fields.
  rc_help <- dplyr::bind_cols(
    ovc_ref_address(rc_all),
    dplyr::tibble(cmun_ine = paste0(rc_all$dt.loine.cp, rc_all$dt.loine.cm))
  )

  # Join helper fields and the raw API response.
  out <- dplyr::bind_cols(overall, rc_help, rc_all)

  ovc_numeric_coords(out)
}

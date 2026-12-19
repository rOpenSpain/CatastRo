# OVCCoordenadas: Find cadastral references near coordinates

Query the OVCCoordenadas [Consulta RCCOOR
Distancia](https://ovc.catastro.meh.es/ovcservweb/ovcswlocalizacionrc/ovccoordenadas.asmx?op=Consulta_RCCOOR_Distancia)
service to retrieve cadastral references near a pair of coordinates. If
no exact match is found, the API searches a square with sides of 50
meters, centered on the requested coordinates.

## Usage

``` r
catr_ovc_get_rccoor_distancia(lat, lon, srs = 4326, verbose = FALSE)
```

## Arguments

- lat:

  Y coordinate for the query, expressed in the SRS/CRS defined by `srs`.
  For geographic coordinates, this is the latitude.

- lon:

  X coordinate for the query, expressed in the SRS/CRS defined by `srs`.
  For geographic coordinates, this is the longitude.

- srs:

  SRS/CRS to use in the query. To see allowed values, use
  [catr_srs_values](https://ropenspain.github.io/CatastRo/dev/reference/catr_srs_values.md),
  specifically the `ovc_service` column.

- verbose:

  Logical. Whether to display informational messages.

## Value

A [tibble](https://tibble.tidyverse.org/reference/tbl_df-class.html) as
described in **Details**. Returns
[`NULL`](https://rdrr.io/r/base/NULL.html) if the request fails.

## Details

If the API returns no results or reports an error, the result is a
[tibble](https://tibble.tidyverse.org/reference/tbl_df-class.html)
containing only query information.

On a successful query, this function returns a tibble with one row per
cadastral reference, including the following columns:

- `geo.xcen`, `geo.ycen`, `geo.srs`: Input arguments of the query.

- `refcat`: Cadastral reference.

- `address`: Address as recorded in the Spanish Cadastre.

- `cmun_ine`: Full five-digit INE municipality code, combining the
  province and municipality codes (National Statistics Institute).

- `dis`: Distance from the cadastral reference to the queried point.

- Remaining fields: See the API documentation.

## References

[Consulta RCCOOR
Distancia](https://ovc.catastro.meh.es/ovcservweb/ovcswlocalizacionrc/ovccoordenadas.asmx?op=Consulta_RCCOOR_Distancia).

## See also

[`catr_ovc_get_rccoor()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_ovc_get_rccoor.md)
looks up the cadastral reference at the exact coordinates.
[`catr_wfs_get_parcels_parcel()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_wfs_get_parcels.md)
retrieves parcel geometries using the returned cadastral references.

Work with cadastral references:
[`catr_ovc_get_cpmrc()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_ovc_get_cpmrc.md),
[`catr_ovc_get_rccoor()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_ovc_get_rccoor.md)

Query OVC web services:
[`catr_ovc_get_cod_munic()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_ovc_get_cod_munic.md),
[`catr_ovc_get_cod_provinces()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_ovc_get_cod_provinces.md),
[`catr_ovc_get_cpmrc()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_ovc_get_cpmrc.md),
[`catr_ovc_get_rccoor()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_ovc_get_rccoor.md)

## Examples

``` r
# \donttest{
catr_ovc_get_rccoor_distancia(
  lat = 40.963200,
  lon = -5.671420,
  srs = 4326
)
#> ✖ The request could not be completed.
#> ! Failed to perform HTTP request. Caused by error in `curl::curl_fetch_memory()`: ! Timeout was reached [ovc.catastro.meh.es]: Operation timed out after 600000 milliseconds with 0 bytes received
#> Returning `NULL` because the request failed.
#> NULL
# }
```

# Query WFS INSPIRE services

Build and run a WFS INSPIRE request. This function supports the
package's WFS functions and is also available for querying other
cadastral or INSPIRE resources.

## Usage

``` r
inspire_wfs_get(
  scheme = "https",
  hostname = "ovc.catastro.meh.es",
  path = "INSPIRE/wfsCP.aspx",
  query = list(),
  cache_dir = NULL,
  verbose = FALSE
)
```

## Arguments

- scheme:

  Character string specifying the protocol used to access the resource.

- hostname:

  Character string specifying the resource host.

- path:

  Character string specifying the resource path on the host.

- query:

  Named list of query parameters and their values.

- cache_dir:

  Path to a cache directory. If `NULL` or `FALSE`, the function stores
  cached files in a temporary directory. See
  [`base::tempdir()`](https://rdrr.io/r/base/tempfile.html).

- verbose:

  Logical. Whether to display informational messages.

## Value

A [character](https://rdrr.io/r/base/character.html) string containing
the downloaded file path. Returns
[`NULL`](https://rdrr.io/r/base/NULL.html) if the request fails.

## Details

This function constructs a request URL from its components, downloads
the result to the cache directory and reports WFS exceptions. See
**Examples**.

## See also

Query WFS INSPIRE services:
[`catr_wfs_get_address_bbox()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_wfs_get_address.md),
[`catr_wfs_get_buildings_bbox()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_wfs_get_buildings.md),
[`catr_wfs_get_parcels_bbox()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_wfs_get_parcels.md)

## Examples

``` r
# Access the Cadastre of Navarre.
# See also https://ropenspain.github.io/CatastRoNav/

file_local <- inspire_wfs_get(
  hostname = "inspire.navarra.es",
  path = "services/BU/wfs",
  query = list(
    service = "WFS",
    request = "getfeature",
    typenames = "BU:Building",
    bbox = "609800,4740100,611000,4741300",
    SRSNAME = "EPSG:25830"
  )
)
#> ✖ The download request could not be completed.
#> ! Failed to perform HTTP request. Caused by error in `curl::curl_fetch_memory()`: ! Timeout was reached [inspire.navarra.es]: Failed to connect to inspire.navarra.es port 443 after 136605 ms: Could not connect to server
#> Returning `NULL` because the download failed.

if (!is.null(file_local)) {
  pamp <- sf::read_sf(file_local)

  if (requireNamespace("ggplot2", quietly = TRUE)) {
    library(ggplot2)
    ggplot(pamp) +
      geom_sf()
  }
}
```

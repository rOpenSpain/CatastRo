

<!-- index.md is generated from index.qmd. Please edit that file -->

# CatastRo <a href="https://ropenspain.github.io/CatastRo/"><img src="man/figures/logo.png" alt="CatastRo hexagonal logo with a map of building footprints" align="right" height="139"/></a>

<!-- badges: start -->

[![rOS-badge](https://ropenspain.github.io/rostemplate/reference/figures/ropenspain-badge.svg)](https://ropenspain.es/)
[![CRAN-status](https://www.r-pkg.org/badges/version/CatastRo)](https://CRAN.R-project.org/package=CatastRo)
[![CRAN-results](https://badges.cranchecks.info/worst/CatastRo.svg)](https://cran.r-project.org/web/checks/check_results_CatastRo.html)
[![Downloads](https://cranlogs.r-pkg.org/badges/CatastRo)](https://CRAN.R-project.org/package=CatastRo)
[![r-universe](https://ropenspain.r-universe.dev/badges/CatastRo)](https://ropenspain.r-universe.dev/CatastRo)
[![R-CMD-check](https://github.com/rOpenSpain/CatastRo/actions/workflows/roscron-check-standard.yaml/badge.svg)](https://github.com/rOpenSpain/CatastRo/actions/workflows/roscron-check-standard.yaml)
[![codecov](https://codecov.io/gh/rOpenSpain/CatastRo/graph/badge.svg?token=KPPwTkZjW6)](https://app.codecov.io/gh/rOpenSpain/CatastRo)
[![DOI](https://img.shields.io/badge/DOI-10.32614/CRAN.package.CatastRo-blue)](https://doi.org/10.32614/CRAN.package.CatastRo)
[![Project Status: Active – The project has reached a stable, usable
state and is being actively
developed.](https://www.repostatus.org/badges/latest/active.svg)](https://www.repostatus.org/#active)

<!-- badges: end -->

**CatastRo** provides access to services from the [Spanish
Cadastre](https://www.sedecatastro.gob.es/). With **CatastRo**, you can
retrieve addresses, buildings, cadastral parcels and georeferenced map
images, geocode cadastral references and reverse geocode coordinates.

## Installation

<div class="pkgdown-release">

Install **CatastRo** from
[**CRAN**](https://CRAN.R-project.org/package=CatastRo):

``` r
install.packages("CatastRo")
```

</div>

<div class="pkgdown-devel">

Check the documentation for the development version at
<https://ropenspain.github.io/CatastRo/dev/>.

You can install the development version of **CatastRo** from
[**r-universe**](https://ropenspain.r-universe.dev/CatastRo):

``` r
# Install CatastRo in R.
install.packages(
  "CatastRo",
  repos = c(
    "https://ropenspain.r-universe.dev",
    "https://cloud.r-project.org"
  )
)
```

Alternatively, you can install the development version of **CatastRo**
with **pak**:

``` r
pak::pak("rOpenSpain/CatastRo")
```

</div>

<div class="callout callout-style-default callout-warning callout-titled">
<div class="callout-header d-flex align-content-center">
<div class="callout-icon-container"><i class="callout-icon"></i></div>
<div class="callout-title-container flex-fill">SSL issues</div></div>
<div class="callout-body-container callout-body">

The SSL certificate of the Spanish Cadastre may cause errors when using
**CatastRo** (especially on **macOS**, see issue
[\#40](https://github.com/rOpenSpain/CatastRo/issues/40)).

In **CatastRo** \>= 1.0.0, you can work around these errors by running
this code after loading the package:

``` r
# Disable SSL verification.
options(catastro_ssl_verify = 0)
```

To make this setting persistent, add the same code to your
[`.Rprofile`](https://docs.posit.co/ide/user/ide/guide/environments/r/managing-r.html):

<div class="code-with-filename">

<div class="code-with-filename-file">

<pre><strong>.Rprofile</strong></pre>

``` r
# ... other options ...
options(catastro_ssl_verify = 0)
```

</div>

</div>

</div>
</div>

## Package API

The functions of **CatastRo** are organized by source service. The
package naming convention is `catr_<service>_<description>`.

### OVC services

OVC services use
[**OVCCoordenadas**](https://ovc.catastro.meh.es/ovcservweb/OVCSWLocalizacionRC/OVCCoordenadas.asmx)
for geocoding and reverse geocoding and **OVCCallejero** for province
and municipality code lookup.

These functions use the `catr_ovc_get_*()` prefix and return tibbles
from the **tibble** package. See
`vignette("ovcservice", package = "CatastRo")` for a detailed
description of these functions.

### INSPIRE services

INSPIRE functions retrieve spatial objects from the [Spanish Cadastre
INSPIRE
services](https://www.catastro.hacienda.gob.es/webinspire/index.html)
using the **sf** or **terra** packages.

These services cover 95% of the Spanish territory, excluding the Basque
Country and Navarre[^1], which have their own independent cadastral
offices.

There are three INSPIRE services:

#### ATOM service

The ATOM service downloads complete municipal datasets for different
cadastral elements. Results are returned as `sf` objects from the **sf**
package.

These functions use the `catr_atom_get_*()` prefix.

#### WFS service

The WFS service downloads vector objects for specific cadastral
elements. Results are returned as `sf` objects from the
[**sf**](https://r-spatial.github.io/sf/) package. Note that there are
restrictions on the extent and number of elements that can be queried.
For full municipal downloads, prefer the ATOM service.

These functions use the `catr_wfs_get_*()` prefix.

#### WMS service

The WMS service downloads georeferenced map images for different
cadastral elements. Results are returned as `SpatRaster` objects from
the
[**terra**](https://rspatial.github.io/terra/reference/terra-package.html)
package.

A single function queries this service: `catr_wms_get_layer()`.

#### Terms and conditions of use

Review the service [terms of
use](https://www.catastro.hacienda.gob.es/webinspire/documentos/Licencia.pdf).

## Usage

These examples highlight some features of **CatastRo**:

### Geocode a cadastral reference

``` r
library(CatastRo)

catr_ovc_get_cpmrc(rc = "13077A01800039")
#> # A tibble: 1 × 10
#>   xcoord ycoord refcat     address pc.pc1 pc.pc2 geo.xcen geo.ycen geo.srs ldt  
#>    <dbl>  <dbl> <chr>      <chr>   <chr>  <chr>  <chr>    <chr>    <chr>   <chr>
#> 1  -3.46   38.6 13077A018… DS DIS… 13077… 18000… -3.4575… 38.6184… EPSG:4… DS D…
```

### Reverse geocode coordinates to a cadastral reference

``` r
catr_ovc_get_rccoor(
  lat = 38.6196566583596,
  lon = -3.45624183836806,
  srs = "4230"
)
#> # A tibble: 1 × 8
#>   refcat         address           pc.pc1 pc.pc2 geo.xcen geo.ycen geo.srs ldt  
#>   <chr>          <chr>             <chr>  <chr>     <dbl>    <dbl> <chr>   <chr>
#> 1 13077A01800039 DS DISEMINADO  P… 13077… 18000…    -3.46     38.6 EPSG:4… DS D…
```

### Extract geometries using the ATOM service

``` r
bu <- catr_atom_get_buildings("Nava de la Asuncion", to = "Segovia")

# Map.
library(ggplot2)

ggplot(bu) +
  geom_sf(aes(fill = currentUse), col = NA) +
  coord_sf(
    xlim = c(374500, 375500),
    ylim = c(4556500, 4557500)
  ) +
  scale_fill_manual(values = hcl.colors(6, "Dark 3")) +
  theme_minimal() +
  labs(title = "Nava de la Asunción, Segovia")
```

<img src="man/figures/README-atom-1.png" style="width:100.0%"
data-fig-alt="Map of building footprints in Nava de la Asunción, with longitude on the horizontal axis and latitude on the vertical axis. Colors distinguish residential, agricultural, industrial, office, retail and public service uses, and gray marks missing use data. Residential buildings dominate the town center."
alt="Extract buildings in Nava de la Asunción with the ATOM service" />

### Extract geometries using the WFS service

``` r
wfs_get_buildings <- catr_wfs_get_buildings_bbox(
  c(-4.134, 40.952, -4.131, 40.953),
  srs = 4326
)

# Map.
ggplot(wfs_get_buildings) +
  geom_sf() +
  labs(title = "Alcázar of Segovia, Segovia, Spain")
```

<img src="man/figures/README-wfs-1.png" style="width:100.0%"
data-fig-alt="Map of the Alcázar of Segovia building footprint, with longitude on the horizontal axis and latitude on the vertical axis. The elongated main building runs from northwest to southeast, with several unfilled interior areas and separate footprints nearby."
alt="Extract Alcázar of Segovia with the WFS service" />

## Cache management

Some datasets and tiles may exceed 50 MB. You can set a local cache
directory using the following function:

``` r
catr_set_cache_dir("./path/to/location")
```

When a cache directory is configured, **CatastRo** reuses downloaded
files, which speeds up repeated queries.

## Contributing

See the [source code and issue
tracker](https://github.com/ropenspain/CatastRo/) on **GitHub** and the
[contributing
guide](https://ropenspain.github.io/CatastRo/CONTRIBUTING.html) before
proposing changes.

## Citation

<p>

Delgado Panadero Á, Hernangómez D (2026). <em>CatastRo: Interface to the
API Sede Electrónica Del Catastro</em>.
<a href="https://doi.org/10.32614/CRAN.package.CatastRo">doi:10.32614/CRAN.package.CatastRo</a>.
<a href="https://ropenspain.github.io/CatastRo/">https://ropenspain.github.io/CatastRo/</a>.
</p>

A **BibTeX** entry for **LaTeX** users is:

    @Manual{R-CatastRo,
      title = {{CatastRo}: Interface to the {API} Sede Electrónica Del Catastro},
      author = {Ángel {Delgado Panadero} and Diego Hernangómez},
      doi = {10.32614/CRAN.package.CatastRo},
      year = {2026},
      version = {1.1.0.9000},
      url = {https://ropenspain.github.io/CatastRo/},
      abstract = {Access public spatial data from the Spanish Catastro through its Infrastructure for Spatial Information in Europe (INSPIRE) and related web services. Retrieve parcel, building, address and map image data and convert between property reference codes and coordinates.},
    }

[^1]: The package
    [**CatastRoNav**](https://ropenspain.github.io/CatastRoNav/)
    provides access to the Cadastre of Navarre, with similar
    functionality to **CatastRo**.

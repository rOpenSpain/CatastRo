# Changelog

## CatastRo (development version)

- The minimum required **R** version is now 4.2.0.
- [`catr_atom_get_address()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_atom_get_address.md),
  [`catr_atom_get_buildings()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_atom_get_buildings.md)
  and
  [`catr_atom_get_parcels()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_atom_get_parcels.md)
  now return `NULL` when the territorial office index download fails.
- [`catr_wfs_get_address_bbox()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_wfs_get_address.md),
  [`catr_wfs_get_buildings_bbox()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_wfs_get_buildings.md)
  and
  [`catr_wfs_get_parcels_bbox()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_wfs_get_parcels.md)
  now preserve the coordinate reference system of spatial inputs even
  when `srs` is supplied.
- [`inspire_wfs_get()`](https://ropenspain.github.io/CatastRo/dev/reference/inspire_wfs_get.md)
  now reports WFS exceptions with XML namespace prefixes and removes the
  failed response from the cache.

## CatastRo 1.1.0

CRAN release: 2026-10-05

- The reference index now groups functions by Spanish Cadastre service,
  alongside the existing task-based sections.
- CLI messages now display braces in paths, URLs and argument values
  literally.
- **CatastRo** users can now configure HTTP timeout and SSL verification
  with the `CATASTRO_TIMEOUT` and `CATASTRO_SSL_VERIFY` environment
  variables. The existing `catastro_timeout` and `catastro_ssl_verify`
  options still take precedence
  ([\#82](https://github.com/rOpenSpain/CatastRo/issues/82)).
- **CatastRo** now preserves existing cached files when a refresh fails
  and validates required query values before making a request.
- `catr_atom_get_*()` functions now respect exact territorial office
  matches, propagate cache refresh options and preserve the update date
  of each ATOM entry.
- [`catr_atom_search_munic()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_atom_search_munic.md)
  now filters results when `to` matches exactly one territorial office.
- [`catr_clear_cache()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_clear_cache.md)
  now reports incomplete deletions instead of announcing success when
  files remain.
- [`catr_ovc_get_rccoor()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_ovc_get_rccoor.md)
  now preserves the correct X and Y coordinates when the API returns an
  error.
- [`catr_ovc_get_rccoor_distancia()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_ovc_get_rccoor_distancia.md)
  now reports API errors and returns the queried coordinates and SRS.

## CatastRo 1.0.2

CRAN release: 2026-06-03

- Improve internal maintenance, **cli** messages, **roxygen2** metadata
  and package documentation.

## CatastRo 1.0.1

CRAN release: 2026-04-27

- Improve documentation for cache behavior, INSPIRE services and OVC
  reference data.

## CatastRo 1.0.0

CRAN release: 2026-02-23

This major release introduces a full overhaul of the codebase and test
suite. All requests now use **httr2**. Cached files are organized into
topic-based subdirectories for easier management.

> Because of internal changes, **existing caches are not compatible**
> with this release and must be rebuilt.

Persistent cache directories now use
[`tools::R_user_dir()`](https://rdrr.io/r/tools/userdir.html) instead of
[`rappdirs::user_config_dir()`](https://rappdirs.r-lib.org/reference/user_data_dir.html).
If you already have a cache directory, **CatastRo** displays a one-time
migration message.

The package now requires **R** ≥ 4.1.0 and dependency updates improve
both performance and maintainability. Data retrieval functions return
tidy objects (tibbles, `sf` objects with tibble data or `SpatRaster`
objects).

### Major changes

- Minimum required **R** version is now 4.1.0.
- Refactor the code and test suite to improve stability.
- Switch API requests to **httr2**.
- Add new options, especially for **macOS** and **Linux** users:
  - On SSL errors, use `options(catastro_ssl_verify = 0)` to disable SSL
    verification.
  - Query timeout can be controlled with
    `options(catastro_timeout = 300)` (default value). Check
    [`httr2::req_timeout()`](https://httr2.r-lib.org/reference/req_timeout.html)
    for details.
- Reorganize the cache into topic-based subdirectories.

> **Note:** Previous caches must be recreated.

#### Compatibility and performance

- Require **R** ≥ 4.1.0.
- Update dependencies:
  - Add: **cli**, **lifecycle** and **withr**.
  - Remove: **png** and **slippymath**.
- Return tidy objects consistently.
- Migrate the vignette engine to **Quarto**.

### Deprecations

- The `cache` argument is deprecated in all functions.

### New features

- Add
  [`inspire_wfs_get()`](https://ropenspain.github.io/CatastRo/dev/reference/inspire_wfs_get.md),
  a general function that downloads data from any INSPIRE-based service
  endpoint.

### Other updates

- Review and improve documentation.
- Rewrite the full test suite.
- Use **cli** for all messages.

## CatastRo 0.4.1

CRAN release: 2025-03-24

- Update documentation and URLs.

## CatastRo 0.4.0

CRAN release: 2024-06-02

- Update entry points
  ([\#53](https://github.com/rOpenSpain/CatastRo/issues/53)).

## CatastRo 0.3.1

CRAN release: 2024-04-12

- Migrate from **httr** to **httr2**
  ([\#44](https://github.com/rOpenSpain/CatastRo/issues/44)), with no
  visible change for users.
- Improve documentation.

## CatastRo 0.3.0

CRAN release: 2024-01-18

- Update documentation and tests.
- [`catr_atom_get_address()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_atom_get_address.md)
  also returns the names of the streets (layer `"ThoroughfareName"` of
  the `*.gml` file). The new fields are named with the prefix
  `tfname_*`.
- Add a helper function for detecting `cache_dir`:
  [`catr_detect_cache_dir()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_set_cache_dir.md).

## CatastRo 0.2.3

CRAN release: 2023-01-08

- Update documentation and package maintenance files.
- [`catr_wms_get_layer()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_wms_get_layer.md)
  is now compatible with **mapSpain** (\>= 0.7.0).

## CatastRo 0.2.2

CRAN release: 2022-05-27

- Add **tidyterra** to `Suggests`.
- [`catr_clear_cache()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_clear_cache.md)
  now has `config = FALSE` as the default.
- [`catr_get_code_from_coords()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_get_code_from_coords.md)
  now handles `sfc` objects
  ([\#26](https://github.com/rOpenSpain/CatastRo/issues/26)).

## CatastRo 0.2.1

CRAN release: 2022-03-08

- Fix **CRAN** tests.

## CatastRo 0.2.0

CRAN release: 2022-02-28

**Overall revamp of the package. Major changes to the API.**

- Add **ATOM INSPIRE** capabilities:
  - Addresses:
    [`catr_atom_get_address()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_atom_get_address.md),
    [`catr_atom_get_address_db_all()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_atom_get_address_db.md).
  - Cadastral parcels:
    [`catr_atom_get_parcels()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_atom_get_parcels.md),
    [`catr_atom_get_parcels_db_all()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_atom_get_parcels_db.md).
  - Buildings:
    [`catr_atom_get_buildings()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_atom_get_buildings.md),
    [`catr_atom_get_buildings_db_all()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_atom_get_buildings_db.md).
- Add **WFS INSPIRE** capabilities:
  - Addresses:
    [`catr_wfs_get_address_bbox()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_wfs_get_address.md),
    [`catr_wfs_get_address_codvia()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_wfs_get_address.md),
    [`catr_wfs_get_address_postalcode()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_wfs_get_address.md),
    [`catr_wfs_get_address_rc()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_wfs_get_address.md).
  - Cadastral parcels:
    [`catr_wfs_get_parcels_neigh_parcel()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_wfs_get_parcels.md),
    [`catr_wfs_get_parcels_parcel()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_wfs_get_parcels.md),
    [`catr_wfs_get_parcels_parcel_zoning()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_wfs_get_parcels.md),
    [`catr_wfs_get_parcels_zoning()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_wfs_get_parcels.md).
  - Buildings:
    [`catr_wfs_get_buildings_bbox()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_wfs_get_buildings.md),
    [`catr_wfs_get_buildings_rc()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_wfs_get_buildings.md).
- Add **WMS INSPIRE** capabilities:
  [`catr_wms_get_layer()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_wms_get_layer.md).
- Add a new interface for **OVC services**. Deprecated previous
  functions in favor of the new API:
  - The new SRS reference dataset in
    [`?catr_srs_values`](https://ropenspain.github.io/CatastRo/dev/reference/catr_srs_values.md)
    replaces `coordinates`.
  - [`catr_ovc_get_rccoor_distancia()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_ovc_get_rccoor_distancia.md)
    replaces `near_rc()`.
  - [`catr_ovc_get_rccoor()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_ovc_get_rccoor.md)
    replaces `get_rc()`.
  - [`catr_ovc_get_cpmrc()`](https://ropenspain.github.io/CatastRo/dev/reference/catr_ovc_get_cpmrc.md)
    replaces `get_coor()`.
- Add
  [precomputed](https://ropensci.org/blog/2019/12/08/precompute-vignettes/)
  vignettes.

## CatastRo 0.1.0

- Initial release.

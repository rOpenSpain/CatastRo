test_that("wfs_get_bbox() converts bounding boxes to spatial features", {
  expect_snapshot(error = TRUE, wfs_get_bbox(c(1, 2)))
  expect_snapshot(error = TRUE, wfs_get_bbox(c(1, 2, 3, 4)))
  expect_silent(ok <- wfs_get_bbox(c(1, 1, 1, 1), srs = 4326))
  expect_s3_class(ok, "bbox")

  expect_equal(sf::st_crs(ok)$epsg, 3857)

  expect_type(as.vector(ok), "double")
  expect_length(ok, 4)
  expect_identical(ok, wfs_get_bbox(sf::st_as_sfc(ok)))

  # Trigger limit
  buf <- c(0, 0, 10000, 10000)
  class(buf) <- "bbox"
  buf <- sf::st_as_sfc(buf)
  buf <- sf::st_set_crs(buf, 3857)
  expect_snapshot(wfs_get_bbox(buf, limit_km2 = 1))

  # Check transformation to another SRS.
  geobox <- c(1, 1, 2, 1)
  another <- wfs_get_bbox(geobox, srs = 4326, srs_dest = 25830)
  merc <- wfs_get_bbox(geobox, srs = 4326, srs_dest = 3857)

  expect_false(any(another == merc))
})

test_that("wfs_read_stored_query() reads local WFS results", {
  cdir <- withr::local_tempdir(pattern = "wfs_stored_query")
  local_mocked_bindings(inspire_wfs_get = function(...) {
    out <- file.path(cdir, "stored.gpkg")
    sfobj <- sf::st_sf(
      id = 1,
      geometry = sf::st_sfc(sf::st_point(c(1, 1)), crs = 25829)
    )
    sf::st_write(sfobj, out, quiet = TRUE)
    out
  })

  out <- wfs_read_stored_query(
    path = "INSPIRE/wfsBU.aspx",
    query = list(request = "getfeature"),
    srs = 25829
  )

  expect_s3_class(out, "sf")
  expect_equal(sf::st_crs(out)$epsg, 25829)
})

test_that("wfs_read_stored_query() returns NULL when downloads fail", {
  local_mocked_bindings(inspire_wfs_get = function(...) NULL)

  expect_null(wfs_read_stored_query(
    path = "INSPIRE/wfsBU.aspx",
    query = list(request = "getfeature")
  ))
})

test_that("wfs_read_bbox_query() reads and transforms local WFS results", {
  cdir <- withr::local_tempdir(pattern = "wfs_bbox_query")
  local_mocked_bindings(inspire_wfs_get = function(...) {
    out <- file.path(cdir, "bbox.gpkg")
    sfobj <- sf::st_sf(
      id = 1,
      geometry = sf::st_sfc(sf::st_point(c(760926, 4019259)), crs = 25830)
    )
    sf::st_write(sfobj, out, quiet = TRUE)
    out
  })

  bbox <- c(760926, 4019259, 761155, 4019366)
  class(bbox) <- "bbox"
  bbox <- bbox |>
    sf::st_as_sfc() |>
    sf::st_set_crs(25829)

  out <- wfs_read_bbox_query(
    x = bbox,
    path = "INSPIRE/wfsBU.aspx",
    typenames = "BU.BUILDING",
    limit_km2 = 1
  )

  expect_s3_class(out, "sf")
  expect_equal(sf::st_crs(out)$epsg, 25829)

  out <- catr_wfs_get_address_bbox(sf::st_sf(geometry = bbox), srs = 25830)
  expect_equal(sf::st_crs(out), sf::st_crs(bbox))
})

test_that("wfs_read_bbox_query() returns NULL when downloads fail", {
  local_mocked_bindings(inspire_wfs_get = function(...) NULL)

  expect_null(wfs_read_bbox_query(
    x = c(760926, 4019259, 761155, 4019366),
    srs = 25829,
    path = "INSPIRE/wfsBU.aspx",
    typenames = "BU.BUILDING",
    limit_km2 = 1
  ))
})

test_that("inspire_wfs_get() returns NULL when offline", {
  local_mocked_bindings(is_online_fun = function(...) {
    FALSE
  })

  cdir <- withr::local_tempdir(pattern = "wfs_inspire_cache")
  expect_snapshot(
    fend <- inspire_wfs_get(
      path = "INSPIRE/wfsBU.aspx",
      cache_dir = cdir,
      query = list(
        request = "getfeature",
        Typenames = "BU.BUILDING",
        SRSname = 25829,
        bbox = "742438,4046840,742613,4046970"
      )
    )
  )
  expect_null(fend)
  expect_length(list.files(cdir, recursive = TRUE), 0)
})

test_that("inspire_wfs_get() returns NULL after an HTTP 404", {
  cdir <- withr::local_tempdir(pattern = "wfs_inspire_cache")

  local_mocked_bindings(
    is_online_fun = function(...) TRUE,
    is_404 = function(...) TRUE
  )

  expect_message(
    s <- inspire_wfs_get(
      path = "INSPIRE/wfsBU.aspx",
      cache_dir = cdir,
      query = list(
        request = "getfeature",
        Typenames = "BU.BUILDING",
        SRSname = 25829,
        bbox = "742438,4046840,742613,4046970"
      )
    ),
    "HTTP error"
  )
  expect_null(s)

  local_mocked_bindings(is_404 = function(...) {
    FALSE
  })

  local_mocked_bindings(download_url = function(
    url,
    name,
    cache_dir,
    subdir,
    ...
  ) {
    out <- file.path(cache_dir, subdir, name)
    dir.create(dirname(out), recursive = TRUE, showWarnings = FALSE)
    sfobj <- sf::st_sf(
      id = 1,
      geometry = sf::st_sfc(sf::st_point(c(742438, 4046840)), crs = 25829)
    )
    sf::st_write(sfobj, out, quiet = TRUE)
    out
  })

  expect_silent(
    s <- inspire_wfs_get(
      path = "INSPIRE/wfsBU.aspx",
      cache_dir = cdir,
      query = list(
        request = "getfeature",
        Typenames = "BU.BUILDING",
        SRSname = 25829,
        bbox = "742438,4046840,742613,4046970"
      )
    )
  )
  expect_length(s, 1)
  expect_type(s, "character")
  expect_true(file.exists(s))
  expect_silent(tosf <- sf::read_sf(s))
  expect_s3_class(tosf, "sf")
})

test_that("inspire_wfs_get() reports WFS service exceptions", {
  cdir <- withr::local_tempdir(pattern = "wfs_inspire_cache")

  local_mocked_bindings(download_url = function(
    url,
    name,
    cache_dir,
    subdir,
    ...
  ) {
    out <- file.path(cache_dir, subdir, name)
    dir.create(dirname(out), recursive = TRUE, showWarnings = FALSE)
    writeLines(
      c(
        "<?xml version=\"1.0\" encoding=\"UTF-8\"?>",
        "<ExceptionReport>",
        "  <Exception>",
        "    <ExceptionText>Bad WFS query.</ExceptionText>",
        "  </Exception>",
        "</ExceptionReport>"
      ),
      out
    )
    out
  })

  expect_message(
    s <- inspire_wfs_get(
      path = "INSPIRE/wfsBU.aspx",
      cache_dir = cdir,
      query = list(
        request = "getfeatureaa",
        Typenames = "BU.BUILDING",
        SRSname = 25829,
        bbox = "742438,4046840,742613,4046970"
      )
    ),
    "WFS query returned an exception"
  )
  expect_null(s)
})

test_that("inspire_wfs_get() reports and removes namespaced exceptions", {
  file <- withr::local_tempfile(
    fileext = ".gml",
    lines = c(
      "<?xml version='1.0'?>",
      rep("<!-- metadata -->", 20),
      "<ows:ExceptionReport xmlns:ows='http://www.opengis.net/ows/1.1'>",
      "  <ows:Exception>",
      "    <ows:ExceptionText>Invalid layer</ows:ExceptionText>",
      "  </ows:Exception>",
      "</ows:ExceptionReport>"
    )
  )
  local_mocked_bindings(download_url = function(...) file)

  expect_message(
    out <- inspire_wfs_get(query = list(request = "getfeature")),
    "Invalid layer"
  )
  expect_null(out)
  expect_false(file.exists(file))
})

test_that("wfs_exception_report() ignores files without a root exception", {
  no_tags <- withr::local_tempfile(fileext = ".gml", lines = "Plain text")
  expect_null(wfs_exception_report(no_tags))

  nested <- withr::local_tempfile(
    fileext = ".gml",
    lines = "<Results><ExceptionReport/></Results>"
  )
  expect_null(wfs_exception_report(nested))
})

test_that("inspire_wfs_get() rejects invalid query lists", {
  expect_snapshot(
    error = TRUE,
    s <- inspire_wfs_get(path = "INSPIRE/wfsBU.aspx", query = 20)
  )

  expect_snapshot(
    error = TRUE,
    s <- inspire_wfs_get(
      path = "INSPIRE/wfsBU.aspx",
      query = list(20, NA, NULL)
    )
  )
})

test_that("inspire_wfs_get() normalizes query names and SRS values", {
  state <- new.env(parent = emptyenv())
  cdir <- withr::local_tempdir(pattern = "wfs_inspire_cache")
  state$seen <- character()

  local_mocked_bindings(download_url = function(
    url,
    name,
    cache_dir,
    subdir,
    ...
  ) {
    state$seen <- c(state$seen, url)
    out <- file.path(cache_dir, subdir, name)
    dir.create(dirname(out), recursive = TRUE, showWarnings = FALSE)
    sfobj <- sf::st_sf(
      id = 1,
      geometry = sf::st_sfc(sf::st_point(c(742438, 4046840)), crs = 25829)
    )
    sf::st_write(sfobj, out, quiet = TRUE)
    out
  })

  expect_message(
    s <- inspire_wfs_get(
      path = "INSPIRE/wfsBU.aspx",
      cache_dir = cdir,
      query = list(
        request = "getfeature",
        STOREDQUERIE_ID = "GETOTHERBUILDINGBYPARCEL",
        NULL,
        refcat = "9398516VK3799G",
        NA,
        "another one bite the dust",
        srsname = "EPSG::25829"
      ),
      verbose = TRUE
    ),
    "Removed 3 empty or unnamed elements"
  )

  expect_type(s, "character")

  expect_silent(
    s2 <- inspire_wfs_get(
      path = "INSPIRE/wfsBU.aspx",
      cache_dir = cdir,
      query = list(
        request = "getfeature",
        STOREDQUERIE_ID = "GETOTHERBUILDINGBYPARCEL",
        refcat = "9398516VK3799G",
        srsname = 25829
      )
    )
  )

  expect_type(s2, "character")
  expect_length(state$seen, 2)
  expect_match(state$seen[[1]], "srsname=EPSG::25829", fixed = TRUE)
  expect_match(state$seen[[2]], "srsname=EPSG:25829", fixed = TRUE)
})

test_that("inspire_wfs_get() can call the real API", {
  skip_on_cran()
  skip_if_offline()
  skip_on_ci()

  file_local <- inspire_wfs_get(
    path = "INSPIRE/wfsBU.aspx",
    query = list(
      request = "getfeature",
      typenames = "BU.BUILDING",
      bbox = "760926,4019259,761155,4019366",
      SRSNAME = 25829
    )
  )
  expect_type(file_local, "character")
  expect_true(file.exists(file_local))
  unlink(file_local)
})

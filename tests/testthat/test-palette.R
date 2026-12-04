test_that("with_palette changes the colours and restores the previous palette", {
  old <- grDevices::palette()
  colours <- c("orange", "black")

  expect_identical(with_palette(colours, grDevices::palette()), colours)
  expect_identical(grDevices::palette(), old)
})

test_that("local_palette restores the surrounding palette when the scope exits", {
  old <- grDevices::palette()
  outer <- c("orange", "black")
  inner <- c("blue", "white")

  with_palette(outer, {
    local({
      expect_identical(local_palette(inner), outer)
      expect_identical(grDevices::palette(), inner)
    })
    expect_identical(grDevices::palette(), outer)
  })
  expect_identical(grDevices::palette(), old)
})

test_that("palette changes are restored when scoped code errors", {
  old <- grDevices::palette()
  colours <- c("orange", "black")

  expect_error(with_palette(colours, stop("with scope")), "with scope")
  expect_identical(grDevices::palette(), old)

  expect_error(local({
    local_palette(colours)
    stop("local scope")
  }), "local scope")
  expect_identical(grDevices::palette(), old)
})

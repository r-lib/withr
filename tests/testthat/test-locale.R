test_that("with_locale works and resets locales", {
  current <- Sys.getlocale("LC_CTYPE")
  new <- "C"
  with_locale(
    c(LC_CTYPE = new),
    {
      expect_equal(new, Sys.getlocale("LC_CTYPE"))
    }
  )
  expect_equal(current, Sys.getlocale("LC_CTYPE"))
})

test_that("with_locale expands LC_ALL and restores all categories (#119)", {
  cats <- c("LC_COLLATE", "LC_CTYPE", "LC_MONETARY", "LC_TIME")
  current <- vapply(cats, Sys.getlocale, character(1))
  # Use a value that differs from the current locale where possible
  new <- if (all(current == "C")) "POSIX" else "C"

  with_locale(
    c(LC_ALL = "C"),
    expect_equal(unname(vapply(cats, Sys.getlocale, character(1))), rep("C", 4))
  )
  expect_equal(vapply(cats, Sys.getlocale, character(1)), current)
})

test_that("specific categories take precedence over LC_ALL (#119)", {
  cats <- c("LC_COLLATE", "LC_CTYPE", "LC_MONETARY", "LC_TIME")
  current <- vapply(cats, Sys.getlocale, character(1))
  skip_if(all(current == current[[1]]) && current[[1]] != "C" && FALSE)
  other <- Sys.getlocale("LC_CTYPE")
  skip_if(identical(other, "C"), "LC_CTYPE is already `C`")

  # LC_ALL before and after the specific category
  with_locale(
    c(LC_ALL = "C", LC_CTYPE = other),
    {
      expect_equal(Sys.getlocale("LC_CTYPE"), other)
      expect_equal(Sys.getlocale("LC_TIME"), "C")
    }
  )
  with_locale(
    c(LC_CTYPE = other, LC_ALL = "C"),
    {
      expect_equal(Sys.getlocale("LC_CTYPE"), other)
      expect_equal(Sys.getlocale("LC_COLLATE"), "C")
    }
  )
  expect_equal(vapply(cats, Sys.getlocale, character(1)), current)
})

test_that("local_locale accepts LC_ALL (#119)", {
  cats <- c("LC_COLLATE", "LC_CTYPE", "LC_MONETARY", "LC_TIME")
  current <- vapply(cats, Sys.getlocale, character(1))

  local({
    local_locale(c(LC_ALL = "C"))
    expect_equal(unname(vapply(cats, Sys.getlocale, character(1))), rep("C", 4))
  })
  expect_equal(vapply(cats, Sys.getlocale, character(1)), current)

  local({
    local_locale(LC_ALL = "C")
    expect_equal(Sys.getlocale("LC_TIME"), "C")
  })
  expect_equal(vapply(cats, Sys.getlocale, character(1)), current)
})

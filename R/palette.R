#' Graphics colour palette
#'
#' Temporarily change the palette used to interpret numeric colours in plots.
#'
#' @template with
#' @param new A character vector of colours, or `"default"` to select the
#'   default palette. See [grDevices::palette()] for accepted values.
#' @param .local_envir The environment to apply the change to.
#' @seealso [grDevices::palette()]
#' @export
#' @examples
#' with_palette(c("orange", "black"), grDevices::palette())
with_palette <- function(new, code) {
  local_palette(new)
  code
}

#' @rdname with_palette
#' @export
local_palette <- function(new, .local_envir = parent.frame()) {
  old <- grDevices::palette()
  defer(grDevices::palette(old), envir = .local_envir)
  grDevices::palette(new)
  invisible(old)
}

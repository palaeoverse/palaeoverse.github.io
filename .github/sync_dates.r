#!/usr/bin/env Rscript

# Set the `date:` field of every module's .qmd in a clone of palaeoverse/modules
# to the date of the last commit that changed the file. We can't use `last-modified`
# provided by Quarto because it would use the checkout time when the website is
# rendered in CI.
#
# Modules shouldn't have the `date` field, this script adds it based on the last
# file modification date detected by git.
#
# Usage: Rscript path/to/sync_dates.r        (run from the root of the clone)

qmds <- system2("git", c("ls-files", "'*/*.qmd'"), stdout = TRUE)
qmds <- qmds[!startsWith(qmds, "_")]

for (f in qmds) {
  date <- system2(
    "git",
    c("log", "-1", "--format=%cs", "--", shQuote(f)),
    stdout = TRUE
  )
  if (length(date) == 0) {
    next
  }

  lines <- readLines(f, warn = FALSE)
  # only look inside the front matter, so a `date:` line in a code chunk is safe
  delims <- which(lines == "---")
  if (length(delims) < 2 || delims[1] != 1) {
    next
  }
  i <- grep("^date:", lines[seq_len(delims[2])])

  new <- sprintf('date: "%s"', date)
  if (length(i) == 0) {
    lines <- append(lines, new, after = delims[2] - 1)
  } else if (identical(lines[i[1]], new)) {
    next
  } else {
    lines[i[1]] <- new
  }
  writeLines(lines, f)
  message("sync_dates: ", f, " -> ", date)
}

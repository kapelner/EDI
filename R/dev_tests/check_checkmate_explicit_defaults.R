# Static check (v1.0.6-TODO-60; run by scripts/pre-push, ~2 s): flag assertNumeric/assertNumber/assertIntegerish
# calls that leave checkmate's permissive defaults implicit.
#   assertNumeric/assertIntegerish: must name any.missing; assertNumeric must also name finite or both lower and upper.
#   assertNumber: must name finite or both lower and upper.
# A call can opt out with a trailing comment "# checkmate-loose: <why>" on the line before.
files = list.files("R/EDI/R", pattern = "\\.R$", full.names = TRUE)
bad = character()
for (f in files) {
  pd = getParseData(parse(f, keep.source = TRUE))
  src = readLines(f)
  hits = pd[pd$token == "SYMBOL_FUNCTION_CALL" & pd$text %in% c("assertNumeric", "assertNumber", "assertIntegerish"), ]
  for (i in seq_len(nrow(hits))) {
    call_id = pd$parent[pd$id == hits$parent[i]]
    kids = pd[pd$parent == call_id, ]
    named = kids$text[kids$token == "SYMBOL_SUB"]
    fn = hits$text[i]; ln = hits$line1[i]
    call_text = paste(c(substring(src[ln], hits$col1[i]), src[seq_len(max(kids$line2) - ln) + ln]), collapse = " ")
    if (fn %in% c("assertNumeric", "assertNumber") &&
        grepl("^assert(?:Numeric|Number)\\((?:alpha|tau|prob_T|ctrl\\$mc_conf_level),", trimws(call_text), perl = TRUE) &&
        grepl("upper\\s*=\\s*1\\s*-\\s*\\.Machine\\$double\\.eps", call_text, perl = TRUE)) {
      bad = c(bad, sprintf("%s:%d use assert_open_unit_interval() for this bound", basename(f), ln))
    }
    if (ln > 1 && grepl("checkmate-loose:", src[ln - 1])) next
    bounded = all(c("lower", "upper") %in% named)
    need = character()
    if (fn %in% c("assertNumeric", "assertIntegerish") && !"any.missing" %in% named) need = c(need, "any.missing")
    if (fn %in% c("assertNumeric", "assertNumber") && !"finite" %in% named && !bounded) need = c(need, "finite (or lower+upper)")
    if (length(need)) bad = c(bad, sprintf("%s:%d %s needs %s", basename(f), ln, fn, paste(need, collapse = ", ")))
  }
}
cat(bad, sep = "\n"); cat(length(bad), "flagged\n")
if (length(bad)) {
	cat("Name the arguments explicitly, use assert_open_unit_interval() for open probability bounds, or explain an exception with a `# checkmate-loose: <why>` comment.\n")
	quit(status = 1)
}

-- see `:h MiniSnippets-file-specification`
return {
  {
    prefix = "cdtm",
    body = "$CURRENT_YEAR-$CURRENT_MONTH-$CURRENT_DATE $CURRENT_HOUR:$CURRENT_MINUTE:$CURRENT_SECOND",
    desc = "Insert current datetime (YYYY-mm-dd HH:MM:SS)",
  },
  {
    prefix = "cdate",
    body = "$CURRENT_YEAR-$CURRENT_MONTH-$CURRENT_DATE",
    desc = "Insert current date (YYYY-mm-dd)",
  },
  {
    prefix = "ctime",
    body = "$CURRENT_HOUR:$CURRENT_MINUTE:$CURRENT_SECOND",
    desc = "Insert current time (HH:MM:SS)",
  },
}

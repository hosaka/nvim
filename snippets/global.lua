-- see `:h MiniSnippets-file-specification`
return {
  {
    prefix = "cdtm",
    body = "$CURRENT_YEAR-$CURRENT_MONTH-${CURRENT_DATE}T$CURRENT_HOUR:$CURRENT_MINUTE:$CURRENT_SECOND",
    desc = "Insert current datetime (ISO 8601, YYYY-mm-ddTHH:MM:SS)",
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
  {
    prefix = "uuid",
    body = "$UUID",
    desc = "Insert a version 4 UUID",
  },
  {
    prefix = "copyright",
    body = "Copyright (c) $CURRENT_YEAR ${0:Author}. All Rights Reserved.",
    desc = "Insert copyright notice",
  },
}

-- see `:h MiniSnippets-file-specification`
return {
  {
    prefix = "h1",
    body = "# ${0}",
    desc = "Add header level 1",
  },
  {
    prefix = "h2",
    body = "## ${0}",
    desc = "Add header level 2",
  },
  {
    prefix = "h3",
    body = "### ${0}",
    desc = "Add header level 3",
  },
  {
    prefix = "h4",
    body = "#### ${0}",
    desc = "Add header level 4",
  },
  {
    prefix = "h5",
    body = "##### ${0}",
    desc = "Add header level 5",
  },
  {
    prefix = "h6",
    body = "###### ${0}",
    desc = "Add header level 6",
  },
  {
    prefix = {
      "l",
      "link",
    },
    body = "[${1:text}](${2:url}) ${0}",
    desc = "Add links",
  },
  {
    prefix = {
      "u",
      "url",
    },
    body = "<${1}> ${0}",
    desc = "Add urls",
  },
  {
    prefix = "img",
    body = "![${1:alt text}](${2:path}) ${0}",
    desc = "Add images",
  },
  {
    prefix = "strikethrough",
    body = "~~${1}~~ ${0}",
    desc = "Insert strikethrough",
  },
  {
    prefix = {
      "bold",
      "b",
    },
    body = "**${1}** $0",
    desc = "Insert bold text",
  },
  {
    prefix = {
      "i",
      "italic",
    },
    body = "*${1}* $0",
    desc = "Insert italic text",
  },
  {
    prefix = {
      "bold and italic",
      "bi",
    },
    body = "***${1}*** $0",
    desc = "Insert bold and italic text",
  },
  {
    prefix = "quote",
    body = "> ${1}",
    desc = "Insert quoted text",
  },
  {
    prefix = "code",
    body = "`${1}` $0",
    desc = "Insert code",
  },
  {
    prefix = "codeblock",
    body = {
      "```${1:language}",
      "$0",
      "```",
    },
    desc = "Insert fenced code block",
  },
  {
    prefix = "unordered list",
    body = {
      "- ${1:first}",
      "- ${2:second}",
      "- ${3:third}",
      "$0",
    },
    desc = "Insert unordered list",
  },
  {
    prefix = "ordered list",
    body = {
      "1. ${1:first}",
      "2. ${2:second}",
      "3. ${3:third}",
      "$0",
    },
    desc = "Insert ordered list",
  },
  {
    prefix = "horizontal rule",
    body = "----------\n",
    desc = "Insert horizontal rule",
  },
  {
    prefix = "task",
    body = {
      "- [${1| ,x|}] ${2:text}",
      "${0}",
    },
    desc = "Insert task list",
  },
  {
    prefix = "todo",
    body = {
      "- [${1| ,x|}] ${2:text}",
      "${0}",
    },
    desc = "Create list of todos",
  },
  {
    prefix = "task2",
    body = {
      "- [${1| ,x|}] ${2:text}",
      "- [${3| ,x|}] ${4:text}",
      "${0}",
    },
    desc = "Insert task list with 2 tasks",
  },
  {
    prefix = "todo2",
    body = {
      "- [${1| ,x|}] ${2:text}",
      "- [${3| ,x|}] ${4:text}",
      "${0}",
    },
    desc = "Create list of 2 todos",
  },
  {
    prefix = "task3",
    body = {
      "- [${1| ,x|}] ${2:text}",
      "- [${3| ,x|}] ${4:text}",
      "- [${5| ,x|}] ${6:text}",
      "${0}",
    },
    desc = "Insert task list with 3 tasks",
  },
  {
    prefix = "todo3",
    body = {
      "- [${1| ,x|}] ${2:text}",
      "- [${3| ,x|}] ${4:text}",
      "- [${5| ,x|}] ${6:text}",
      "${0}",
    },
    desc = "Create list of 3 todos",
  },
  {
    prefix = "table",
    body = {
      "| ${1:Column1} | ${2:Column2} | ${3:Column3} |",
      "| ------------- | -------------- | -------------- |",
      "| ${4:Item1} | ${5:Item1} | ${6:Item1} |",
      "${0}",
    },
    desc = "Insert table with 2 rows and 3 columns. First row is heading.",
  },
  {
    prefix = "2x1table",
    body = {
      "| ${1:Column1} |",
      "| ------------- |",
      "| ${2:Item1} |",
      "${0}",
    },
    desc = "Insert table with 2 rows and 1 column. First row is heading.",
  },
  {
    prefix = "3x1table",
    body = {
      "| ${1:Column1} |",
      "| ------------- |",
      "| ${2:Item1} |",
      "| ${3:Item2} |",
      "${0}",
    },
    desc = "Insert table with 3 rows and 1 column. First row is heading.",
  },
  {
    prefix = "2x2table",
    body = {
      "| ${1:Column1} | ${2:Column2} |",
      "| -------------- | --------------- |",
      "| ${3:Item1.1} | ${4:Item2.1} |",
      "${0}",
    },
    desc = "Insert table with 2 rows and 2 columns. First row is heading.",
  },
  {
    prefix = "3x2table",
    body = {
      "| ${1:Column1} | ${2:Column2} |",
      "| -------------- | --------------- |",
      "| ${3:Item1.1} | ${4:Item2.1} |",
      "| ${5:Item1.2} | ${6:Item2.2} |",
      "${0}",
    },
    desc = "Insert table with 3 rows and 2 columns. First row is heading.",
  },
  {
    prefix = "2x3table",
    body = {
      "| ${1:Column1} | ${2:Column2} | ${3:Column3} |",
      "| --------------- | --------------- | --------------- |",
      "| ${4:Item1.1} | ${5:Item2.1} | ${6:Item3.1} |",
      "${0}",
    },
    desc = "Insert table with 2 rows and 3 columns. First row is heading.",
  },
  {
    prefix = "3x3table",
    body = {
      "| ${1:Column1} | ${2:Column2} | ${3:Column3} |",
      "| --------------- | --------------- | --------------- |",
      "| ${4:Item1.1} | ${5:Item2.1} | ${6:Item3.1} |",
      "| ${7:Item1.2} | ${8:Item2.2} | ${9:Item3.2} |",
      "${0}",
    },
    desc = "Insert table with 3 rows and 3 columns. First row is heading.",
  },
  {
    prefix = "sub",
    body = "${1}<sub>${0}",
    desc = "Create a subscript.",
  },
  {
    prefix = "sup",
    body = "${1}<sup>${0}",
    desc = "Create a superscript.",
  },
  {
    prefix = {
      "note",
      "n",
    },
    body = "> [!NOTE]\n> ",
    desc = "Insert Note",
  },
  {
    prefix = {
      "tip",
      "t",
    },
    body = "> [!TIP]\n> ",
    desc = "Insert Tip",
  },
  {
    prefix = {
      "important",
      "imp",
    },
    body = "> [!IMPORTANT]\n> ",
    desc = "Insert Important",
  },
  {
    prefix = {
      "warning",
      "w",
    },
    body = "> [!WARNING]\n> ",
    desc = "Insert Warning",
  },
  {
    prefix = {
      "caution",
      "c",
    },
    body = "> [!CAUTION]\n> ",
    desc = "Insert Caution",
  },
}

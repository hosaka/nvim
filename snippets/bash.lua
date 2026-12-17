-- see `:h MiniSnippets-file-specification`
return {
  {
    prefix = "echo",
    body = 'echo "${0:message}"',
    desc = "Echo a message.",
  },
  {
    prefix = "read",
    body = "read -r ${0:VAR}",
    desc = "Read input of ${VAR}.",
  },
  {
    prefix = "if",
    body = "if [[ ${1:condition} ]]; then\n\t${0}\nfi",
    desc = "An IF statement.",
  },
  {
    prefix = "elseif",
    body = "elif [[ ${1:condition} ]]; then\n\t${0}",
    desc = "Add an elseif to an if statement.",
  },
  {
    prefix = "else",
    body = "else\n\t${0:command}",
    desc = "else",
  },
  {
    prefix = "for_in",
    body = 'for ${1:VAR} in ${0:LIST}\ndo\n\techo "\\$${1:VAR}"\ndone\n',
    desc = "for loop in list",
  },
  {
    prefix = "for_i",
    body = 'for ((${1:i} = 0; ${1:i} < ${0:10}; ${1:i}++)); do\n\techo "\\$${1:i}"\ndone\n',
    desc = "An index-based iteration for loop.",
  },
  {
    prefix = "while",
    body = "while [[ ${1:condition} ]]; do\n\t${0}\ndone\n",
    desc = "A while loop by condition.",
  },
  {
    prefix = "until",
    body = "until [[ ${1:condition} ]]; do\n\t${0}\ndone\n",
    desc = "until loop by condition",
  },
  {
    prefix = "function",
    body = "${1:name} ()\n{\n\t${0}\n}",
    desc = {
      "This defines a function named name.\n",
      "The reserved word function is optional.\n",
      "If the function reserved word is supplied, the parentheses are optional.\n",
      "1. Recommended way:\n",
      "name() {}\n",
      "2. C-like-way:\nfunction name [()] {}",
    },
  },
  {
    prefix = "case",
    body = 'case "\\$${1:VAR}" in\n\t${2:1}) echo 1\n\t;;\n\t${3:2|3}) echo 2 or 3\n\t;;\n\t*) echo default\n\t;;\nesac\n',
    desc = {
      "case word in [ [(] pattern [ | pattern ] ... ) list ;; ] ... esac\n",
      "A case command first expands word, and tries to match it against each pattern in turn.",
    },
  },
  {
    prefix = "break",
    body = "break ${0}",
    desc = {
      "The break command tells Bash to leave the loop straight away.\n",
      "Enter the break or break (n) where n=number of loops.",
    },
  },
  {
    prefix = "expr",
    body = "expr ${0:1 + 1}",
    desc = "Calculate numbers with Bash.",
  },
}

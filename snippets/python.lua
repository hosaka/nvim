-- see `:h MiniSnippets-file-specification`
return {
  {
    prefix = "env",
    body = "#!/usr/bin/env python\n$0",
    desc = "Shebang line for default python interpreter",
  },
  {
    prefix = "im",
    body = "import ${1:package/module}$0",
    desc = "import ..",
  },
  {
    prefix = "fim",
    body = "from ${1:package/module} import ${2:names}$0",
    desc = "from .. import ..",
  },
  {
    prefix = "class",
    body = {
      "class ${1:classname}(${2:object}):",
      "\t${3:pass}",
    },
    desc = "class definition",
  },
  {
    prefix = "classi",
    body = 'class ${1:ClassName}(${2:object}):\n\t"""${3:docstring for $1.}"""\n\tdef __init__(self, ${4:arg}):\n\t\t${5:super($1, self).__init__()}\n\t\tself.arg = arg\n\t\t$0',
    desc = "class definition with init",
  },
  {
    prefix = "defs",
    body = "def ${1:mname}(self, ${2:arg}):\n\t${3:pass}$0",
    desc = "class method definition",
  },
  {
    prefix = "defst",
    body = "def ${1:mname}(self, ${2:arg}) -> ${3:return_type}:\n\t${4:pass}$0",
    desc = "class method definition with return type",
  },
  {
    prefix = "def",
    body = "def ${1:fname}(${2:arg}):\n\t${3:pass}$0",
    desc = "function definition",
  },
  {
    prefix = "deft",
    body = "def ${1:fname}(${2:arg}) -> ${3:return_type}:\n\t${4:pass}$0",
    desc = "function definition with return type",
  },
  {
    prefix = "adef",
    body = "async def ${1:fname}(${2:arg}):\n\t${3:pass}$0",
    desc = "async function definition.",
  },
  {
    prefix = "property",
    body = '@property\ndef ${1:foo}(self):\n    """${2:The $1 property.}"""\n    ${3:return self._$1}\n@${4:$1}.setter\ndef ${5:$1}(self, value):\n    ${6:self._$1} = value',
    desc = "property with get and set via decorator",
  },
  {
    prefix = "if",
    body = "if ${1:condition}:\n\t${2:pass}$0",
    desc = "if statement",
  },
  {
    prefix = "if/else",
    body = {
      "if ${1:condition}:",
      "\t${2:pass}",
      "else:",
      "\t${3:pass}",
    },
    desc = "if statement with else",
  },
  {
    prefix = "elif",
    body = {
      "elif ${1:expression}:",
      "\t${2:pass}",
    },
    desc = "elif clause",
  },
  {
    prefix = "else",
    body = {
      "else:",
      "\t${1:pass}",
    },
    desc = "else clause",
  },
  {
    prefix = "for",
    body = "for ${1:value} in ${2:iterable}:\n\t${3:pass}$0",
    desc = "for loop structure",
  },
  {
    prefix = "for/else",
    body = {
      "for ${1:target_list} in ${2:expression_list}:",
      "\t${3:pass}",
      "else:",
      "\t${4:pass}",
    },
    desc = "for loop with else",
  },
  {
    prefix = "while",
    body = "while ${1:condition}:\n\t${2:pass}$0",
    desc = "while loop structure",
  },
  {
    prefix = "while/else",
    body = {
      "while ${1:expression}:",
      "\t${2:pass}",
      "else:",
      "\t${3:pass}",
    },
    desc = "for a while loop with else",
  },
  {
    prefix = "try",
    body = "try:\n\t${1:pass}\nexcept ${2:Exception} as ${3:e}:\n\t${4:raise $3}$0",
    desc = "try and except blocks",
  },
  {
    prefix = "tryef",
    body = "try:\n\t${1:pass}\nexcept${2: ${3:Exception} as ${4:e}}:\n\t${5:raise}\nelse:\n\t${6:pass}\nfinally:\n\t${7:pass}$0",
    desc = "try/except/finally with else statement",
  },
  {
    prefix = "trye",
    body = "try:\n\t${1:pass}\nexcept ${2:Exception} as ${3:e}:\n\t${4:raise $3}\nelse:\n\t${5:pass}$0",
    desc = "try/except with else statement",
  },
  {
    prefix = "tryf",
    body = "try:\n\t${1:pass}\nexcept ${2:Exception} as ${3:e}:\n\t${4:raise $3}\nfinally:\n\t${5:pass}$0",
    desc = "try/except/finally",
  },
  {
    prefix = "with",
    body = {
      "with ${1:expression} as ${2:target}:",
      "\t${3:pass}",
    },
    desc = "with statement",
  },
  {
    prefix = "s",
    body = "self.$0",
    desc = "shortend self property in an object",
  },
  {
    prefix = "__",
    body = "__${1:init}__$0",
    desc = "Create magic method",
  },
  {
    prefix = "ifmain",
    body = 'if __name__ == "__main__":\n\t${1:main()}$0',
    desc = "wrap a __main__ function",
  },
  {
    prefix = "lc",
    body = "[${1:value} for ${2:value} in ${3:iterable}]$0",
    desc = "create a list based on existing lists",
  },
  {
    prefix = "lci",
    body = "[${1:value} for ${2:value} in ${3:iterable} if ${4:condition}$0]",
    desc = "create a list based on existing lists, with conditional if statement",
  },
  {
    prefix = "lcie",
    body = "[${1:value} if ${2:condition} else ${3:condition} for ${4:value} in ${5:iterable}]$0",
    desc = "create a list based on existing lists, with conditional if-else statement",
  },
}

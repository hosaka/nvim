-- see `:h MiniSnippets-file-specification`
return {
  {
    prefix = "req",
    body = 'require("${1:module}")',
    desc = "require()",
  },
  {
    prefix = "rt",
    body = "return $0",
    desc = "return",
  },
  {
    prefix = "ll",
    body = "local ${1:varName} = ${0:value}",
    desc = "local x = 1",
  },
  {
    prefix = "l",
    body = "local ${0}",
    desc = "local x",
  },
  {
    prefix = "lreq",
    body = 'local ${1:var} = require("${2:module}")',
    desc = "local x = require()",
  },
  {
    prefix = "cl",
    body = {
      "${1:className} = {}\n",
      "$1.${2:new} = function($3)",
      "\tlocal ${4:varName} = ${5:value}\n",
      "\t${6: --code}\n",
      "\treturn $4",
      "end",
    },
    desc = "class",
  },
  {
    prefix = "if",
    body = {
      "if ${1:true} then",
      "\t$0",
      "end",
    },
    desc = "if",
  },
  {
    prefix = "elseif",
    body = {
      "elseif ${1:true} then",
      "\t$0",
    },
    desc = "elseif",
  },
  {
    prefix = "else",
    body = {
      "else",
      "\t$0",
    },
    desc = "else",
  },
  {
    prefix = "for",
    body = {
      "for ${1:i}=${2:1},${3:10} do",
      "\t$0",
      "end",
    },
    desc = "for x=1,n ..",
  },
  {
    prefix = "fori",
    body = {
      "for i, ${1:x} in ipairs(${2:table}) do",
      "\t$0",
      "end",
    },
    desc = "for .. ipairs()",
  },
  {
    prefix = "forp",
    body = {
      "for i, ${1:x} in pairs(${2:table}) do",
      "\t$0",
      "end",
    },
    desc = "for .. pairs()",
  },
  {
    prefix = "fun",
    body = {
      "function ${1:name}($2)",
      "\t${0:-- code}",
      "end",
    },
    desc = "function",
  },
  {
    prefix = "p",
    body = "print(${0})",
    desc = "print()",
  },
  {
    prefix = "self:",
    body = {
      "function self:${1:methodName}($2)",
      "\t$0",
      "end",
    },
    desc = "function self:x()",
  },
  {
    prefix = "while",
    body = {
      "while ${1:true} do",
      "\t$0",
      "end",
    },
    desc = "while loop",
  },
  {
    prefix = "pcall",
    body = "pcall(${1:function})",
    desc = "pcall()",
  },
  {
    prefix = "lpcall",
    body = "local ${1:status}, ${2:err_or_value} = pcall(${3:function})",
    desc = "local x, err = pcall()",
  },
}

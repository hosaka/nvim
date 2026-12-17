-- see `:h MiniSnippets-file-specification`
return {
  {
    prefix = "/",
    body = "/*$0 */",
    desc = "Convenient comment block",
  },
  {
    prefix = "//",
    body = {
      "/*$0",
      " */",
    },
    desc = "Convenient multiline comment",
  },
  {
    prefix = "st",
    body = {
      "#include <stdbool.h>",
      "#include <stdio.h>",
      "#include <stdlib.h>",
      "",
      "int main(int argc, char *argv[])",
      "{$0",
      "\treturn EXIT_SUCCESS;",
      "}",
    },
    desc = "Standard starter template for a tiny C program",
  },
  {
    prefix = "#st",
    body = {
      "#include <assert.h>",
      "#include <errno.h>",
      "#include <stdbool.h>",
      "#include <stddef.h>",
      "#include <stdint.h>",
      "#include <stdio.h>",
      "#include <stdlib.h>",
    },
    desc = "Preprocessor starter template for a C project",
  },
  {
    prefix = "main",
    body = {
      "int main(int argc, char *argv[])",
      "{$0",
      "\treturn EXIT_SUCCESS;",
      "}",
    },
    desc = "Standard main() snippet",
  },
  {
    prefix = "mainn",
    body = {
      "int main(void)",
      "{$0",
      "\treturn EXIT_SUCCESS;",
      "}",
    },
    desc = "No-args main() snippet",
  },
  {
    prefix = "#inc",
    body = "#include <$0>",
    desc = "#include <...> snippet",
  },
  {
    prefix = "#incl",
    body = '#include "$0"',
    desc = '#include "..." snippet',
  },
  {
    prefix = "#def",
    body = "#define ${1:MACRO}",
    desc = "Textual macro snippet",
  },
  {
    prefix = "#deff",
    body = "#define ${1:MACRO}($2) ($3)",
    desc = "Function-like macro snippet",
  },
  {
    prefix = "#gnu",
    body = "#define _GNU_SOURCE",
    desc = "Enable GNU extensions (functions)",
  },
  {
    prefix = "#if",
    body = {
      "#if ${1:0}",
      "$0",
      "#endif /* if $1 */",
    },
    desc = "#if snippet",
  },
  {
    prefix = "#ifdef",
    body = {
      "#ifdef ${1:MACRO}",
      "$0",
      "#endif /* ifdef $1 */",
    },
    desc = "#ifdef snippet",
  },
  {
    prefix = "#ifndef",
    body = {
      "#ifndef ${1:MACRO}",
      "$0",
      "#endif /* ifndef $1 */",
    },
    desc = "#ifndef snippet",
  },
  {
    prefix = "#once",
    body = {
      "#ifndef ${1:FILE}_H",
      "#define $1_H",
      "$0",
      "",
      "#endif /* end of include guard: $1_H */",
    },
    desc = "Header include guard",
  },
  {
    prefix = "#nocpp",
    body = {
      "#ifdef __cplusplus",
      'extern "C" {',
      "#endif",
      "$0",
      "",
      "#ifdef __cplusplus",
      '} /* extern "C" */',
      "#endif",
    },
    desc = "Disable C++ name mangling in C headers",
  },
  {
    prefix = "#err",
    body = '#error "$0"',
    desc = "#error snippet",
  },
  {
    prefix = "#warn",
    body = '#warning "$0"',
    desc = "#warning snippet",
  },
  {
    prefix = "if",
    body = {
      "if (${1:true}) {$0",
      "}",
    },
    desc = "'if' snippet",
  },
  {
    prefix = "ifelse",
    body = {
      "if (${1:true}) {$2",
      "} else {$0",
      "}",
    },
    desc = "'if' with 'else'",
  },
  {
    prefix = "else",
    body = {
      "else {$0",
      "}",
    },
    desc = "'else' snippet",
  },
  {
    prefix = "elseif",
    body = {
      "else if (${1:true}) {$0",
      "}",
    },
    desc = "else-if snippet",
  },
  {
    prefix = "ifi",
    body = "if (${1:true})$0",
    desc = "1-line-if",
  },
  {
    prefix = "elseifi",
    body = "else if (${1:true})$0",
    desc = "1-line-else-if",
  },
  {
    prefix = "switch",
    body = {
      "switch (${1:expression}) {$0",
      "}",
    },
    desc = "'switch' snippet",
  },
  {
    prefix = "case",
    body = "case ${1:0}:$0",
    desc = "'case' branch",
  },
  {
    prefix = "default",
    body = "default:$0",
    desc = "'default' branch",
  },
  {
    prefix = "while",
    body = {
      "while (${1:true}) {$0",
      "}",
    },
    desc = "'while' loop snippet",
  },
  {
    prefix = "do",
    body = {
      "do {$0",
      "} while (${1:false});",
    },
    desc = "do...while loop snippet",
  },
  {
    prefix = "return",
    body = "return ${1:0};",
    desc = "'return' snippet",
  },
  {
    prefix = "exit",
    body = "exit(${1:EXIT_FAILURE});",
    desc = "exit() snippet",
  },
  {
    prefix = "for",
    body = {
      "for ($1;$2;$3) {$0",
      "}",
    },
    desc = "Generic 'for' loop",
  },
  {
    prefix = "forc",
    body = {
      "for (${1:size_t} ${2:i} = ${3:0}; $2 < ${4:count}; $2${5:++}) {$0",
      "}",
    },
    desc = "'for' loop focusing on iteration times",
  },
  {
    prefix = "forg",
    body = {
      "for (${1:size_t} ${2:i} = ${3:1}; $2 <= ${4:last}; $2${5:++}) {$0",
      "}",
    },
    desc = "'for' loop focusing on inclusive range",
  },
  {
    prefix = "fora",
    body = {
      "for (int ${1:i} = ${2:1}; $1 < argc; $1++) {$0",
      "}",
    },
    desc = "'for' loop for cmdline arguments",
  },
  {
    prefix = "fun",
    body = "${2:void} ${1:fun}(${3:void})$0",
    desc = "Make a function declaration/definition/pointer",
  },
  {
    prefix = "func",
    body = {
      "${2:void} ${1:fun}(${3:void})",
      "{$0",
      "}",
    },
    desc = "Define a function",
  },
  {
    prefix = "typedef",
    body = "typedef ${1:void} ${2:Emptiness};",
    desc = "'typedef' snippet",
  },
  {
    prefix = "typedeff",
    body = "typedef $0;",
    desc = "Declaration-like typedef for func-ptr,array,etc.",
  },
  {
    prefix = "typedefst",
    body = "typedef struct $1 ${1:Box};",
    desc = "Implicit struct typedef",
  },
  {
    prefix = "typedefun",
    body = "typedef union $1 ${1:Cell};",
    desc = "Implicit union typedef",
  },
  {
    prefix = "struct",
    body = {
      "struct ${1:MyStruct} {$0",
      "};",
    },
    desc = "'struct' snippet",
  },
  {
    prefix = "typestruct",
    body = {
      "typedef struct $1 ${1:Box};",
      "struct $1 {$0",
      "};",
    },
    desc = "Define a type with struct",
  },
  {
    prefix = "union",
    body = {
      "union ${1:MyUnion} {$0",
      "};",
    },
    desc = "'union' snippet",
  },
  {
    prefix = "typeunion",
    body = {
      "typedef union $1 ${1:Cell};",
      "union $1 {$0",
      "};",
    },
    desc = "Define a type with union",
  },
  {
    prefix = "enum",
    body = "enum $1{ $0 };",
    desc = "Define an enumeration",
  },
  {
    prefix = "puts",
    body = 'puts("${1:This function doesn\'t need newline.}");$0',
    desc = "puts() snippet",
  },
  {
    prefix = "fputs",
    body = 'fputs("${2:This is a simpler printf.\\n}", ${1:stdout});$0',
    desc = "puts() snippet",
  },
  {
    prefix = "printf",
    body = 'printf("${1:%s}\\n"$2);$0',
    desc = "printf() snippet",
  },
  {
    prefix = "fprintf",
    body = 'fprintf(${1:stderr}, "${2:%s}\\n"$3);$0',
    desc = "fprintf() snippet",
  },
  {
    prefix = "sprintf",
    body = 'sprintf(${1:buf}, "${2:%s}\\n"$3);$0',
    desc = "sprintf() snippet",
  },
  {
    prefix = "snprintf",
    body = 'snprintf(${1:buf}, ${2:max}, "${3:%s}\\n"$4);$0',
    desc = "snprintf() snippet",
  },
  {
    prefix = "scanf",
    body = 'scanf("${1:%d}"$2);$0',
    desc = "scanf() snippet",
  },
  {
    prefix = "fscanf",
    body = 'fscanf(${1:stdin}, "${2:%d}"$3);$0',
    desc = "fscanf() snippet",
  },
  {
    prefix = "sscanf",
    body = 'sscanf(${1:buf}, "${2:%d}"$3);$0',
    desc = "sscanf() snippet",
  },
  {
    prefix = "malloc",
    body = "malloc(sizeof(${1:int[69]})$2);$0",
    desc = "malloc() snippet",
  },
  {
    prefix = "calloc",
    body = "calloc(${1:1}, sizeof(${2:int})$3);$0",
    desc = "calloc() snippet",
  },
  {
    prefix = "realloc",
    body = "realloc(${1:ptr}, sizeof(${2:int[69]})$3);$0",
    desc = "realloc() snippet",
  },
  {
    prefix = "reallocarray",
    body = "reallocarray(${1:ptr}, ${2:69}, sizeof(${3:int})$4);$0",
    desc = "reallocarray() snippet",
  },
  {
    prefix = "free",
    body = "free(${1:NULL});",
    desc = "free() snippet",
  },
  {
    prefix = "assert",
    body = "assert($0);",
    desc = "assert() snippet",
  },
  {
    prefix = "static_assert",
    body = 'static_assert(${1:false}, "${2:Oopsie}");',
    desc = "static_assert() snippet",
  },
  {
    prefix = "printv",
    body = 'printf("$1 = %${2:d}\\n", ${1:var}$3);',
    desc = "Call printf() to log value of a variable",
  },
  {
    prefix = "arrlen",
    body = "(sizeof ${1:arr} / sizeof $1[0])",
    desc = "Calculate number of elements in an array",
  },
}

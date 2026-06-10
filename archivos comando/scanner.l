%option noyywrap

%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "parser.tab.h"

int nro_linea = 1;
%}

/* ===== Definiciones ===== */

LETRA          [a-zA-Z]
DIGITO         [0-9]

IDENTIFICADOR  \#[A-Za-z][A-Za-z0-9]{0,10}

CONST_NUM      -?{DIGITO}+(\.{DIGITO}+)?
CONST_TEX      \"([^\"\\\n]|\\.)*\"

/* ===== Reglas ===== */
%%
[Bb][Ee][Gg][Ii][Nn]      { return TK_BEGIN; }
[Ee][Nn][Dd]              { return TK_END; }
[Nn][Rr][Oo]              { return TK_NRO; }
[Tt][Ee][Xx]              { return TK_TEX; }
[Ww][Hh][Ee][Nn]          { return TK_WHEN; }
[Ee][Qq]                  { return TK_EQ; }

{IDENTIFICADOR} {
    yylval.str = strdup(yytext);
    return TK_IDENTIFICADOR;
}

{CONST_NUM} {
    yylval.num = atof(yytext);
    return TK_CONST_NUMERICA;
}

{CONST_TEX} {
    yylval.str = strdup(yytext);
    return TK_CONST_TEXTO;
}

":="          { return TK_OP_ASIG; }
"+"           { return TK_OP_SUMA; }
"-"           { return TK_OP_RESTA; }
"*"           { return TK_OP_MULT; }
"<"           { return TK_MENOR; }
">"           { return TK_MAYOR; }

"{"           { return '{'; }
"}"           { return '}'; }
";"           { return ';'; }
"("           { return '('; }
")"           { return ')'; }

\/\/[^\n]*    { }

[ \t\r]+      { }
\n            { nro_linea++; }

. {
    fprintf(stderr, "Error Lexico (linea %d): caracter '%c'\n",
            nro_linea, yytext[0]);
}
%%
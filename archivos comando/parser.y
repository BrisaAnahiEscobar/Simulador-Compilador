/* ============================================================
   parser.y - Equipo 5 - TP Sintaxis y Semántica
   Lenguaje con:
   - BEGIN ... END
   - Declaraciones NRO y TEX
   - Asignaciones
   - Expresiones numéricas y de texto
   - Operadores: + - *
   - Comparaciones: EQ, >, <
   - Bloques WHEN(condición) { ... }
   ============================================================ */

%{

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>

#include "parser.tab.h"

/* ----------------------------------
   Tabla de símbolos simple
---------------------------------- */

#define TIPO_NRO 1
#define TIPO_TEX 2

typedef struct simb {
    char *nombre;
    int tipo;
    int inicializado;
    double num;
    char *str;
    struct simb *sig;
} simb;

simb *tabla = NULL;

/* --- ejecución condicional --- */
int exec_stack[100];
int exec_top = 0;

void push_exec(int v) { exec_stack[exec_top++] = v; }
void pop_exec(void)   { exec_top--; }
int should_execute()  { return exec_top == 0 ? 1 : exec_stack[exec_top-1]; }

/* ----------------------------------
   Funciones tabla de símbolos
---------------------------------- */

void sym_add(const char *name, int tipo) {
    simb *s = malloc(sizeof(simb));
    s->nombre = strdup(name);
    s->tipo = tipo;
    s->inicializado = 0;
    s->str = NULL;
    s->sig = tabla;
    tabla = s;
}

int sym_exists(const char *name) {
    simb *s = tabla;
    while (s) {
        if (strcmp(s->nombre, name) == 0) return 1;
        s = s->sig;
    }
    return 0;
}

int sym_get_tipo(const char *name) {
    simb *s = tabla;
    while (s) {
        if (strcmp(s->nombre, name) == 0) return s->tipo;
        s = s->sig;
    }
    return 0;
}

int sym_is_initialized(const char *name) {
    simb *s = tabla;
    while (s) {
        if (strcmp(s->nombre, name) == 0) return s->inicializado;
        s = s->sig;
    }
    return 0;
}

void sym_set_num(const char *name, double v) {
    simb *s = tabla;
    while (s) {
        if (strcmp(s->nombre, name) == 0) {
            s->num = v;
            s->inicializado = 1;
            return;
        }
        s = s->sig;
    }
}

double sym_get_num(const char *name) {
    simb *s = tabla;
    while (s) {
        if (strcmp(s->nombre, name) == 0) return s->num;
        s = s->sig;
    }
    return 0;
}

/* TEX */
void sym_set_str_raw(const char *name, const char *v) {
    simb *s = tabla;
    while (s) {
        if (strcmp(s->nombre, name) == 0) {
            if (s->str) free(s->str);
            s->str = strdup(v);
            s->inicializado = 1;
            return;
        }
        s = s->sig;
    }
}

char *sym_get_str(const char *name) {
    simb *s = tabla;
    while (s) {
        if (strcmp(s->nombre, name) == 0) return s->str;
        s = s->sig;
    }
    return "";
}

/* --- quitar comillas de cadenas --- */
char *strip_quotes(const char *q) {
    int n = strlen(q);
    char *r = malloc(n-1);
    strncpy(r, q+1, n-2);
    r[n-2] = 0;
    return r;
}

/* prototypes */
int yylex(void);
int yyerror(const char *s);
extern FILE *yyin;

%}

/* ============================================================
   Tipos del parser
   ============================================================ */

%union {
    double num;
    char  *str;
    int    cond;
}

/* ------ TOKENS ------ */
%token TK_BEGIN TK_END TK_NRO TK_TEX TK_WHEN TK_EQ
%token TK_OP_ASIG TK_OP_SUMA TK_OP_RESTA TK_OP_MULT
%token TK_MENOR TK_MAYOR

/* tokens con tipos */
%token <str> TK_IDENTIFICADOR
%token <num> TK_CONST_NUMERICA
%token <str> TK_CONST_TEXTO

/* tipos no terminales */
%type <num> expresion
%type <str> expresion_texto
%type <cond> comparacion

/* ============================================================
   Precedencia
   ============================================================ */
%left TK_OP_SUMA
%left TK_OP_RESTA
%left TK_OP_MULT

/* ============================================================ */

%%

programa:
      TK_BEGIN lista_sentencias TK_END
        { printf("=== Parse y ejecución finalizados: OK ===\n"); }
    ;

lista_sentencias:
      /* vacío */
    | lista_sentencias sentencia
    ;

sentencia:
      /* declaración NRO */
      TK_NRO TK_IDENTIFICADOR ';'
        {
            if (should_execute()) {
                sym_add($2, TIPO_NRO);
                printf("DECLARACION: NRO %s\n", $2);
            }
        }

    /* declaración TEX */
    | TK_TEX TK_IDENTIFICADOR ';'
        {
            if (should_execute()) {
                sym_add($2, TIPO_TEX);
                printf("DECLARACION: TEX %s\n", $2);
            }
        }

    /* asignación numérica */
    | TK_IDENTIFICADOR TK_OP_ASIG expresion ';'
        {
            if (should_execute()) {

                if (!sym_exists($1)) {
                    fprintf(stderr,"Error: variable %s no declarada\n", $1);
                } else if (sym_get_tipo($1) != TIPO_NRO) {
                    fprintf(stderr,"Error: asignación numérica a variable TEX %s\n", $1);
                } else {
                    sym_set_num($1, $3);
                    printf("ASIGNACION: %s := %g\n", $1, $3);
                }
            }
        }

    /* asignación TEX */
    | TK_IDENTIFICADOR TK_OP_ASIG expresion_texto ';'
        {
            if (should_execute()) {

                if (!sym_exists($1)) {
                    fprintf(stderr,"Error: variable %s no declarada\n", $1);
                } else if (sym_get_tipo($1) != TIPO_TEX) {
                    fprintf(stderr,"Error: asignación TEX a variable NRO %s\n", $1);
                } else {
                    sym_set_str_raw($1, $3);
                    printf("ASIGNACION: %s := %s\n", $1, $3);
                    free($3);
                }
            }
        }

    /* declaración + asignación NRO */
    | TK_NRO TK_IDENTIFICADOR TK_OP_ASIG expresion ';'
        {
            if (should_execute()) {
                sym_add($2, TIPO_NRO);
                sym_set_num($2, $4);
                printf("DECL + ASIG: NRO %s := %g\n", $2, $4);
            }
        }

    /* declaración + asignación TEX */
    | TK_TEX TK_IDENTIFICADOR TK_OP_ASIG expresion_texto ';'
        {
            if (should_execute()) {
                sym_add($2, TIPO_TEX);
                sym_set_str_raw($2, $4);
                printf("DECL + ASIG: TEX %s := %s\n", $2, $4);
                free($4);
            }
        }

    /* WHEN(cond){...} */
    | TK_WHEN '(' comparacion ')'
          { 
              printf("EVALUANDO WHEN: Condición es %s\n", $3 ? "True" : "False");
              push_exec($3); 
              if ($3) {
                  printf("BLOQUE WHEN: Ejecutando...\n");
              } else {
                  printf("BLOQUE WHEN: No ejecutando.\n");
              }
          }
      '{' lista_sentencias '}'
          { pop_exec(); }
    ;

comparacion:
      expresion TK_EQ expresion
        { 
            $$ = ($1 == $3); 
            if (should_execute()) {
                printf("COMPARACION NRO: %g == %g => %s\n", $1, $3, $$ ? "True" : "False");
            }
        }

    | expresion TK_MAYOR expresion
        { 
            $$ = ($1 > $3); 
            if (should_execute()) {
                printf("COMPARACION NRO: %g > %g => %s\n", $1, $3, $$ ? "True" : "False");
            }
        }

    | expresion TK_MENOR expresion
        { 
            $$ = ($1 < $3); 
            if (should_execute()) {
                printf("COMPARACION NRO: %g < %g => %s\n", $1, $3, $$ ? "True" : "False");
            }
        }

    | expresion_texto TK_EQ expresion_texto
        { 
            $$ = (strcmp($1, $3)==0); 
            if (should_execute()) {
                printf("COMPARACION TEX: '%s' == '%s' => %s\n", $1, $3, $$ ? "True" : "False");
            }
            free($1); free($3); 
        }
    ;

expresion:
      TK_CONST_NUMERICA
        { $$ = $1; }

    | TK_IDENTIFICADOR
        {
            if (!sym_exists($1) || !sym_is_initialized($1))
                fprintf(stderr,"Error: variable numérica %s no inicializada\n",$1);
            $$ = sym_get_num($1);
        }

    | expresion TK_OP_SUMA expresion
        { 
            $$ = $1 + $3;
            if (should_execute()) {
                printf("EXPRESION NRO: %g + %g = %g\n", $1, $3, $$);
            }
        }

    | expresion TK_OP_RESTA expresion
        { 
            $$ = $1 - $3; 
            if (should_execute()) {
                printf("EXPRESION NRO: %g - %g = %g\n", $1, $3, $$);
            }
        }

    | expresion TK_OP_MULT expresion
        { 
            $$ = $1 * $3;
            if (should_execute()) {
                printf("EXPRESION NRO: %g * %g = %g\n", $1, $3, $$);
            } 
        }

    | '(' expresion ')'
        { $$ = $2; }
    ;

expresion_texto:
      TK_CONST_TEXTO
        { $$ = strip_quotes($1); }

    | TK_IDENTIFICADOR
        {
            if (!sym_exists($1) || !sym_is_initialized($1))
                fprintf(stderr,"Error: variable TEX %s no inicializada\n",$1);
            $$ = strdup(sym_get_str($1));
        }

    | expresion_texto TK_OP_SUMA expresion_texto
        {
            int n = strlen($1) + strlen($3) + 1;
            char *r = malloc(n);
            strcpy(r, $1);
            strcat(r, $3);
            
            if (should_execute()) {
                printf("CONCATENACION TEX: '%s' + '%s' = '%s'\n", $1, $3, r);
            }

            free($1);
            free($3);
            $$ = r;
        }

    | '(' expresion_texto ')'
        { $$ = $2; }
    ;

%%

int yyerror(const char *s) {
    fprintf(stderr,"Parser: %s\n", s);
    return 0;
}

/* ============================================================
   MAIN
   ============================================================ */
int main(int argc, char *argv[])
{
    if (argc != 2) {
        fprintf(stderr, "Uso: %s <archivo_programa>\n", argv[0]);
        return 1;
    }

    FILE *f = fopen(argv[1], "r");
    if (!f) {
        fprintf(stderr, "Error: no se pudo abrir el archivo %s\n", argv[1]);
        return 1;
    }

    yyin = f;

    printf("=== Inicio del parser ===\n");
    yyparse();
    printf("=== Fin del parser ===\n");

    fclose(f);
    return 0;
}
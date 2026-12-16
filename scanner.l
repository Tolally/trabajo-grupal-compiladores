%{
/*
------- INTEGRANTES -----
Adolfo Cañoles 
Eduardo Montecinos
Matías Toledo
*/
#include <cstdlib>
#include <cstring>
#include <cstdio>
#include "parser.tab.hpp"
%}

%option noyywrap

LETRA   [A-Z]
DIGITO  [0-9]

%%
dibujar                 { return DIBUJAR; }
fin                     { return FIN; }
linea                   { return LINEA; }
cuadro                  { return CUADRO; }
redondo                 { return REDONDO; }
triangulo               { return TRIANGULO; }
color                   { return COLOR; }
relleno                 { return RELLENO; }
asignar                 { return ASIGNAR; }

rojo                    { return ROJO; }
verde                   { return VERDE; }
azul                    { return AZUL; }
amarillo                { return AMARILLO; }
blanco                  { return BLANCO; }
si                      { return SI; }
no                      { return NO; }

{LETRA}{DIGITO}*        { yylval.str = strdup(yytext); return ID; }
{DIGITO}+               { yylval.num = atoi(yytext); return ENTERO; }
[(),=]                  { return yytext[0]; }

[ \t\r\n]+              { /* para ignorar espacios */ }
[a-zA-Z0-9]+            { printf("Error lexico: palabra invalida '%s'\n", yytext); }
.                       { printf("Error lexico: caracter invalido '%s'\n", yytext); }
%%

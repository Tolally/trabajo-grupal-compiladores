%option noyywrap

LETRA [A-Z]
DIGITO [0-9]
SIMBOLO [(),=]

%%
dibujar|linea|redondo|asignar|fin   {printf("%s Palabra Reservada \n", yytext);}
[LETRA][DIGITO]*                    {printf("%s Identificador\n", yytext);}
{DIGITO}+                           {printf("%s Constante Entera\n", yytext);}
{SIMBOLO}                           {printf("%s Simbolo\n", yytext);}
[ \t\n]+                            /* Para Ignorar Espacios en Blanco*/
.                                   {printf("%s Caracter Invalido\n", yytext);}

%%

int main( int argc, char* argv[]){
    printf("Ingresa tu palagra:\n");
    while (yylex() != 0){
    }
    return 0;
}



%{
%}

%option noyywrap

DIGITO [0-9]
IDENTIFICADOR [A-Z][0-9]*

%%
dibujar|linea|redondo|asignar|fin   {printf("%s Palabra Reservada \n", yytext);}
{IDENTIFICADOR}                     {printf("%s Identificador\n", yytext);}
{DIGITO}+                           {printf("%s Constante Entera\n", yytext);}
'('|')'|','|'='                     {printf("%s Simbolo"), yytext;}
[ \t\n]+          /* Para Ignorar Espacios en Blanco*/
.                                    {printf("%s Caracter Invalido\n", yytext);}

%%

int main( int argc, char* argv[]){
    printf("Ingresa tu weá\n");
    while (yylex() != 0){
    }
    return 0;
}



%option noyywrap

LETRA [A-Z]
DIGITO [0-9]
SIMBOLO [(),=]
ERROR [a-zA-Z0-9]

%%
dibujar|linea|redondo|asignar|fin   {printf("%s: Palabra Reservada \n", yytext);}
{LETRA}{DIGITO}*                    {printf("%s: Identificador\n", yytext);}
{DIGITO}+                           {printf("%s: Constante Entera\n", yytext);}
{SIMBOLO}                           {printf("%s: Simbolo\n", yytext);}

{ERROR}+                            {printf("%s: Error Lexico (Palabra invalida)\n", yytext);}
[ \t\n]+                            /* Para Ignorar Espacios en Blanco*/
.                                   {printf("%s: Entrada Invalida\n", yytext);}

%%

int main( int argc, char* argv[]){
    printf("   Analizador Lexico - Lenguaje BLOCK   \n");
    printf("Ingresa tus instrucciones por pantalla.\n");
    printf("(Presiona Ctrl+D en Linux/Mac o Ctrl+Z en Windows para salir)\n\n");
    while (yylex() != 0){
    }
    printf("\nAnalisis finalizado. Saliendo del programa...\n");
    return 0;
}



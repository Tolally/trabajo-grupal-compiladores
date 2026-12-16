/*
------- INTEGRANTES -----
Adolfo Cañoles 
Eduardo Montecinos
Matías Toledo
*/

%{
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string>
#include <map>
#include <iostream>
#include <fstream>
#include <vector>
#include <algorithm>

int  yylex();
void yyerror(const char *s);

/* ---------- Tabla de simbolos ---------- */
enum Tipo { T_ENTERO, T_COLOR, T_BOOL };

struct Valor {
    Tipo        tipo;
    int         num;   // entero, o 1/0 si es booleano
    std::string txt;   // nombre del color si es color
};

std::map<std::string, Valor> tabla;

/* ---------- Estado actual del dibujo ---------- */
std::string colorActual  = "negro";
bool        rellenoActual = false;

/* ---------- Funciones Helpers ---------- */
int valorEntero(char *id) {
    auto it = tabla.find(id);
    if (it == tabla.end()){ 
        printf("Error: '%s' no esta definido\n", id); 
        return 0; 
    }
    if (it->second.tipo != T_ENTERO){ 
        printf("Error: '%s' no es un entero\n", id);  
        return 0; 
    }
    return it->second.num;
}

void fijarColor(const std::string &c) {
    colorActual = c;
    printf("-> color actual: %s\n", c.c_str());
}

void fijarColorId(char *id) {
    auto it = tabla.find(id);
    if (it == tabla.end()){ 
        printf("Error: '%s' no esta definido\n", id); 
        return; 
    }
    if (it->second.tipo != T_COLOR){ 
        printf("Error: '%s' no es un color\n", id);   
        return; 
    }
    fijarColor(it->second.txt);
}

void fijarRelleno(bool b) {
    rellenoActual = b;
    printf("-> relleno: %s\n", b ? "si" : "no");
}

void fijarRellenoId(char *id) {
    auto it = tabla.find(id);
    if (it == tabla.end()) { 
        printf("Error: '%s' no esta definido\n", id); 
        return; 
    }
    if (it->second.tipo != T_BOOL){ 
        printf("Error: '%s' no es si/no\n", id);       
        return; 
    }
    fijarRelleno(it->second.num != 0);
}

/* ---------- Salida grafica: SVG que se reescribe en cada figura ---------- */
const int ANCHO = 800, ALTO = 600;
std::vector<std::string> figuras;   // elementos SVG dibujados hasta ahora

// Nombre del color BLOCK -> color SVG
std::string colorSVG(const std::string &c) {
    if (c == "rojo")     return "#ff0000";
    if (c == "verde")    return "#00a000";
    if (c == "azul")     return "#4472c4";
    if (c == "amarillo") return "#ffd700";
    if (c == "blanco")   return "#bbbbbb";  // gris claro para que se vea sobre el fondo blanco
    return "#000000";                       // color por defecto: negro
}

// Reescribe salida.svg y salida.html (el .html se recarga solo cada 1 s)
void guardarSVG() {
    std::string svg = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"" + std::to_string(ANCHO) +
                      "\" height=\"" + std::to_string(ALTO) + "\">\n" +
                      "<rect width=\"100%\" height=\"100%\" fill=\"white\" stroke=\"#999\"/>\n";
    for (auto &f : figuras) svg += f + "\n";
    svg += "</svg>\n";

    std::ofstream a("salida.svg");  a << svg;
    std::ofstream b("salida.html");
    b << "<!DOCTYPE html><html><head><meta charset=\"utf-8\">"
         "<meta http-equiv=\"refresh\" content=\"1\"><title>BLOCK</title></head>"
         "<body style=\"margin:10px\">" << svg << "</body></html>\n";
}

void iniciarSVG() { figuras.clear(); guardarSVG(); }

// Atributos de relleno/borde segun el estado actual
std::string estilo() {
    std::string c = colorSVG(colorActual);
    return "fill=\"" + (rellenoActual ? c : std::string("none")) +
           "\" stroke=\"" + c + "\" stroke-width=\"3\"";
}

void dibujarLinea(int a, int b, int c, int d) {
    printf("-> linea (%d,%d)-(%d,%d) color=%s\n", a, b, c, d, colorActual.c_str());
    figuras.push_back("<line x1=\"" + std::to_string(a) + "\" y1=\"" + std::to_string(b) +
                      "\" x2=\"" + std::to_string(c) + "\" y2=\"" + std::to_string(d) +
                      "\" stroke=\"" + colorSVG(colorActual) + "\" stroke-width=\"3\"/>");
    guardarSVG();
}
void dibujarCuadro(int a, int b, int c, int d) {
    printf("-> cuadro (%d,%d)-(%d,%d) color=%s relleno=%s\n", a, b, c, d,
           colorActual.c_str(), rellenoActual ? "si" : "no");
    figuras.push_back("<rect x=\"" + std::to_string(std::min(a, c)) + "\" y=\"" + std::to_string(std::min(b, d)) +
                      "\" width=\"" + std::to_string(std::abs(c - a)) + "\" height=\"" + std::to_string(std::abs(d - b)) +
                      "\" " + estilo() + "/>");
    guardarSVG();
}
void dibujarRedondo(int a, int b, int r) {
    printf("-> circulo centro=(%d,%d) radio=%d color=%s relleno=%s\n", a, b, r,
           colorActual.c_str(), rellenoActual ? "si" : "no");
    figuras.push_back("<circle cx=\"" + std::to_string(a) + "\" cy=\"" + std::to_string(b) +
                      "\" r=\"" + std::to_string(r) + "\" " + estilo() + "/>");
    guardarSVG();
}
void dibujarTriangulo(int a, int b, int c, int d, int e, int f) {
    printf("-> triangulo (%d,%d) (%d,%d) (%d,%d) color=%s relleno=%s\n", a, b, c, d, e, f,
           colorActual.c_str(), rellenoActual ? "si" : "no");
    figuras.push_back("<polygon points=\"" + std::to_string(a) + "," + std::to_string(b) + " " +
                      std::to_string(c) + "," + std::to_string(d) + " " +
                      std::to_string(e) + "," + std::to_string(f) + "\" " + estilo() + "/>");
    guardarSVG();
}
%}

%code requires { struct Valor; }

%union {
    int         num;
    char       *str;
    const char *cstr;
    Valor      *val;
}

%token DIBUJAR FIN LINEA CUADRO REDONDO TRIANGULO COLOR RELLENO ASIGNAR
%token ROJO VERDE AZUL AMARILLO BLANCO SI NO
%token <num> ENTERO
%token <str> ID

%type <num>  C B bool
%type <cstr> colores
%type <val>  var_asig

%%

prog      : DIBUJAR { printf("== inicio del dibujo ==\n"); iniciarSVG(); }
            inst_list FIN { printf("== fin del dibujo ==\n"); }
          ;

inst_list : inst_list inst
          | inst
          ;

inst      : inst_asig
          | inst_dib
          | inst_set
          ;

inst_asig : ASIGNAR ID '=' var_asig
              {
                  tabla[$2] = *$4;
                  printf("-> %s asignado\n", $2);
                  delete $4; free($2);
              }
          ;

inst_dib  : LINEA '(' C ',' C ',' C ',' C ')'
              { dibujarLinea($3, $5, $7, $9); }
          | CUADRO '(' C ',' C ',' C ',' C ')'
              { dibujarCuadro($3, $5, $7, $9); }
          | REDONDO '(' C ',' C ',' C ')'
              { dibujarRedondo($3, $5, $7); }
          | TRIANGULO '(' C ',' C ',' C ',' C ',' C ',' C ')'
              { dibujarTriangulo($3, $5, $7, $9, $11, $13); }
          ;

/* Sugerencia de la profesora: los colores directamente en inst_set */
inst_set  : COLOR '(' ROJO ')'      { fijarColor("rojo"); }
          | COLOR '(' VERDE ')'     { fijarColor("verde"); }
          | COLOR '(' AZUL ')'      { fijarColor("azul"); }
          | COLOR '(' AMARILLO ')'  { fijarColor("amarillo"); }
          | COLOR '(' BLANCO ')'    { fijarColor("blanco"); }
          | COLOR '(' ID ')'        { fijarColorId($3); free($3); }
          | RELLENO '(' B ')'       { fijarRelleno($3 != 0); }
          | RELLENO '(' ID ')'      { fijarRellenoId($3); free($3); }
          ;

var_asig  : colores   { $$ = new Valor{T_COLOR,  0,  $1}; }
          | ENTERO    { $$ = new Valor{T_ENTERO, $1, ""}; }
          | bool      { $$ = new Valor{T_BOOL,   $1, ""}; }
          ;

B         : bool      { $$ = $1; }
          ;

C         : ENTERO    { $$ = $1; }
          | ID        { $$ = valorEntero($1); free($1); }
          ;

bool      : SI        { $$ = 1; }
          | NO        { $$ = 0; }
          ;

colores   : ROJO      { $$ = "rojo"; }
          | VERDE     { $$ = "verde"; }
          | AZUL      { $$ = "azul"; }
          | AMARILLO  { $$ = "amarillo"; }
          | BLANCO    { $$ = "blanco"; }
          ;

%%

void yyerror(const char *s) {
    printf("Error de sintaxis: %s\n", s);
}

int main() {
    printf("=== Traductor BLOCK ===\n");
    printf("Escribe tu programa (empieza con 'dibujar', termina con 'fin').\n");
    printf("Ctrl+D para salir.\n\n");
    yyparse();
    return 0;
}

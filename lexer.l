/*# *******************************************************
# Nom ..........: lexer.l
# Rôle ........ : Auteur
# Auteur ...... : Doryan, Dijoux
# Version ..... : V1.0 du 14/05/2024
# Licence ..... : réalisé dans le cadre du cours Interprétation et Compilation
# (L3/I&I)
# Compilation : make
# Usage : Pour exécuter : ./chart_parser
#********************************************************/
%{
#define YY_NO_INPUT 1 // evite de generer des fonctions non utilisées
#define YY_NO_UNPUT 1 // evite de generer des fonctions non utilisées
#include "chart_types.h"
#include "parser.tab.h" 
%}

%%
"barre"                { return BARRE;}
"camembert"            { return CAMEMBERT;}
"ligne"                { return LIGNE;}
"donnee"               { return DONNEE; }
"titre"                { return TITRE; }
"couleur"              { return COULEUR; }
"xlabel"               { return XLABEL; }
"ylabel"               { return YLABEL; }
"couleurs"             { return COLORS;}
[0-9]+(\.[0-9]+)?      { yylval.number = atof(yytext); return NUMBER; }  // Accepte les entiers et les flottants
"q"		       { return QUIT;}
\"[^\"]*\"             { yytext[strlen(yytext)-1] = '\0'; yylval.string = strdup(yytext+1); return STRING_WITH_SPACES; } // chaine avec espaces
[a-zA-ZÀ-ÖØ-öø-ÿ_]+    {yylval.string= strdup(yytext); return STRING; }
[ \t]+                 { /* Ignorer les espaces blancs */ }
\n                     {return EOL;}
%%

int yywrap() {
    return 1;
}

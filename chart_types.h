/*# *******************************************************
# Nom ..........: chart_types.h
# Rôle ........ : Auteur
# Auteur ...... : Doryan, Dijoux
# Version ..... : V0.1 du 15/05/2024
# Licence ..... : réalisé dans le cadre du cours Interprétation et Compilation
# (L3/I&I)
#********************************************************/
#ifndef CHART_TYPES_H
#define CHART_TYPES_H

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <json-c/json.h>

// Structure pour donnée individuelle
typedef struct Data {
	char* name;
	double value;
	struct Data *next; // Pointeur vers la prochaine donnée dans la liste chaînée
} t_Data;

// Structure pour couleurs camembert
typedef struct Strings{
	char * string;
	struct Strings *next; // Pointeur vers la prochaine chaîne dans la liste chaînée
} t_Strings;

// Structure pour graphique
typedef struct Chart {
	char* type;
	char* title;
	t_Data* data_head; 
	char* color;
	char *xlabel;
	char *ylabel;
	t_Strings *colors;
	int nb_value;
    	int nb_string;
} t_Chart;



#endif // CHART_TYPES_H

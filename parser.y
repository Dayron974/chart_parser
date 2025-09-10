/*# *******************************************************
# Nom ..........: parser.y
# Rôle ........ : Auteur
# Auteur ...... : Doryan, Dijoux
# Version ..... : V1.0 du 05/06/2024
# Licence ..... : réalisé dans le cadre du cours Interprétation et Compilation
# (L3/I&I)
# Compilation : make
# Usage : Pour exécuter : ./chart_parser
#********************************************************/
%{
#include "chart_types.h"

// affiche les erreurs de syntaxe
void yyerror(const char *s) { printf("Erreur : %s\n", s); }

// fonction d'analyse lexicale générée par Flex
extern int yylex();
t_Chart* current_chart = NULL; // Variable globale pour suivre le graphique actuel

// Tableaux de couleurs valides en anglais puis français
const char* valid_colors[] = {
    "red", "green", "blue", "yellow", "purple", "orange", "black", "white", "gray", "brown", NULL
};

const char* french_colors[] = {
    "rouge", "vert", "bleu", "jaune", "violet", "orange", "noir", "blanc", "gris", "marron", NULL
};

// executer le script Python
void python_script() 
{
	char command[18] = "python3 script.py";
	int result = system(command);
	if (result == -1)
	{
		perror("Erreur lors de l'exécution du script Python");
	}
}

// libère la mémoire allouée
void free_chart(t_Chart* chart) {
	if (chart != NULL) {

		if (chart->type != NULL) {
			free(chart->type);
		}

		if (chart->title != NULL) {
			free(chart->title);
		}

		t_Data* current = chart->data_head;
		while (current != NULL) {
			t_Data* next = current->next;
			if (current->name != NULL) {
				free(current->name);
			}
			free(current);
			current = next;
		}

		if (chart->color != NULL) {
			free(chart->color);
		}
        
		if (chart->xlabel != NULL) {
			free(chart->xlabel);
		}
        
		if (chart->ylabel != NULL) {
			free(chart->ylabel);
		}
        
		t_Strings *current_color = chart->colors;
		while (current_color != NULL) {
			t_Strings *next = current_color->next;
			free(current_color->string);
			free(current_color);
			current_color = next;
		}
		free(chart);
	}
}

// ajoute des donnees a la liste des donnees
t_Data * add_data(char * x, double y, t_Data * list)
{
	t_Data *nouveau = (t_Data *)malloc(sizeof(t_Data));
	if(nouveau == NULL)
	{
		yyerror("Problème d'allocation dynamique des données");
		free_chart(current_chart);
		return NULL;
	}
	nouveau->name = (char *)malloc(strlen(x)*sizeof(char) +1);
	if(nouveau->name == NULL)
	{
		yyerror("Problème d'allocation dynamique du nom de la donnee");
		free_chart(current_chart);
		free(nouveau);
		return NULL;
	}
	strcpy(nouveau->name, x);
	current_chart->nb_value +=1;
	nouveau->value = y;
	nouveau->next = NULL;
	
	if(list == NULL)
	{
		list = nouveau;
	}
	else
	{
		t_Data * current = list;
		while(current->next != NULL)
		{
			current = current->next;
		}
		current->next = nouveau;
		
	}
	return list;
}

// ajoute des couleurs a la liste des couleurs
t_Strings * add_color(const char *chaine, t_Strings *list)
{
	t_Strings * nouveau = (t_Strings *)malloc(sizeof(t_Strings));
	if(nouveau == NULL)
	{
		yyerror("Problème d'allocation dynamique des listes de couleurs");
		free_chart(current_chart);
		return NULL;  
	}
	nouveau->string = (char *)malloc(strlen(chaine)*sizeof(char) +1);
	if(nouveau->string == NULL)
	{
		yyerror("Problème d'allocation dynamique d'une couleur du graphique");
		free_chart(current_chart);
		return NULL;  
	}
	strcpy(nouveau->string, chaine);
	nouveau->next = NULL;
	if (list == NULL) 
	{
		return nouveau;
	}
	else
	{
		t_Strings * current = list;
		while(current->next != NULL)
		{
			current = current->next;
		}
		current->next = nouveau;
		nouveau->next = NULL;
		return list;
	}
}

// verifie si la couleur est valide 
int is_valid_color(const char* color) 
{
	for (int i = 0; french_colors[i] != NULL; i++) 
	{
		if (strcmp(french_colors[i], color) == 0) 
		{
			return 1;
		}
	}
	return 0;
}

// traduis la couleur pour correspondre à maptolib
const char* translate_color(char* french_color) 
{
	for (int i = 0; french_colors[i] != NULL; i++) 
	{
		if (strcmp(french_colors[i], french_color) == 0) 
		{
		    return valid_colors[i];
		}
	}
	return NULL;
}
		
// Exporte les donnees du graphique en JSON
void export_to_json(t_Chart *chart) {
    json_object *jobj = json_object_new_object();
    json_object_object_add(jobj, "type", json_object_new_string(chart->type));
    if (chart->title) {
        json_object_object_add(jobj, "title", json_object_new_string(chart->title));
    }
    if (chart->color) {
        json_object_object_add(jobj, "color", json_object_new_string(chart->color));
    }
    if (chart->xlabel) {
        json_object *jxlabel = json_object_new_string(chart->xlabel);
        json_object_object_add(jobj, "xlabel", jxlabel);
    }

    if (chart->ylabel) {
        json_object *jylabel = json_object_new_string(chart->ylabel);
        json_object_object_add(jobj, "ylabel", jylabel);
    }
    
    if (chart->colors) {
        json_object *jcolors = json_object_new_array();
        t_Strings *current_color = chart->colors;
        while (current_color != NULL) {
            json_object_array_add(jcolors, json_object_new_string(current_color->string));
            current_color = current_color->next;
        }
        json_object_object_add(jobj, "colors", jcolors);
    }

    json_object *jdata = json_object_new_array();
    t_Data *current = chart->data_head;
    while (current != NULL) {
        json_object *jentry = json_object_new_object();
        json_object_object_add(jentry, "name", json_object_new_string(current->name));
        json_object_object_add(jentry, "value", json_object_new_int(current->value));
        json_object_array_add(jdata, jentry);
        current = current->next;
    }
    json_object_object_add(jobj, "data", jdata);

    FILE *fp = fopen("chart_data.json", "w");
    if (fp) {
        fprintf(fp, "%s", json_object_to_json_string(jobj));
        fclose(fp);
    }

    json_object_put(jobj);
}

%}

%union {
	char* string;
	double number;
}

%token DONNEE TITRE COULEUR BARRE CAMEMBERT LIGNE XLABEL YLABEL COLORS EOL QUIT
%token <string> STRING
%token <string> STRING_WITH_SPACES
%token <number> NUMBER
%type <string> chart_type_value

%%

// permet de saisir plusieurs lignes
start: start_line
	| start start_line
	;

// definition d'une ligne de description
start_line: initialize_chart chart_type data_list options EOL{ 
	if (current_chart != NULL) 
	{
		// copie les infos graphiques dans un JSON
		export_to_json(current_chart);
		// affiche le graphique
		python_script();
		free_chart(current_chart);
		current_chart = NULL;
	}
}
	| error EOL { // ne stoppe pas l'analyse apres une erreur syntaxique
	free_chart(current_chart);
        yyerror("Erreur de syntaxe détectée. Reprise de l'analyse.");
        yyerrok; // Réinitialise l'état d'erreur
}
	| quitter
	;
	
quitter: QUIT {
	YYABORT; // arreter l'analyse syntaxique
	}
;

// permet d'allouer une structure pour le graphique courant
initialize_chart: /* rien */{
	current_chart = (t_Chart*)malloc(sizeof(t_Chart));
	if(current_chart == NULL)
	{
		yyerror("Problème d'allocation dynamique du graphique");
		free_chart(current_chart);
		YYABORT;  // stoppe l'analyse syntaxique
	}
	else
	{
		current_chart->type = NULL;
		current_chart->data_head = NULL;
		current_chart->title = NULL;
		current_chart->color = NULL;
		current_chart->xlabel = NULL;
		current_chart->ylabel = NULL;
		current_chart->colors = NULL;
		current_chart->nb_string = 0;
		current_chart->nb_value = 0;
	}
}
;

// recupère le type de graphique
chart_type: chart_type_value {
	current_chart->type = (char *)malloc(strlen($1)*sizeof(char) +1);
	if(current_chart->type == NULL)
	{
		yyerror("Problème d'allocation dynamique du type du graphique");
		free_chart(current_chart);
		YYABORT;  // arrêter l'analyse syntaxique
	}
	strcpy(current_chart->type, $1);
}
;
// type de graphique
chart_type_value: BARRE { $$ = "bar"; }
	| CAMEMBERT { $$ = "pie"; }
	| LIGNE { $$ = "line"; }
   

options: /* peut etre rien */
	| options option
;

// les différentes options
option: TITRE STRING_WITH_SPACES { 
	current_chart->title = (char *)malloc(strlen($2)*sizeof(char) +1);
	if(current_chart->title == NULL)
	{
		yyerror("Problème d'allocation dynamique du titre du graphique");
		free_chart(current_chart);
		YYABORT;  // arrêter l'analyse syntaxique
	}
	strcpy(current_chart->title, $2);
	free($2);
	}
	| COULEUR STRING { 
	if (strcmp(current_chart->type, "bar") == 0 || strcmp(current_chart->type, "line") == 0) 
	{
		if (!is_valid_color($2)) 
		{
			yyerror("Couleur non disponible");
			free($2);
			free_chart(current_chart);
			current_chart = NULL; // pour ne pas afficher le graphe
		}
		else
		{
			const char * translation = translate_color($2);
			current_chart->color = (char *)malloc(strlen(translation)*sizeof(char) +1);
			if(current_chart->color == NULL)
			{
				yyerror("Problème d'allocation dynamique de la couleur du graphique");
				free_chart(current_chart);
				free($2);
				YYABORT;
			}
			strcpy(current_chart->color, translation);
			current_chart->nb_string +=1;
			free($2);
		}
	}
	else 
	{
		yyerror("Option couleur unique disponible uniquement pour les graphiques à barres et en lignes");
		free_chart(current_chart);
		free($2);
		current_chart = NULL; // pour ne pas afficher le graphe
	}
	}
	| XLABEL STRING_WITH_SPACES {
	if (strcmp(current_chart->type, "bar") == 0 || strcmp(current_chart->type, "line") == 0) 
	{
		current_chart->xlabel = (char *)malloc(strlen($2) + 1);
		if (current_chart->xlabel == NULL) 
		{
			yyerror("Problème d'allocation dynamique de l'étiquette x du graphique");
			free_chart(current_chart);
			YYABORT;  // arrêter l'analyse syntaxique
		}
		strcpy(current_chart->xlabel, $2);
		free($2);
	}
	else 
	{
		yyerror("Option xlabel disponible uniquement pour les graphiques à barres et en lignes");
		free($2);
		free_chart(current_chart);
		current_chart = NULL; // pour ne pas afficher le graphe
	}
	}
	| YLABEL STRING_WITH_SPACES {
	if (strcmp(current_chart->type, "bar") == 0 || strcmp(current_chart->type, "line") == 0) 
	{
		current_chart->ylabel = (char *)malloc(strlen($2) + 1);
		if (current_chart->ylabel == NULL) 
		{
			yyerror("Problème d'allocation dynamique de l'étiquette x du graphique");
			free_chart(current_chart);
			YYABORT;  // arrêter l'analyse syntaxique
		}
		strcpy(current_chart->ylabel, $2);
		free($2);
	}
	else 
	{
		yyerror("Option ylabel disponible uniquement pour les graphiques à barres et en lignes");
		free($2);
		free_chart(current_chart);
		current_chart = NULL; // pour ne pas afficher le graphe
	}
	}
	| COLORS color_list {
	if(current_chart->nb_string != -1)
	{
		if(current_chart->nb_value != current_chart->nb_string)
		{
			yyerror("Option couleurs n'est pas suivie du bon nombre de couleurs (doit etre egal au nombre de donnees)");
			free_chart(current_chart);
			current_chart = NULL; // pour ne pas afficher le graphe
		}
	}
	free_chart(current_chart);
	current_chart = NULL; // pour ne pas afficher le graphe
	}
;
	
color_list: STRING {
	if (strcmp(current_chart->type, "pie") == 0) 
	{
		if (!is_valid_color($1)) 
		{
			yyerror("Couleur non disponible");
			free($1);
			current_chart->nb_string = -1;
		}
		else
		{
			const char * translation = translate_color($1);
			current_chart->colors = add_color(translation, current_chart->colors);
			current_chart->nb_string +=1; //flag permettant de free graphique dans la production COLORS color_list
			free($1);
		}
	}
	else 
	{
		yyerror("Option couleurs disponible uniquement pour les graphiques en camembert");
		current_chart->nb_string = -1;//flag permettant de free graphique dans la production COLORS color_list
	}
}
	| color_list STRING {
	if (strcmp(current_chart->type, "pie") == 0) 
	{
		if (!is_valid_color($2)) 
		{
			yyerror("Couleur non disponible");
			free($2);
			current_chart->nb_string = -1;
		}
		else
		{
			const char * translation = translate_color($2);
			current_chart->colors = add_color(translation, current_chart->colors);
			current_chart->nb_string +=1;//flag permettant de free graphique dans la production COLORS color_list
			free($2);
		}
	}
}
;

// mot clef "donnee" + liste de donnees
data_list: DONNEE data_items
;

data_items: data_item
	| data_items data_item
;

data_item: STRING NUMBER {
	current_chart->data_head = add_data($1, $2, current_chart->data_head);
	if(current_chart->data_head == NULL)
	{
		YYABORT;
	}
	}
	| NUMBER NUMBER {
	char buffer[20];
	//chaine de caracteres pour correspondre a add_data
	snprintf(buffer, sizeof(buffer), "%g", $1);// Utilise %g pour gérer les flottants
	current_chart->data_head = add_data(buffer, $2, current_chart->data_head);
	if(current_chart->data_head == NULL)
	{
		YYABORT;
	}
	}
;

%%

int main() 
{
	printf("Entrez la description du graphique (saisissez \"q\" pour quitter).\n");
	yyparse();
}

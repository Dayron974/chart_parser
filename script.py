# *******************************************************
# Nom ..........: scrpit.py
# Rôle ........ : Auteur
# Auteur ...... : Doryan, Dijoux
# Version ..... : V0.1 du 04/06/2024
# Licence ..... : réalisé dans le cadre du cours Interprétation et Compilation
# (L3/I&I)
#********************************************************/
import json
import matplotlib.pyplot as plt

def create_chart_from_json(json_file):
	with open(json_file, 'r') as f:
		chart_data = json.load(f)
    
	chart_type = chart_data.get("type")
	title = chart_data.get("title")
	data = chart_data.get("data", [])
	color = chart_data.get("color", None)
	xlabel = chart_data.get("xlabel", "")
	ylabel = chart_data.get("ylabel", "")
	colors = chart_data.get("colors", [])

	names = [item['name'] for item in data]
	values = [item['value'] for item in data]

	if chart_type == "bar":
		plt.bar(names, values, color=color)
	elif chart_type == "pie":
		# Vérification de la longueur de la liste de couleurs
        	if len(colors) < len(values):
            		colors = None #utilise couleurs par défaut
        	plt.pie(values, labels=names, colors=colors, autopct='%1.1f%%')
	elif chart_type == "line":
		plt.plot(names, values, marker='o', color=color)
	else:
		raise ValueError(f"Type de graphique non supporté : {chart_type}")

	plt.title(title)
	plt.xlabel(xlabel)
	plt.ylabel(ylabel)
	plt.show()

# Utilisation du script
create_chart_from_json('chart_data.json')

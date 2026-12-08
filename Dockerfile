# Image de base légère avec Python
FROM python:3.12-slim

# Dossier de travail dans le conteneur
WORKDIR /app

# On copie d'abord requirements.txt seul pour profiter du cache Docker
# (si le code change mais pas les dépendances, pip install n'est pas refait)
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Puis on copie le reste du code de l'application
COPY app.py contacts.csv ./

# Le serveur Flask écoute sur le port 5000
EXPOSE 5000

# Démarrage de l'application
CMD ["python", "app.py"]

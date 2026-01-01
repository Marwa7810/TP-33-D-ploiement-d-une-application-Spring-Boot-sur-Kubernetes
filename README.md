# Lab : Déploiement d'une Application Spring Boot sur Kubernetes

Ce laboratoire démontre comment conteneuriser une application Spring Boot simple et la déployer sur un cluster Kubernetes. L'application expose une API REST qui lit un message de configuration injecté via un ConfigMap Kubernetes.

![Aperçu](screans/1.png)

## 📋 Prérequis

*   **Java 17**
*   **Maven**
*   **Docker**
*   **Kubernetes Cluster** (Minikube, Kind, ou Docker Desktop avec Kubernetes activé)
*   **kubectl** (Ligne de commande Kubernetes)

## 🚀 Installation et Démarrage

### 1. Cloner le projet
```bash
git clone <votre-repo>
cd Tp33
```

### 2. Construire l'application (JAR)
Compilez le projet et créez le fichier JAR exécutable :
```bash
mvn clean package
```

### 3. Construire l'image Docker
Construisez l'image Docker de l'application. Assurez-vous d'être dans le répertoire racine du projet (là où se trouve le `Dockerfile`).

```bash
docker build -t demo-k8s:1.0.0 .
```

> **Note :** Si vous utilisez Minikube, pensez à pointer votre terminal vers le démon Docker de Minikube avant de construire l'image :
> `eval $(minikube docker-env)`

### 4. Déploiement sur Kubernetes

Appliquez les fichiers de configuration Kubernetes dans l'ordre suivant :

**a. Créer le ConfigMap**
Le ConfigMap contient la configuration de l'application (le message à afficher).
```bash
kubectl apply -f k8s-configmap.yaml
```

**b. Créer le Déploiement (Deployment)**
Le déploiement gère les Pods de l'application (2 répliques configurées).
```bash
kubectl apply -f k8s-deployment.yaml
```

**c. Créer le Service**
Le service expose l'application pour qu'elle soit accessible.
```bash
kubectl apply -f k8s-service.yaml
```

## ✅ Vérification

1.  **Vérifier les Pods :**
    Assurez-vous que les pods sont en statut `Running`.
    ```bash
    kubectl get pods -n lab-k8s
    ```
    *(Note : Le namespace est `lab-k8s`. Si vous ne l'avez pas créé, vous devrez peut-être le faire (`kubectl create namespace lab-k8s`) ou ajuster les fichiers YAML).*

2.  **Accéder à l'application :**
    Si vous utilisez `NodePort` ou `LoadBalancer`, récupérez l'URL ou le port. Avec Minikube :
    ```bash
    minikube service demo-k8s-service -n lab-k8s --url
    ```
    
    Testez l'endpoint Hello :
    ```bash
    curl http://<IP>:<PORT>/api/hello
    ```
    
    Réponse attendue :
    ```json
    {"message":"Welcome to Kubernetes Lab!","status":"OK"}
    ```

## 🛠️ Concepts Clés Abordés

*   **Deployment** : Gestion des répliques de l'application et des mises à jour.
*   **ConfigMap** : Externalisation de la configuration (`APP_MESSAGE`). L'application lit cette valeur sans recompiler le code.
*   **Probes (Sondes)** :
    *   `readinessProbe` : Vérifie si l'application est prête à recevoir du trafic (`/api/hello`).
    *   `livenessProbe` : Vérifie si l'application est toujours en vie (`/actuator/health`).
*   **Actuator** : Utilisé pour exposer les métriques de santé pour le `livenessProbe`.

## 📁 Structure du Projet

*   `src/main/java/.../DemoK8sApplication.java` : Point d'entrée Spring Boot.
*   `src/main/java/.../api/HelloController.java` : Contrôleur REST simple.
*   `Dockerfile` : Instructions pour conteneuriser l'application.
*   `k8s-*.yaml` : Manifestes Kubernetes pour le déploiement.

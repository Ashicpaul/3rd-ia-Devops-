# TaskMaster — Automated CI/CD Pipeline

**Project:** Automated CI/CD Pipeline for Containerized Web Application  
**Tools:** Git · GitHub · Jenkins · Docker · Kubernetes · Ansible  
**App:** Task Manager (Python Flask)

## Recent Updates / Current Progress
- ✅ **GitHub Connection:** GitHub has been successfully connected.
- ✅ **Local App Testing:** Dependencies verified and Flask application is running locally at `http://localhost:5000`.

---

## Project Architecture

```
Developer → GitHub → Jenkins (CI/CD) → Docker Hub → Kubernetes (K8s)
                                ↑
                           Ansible (IaC Setup)
```

## Tech Stack

| Layer            | Technology          | Purpose                         |
|------------------|--------------------|---------------------------------|
| Application      | Python Flask        | Simple web app                  |
| Version Control  | Git + GitHub        | Source code management          |
| CI/CD            | Jenkins             | Automated build & deploy        |
| Containerization | Docker              | Package app into containers     |
| Registry         | Docker Hub          | Store Docker images             |
| Orchestration    | Kubernetes (Minikube)| Run and scale containers       |
| IaC              | Ansible             | Automate server setup           |

---

## Folder Structure

```
devops-cicd-project/
├── app/
│   ├── app.py               ← Flask application
│   ├── requirements.txt     ← Python dependencies
│   └── templates/
│       └── index.html       ← Frontend UI
├── kubernetes/
│   ├── deployment.yaml      ← K8s Deployment (3 replicas)
│   ├── service.yaml         ← K8s Service (NodePort 30007)
│   └── configmap.yaml       ← App environment config
├── ansible/
│   ├── playbook.yml         ← Server setup automation
│   └── inventory.ini        ← Target hosts
├── Dockerfile               ← Container image definition
├── docker-compose.yml       ← Local dev setup
├── Jenkinsfile              ← CI/CD pipeline definition
├── .gitignore
└── .dockerignore
```

---

## Step-by-Step Implementation Guide

### Step 1 — Git Setup

```bash
# Initialize repo
git init
git remote add origin https://github.com/YOUR_USERNAME/taskmaster-devops.git

# Create development branch
git checkout -b develop

# Add files and commit
git add .
git commit -m "feat: initial project setup"
git push -u origin develop

# Merge to main via Pull Request on GitHub
```

**Git Workflow:**
- `main` branch → production-ready code
- `develop` branch → active development
- Always push to `develop`, create PR to merge into `main`
- Jenkins triggers on `main` branch merge

---

### Step 2 — Run App Locally (Test First)

```bash
cd app
pip install -r requirements.txt
python app.py
# Visit: http://localhost:5000
```

---

### Step 3 — Docker (Local)

```bash
# Build the Docker image
docker build -t taskmaster-app:v1 .

# Run the container
docker run -d -p 5000:5000 --name taskmaster taskmaster-app:v1

# Verify
docker ps
docker logs taskmaster
curl http://localhost:5000/health

# Stop
docker stop taskmaster && docker rm taskmaster
```

**Or use Docker Compose:**
```bash
docker compose up --build
# Visit: http://localhost:5000
```

---

### Step 4 — Push to Docker Hub

```bash
# Login
docker login

# Tag and push
docker tag taskmaster-app:v1 YOUR_DOCKERHUB_USERNAME/taskmaster-app:v1
docker push YOUR_DOCKERHUB_USERNAME/taskmaster-app:latest
```

---

### Step 5 — Ansible Setup (Install Jenkins + Docker)

```bash
# Install Ansible
pip install ansible

# Run the playbook (installs Docker, Jenkins, kubectl)
cd ansible
ansible-playbook -i inventory.ini playbook.yml --ask-become-pass

# Get Jenkins admin password after setup
sudo cat /var/lib/jenkins/secrets/initialAdminPassword
```

---

### Step 6 — Jenkins Configuration

1. Open Jenkins at `http://localhost:8080`
2. Enter the admin password from Ansible output
3. Install suggested plugins
4. Create admin user
5. Add credentials:
   - Go to **Manage Jenkins → Credentials → Global**
   - Add **Username + Password** for Docker Hub (ID: `dockerhub-credentials`)
6. Create Pipeline job:
   - New Item → Pipeline → name: `taskmaster-pipeline`
   - Under Pipeline → Definition: **Pipeline script from SCM**
   - SCM: Git → enter your GitHub repo URL
   - Script Path: `Jenkinsfile`
7. Add GitHub Webhook:
   - GitHub repo → Settings → Webhooks → Add
   - URL: `http://YOUR_JENKINS_IP:8080/github-webhook/`
   - Content type: `application/json`
   - Trigger: **Push events**

---

### Step 7 — Kubernetes (Minikube)

```bash
# Start Minikube
minikube start

# Update image name in deployment.yaml
# Replace IMAGE_PLACEHOLDER with: YOUR_DOCKERHUB_USERNAME/taskmaster-app:latest

# Apply all manifests
kubectl apply -f kubernetes/deployment.yaml
kubectl apply -f kubernetes/service.yaml
kubectl apply -f kubernetes/configmap.yaml

# Check status
kubectl get pods
kubectl get services
kubectl get deployments

# Access the app
minikube service taskmaster-service
# OR
minikube ip  # then visit http://<ip>:30007

# View logs
kubectl logs -l app=taskmaster

# Scale up to 5 replicas (demo scaling)
kubectl scale deployment taskmaster-deployment --replicas=5
kubectl get pods   # watch them appear
```

---

### Step 8 — Trigger the Full Pipeline

```bash
# Make a change to the app
echo "# change" >> app/app.py

git add .
git commit -m "feat: trigger pipeline demo"
git push origin develop

# Create Pull Request → merge to main
# Jenkins webhook fires → pipeline runs automatically
```

Watch Jenkins dashboard for live build progress!

---

## Expected Demo Flow

1. Show GitHub repo with the folder structure
2. Show `git push` triggering Jenkins (via webhook)
3. Jenkins dashboard: watch all 5 stages turn green
4. Show Docker Hub with the pushed image
5. Show `kubectl get pods` with 3 running pods
6. Open the app in browser: `http://<minikube-ip>:30007`
7. Add a task, mark it done — show it works!
8. Scale: `kubectl scale deployment taskmaster-deployment --replicas=5`

---

## Viva Explanation — Each Tool

### Git / GitHub
> "Git is a version control system that tracks every change to our code. GitHub hosts the repository and acts as the central source of truth. We use a branch strategy — develop for work-in-progress, main for production. A push to main triggers our Jenkins pipeline automatically via a webhook."

### Jenkins
> "Jenkins is our CI/CD automation server. The Jenkinsfile in our repo defines 5 stages: Checkout, Build & Test, Docker Build, Docker Push, and Kubernetes Deploy. When a developer pushes code, the GitHub webhook notifies Jenkins and the pipeline runs automatically — no manual steps."

### Docker
> "Docker packages our Flask application and all its dependencies into a container image. This image runs identically on any machine. Our Dockerfile defines the base Python image, copies the app, installs dependencies, and runs it with Gunicorn. The image is versioned and pushed to Docker Hub."

### Kubernetes
> "Kubernetes is our container orchestration platform. It runs our app across 3 replicas for high availability, automatically restarts crashed pods, and exposes the app via a Service. We use a Deployment for rolling updates — no downtime when deploying new versions."

### Ansible
> "Ansible is our Infrastructure as Code tool. Instead of manually installing Docker, Jenkins, and kubectl on every server, we wrote a playbook that does it all automatically and repeatably. This makes our infrastructure auditable, versionable, and reproducible."

---

## Troubleshooting

```bash
# Jenkins not starting?
sudo systemctl status jenkins
sudo journalctl -u jenkins -n 50

# Docker permission denied?
sudo usermod -aG docker $USER && newgrp docker

# Pod stuck in Pending?
kubectl describe pod <pod-name>

# Minikube reset?
minikube delete && minikube start

# Check all K8s resources
kubectl get all -n default
```

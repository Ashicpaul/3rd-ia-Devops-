// ─────────────────────────────────────────────────────────
// Jenkinsfile — CI/CD Pipeline for TaskMaster App
//
// Pipeline stages:
//   1. Checkout       - Pull source code from GitHub
//   2. Build & Test   - Install deps, run basic tests
//   3. Docker Build   - Build the Docker image
//   4. Docker Push    - Push image to Docker Hub
//   5. Deploy         - Apply Kubernetes manifests
// ─────────────────────────────────────────────────────────

pipeline {

    // Run on any available Jenkins agent
    agent any

    // ── Environment variables ──────────────────────────
    environment {
        // Your Docker Hub username (set in Jenkins Credentials)
        DOCKER_HUB_USER = credentials('dockerhub-username')

        // Docker image name and tag
        IMAGE_NAME      = "taskmaster-app"
        IMAGE_TAG       = "v${BUILD_NUMBER}"   // e.g. v5
        FULL_IMAGE      = "${DOCKER_HUB_USER}/${IMAGE_NAME}:${IMAGE_TAG}"
        LATEST_IMAGE    = "${DOCKER_HUB_USER}/${IMAGE_NAME}:latest"

        // Kubernetes namespace
        K8S_NAMESPACE   = "default"
    }

    // ── Pipeline options ───────────────────────────────
    options {
        timestamps()                      // Add timestamps to console log
        timeout(time: 20, unit: 'MINUTES')
        buildDiscarder(logRotator(numToKeepStr: '5'))
    }

    // ── Stages ────────────────────────────────────────
    stages {

        // ── Stage 1: Checkout ──────────────────────────
        stage('Checkout') {
            steps {
                echo "=== Stage 1: Checking out source code ==="
                checkout scm
                sh 'echo "Branch: $(git rev-parse --abbrev-ref HEAD)"'
                sh 'echo "Commit: $(git rev-parse --short HEAD)"'
            }
        }

        // ── Stage 2: Build & Test ─────────────────────
        stage('Build & Test') {
            steps {
                echo "=== Stage 2: Installing dependencies and running tests ==="
                sh '''
                    python3 -m venv venv
                    . venv/bin/activate
                    pip install -r app/requirements.txt
                    echo "Dependencies installed."

                    # Basic smoke test: import the app module
                    cd app
                    python -c "from app import app; print('App imported successfully')"
                    echo "Smoke test passed."
                '''
            }
        }

        // ── Stage 3: Docker Build ─────────────────────
        stage('Docker Build') {
            steps {
                echo "=== Stage 3: Building Docker image: ${FULL_IMAGE} ==="
                sh '''
                    docker build -t ${FULL_IMAGE} -t ${LATEST_IMAGE} .
                    echo "Docker image built successfully."
                    docker images | grep ${IMAGE_NAME}
                '''
            }
        }

        // ── Stage 4: Docker Push ──────────────────────
        stage('Docker Push') {
            steps {
                echo "=== Stage 4: Pushing image to Docker Hub ==="
                withCredentials([usernamePassword(
                    credentialsId: 'dockerhub-credentials',
                    usernameVariable: 'DOCKER_USER',
                    passwordVariable: 'DOCKER_PASS'
                )]) {
                    sh '''
                        echo "${DOCKER_PASS}" | docker login -u "${DOCKER_USER}" --password-stdin
                        docker push ${FULL_IMAGE}
                        docker push ${LATEST_IMAGE}
                        echo "Image pushed: ${FULL_IMAGE}"
                    '''
                }
            }
        }

        // ── Stage 5: Deploy to Kubernetes ─────────────
        stage('Deploy to Kubernetes') {
            steps {
                echo "=== Stage 5: Deploying to Kubernetes ==="
                sh '''
                    # Update the image tag in deployment YAML on the fly
                    sed -i "s|IMAGE_PLACEHOLDER|${FULL_IMAGE}|g" kubernetes/deployment.yaml

                    # Apply manifests
                    kubectl apply -f kubernetes/deployment.yaml --namespace=${K8S_NAMESPACE}
                    kubectl apply -f kubernetes/service.yaml    --namespace=${K8S_NAMESPACE}
                    kubectl apply -f kubernetes/configmap.yaml  --namespace=${K8S_NAMESPACE}

                    # Wait for rollout to complete
                    kubectl rollout status deployment/taskmaster-deployment \
                        --namespace=${K8S_NAMESPACE} \
                        --timeout=120s

                    echo "Deployment successful!"
                    kubectl get pods --namespace=${K8S_NAMESPACE}
                '''
            }
        }
    }

    // ── Post-build actions ────────────────────────────
    post {
        success {
            echo "✅ Pipeline SUCCESS — Build #${BUILD_NUMBER} deployed."
        }
        failure {
            echo "❌ Pipeline FAILED — Check logs for Build #${BUILD_NUMBER}."
        }
        always {
            // Clean up Docker images from agent to save disk space
            sh 'docker rmi ${FULL_IMAGE} ${LATEST_IMAGE} || true'
            cleanWs()
        }
    }
}

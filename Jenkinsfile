pipeline {
    agent any

    environment {
        IMAGE_NAME    = "daodat19/springboot-cicd-demo"
        IMAGE_TAG     = "${env.BUILD_NUMBER}"
        K8S_NAMESPACE = "datdq-demo"
    }

    stages {
        stage('1. Checkout') {
            steps {
                checkout scm
            }
        }

        stage('2. Unit Test') {
            steps {
                sh 'mvn test -B'
            }
        }

        stage('3. Build Docker Image') {
            steps {
                sh "docker build -t ${IMAGE_NAME}:${IMAGE_TAG} -t ${IMAGE_NAME}:latest ."
            }
        }

        stage('4. Push to Docker Hub') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'dockerhub-creds',
                    usernameVariable: 'DOCKER_USER',
                    passwordVariable: 'DOCKER_PASS'
                )]) {
                    sh 'echo "$DOCKER_PASS" | docker login -u "$DOCKER_USER" --password-stdin'
                    sh "docker push ${IMAGE_NAME}:${IMAGE_TAG}"
                    sh "docker push ${IMAGE_NAME}:latest"
                }
            }
        }

        stage('5. Deploy to Kubernetes (Helm)') {
            steps {
                withCredentials([file(credentialsId: 'k8s-kubeconfig', variable: 'KUBECONFIG')]) {
                    sh """
                        helm upgrade --install springboot-demo ./helm/demo-chart \
                          --namespace ${K8S_NAMESPACE} --create-namespace \
                          --set image.repository=${IMAGE_NAME} \
                          --set image.tag=${IMAGE_TAG} \
                          --wait --timeout 120s
                    """
                }
            }
        }
    }

    post {
        always {
            sh 'docker logout || true'
        }
        success {
            echo "Deploy thành công bản ${IMAGE_NAME}:${IMAGE_TAG} lên K8s!"
        }
        failure {
            echo "Pipeline thất bại ở build #${env.BUILD_NUMBER}!"
        }
    }
}
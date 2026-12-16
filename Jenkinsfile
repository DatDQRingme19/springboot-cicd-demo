pipeline {
    agent any

    environment {
        // Nhớ thay <dockerhub-user> bằng username Docker Hub của bạn
        IMAGE_NAME    = "daodat19/springboot-cicd-demo"
        IMAGE_TAG     = "${env.BUILD_NUMBER}"   // Tag bất biến: 1, 2, 3... để K8s luôn Rolling Update
        K8S_NAMESPACE = "demo"
    }

        stage('1. Checkout') {
            steps {
                checkout scm    // Tự động kéo đúng nhánh & commit đã cấu hình trong Job Jenkins
            }
        }

        stage('2. Unit Test (Maven in Docker)') {
            steps {
                sh '''
                    docker run --rm \
                      -v "$PWD":/workspace \
                      -v maven-repo:/root/.m2 \
                      -w /workspace \
                      maven:3.9-eclipse-temurin-17-alpine \
                      mvn test -B
                '''
            }
        }
        stage('3. Build Docker Image') {
            steps {
                sh "docker build -t ${IMAGE_NAME}:${IMAGE_TAG} -t ${IMAGE_NAME}:latest ."
            }
        }

        stage('4. Push to Docker Hub') {
            when {
                // Chạy khi ở nhánh main (Multibranch) HOẶC khi tạo Pipeline Job đơn giản (BRANCH_NAME == null)
                anyOf {
                    branch 'main'
                    expression { env.BRANCH_NAME == null }
                }
            }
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
            sh 'docker logout || true'   // Luôn đăng xuất Docker Hub sau khi chạy xong
        }
        success {
            echo "Deploy thành công bản ${IMAGE_NAME}:${IMAGE_TAG} lên K8s!"
        }
        failure {
            echo "Pipeline thất bại ở build #${env.BUILD_NUMBER}!"
        }
    }
}
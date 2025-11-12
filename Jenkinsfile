pipeline {
    agent any
    environment {
        // Replace with your Docker Hub username/repository name
        DOCKER_IMAGE = "YOUR_DOCKERHUB_USER/my-nginx-app"
        // ID of the 'Username with password' credential stored in Jenkins for Docker Hub
        DOCKER_CREDENTIAL_ID = 'dockerhub-creds' 
    }
    
    stages {
        stage('Checkout Code') {
            steps {
                // Clones the code from the SCM configured in the Jenkins job
                checkout scm
            }
        }
        
        stage('Build Docker Image') {
            steps {
                script {
                    // Build the Docker image, tagging it with the Jenkins BUILD_NUMBER
                    dockerImage = docker.build("${DOCKER_IMAGE}:${env.BUILD_NUMBER}", ".")
                    echo "Built Docker image: ${dockerImage.id}"
                }
            }
        }
        
        stage('Push Image to Registry') {
            steps {
                // Use withRegistry to log into Docker Hub before pushing
                withCredentials([usernamePassword(credentialsId: DOCKER_CREDENTIAL_ID, passwordVariable: 'DOCKER_PASSWORD', usernameVariable: 'DOCKER_USERNAME')]) {
                    sh "docker login -u ${DOCKER_USERNAME} -p ${DOCKER_PASSWORD}"
                    sh "docker push ${DOCKER_IMAGE}:${env.BUILD_NUMBER}"
                    sh "docker tag ${DOCKER_IMAGE}:${env.BUILD_NUMBER} ${DOCKER_IMAGE}:latest"
                    sh "docker push ${DOCKER_IMAGE}:latest"
                }
            }
        }
        
        stage('Deploy to Server') {
            steps {
                // This step assumes you are deploying to the same machine Jenkins is running on,
                // or a machine accessible via SSH (requires the SSH Agent plugin).
                
                // Stop and remove any previous running container with the same name
                sh "docker stop my-web-container || true" 
                sh "docker rm my-web-container || true"

                // Run the new container from the latest image, exposing port 80
                sh "docker run -d --name my-web-container -p 8080:80 ${DOCKER_IMAGE}:latest"
            }
        }
    }
    
    post {
        always {
            // Cleanup: remove the image locally to save space
            sh "docker rmi ${DOCKER_IMAGE}:${env.BUILD_NUMBER} || true"
        }
        success {
            echo 'Pipeline finished successfully!'
        }
        failure {
            echo 'Pipeline failed. Check build logs.'
        }
    }
}


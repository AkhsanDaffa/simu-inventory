pipeline {
    agent any

    environment {
        IMAGE_NAME = "inventory-backend"
        TAG = "${BUILD_NUMBER}"
    }

    stages {
        stage('Checkout Code') {
            steps {
                checkout scm
                echo 'Sukses download source code dari GitHub'
            }
        }

        stage('Build Docker Image') {
            steps {
                script {
                    echo 'Building Docker Image...'
                    sh "docker build -t ${IMAGE_NAME}:${TAG} ./backend"
                }
            }
        }

        stage('Unit Test (Container)') {
            steps {
                script {
                    echo 'Running Test Container...'

                    sh "docker run --rm ${IMAGE_NAME}:${TAG} python --version"
                }
            }
        }
    }

    post {
        always {
            echo 'Pipeline selesai.'
        }
        success {
            echo 'Build Berhasil! Image siap.'
        }
        failure {
            echo 'Failed Build. Check Error Log'
        }
    }
}
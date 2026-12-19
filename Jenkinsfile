pipeline {
    agent { label 'docker' }

    options {
        timeout(time: 20, unit: 'MINUTES')
        disableConcurrentBuilds()
    }

    triggers {
        pollSCM('H/5 * * * *')
    }

    stages {
        stage('Build') {
            steps {
                sh 'sh ci/build.sh'
            }
        }
        stage('Test') {
            steps {
                sh 'sh ci/test.sh'
            }
        }
        stage('Scan') {
            steps {
                sh 'sh ci/scan.sh'
            }
        }
    }
}

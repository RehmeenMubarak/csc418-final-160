pipeline {
    agent any
    options {
        disableConcurrentBuilds()
        buildDiscarder(logRotator(numToKeepStr: '12'))
    }
    triggers { pollSCM('* * * * *') }
    environment {
        APP_NAME = 'shopcalc-160'
        REG_NO = 'FA23-BSE-160'
        MAVEN_OPTS = '-Xmx320m'
    }
    stages {
        stage('Build') {
            steps {
                sh 'date -Is && git rev-parse HEAD && mvn -B clean compile'
            }
        }
        stage('Test') {
            steps { sh 'mvn -B test' }
            post {
                always { junit 'target/surefire-reports/TEST-*.xml' }
            }
        }
        stage('Package') {
            steps {
                sh 'mvn -B -DskipTests package'
                archiveArtifacts artifacts: 'target/shopcalc.jar', fingerprint: true
            }
        }
        stage('Docker image') {
            steps { sh 'docker build -t "$APP_NAME:$BUILD_NUMBER" .' }
        }
        stage('Approval') {
            steps {
                timeout(time: 5, unit: 'MINUTES') {
                    input message: "Deploy ${env.APP_NAME}:${env.BUILD_NUMBER}?", ok: 'Deploy'
                }
            }
        }
        stage('Deploy') {
            steps {
                sh '''
                    set -eu
                    if docker container inspect "$APP_NAME" >/dev/null 2>&1; then
                        docker rm -f "$APP_NAME"
                    fi
                    docker run -d --name "$APP_NAME" --restart unless-stopped -p 8160:8080 -e REG_NO="$REG_NO" "$APP_NAME:$BUILD_NUMBER"
                    docker ps --filter "name=$APP_NAME"
                '''
            }
        }
        stage('Smoke test') {
            steps { sh 'sh scripts/smoke.sh' }
        }
    }
    post {
        success { echo "SUCCESS: build ${env.BUILD_NUMBER} passed both score checks." }
        failure { echo "FAILED: inspect the failed stage in build ${env.BUILD_NUMBER}." }
        aborted { echo 'ABORTED: check the approval decision or timeout.' }
        cleanup {
            sh 'docker image prune -af --filter "label=csc418.app=$APP_NAME"'
        }
    }
}

pipeline {
    agent any

    options {
        disableConcurrentBuilds()
        timestamps()
    }

    parameters {
        string(
            name: 'QA_APP_JAR',
            defaultValue: '',
            description: 'Path to qa-training-app.jar on this Jenkins agent'
        )
    }

    stages {
        stage('Preflight') {
            steps {
                sh '''
                    set -eu
                    if [ -z "$QA_APP_JAR" ] || [ ! -f "$QA_APP_JAR" ]; then
                        echo "Set QA_APP_JAR to the app JAR path on this Jenkins agent."
                        exit 1
                    fi
                    if ! java -version 2>&1 | grep -Eq 'version "21([.]|")'; then
                        echo "JDK 21 is required."
                        exit 1
                    fi
                '''
            }
        }

        stage('M4 API tests') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'qa-training-test-db',
                    usernameVariable: 'QA_DB_USER',
                    passwordVariable: 'QA_DB_PASSWORD'
                )]) {
                    sh '''
                        set -eu
                        set +x
                        mkdir -p target

                        export SPRING_DATASOURCE_URL='jdbc:mysql://127.0.0.1:3306/qa_training_app_test?serverTimezone=UTC&allowPublicKeyRetrieval=true&useSSL=false'
                        export SPRING_DATASOURCE_USERNAME="$QA_DB_USER"
                        export SPRING_DATASOURCE_PASSWORD="$QA_DB_PASSWORD"

                        app_dir=$(dirname "$QA_APP_JAR")
                        app_file=$(basename "$QA_APP_JAR")
                        (cd "$app_dir" && java -jar "$app_file") > target/qa-app.log 2>&1 &
                        app_pid=$!
                        cleanup() {
                            result=$?
                            trap - EXIT
                            if kill -0 "$app_pid" 2>/dev/null; then
                                kill "$app_pid"
                                wait "$app_pid" 2>/dev/null || true
                            fi
                            exit "$result"
                        }
                        trap cleanup EXIT

                        attempt=0
                        while [ "$attempt" -lt 30 ]; do
                            health=$(curl --fail --silent --max-time 2 http://127.0.0.1:8080/api/health || true)
                            if printf '%s' "$health" | grep -q '"database":"UP"'; then
                                break
                            fi
                            attempt=$((attempt + 1))
                            sleep 2
                        done
                        if [ "$attempt" -eq 30 ]; then
                            cat target/qa-app.log
                            echo "QA app did not report database UP." >&2
                            exit 1
                        fi

                        ./mvnw --batch-mode test \
                            '-Dcucumber.filter.tags=@M4 and @API' \
                            -Dheadless=true \
                            -Dbase.url=http://127.0.0.1:8080 \
                            '-Ddb.url=jdbc:mysql://127.0.0.1:3306/qa_training_app_test?serverTimezone=UTC&allowPublicKeyRetrieval=true&useSSL=false' \
                            "-Ddb.user=$QA_DB_USER" \
                            "-Ddb.password=$QA_DB_PASSWORD"
                    '''
                }
            }
        }
    }

    post {
        always {
            junit testResults: 'target/surefire-reports/*.xml', allowEmptyResults: true
            archiveArtifacts(
                artifacts: 'target/cucumber-report.html,target/cucumber.json,target/qa-app.log',
                allowEmptyArchive: true
            )
        }
    }
}

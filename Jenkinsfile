/*
 * Индивидуальное задание, вариант 15: уведомление о результате Pipeline.
 * Отдельное сообщение формируется для каждого состояния сборки.
 * Сообщение выводится в журнал, сохраняется в notifications/<СТАТУС>.txt
 * и архивируется. Для рассылки по e-mail можно использовать шаг mail
 * (требуется настроенный SMTP-сервер в Jenkins).
 */
def notifyResult(String status, String message) {
    String text = "[${status}] ${env.JOB_NAME} #${env.BUILD_NUMBER}\n" +
                  "${message}\n" +
                  "URL: ${env.BUILD_URL}"
    echo text
    writeFile file: "notifications/${status}.txt", text: text, encoding: 'UTF-8'
    archiveArtifacts artifacts: 'notifications/*.txt', allowEmptyArchive: true
    currentBuild.description = status
    // mail to: 'student@example.com', subject: "[${status}] ${env.JOB_NAME}", body: text
}

pipeline {
    /*
     * Конвейер выполняется на Windows Agent,
     * которому присвоена метка windows-java21-agent.
     */
    agent {
        label 'windows-java21-agent'
    }
    /*
     * Общие настройки Pipeline.
     */
    options {
        // Добавление временных меток в журнал.
        timestamps()
        // Запрет одновременного выполнения нескольких
        // сборок этого Pipeline.
        disableConcurrentBuilds()
        // Хранение последних 20 запусков.
        buildDiscarder(
            logRotator(numToKeepStr: '20')
        )
    }
    /*
     * Параметр для демонстрации состояний UNSTABLE и ABORTED:
     * none     - обычный запуск;
     * unstable - принудительно перевести сборку в UNSTABLE;
     * slow     - пауза 120 секунд, чтобы вручную прервать сборку (ABORTED).
     */
    parameters {
        choice(
            name: 'DEMO_STATE',
            choices: ['none', 'unstable', 'slow'],
            description: 'Режим демонстрации состояний Pipeline'
        )
    }
    stages {
        /*
         * Этап 1. Получение исходного кода.
         */
        stage('Checkout') {
            steps {
                echo 'Получение исходного кода из Git'
                checkout scm
            }
        }
        /*
         * Этап 2. Проверка программного окружения.
         */
        stage('Toolchain') {
            steps {
                echo 'Проверка Java'
                bat 'java -version'
                echo 'Проверка Maven'
                bat 'mvn -version'
                echo 'Проверка Git'
                bat 'git --version'
            }
        }
        /*
         * Демонстрационный этап (только при DEMO_STATE != none).
         */
        stage('Demo State') {
            when {
                expression { params.DEMO_STATE != 'none' }
            }
            steps {
                script {
                    if (params.DEMO_STATE == 'unstable') {
                        unstable('Демонстрация состояния UNSTABLE')
                    } else if (params.DEMO_STATE == 'slow') {
                        echo 'Пауза 120 секунд: прервите сборку вручную (ABORTED).'
                        sleep time: 120, unit: 'SECONDS'
                    }
                }
            }
        }
        /*
         * Этап 3. Сборка приложения и выполнение тестов.
         *
         * Maven выполняет жизненный цикл до verify:
         * компиляцию, модульные и настроенные
         * интеграционные тесты.
         */
        stage('Build and Verify') {
            steps {
                echo 'Запуск полной проверки проекта'
                bat 'mvn -B -ntp clean verify'
            }
        }
        /*
         * Этап 4. Формирование дополнительных отчётов.
         */
        stage('Generate Reports') {
            steps {
                echo 'Формирование HTML-отчёта Surefire'
                bat 'mvn -B -ntp surefire-report:report-only'
                echo 'Формирование HTML-отчёта JaCoCo'
                bat 'mvn -B -ntp jacoco:report'
            }
        }
    }
    /*
     * Действия после выполнения Pipeline.
     */
    post {
        /*
         * Публикация XML-отчётов тестирования
         * и архивирование диагностических материалов.
         */
        always {
            junit(
                allowEmptyResults: true,
                testResults: 'target/surefire-reports/TEST-*.xml,target/failsafe-reports/TEST-*.xml'
            )
            archiveArtifacts(
                artifacts: 'target/surefire-reports/**,target/failsafe-reports/**,target/site/**',
                allowEmptyArchive: true
            )
        }
        /*
         * Отдельные уведомления для каждого состояния сборки.
         * JAR архивируется только при успешной сборке.
         */
        success {
            archiveArtifacts(
                artifacts: 'target/task-manager-cicd-1.0.0.jar',
                fingerprint: true
            )
            notifyResult('SUCCESS', 'Сборка и все проверки выполнены успешно. JAR и отчёты сохранены.')
        }
        failure {
            echo 'Pipeline завершился с ошибкой.'
            echo 'Необходимо изучить Console Output и отчёты.'
            notifyResult('FAILURE', 'Сборка завершилась ошибкой. Изучите Console Output и отчёты тестирования.')
        }
        unstable {
            echo 'Pipeline имеет статус UNSTABLE.'
            echo 'Необходимо проверить результаты тестирования.'
            notifyResult('UNSTABLE', 'Сборка завершена с предупреждениями. Проверьте Test Result.')
        }
        aborted {
            notifyResult('ABORTED', 'Сборка прервана пользователем или системой до завершения.')
        }
    }
}

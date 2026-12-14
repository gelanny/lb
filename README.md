# task-manager-cicd

Учебный REST API управления задачами (Java 21, Spring Boot) для лабораторных по CI: Jenkins и GitHub Actions.

Сборка и все тесты: `mvn -B -ntp clean verify`  (модульные - Surefire, интеграционные - Failsafe, покрытие - JaCoCo).
Результат: `target/task-manager-cicd-1.0.0.jar`, отчёты в `target/surefire-reports`, `target/failsafe-reports`, `target/site/jacoco`.

Пошаговая инструкция по лабораторной: README-CI-LAB.md

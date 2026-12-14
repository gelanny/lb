# Что запускать (лаба CI: Jenkins + GitHub Actions, вариант 15)

Проект уже содержит всё необходимое: исходники, pom.xml (с JaCoCo Check), Jenkinsfile, .github/workflows/ci.yml.

## Вариант 15
- **Jenkins:** уведомление о результате Pipeline с отдельными сообщениями для SUCCESS, FAILURE, UNSTABLE, ABORTED
  (функция `notifyResult` в Jenkinsfile; сообщения в Console Output и в артефактах `notifications/*.txt`).
- **GitHub Actions:** контроль покрытия кода тестами (JaCoCo Check в pom.xml, порог `jacoco.minimum.coverage` = 0.60;
  шаг "Coverage summary" выводит % покрытия в Job Summary).

## Порядок
1. Локально: `mvn -B -ntp clean verify`, затем `mvn -B -ntp jacoco:report` и `powershell -File scripts/collect-protocol.ps1`
   (ожидается 14 + 11 тестов, BUILD SUCCESS; скрипт покажет SHA коммита, % покрытия, SHA-256 JAR).
2. Jenkins: New Item -> Pipeline -> Pipeline script from SCM -> Git, ветка feature/task-priority, Script Path = Jenkinsfile.
   Первый запуск "Build Now" (после него появится "Build with Parameters").
3. Четыре состояния Jenkins (скриншот Console Output и/или артефакта notifications/<СТАТУС>.txt для каждого):
   - SUCCESS: обычный запуск (DEMO_STATE = none);
   - UNSTABLE: Build with Parameters -> DEMO_STATE = unstable;
   - ABORTED: DEMO_STATE = slow, во время паузы нажать красный крест у сборки;
   - FAILURE: положить extras/BrokenPriorityTest.java в src/test/java/by/edu/example/taskmanager/service/, push/запуск, потом УДАЛИТЬ файл.
4. GitHub Actions: `git add . && git commit -m "ci" && git push` -> вкладка Actions.
   Скриншоты: страница run, журнал Job, Artifacts, Job Summary с покрытием.
5. Контроль покрытия, два сценария: (а) порог 0.60 -> сборка успешна; (б) в pom.xml поставить
   `<jacoco.minimum.coverage>0.99</jacoco.minimum.coverage>`, push -> шаг Build and verify красный,
   JAR не публикуется, отчёты публикуются. Затем вернуть 0.60.
6. Вставить скриншоты и значения в отчёт (жёлтые поля).

Нужно в Jenkins: агент с меткой windows-java21-agent (JDK 21, Maven, Git) и плагин JUnit.
Если агента нет, временно замените `agent { label '...' }` на `agent any`.

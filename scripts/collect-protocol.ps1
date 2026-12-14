# Run from the project root AFTER: mvn -B -ntp clean verify ; mvn -B -ntp jacoco:report
Write-Host "Commit SHA : $(git rev-parse HEAD)"
Write-Host "Branch     : $(git rev-parse --abbrev-ref HEAD)"

function Sum-Tests($dir) {
  $t=0;$f=0;$e=0;$s=0
  Get-ChildItem "$dir/TEST-*.xml" -ErrorAction SilentlyContinue | ForEach-Object {
    $x=[xml](Get-Content $_.FullName -Encoding UTF8); $r=$x.testsuite
    $t+=[int]$r.tests;$f+=[int]$r.failures;$e+=[int]$r.errors;$s+=[int]$r.skipped }
  "tests=$t failures=$f errors=$e skipped=$s"
}
Write-Host "Surefire   : $(Sum-Tests 'target/surefire-reports')"
Write-Host "Failsafe   : $(Sum-Tests 'target/failsafe-reports')"

$csv='target/site/jacoco/jacoco.csv'
if (Test-Path $csv) {
  $rows=Import-Csv $csv
  $m=($rows|Measure-Object LINE_MISSED -Sum).Sum; $c=($rows|Measure-Object LINE_COVERED -Sum).Sum
  Write-Host ("JaCoCo LINE: {0:N1} %  (covered {1}, missed {2})" -f (100*$c/($c+$m)),$c,$m)
} else { Write-Host "JaCoCo CSV not found: run mvn jacoco:report" }

$jar='target/task-manager-cicd-1.0.0.jar'
if (Test-Path $jar) { Write-Host "JAR SHA-256: $((Get-FileHash $jar -Algorithm SHA256).Hash)" }

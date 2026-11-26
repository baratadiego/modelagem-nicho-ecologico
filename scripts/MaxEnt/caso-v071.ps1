# Receita congelada para a execução aprovada do caso regional (LQ, RM 2).
param([string]$Java = "java", [string]$Jar = ".tools/maxent-amnh-3.4.4/maxent.jar",
      [string]$Local = ".trabalho-local/caso-v071", [string]$Tabela = "resultados/caso-v071/maxent-java.csv")

$ErrorActionPreference = "Stop"
$saida = "$local/java"
New-Item -ItemType Directory -Force $saida | Out-Null
& $Java '-Djava.awt.headless=true' -jar $Jar autorun=true visible=false `
  "samplesfile=$local/presencas.csv" "environmentallayers=$local/fundo.csv" "outputdirectory=$saida" `
  linear=true quadratic=true product=false hinge=false threshold=false autofeature=false `
  betamultiplier=2 outputformat=cloglog randomtestpoints=0 replicates=1 maximumbackground=4000 `
  addsamplestobackground=false randomseed=false responsecurves=true plots=false
if ($LASTEXITCODE -ne 0) { throw "O MaxEnt Java encerrou com código $LASTEXITCODE" }
$r = Import-Csv "$saida/maxentResults.csv"
if (@($r).Count -ne 1 -or $r.'#Training samples' -ne 152 -or $r.'#Background points' -ne 4000) {
    throw "As contagens de treinamento do MaxEnt não conferem"
}
$r | Select-Object Species, '#Training samples', '#Background points', 'Training AUC',
    'Regularized training gain', '10 percentile training presence Cloglog threshold' |
    Export-Csv $Tabela -NoTypeInformation -Encoding UTF8

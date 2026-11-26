param([string]$Java = "java", [string]$Jar = ".tools/maxent-amnh-3.4.4/maxent.jar",
      [string]$Dados = ".trabalho-local/caso-ampliado-v071",
      [string]$Resultados = "resultados/caso-ampliado-v071")

$ErrorActionPreference = "Stop"
$config = Import-Csv "$Resultados/parametros.csv"
if ($config.fc -notin @("L","LQ") -or $config.rm -notin @("1","2")) {
    throw "Configuração fora do plano"
}
$quadratico = ($config.fc -eq "LQ").ToString().ToLowerInvariant()
$saida = "$Dados/java"
New-Item -ItemType Directory -Force $saida | Out-Null
& $Java '-Djava.awt.headless=true' -jar $Jar autorun=true visible=false `
  "samplesfile=$Dados/presencas.csv" "environmentallayers=$Dados/fundo.csv" `
  "projectionlayers=$Dados/projecao.csv" "outputdirectory=$saida" `
  linear=true "quadratic=$quadratico" product=false hinge=false threshold=false autofeature=false `
  "betamultiplier=$($config.rm)" outputformat=cloglog randomtestpoints=0 replicates=1 `
  "maximumbackground=$($config.n_fundo)" addsamplestobackground=false randomseed=false responsecurves=false plots=false
if ($LASTEXITCODE -ne 0) { throw "MaxEnt Java falhou ($LASTEXITCODE)" }
$r = Import-Csv "$saida/maxentResults.csv"
if (@($r).Count -ne 1 -or $r.'#Training samples' -ne $config.n_treino -or
    $r.'#Background points' -ne $config.n_fundo) { throw "Contagens incompatíveis com o ajuste em R" }
$r | Select-Object Species, '#Training samples', '#Background points', 'Training AUC',
    'Regularized training gain', '10 percentile training presence Cloglog threshold' |
    Export-Csv "$Resultados/maxent-java.csv" -NoTypeInformation -Encoding UTF8

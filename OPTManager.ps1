# OPTManager | Windows x64 | PowerShell 5.1 / 7
param([switch]$Verificar,[switch]$Simular,[switch]$TestarConcorrencia,[switch]$ConsultarPontos)
& {
param($SourceFile,$CheckOnly,$SimulateOnly,$ConcurrencyTest,$ReadPointsOnly)
$ErrorActionPreference='Stop'
try{
if(!$ConcurrencyTest -and ($env:OS -ne 'Windows_NT' -or ![Environment]::Is64BitProcess)){throw 'Abra o PowerShell de 64 bits no Windows 10 ou 11.'}
if($ReadPointsOnly -and ($CheckOnly -or $SimulateOnly -or $ConcurrencyTest)){throw 'Execute -ConsultarPontos separadamente.'}
# A14 / Etapa 05. Base A13 fdc9f6b274c31a4341b0913c37c656cda1b369d4c8d47a58b97631616d8aa8eb
# ASCII subset of UTF-8 for legacy hosts and HTTP text decoding.
$program={
param($LocalFile,$CheckOnly,$SimulateOnly)
# A12 / etapa 04: all real mutations remain blocked.
$simulation=[bool]($CheckOnly -or $SimulateOnly)
$releaseReal=$false
$ErrorActionPreference='Stop'
Add-Type -AssemblyName PresentationFramework,PresentationCore,WindowsBase
Add-Type -AssemblyName System.Windows.Forms
$admin=if(!$simulation){([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)}else{$false}
$dir=if(!$simulation){'C:\OPTManager-backup'}else{$null}
$names=[ordered]@{
'1.11'='GPU dedicada ~u2022 MSI e prioridade alta'
'2.1'='HAGS e jogos em janela'
'2.4'='Modo de Jogo sem capturas em segundo plano'
'2.5'='Efeitos visuais, transpar~u00eancia e suaviza~u00e7~u00e3o'
'2.6'='Ocultar Widgets, Copilot, notifica~u00e7~u00f5es e dicas'
'2.7'='Plano Equilibrado sem inicializa~u00e7~u00e3o r~u00e1pida'
'2.8'='Reduzir diagn~u00f3sticos e publicidade'
'2.9'='Disco, USB e PCI Express na tomada'
'3.1'='Standard ~u2022 privacidade, servi~u00e7os e limpeza de tempor~u00e1rios'
'4.1'='Bloquear apps da Store em segundo plano'
'4.2'='Solicitar autoriza~u00e7~u00e3o para downloads do Windows Update'
'5.1'='Cloudflare ~u2022 DNS IPv4 e IPv6'
'5.2'='Ethernet ~u2022 propriedades e energia'
'6.1'='Multim~u00eddia ~u2022 limite de tr~u00e1fego'
'6.2'='Multim~u00eddia ~u2022 resposta do sistema'
'7.1'='Pausar tarefas de terceiros e atualizadores'
'7.2'='Pausar tarefas de diagn~u00f3stico do Windows'
'8.1'='Desativar Integridade da Mem~u00f3ria (HVCI)'
'8.2'='Desativar Sensor de Armazenamento e compartilhamento de downloads'
'8.2S'='Desativar Windows Search (WSearch)'
'8.4'='Mouse 6/11, teclado, acessibilidade e hubs USB'
'8.5'='Fechar processos de fundo do Chrome e Edge'
'8.6'='Interromper DiagTrack'
'8.7'='SSD ~u2022 TRIM e manuten~u00e7~u00e3o agendada'
}
$recommended=@($names.Keys | Where-Object {$_ -notin '1.11','8.1','8.2S'})
$worker={
param($job,$shared,$dir,$ids,$simulation,$model)
# Independent executor boundary. Real execution is forbidden in this revision.
if(!$simulation -and $job.Mode -ne 'Scan'){
 $shared.Stage='Bloqueado';$shared.Report=@([pscustomobject]@{Level='Pulado';Text='Opera~u00e7~u00e3o real bloqueada at~u00e9 a etapa 18.'});return
}
$ErrorActionPreference='Stop'
$ProgressPreference='SilentlyContinue'
if(!$simulation -and !($job.Mode -eq 'Scan' -and $job.PointQuery)){
 $snapshot=Join-Path $dir 'backup_state.json'
 $state=Join-Path $dir 'journal.json'
 $log="$dir\log.txt"
 $sid=[Security.Principal.WindowsIdentity]::GetCurrent().User.Value
}
$layers='HKCU:\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers' 
$report=[Collections.Generic.List[object]]::new()
$actions=[Collections.Generic.List[object]]::new()

$shared.Restart=$false
$balanced='381b4222-f694-41f0-9685-ff5bb260df2e'
$pbo='PBO2 Tuner Undervolt'
$cv='HKCU:\Software\Microsoft\Windows\CurrentVersion'
$pol='HKLM:\SOFTWARE\Policies\Microsoft\Windows'
$ctl='HKLM:\SYSTEM\CurrentControlSet\Control'
$ms='HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile'
$ManualServices = @(
"AJRouter","ALG","AppMgmt","AssignedAccessManagerSvc","autotimesvc",
"AxInstSV","BDESVC","CscService","defragsvc","DeviceAssociationService",
"diagnosticshub.standardcollector.service","DiagSvc","dmwappushservice",
"DPS","Eaphost","Fax","fhsvc","FrameServer","GraphicsPerfSvc","icssvc",
"IKEEXT","iphlpsvc","IpxlatCfgSvc","lltdsvc","MapsBroker","MSiSCSI",
"NcbService","NetTcpPortSharing","PcaSvc","PeerDistSvc","PerfHost",
"PhoneSvc","PolicyAgent","QWAVE","RasAuto","RasMan","RemoteAccess",
"RemoteRegistry","RetailDemo","SCardSvr","ScDeviceEnum","SCPolicySvc",
"SDRSVC","SEMgrSvc","SensorDataService","SensorService","SensrSvc",
"SessionEnv","SharedAccess","shpamsvc","SmsRouter","SNMPTRAP","SSDPSRV",
"SstpSvc","stisvc","SysMain","TabletInputService","TermService","TrkWks",
"tzautoupdate","UevAgentService","upnphost","WalletService","WbioSrvc",
"wcncsvc","WdiServiceHost","WdiSystemHost","WerSvc","WinRM","wisvc",
"WMPNetworkSvc","WpcMonSvc","WPDBusEnum","WpnService","XblAuthManager"
)
$Props = @{
"*EEE"=0; "GreenEthernet"=0; "PowerSavingMode"=0; "GigaLite"=0;
"*InterruptModeration"=0; "*FlowControl"=0; "*WakeOnMagicPacket"=0;
"*WakeOnPattern"=0; "S5WakeOnLan"=0; "WolShutdownLinkSpeed"=2; # 2 = Not Speed Down (varia por driver)
"*ReceiveBuffers"=512; "*TransmitBuffers"=512; "*RSS"=1;
"*IPChecksumOffloadIPv4"=3; "*TCPChecksumOffloadIPv4"=3;
"*UDPChecksumOffloadIPv4"=3; "*LsoV2IPv4"=1; "*LsoV2IPv6"=1
}
function Note($level,$msg){
 $report.Add([pscustomobject]@{Level=$level;Text=$msg})
 # Stage 01: diagnostics are memory-only, including real read-only Scan.
}
function Native($tool){
 if($simulation -or !(($tool -eq 'powercfg' -and $args[0] -in '/getactivescheme','/qh') -or ($tool -eq 'fsutil' -and ($args -join ' ') -eq 'behavior query DisableDeleteNotify'))){throw 'Comando externo bloqueado na etapa 01.'}
 $lines=& "$env:SystemRoot\System32\$tool.exe" @args 2>&1
 if($LASTEXITCODE -ne 0){throw "$tool ($LASTEXITCODE) $lines"}
 $lines -join "`n"
}
# A6: identity evidence is external to the documents. Never trust a self-declared origin.
function Get-OPTByteHash([byte[]]$Bytes){
 $sha=[Security.Cryptography.SHA256]::Create()
 try{[BitConverter]::ToString($sha.ComputeHash($Bytes)).Replace('-','')}finally{$sha.Dispose()}
}
function ConvertFrom-OPTBackup([byte[]]$Bytes){
 if(!$Bytes.Length -or $Bytes.Length -gt 8MB){throw 'Tamanho JSON fora do limite.'}
 try{$text=[Text.UTF8Encoding]::new($false,$true).GetString($Bytes).TrimStart([char]0xfeff)}catch{throw '[JSON_INVALID] UTF-8 inv~u00e1lido.'}
 if(!$text.TrimStart().StartsWith('{')){throw '[JSON_INVALID] Objeto JSON esperado.'}
 if(!$text.TrimEnd().EndsWith('}')){throw '[JSON_TRUNCATED] Documento incompleto.'}
 # Reject duplicate object members before ConvertFrom-Json can collapse them.
 $stack=[Collections.Stack]::new()
 foreach($token in [regex]::Matches($text,'"(?:\\.|[^"\\])*"\s*:?|[{}]|/|,\s*(?=[}\]])')){
 $v=$token.Value
 if($v -eq '{'){$stack.Push(@{});if($stack.Count -gt 24){throw 'JSON profundo demais.'}}
 elseif($v -eq '}'){$null=$stack.Pop()}
 elseif($v.EndsWith(':')){
 $key=$v.Substring(0,$v.Length-1).Trim().Trim('"')
 if($key.Contains('\')){$key=ConvertFrom-Json -InputObject ('"'+$key+'"') -ErrorAction Stop}
 if($stack.Peek().ContainsKey($key)){throw '[JSON_DUP] Chave JSON duplicada.'}
 $stack.Peek()[$key]=$true
 }elseif($v[0] -ne '"'){throw '[JSON_INVALID] Sintaxe JSON inesperada.'}
 }
 if($stack.Count){throw '[JSON_TRUNCATED] JSON truncado.'}
 try{ConvertFrom-Json -InputObject $text -ErrorAction Stop}catch{throw '[JSON_INVALID] JSON inv~u00e1lido.'}
}
function Assert-OPTRoot($source){
 if($source.Root -ine 'C:\OPTManager-backup'){throw '[ROOT] Caminho externo.'}
 if($source.Redirect){throw '[LINK] Raiz redirecionada.'}
 if($source.Denied){throw '[DENIED] Acesso negado ao backup.'}
 if($simulation){return}
 $root=Get-Item -LiteralPath $source.Root -Force -ErrorAction Stop
 if(!$root.PSIsContainer -or $root.FullName -ine $source.Root -or ($root.Attributes -band [IO.FileAttributes]::ReparsePoint)){throw '[LINK] Raiz de backup insegura.'}
 foreach($child in @($root)+@(Get-ChildItem -LiteralPath $source.Root -Force -ErrorAction Stop)){
 if($child.FullName -ine $root.FullName){
 if($child.PSIsContainer -or $child.DirectoryName -ine $root.FullName -or $child.LinkType -or ($child.Attributes -band [IO.FileAttributes]::ReparsePoint)){throw '[LINK] Filho externo, link ou subpasta.'}
 if($child.Name -notmatch '^(backup_state\.json|journal\.json)(\.previous)?$|^(session\.lock|log\.txt|[a-f0-9-]{36}\.reg)$'){throw 'Conte~u00fado desconhecido na pasta. Somente leitura.'}
 $source.Names[$child.Name]=$true
 }
 $acl=Get-Acl -LiteralPath $child.FullName -ErrorAction Stop
 if($acl.GetOwner([Security.Principal.SecurityIdentifier]).Value -notin 'S-1-5-18','S-1-5-32-544',$source.Sid){throw 'Propriet~u00e1rio desconhecido.'}
 foreach($rule in $acl.GetAccessRules($true,$true,[Security.Principal.SecurityIdentifier])){
 if($rule.AccessControlType -eq 'Allow' -and $rule.IdentityReference.Value -notin 'S-1-5-18','S-1-5-32-544' -and ($rule.FileSystemRights -band 0xD0156)){throw 'Permiss~u00f5es de grava~u00e7~u00e3o incompat~u00edveis. Nenhuma permiss~u00e3o alterada.'}
 }
 }
}
function Read-OPTBytes($source,[string]$leaf){
 if($leaf -notmatch '^(backup_state\.json|journal\.json|[a-f0-9]{8}-(?:[a-f0-9]{4}-){3}[a-f0-9]{12}\.reg)$'){throw 'Nome de arquivo recusado.'}
 if(!$source.Names.ContainsKey($leaf)){throw "Arquivo ausente: $leaf"}
 if($simulation){return ,$source.Files[$leaf]}
 $item=Get-Item -LiteralPath (Join-Path $source.Root $leaf) -Force -ErrorAction Stop
 if($item.DirectoryName -ine $source.Root -or $item.LinkType -or ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)){throw 'Destino redirecionado.'}
 $stream=[IO.File]::Open($item.FullName,'Open','Read','Read')
 try{
 if($stream.Length -gt 8MB){throw 'Arquivo excede o limite de leitura.'}
 $bytes=[byte[]]::new([int]$stream.Length)
 $offset=0
 while($offset -lt $bytes.Length){
 $read=$stream.Read($bytes,$offset,$bytes.Length-$offset)
 if(!$read){throw 'Leitura incompleta.'}
 $offset+=$read
 }
 return ,$bytes
 }finally{$stream.Dispose()}
}
function Test-OPTEqualValue($left,$right){
 if($null -eq $left -or $null -eq $right){return ($null -eq $left -and $null -eq $right)}
 if($left.GetType() -ne $right.GetType()){return $false}
 if($left -is [array]){
 if($left.Length -ne $right.Length){return $false}
 for($i=0;$i -lt $left.Length;$i++){if(!(Test-OPTEqualValue $left[$i] $right[$i])){return $false}}
 return $true
 }
 if($left -is [Management.Automation.PSCustomObject]){
 if(@($left.PSObject.Properties).Count -ne @($right.PSObject.Properties).Count){return $false}
 foreach($p in $left.PSObject.Properties){
 $other=$right.PSObject.Properties[$p.Name]
 if(!$other -or !(Test-OPTEqualValue $p.Value $other.Value)){return $false}
 }
 return $true
 }
 return $left.Equals($right)
}
function Assert-OPTImmutable($first,$later,$fields){
 foreach($field in $fields){
 $p=$first.PSObject.Properties[$field];$q=$later.PSObject.Properties[$field]
 if(([bool]$p -ne [bool]$q) -or ($p -and !(Test-OPTEqualValue $p.Value $q.Value))){throw "[IMMUTABLE] Campo original divergente: $field."}
 }
}
function ConvertTo-OPTGuid($value,[string]$where,[switch]$Native){
 if($Native -and $value -is [guid]){$value=$value.ToString('D')}
 if($null -eq $value -or ($value -is [string] -and !$value.Length)){throw "[GUID_EMPTY] $where - GUID vazio."}
 if($value -isnot [string]){throw "[GUID_TYPE] $where - tipo de GUID inv~u00e1lido."}
 $format=if($value.Length -eq 36){'D'}elseif($value.Length -eq 38){'B'}else{''}
 $parsed=[guid]::Empty
 if(!$format -or ![guid]::TryParseExact($value,$format,[ref]$parsed) -or !$parsed.ToString($format).Equals($value,[StringComparison]::OrdinalIgnoreCase)){throw "[GUID_INVALID] $where - formato de GUID inv~u00e1lido."}
 if($parsed -eq [guid]::Empty){throw "[GUID_EMPTY] $where - GUID nulo."}
 $parsed.ToString('D')
}
function Assert-OPTDnsValue($dns,$context){
 $id=ConvertTo-OPTGuid $dns.Guid "$context.Guid"
 if($dns.Family -isnot [string] -or $dns.Family -notin 'IPv4','IPv6'){throw "[DNS_FAMILY] $context.Family - fam~u00edlia inv~u00e1lida."}
 if($dns.Auto -isnot [bool]){throw "[DNS_AUTO] $context.Auto - valor booleano esperado."}
 if($dns.Servers -isnot [array]){throw "[DNS_SERVERS] $context.Servers - lista esperada."}
 $i=0
 foreach($ip in $dns.Servers){
 $i++;$parsed=$null
 if($ip -isnot [string] -or ![Net.IPAddress]::TryParse($ip,[ref]$parsed) -or ($parsed.AddressFamily -eq 'InterNetwork' -and $ip -cne $parsed.ToString())){throw "[DNS_ADDRESS] $context.Servers[$i] - endere~u00e7o inv~u00e1lido."}
 if(($parsed.AddressFamily -eq 'InterNetwork') -ne ($dns.Family -eq 'IPv4')){throw "[DNS_MISMATCH] $context.Servers[$i] - fam~u00edlia incompat~u00edvel."}
 }
 $id
}
# Only called on independent validation copies. Never edit the source record.
function Set-OPTIdentityView($entry,$context){
 if($entry.Kind -isnot [string]){throw "[TYPE] $context.Kind - texto esperado."}
 $kind=$entry.Kind
 if($kind -notin 'DNS','PM','NIC','AC','Plan'){return}
 $context+=" ($kind)"
 if($entry.PSObject.Properties['PlanGuid'] -and $kind -in 'Plan','AC'){$entry.PlanGuid=ConvertTo-OPTGuid $entry.PlanGuid "$context.PlanGuid"}
 if($kind -eq 'Plan'){
 if($entry.PSObject.Properties['Old']){$entry.Old=ConvertTo-OPTGuid $entry.Old "$context.Old"}
 return
 }
 $path=ConvertTo-OPTGuid $entry.Path "$context.Path"
 if($entry.Key -isnot [string]){throw "[KEY_MISMATCH] $context.Key - texto esperado."}
 $parts=$entry.Key.Split('|')
 if($parts.Count -ne 3 -or $parts[0] -ine $kind){throw "[KEY_MISMATCH] $context.Key - categoria divergente."}
 $keyPath=ConvertTo-OPTGuid $parts[1] "$context.Key.Path"
 if($kind -eq 'AC'){
 $entry.Name=ConvertTo-OPTGuid $entry.Name "$context.Name"
 $parts[2]=ConvertTo-OPTGuid $parts[2] "$context.Key.Name"
 $entry.Type=ConvertTo-OPTGuid $entry.Type "$context.Type"
 }elseif($entry.PSObject.Properties['InterfaceGuid']){
 $entry.InterfaceGuid=ConvertTo-OPTGuid $entry.InterfaceGuid "$context.InterfaceGuid"
 if($entry.InterfaceGuid -ne $path){throw "[GUID_MISMATCH] $context.InterfaceGuid - identificador divergente."}
 }
 if($keyPath -ne $path -or $parts[2] -ine $entry.Name){throw "[KEY_MISMATCH] $context.Key - destino divergente."}
 $entry.Path=$path
 $entry.Key="$($parts[0])|$keyPath|$($parts[2])"
}
function Get-OPTOfflineTarget($a){
 $network=$a.Kind -in 'DNS','PM','NIC','AC'
 if($network){$null=ConvertTo-OPTGuid $a.Path 'Recurso ausente.Path'}
 $kind=$a.Kind;$id=$a.Id;$n=$a.Name;$p=$a.Path
 $ok=$false
 switch($kind){
 DNS {$ok=$network -and $id -eq '5.1' -and $n -in 'IPv4','IPv6'}
 NIC {$ok=$network -and $id -eq '5.2' -and $Props.ContainsKey($n)}
 PM {$ok=$network -and $id -eq '5.2' -and $n -eq 'Energia'}
 USB {$ok=$id -eq '8.4' -and !$p -and $n -match '^USB\\[A-Z0-9_&-]+(?:\\[A-Z0-9_&-]+)*_\d+$'}
 Service {$ok=!$p -and (($id -eq '3.1' -and $n -in ($ManualServices+@('lfsvc'))) -or ($id -eq '8.2S' -and $n -eq 'WSearch') -or ($id -eq '8.6' -and $n -eq 'DiagTrack'))}
 Task {
 $ok=($id -eq '7.1' -and $p -match '^\\(?:[A-Z0-9 _-]+\\)*$' -and $n -match '^(OneDrive|AMDInstallUEP|AMD Install Manager|ModifyLinkUpdate|PlatformExperiencesHelper|StartDVR|WindhawkU|MicrosoftEdgeUpdate)[A-Z0-9 _.{}-]*$') -or
 ($id -eq '7.2' -and $p -match '^\\Microsoft\\Windows\\[A-Z0-9 _-]+\\$' -and $n -in 'Microsoft Compatibility Appraiser','PcaPatchDbTask','StartupAppTask','Consolidator','UsbCeip') -or
 ($id -eq '8.7' -and $p -eq '\Microsoft\Windows\Defrag\' -and $n -eq 'ScheduledDefrag')
 }
 AC {
 $pairs=@{'6738e2c4-e8a5-4a42-b16a-e040e769756e'='0012ee47-9041-4b5d-9b77-535fba8b1442';'48e6b7a6-50f5-4782-a5d4-53bb8f07e226'='2a737441-1930-4402-8d77-b2bebba308a3';'ee12f906-d277-404b-b6da-e5fa1a576df5'='501a4d13-42af-4429-9fd1-a8218c268e20'}
 if($network -and $id -eq '2.9' -and $pairs.ContainsKey($n)){return @{Id=$id;Type=$pairs[$n]}}
 }
 Trim {$ok=$id -eq '8.7' -and !$p -and $n -eq 'NTFS'}
 Reg {
 $ok=$id -eq '1.11' -and $p -match '^HKLM:\\SYSTEM\\CurrentControlSet\\Enum\\PCI\\[A-Z0-9_&-]+\\[A-Z0-9_&-]+\\Device Parameters\\Interrupt Management\\(MessageSignaledInterruptProperties|Affinity Policy)$' -and (($n -eq 'MSISupported' -and $p.EndsWith('MessageSignaledInterruptProperties')) -or ($n -eq 'DevicePriority' -and $p.EndsWith('Affinity Policy')))
 }
 }
 if($ok){return @{Id=$id;Type='DWord'}}
}
function Assert-OPTDocument($doc,$source,$allowed,$refs,$document){
 if($doc.Version -isnot [int] -and $doc.Version -isnot [long]){throw '[TYPE] Tipo de vers~u00e3o inv~u00e1lido.'}
 if($doc.Version -ne 1){throw '[VERSION] Formato incompat~u00edvel com A v1.'}
 if($doc.Owner -isnot [string] -or $doc.Owner -ne $source.Sid){throw '[SID] SID incompat~u00edvel.'}
 foreach($field in 'Computer','ComputerName','Machine','MachineName'){
 if($doc.PSObject.Properties[$field] -and ($doc.$field -isnot [string] -or $doc.$field -ine $source.PC)){throw '[PC] Computador diferente.'}
 }
 if($doc.PSObject.Properties['JournalRequired'] -and $doc.JournalRequired -isnot [bool]){throw '[TYPE] JournalRequired inv~u00e1lido.'}
 if($doc.Entries -isnot [array] -or $doc.Entries.Count -gt 4096){throw '[TYPE] Lista de entradas inv~u00e1lida.'}
 $seen=@{}
 $idx=0
 foreach($field in 'Tasks','DNS'){
 if($doc.PSObject.Properties[$field] -and $doc.$field -isnot [array]){throw '[TYPE] Cole~u00e7~u00e3o de backup inv~u00e1lida.'}
 }
 if($null -ne $doc.Plan){$doc.Plan=ConvertTo-OPTGuid $doc.Plan "$document.Plan"}
 if($doc.Plan -and $doc.Plan -ne $active){$isolated['Plan||Plano']=$true}
 foreach($task in $doc.Tasks){
 $tk="Task|$($task.Path)|$($task.Name)"
 if($task.Id -isnot [string] -or $task.Id -notin '7.1','7.2' -or $task.Enabled -isnot [bool] -or $seen.ContainsKey($tk) -or $task.Path -isnot [string] -or $task.Name -isnot [string]){throw '[TYPE] Tarefa inv~u00e1lida.'}
 if(!$allowed.ContainsKey($tk)){
 if(!(Get-OPTOfflineTarget @{Id=$task.Id;Kind='Task';Path=$task.Path;Name=$task.Name})){throw '[DEST] Tarefa fora da lista.'}
 $isolated[$tk]=$true
 }elseif($allowed[$tk].Id -ne $task.Id){throw '[DEST] Tarefa inconsistente.'}
 $seen[$tk]=$true
 }
 foreach($dns in $doc.DNS){
 $idx++;$ctx="$document DNS[$idx]"
 $dns.Guid=Assert-OPTDnsValue $dns $ctx
 $dk="DNS|$($dns.Guid)|$($dns.Family)"
 if($seen.ContainsKey($dk)){throw "[GUID_DUP] $ctx.Guid - adaptador e fam~u00edlia duplicados."}
 if(!$allowed.ContainsKey($dk)){$isolated[$dk]=$ctx}
 $seen[$dk]=$true
 }
 if($doc.PSObject.Properties['Services']){
 if($doc.Services -isnot [Management.Automation.PSCustomObject]){throw '[TYPE] Servi~u00e7os inv~u00e1lidos.'}
 foreach($svc in $doc.Services.PSObject.Properties){
 if(!$services.ContainsKey($svc.Name)){$isolated["Service||$($svc.Name)"]=$true}
 if($svc.Value.StartupType -isnot [string] -or $svc.Name -notin ($ManualServices+@('lfsvc','DiagTrack','WSearch')) -or $svc.Value.StartupType -notin 'Manual','Automatic','Disabled' -or $svc.Value.Running -isnot [bool]){throw '[TYPE] Servi~u00e7o desconhecido ou inv~u00e1lido.'}
 }
 }
 $seen=@{};$idx=0
 foreach($a in $doc.Entries){
 $idx++;$ctx="$document Entries[$idx]"
 Set-OPTIdentityView $a $ctx
 foreach($field in 'Id','Key','Kind','Path','Name','Type'){
 if($a.$field -isnot [string] -or $a.$field -match '[\x00-\x1f]'){throw '[TYPE] Campo de entrada inv~u00e1lido.'}
 }
 $key="$($a.Kind)|$($a.Path)|$($a.Name)"
 if($a.Key -ine $key){throw '[DEST] Chave divergente.'}
 if($seen.ContainsKey($key) -and $a.Kind -in 'DNS','PM','NIC','AC'){throw "[GUID_DUP] $ctx ($($a.Kind)).Key - destino duplicado."}
 if($seen.ContainsKey($key)){throw '[DUP] Destino duplicado ou chave inconsistente.'}
 $seen[$key]=$true
 if($a.Live -isnot [bool] -or !$a.PSObject.Properties['Old']){throw '[TYPE] Estado original ausente.'}
 $target=$allowed[$key]
 if(!$target){
 $target=Get-OPTOfflineTarget $a
 if($target){$isolated[$key]="$ctx ($($a.Kind))"}
 }
 if($a.Kind -eq 'Plan' -and $a.Old -is [string] -and $a.Old -ne $active){$isolated[$key]=$true}
 if($a.Kind -eq 'Service' -and !$services.ContainsKey($a.Name)){$isolated[$key]=$true}
 if(!$target -and $a.Id -like 'Jogo *'){
 $exe=$a.Id.Substring(5)
 if($exe -match '^[a-z]:\\(?:[^\\/:*?"<>|]+\\)*[^\\/:*?"<>|]+\.exe$' -and $exe -notmatch '\\\.\.?\\'){
 if($a.Kind -eq 'Reg' -and $a.Path -eq $layers -and $a.Name -eq $exe){$target=@{Id=$a.Id;Type='String'}}
 if($a.Kind -eq 'QoS' -and $a.Path -eq $exe -and $a.Name -eq ('OPTManager_QoS_'+($exe -split '\\')[-1])){$target=@{Id=$a.Id;Type='DWord'}}
 }
 }
 if(!$target -and $a.Id -eq 'Inicializa~u00e7~u00e3o' -and $a.Kind -eq 'Reg' -and $a.Name -and $a.Path -match '^HK(CU|LM):\\Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\StartupApproved\\(Run|Run32|StartupFolder)$'){$target=@{Id=$a.Id;Type='Binary'}}
 if(!$target -and $a.Id -eq 'PBO' -and $a.Kind -eq 'PBO' -and $a.Name -eq 'PBO2 Tuner Undervolt' -and $a.Path -match '^[a-z]:\\(?:[^\\/:*?"<>|]+\\)*PBO2 tuner\.exe$' -and $a.Path -notmatch '\\\.\.?\\'){$target=@{Id='PBO';Type='String'}}
 if($target -and $target.Type -ine $a.Type){throw '[TYPE] Tipo de destino incompat~u00edvel.'}
 if(!$target -or $target.Id -ine $a.Id){throw "[DEST] $ctx - destino fora do invent~u00e1rio A."}
 if($a.Kind -eq 'Reg'){
 if($a.File -isnot [string] -or $a.Hash -isnot [string] -or $a.Hash -notmatch '^[a-f0-9]{64}$'){throw '[TYPE] Refer~u00eancia de Registro inv~u00e1lida.'}
 if($a.Old.Type -isnot [string] -or $a.Old.Type -notin 'Absent','DWord','String','Binary' -or !$a.Old.PSObject.Properties['Value']){throw '[TYPE] Tipo original de Registro inv~u00e1lido.'}
 if(($a.Old.Type -eq 'Absent' -and $null -ne $a.Old.Value) -or ($a.Old.Type -eq 'DWord' -and $a.Old.Value -isnot [long] -and $a.Old.Value -isnot [int]) -or ($a.Old.Type -in 'String','Binary' -and $a.Old.Value -isnot [string])){throw '[TYPE] Valor original incompat~u00edvel.'}
 if($a.Old.Type -eq 'Binary' -and $a.Old.Value -notmatch '^(?:[0-9]{1,3},)*[0-9]{1,3}$'){throw '[TYPE] Bin~u00e1rio inv~u00e1lido.'}
 try{$expected=Get-OPTRegBytes $a $a.Old}catch{throw '[TYPE] Valor REG inv~u00e1lido.'}
 if((Get-OPTByteHash $expected) -ne $a.Hash){throw '[REG_CONTENT] Conte~u00fado REG incompat~u00edvel com o destino ou o original.'}
 if(!$refs.ContainsKey($a.File)){
 $raw=Read-OPTBytes $source $a.File
 if((Get-OPTByteHash $raw) -ne $a.Hash){throw '[REG_HASH] Hash REG divergente.'}
 $refs[$a.File]=$a.Hash
 }elseif($refs[$a.File] -ne $a.Hash){throw '[TYPE] Refer~u00eancia compartilhada conflitante.'}
 }else{
 if($a.File -or $a.Hash){throw '[TYPE] Refer~u00eancia REG inesperada.'}
 switch($a.Kind){
 Service {if($a.Old.StartupType -isnot [string] -or $a.Old.StartupType -notin 'Automatic','Disabled','Manual' -or $a.Old.Running -isnot [bool]){throw '[TYPE] Estado de servi~u00e7o inv~u00e1lido.'}}
 DNS {
 $a.Old.Guid=Assert-OPTDnsValue $a.Old "$ctx (DNS).Old"
 if($a.Old.Guid -ne $a.Path){throw "[GUID_MISMATCH] $ctx (DNS).Old.Guid - identificador divergente de Path."}
 if($a.Old.Family -ne $a.Name){throw "[DNS_FAMILY] $ctx (DNS).Old.Family - destino incompat~u00edvel."}
 }
 Plan {$null=ConvertTo-OPTGuid $a.Old "$ctx (Plan).Old"}
 {$_ -in 'USB','Task','QoS','PBO'} {if($a.Old -isnot [bool]){throw '[TYPE] Estado booleano inv~u00e1lido.'}}
 {$_ -in 'Trim','AC'} {if($a.Old -isnot [int] -and $a.Old -isnot [long]){throw '[TYPE] Estado num~u00e9rico inv~u00e1lido.'}}
 default {if($a.Old -isnot [string]){throw '[TYPE] Valor de adaptador inv~u00e1lido.'}}
 }
 }
 }
}
function ReadOriginal($source,$catalog,$proof=$null){
 Assert-OPTRoot $source
 $allowed=@{};$refs=@{};$isolated=@{}
 foreach($item in $catalog){
 $a=$item.PSObject.Copy()
 Set-OPTIdentityView $a 'Cat~u00e1logo'
 if($allowed.ContainsKey($a.Key) -and $a.Kind -in 'DNS','NIC','PM','AC'){throw '[GUID_DUP] Cat~u00e1logo - destino duplicado.'}
 $allowed[$a.Key]=$a
 }
 $bytes=Read-OPTBytes $source 'backup_state.json'
 $snap=ConvertFrom-OPTBackup $bytes
 Assert-OPTDocument $snap $source $allowed $refs 'backup_state.json'
 $fingerprint=Get-OPTByteHash $bytes
 $jr=$null;$journalBytes=$null;$jh=''
 if($source.Names.ContainsKey('journal.json')){
 $journalBytes=Read-OPTBytes $source 'journal.json'
 $jr=ConvertFrom-OPTBackup $journalBytes
 Assert-OPTDocument $jr $source $allowed $refs 'journal.json'
 if($jr.SnapshotHash -isnot [string] -or $jr.SnapshotHash -ne $fingerprint){throw '[SNAP_HASH] Hash do original divergente.'}
 if($snap.JournalRequired -and !$jr.JournalRequired){throw 'Contrato do di~u00e1rio incompat~u00edvel.'}
 $jh=Get-OPTByteHash $journalBytes
 }elseif($snap.JournalRequired -or $source.Names.ContainsKey('journal.json.previous') -or $proof.JournalHash){throw '[MISSING] Di~u00e1rio ausente. Original preservado.'}
 foreach($name in $source.Names.Keys){if($name -like '*.reg' -and !$refs.ContainsKey($name)){throw 'REG sem refer~u00eancia. Verifique o hist~u00f3rico.'}}
 if($jr){
 # Live, Desired and transient operation state are intentionally excluded.
 if($snap.DNS.Count -eq $jr.DNS.Count){
 for($k=0;$k -lt $snap.DNS.Count;$k++){
 if($snap.DNS[$k].Guid -ne $jr.DNS[$k].Guid){throw "[GUID_MISMATCH] journal.json DNS[$($k+1)].Guid - identificador divergente do original."}
 foreach($field in 'Family','Auto','Servers'){
 if(!(Test-OPTEqualValue $snap.DNS[$k].$field $jr.DNS[$k].$field)){throw "[IMMUTABLE] journal.json DNS[$($k+1)].$field - valor original divergente."}
 }
 }
 }
 Assert-OPTImmutable $snap $jr @('Plan','Tasks','Services','DNS')
 $byKey=@{};$byIndex=@{}
 foreach($a in $jr.Entries){$byKey[$a.Key]=$a;$byIndex[$a.Key]=$byKey.Count}
 foreach($a in $snap.Entries){
 $later=$byKey[$a.Key]
 if(!$later){throw '[IMMUTABLE] journal.json Entries.Key - entrada original ausente ou identificador divergente.'}
 if($a.Kind -eq 'DNS'){
 foreach($field in 'Guid','Family','Auto','Servers'){
 if(!(Test-OPTEqualValue $a.Old.$field $later.Old.$field)){throw "[IMMUTABLE] journal.json Entries[$($byIndex[$a.Key])] (DNS).Old.$field - valor original divergente."}
 }
 }
 Assert-OPTImmutable $a $later @('Kind','Id','Key','Path','Name','Type','Old','File','Hash','OriginalXml','DeviceId','InterfaceGuid','PlanGuid')
 }
 }
 $trusted=$false
 if($proof){
 if($proof.SnapshotHash -ne $fingerprint -or $proof.JournalHash -ne $jh -or $proof.PC -ne $source.PC -or $proof.Sid -ne $source.Sid){throw 'Refer~u00eancia externa divergente.'}
 $trusted=$simulation -and $proof.Line -ceq 'A'
 }
 # Return untouched representations, retaining the byte-for-byte hash basis.
 $snap=ConvertFrom-OPTBackup $bytes
 if($jr){$jr=ConvertFrom-OPTBackup $journalBytes}
 $historyDoc=if($jr){$jr}else{$snap}
 $games=@($historyDoc.Entries|Where-Object {$_.Id -like 'Jogo *' -and !$isolated.ContainsKey($_.Key)})
 [pscustomobject]@{GameEntries=$games;Isolated=$isolated;Authorized=$false;Snapshot=$snap;Journal=$jr;OriginalBytes=$bytes;JournalBytes=$journalBytes;References=$refs;Trusted=$trusted;Legacy=(!$snap.PSObject.Properties['JournalRequired']);SnapshotHash=$fingerprint;JournalHash=$jh}
}
function WriteOriginal($stage,$record){
 if(!$simulation -or !$record.Trusted -or $stage.ContainsKey('Original')){throw 'Original protegido.'}
 $stage.Original=$record.OriginalBytes.Clone()
 if((Get-OPTByteHash $stage.Original) -ne $record.SnapshotHash){throw 'C~u00f3pia divergente.'}
}
function Persist($stage,$record,$failSecond){
 if($simulation -and $record -is [string] -and $record -in 'Intent','Close'){Save-OPTCycle $stage $record;return}
 if(!$simulation -or !$record.Trusted -or !$stage.Original -or $stage.ContainsKey('Journal')){throw 'Preparo incompleto.'}
 if($failSecond){throw '[SECOND] Falha simulada no segundo arquivo.'}
 $base=if($record.Journal){$record.Journal}else{$record.Snapshot}
 $copy=ConvertFrom-Json -InputObject (ConvertTo-Json -InputObject $base -Depth 32 -Compress)
 $copy|Add-Member -NotePropertyName SnapshotHash -NotePropertyValue $record.SnapshotHash -Force
 $copy|Add-Member -NotePropertyName JournalRequired -NotePropertyValue $true -Force
 $stage.Journal=[Text.Encoding]::UTF8.GetBytes((ConvertTo-Json -InputObject $copy -Depth 32 -Compress))
 $stage.Operations=@()
}
function Invoke-OPTExclusive([string]$name,[scriptblock]$operation){
 if($name -notmatch '^OPTManager\.A7\.[0-9a-f]{32}$'){throw '[LOCK_NAME] Nome de teste invalido.'}
 $mutex=[Threading.Mutex]::new($false,$name)
 $held=$false
 try{
 try{$held=$mutex.WaitOne(0)}catch [Threading.AbandonedMutexException]{$held=$true;throw '[ABANDONED] Trava abandonada. Revalide antes de continuar.'}
 if(!$held){throw '[BUSY] Outra instancia em manutencao.'}
 & $operation
 }finally{try{if($held){$mutex.ReleaseMutex()}}finally{$mutex.Dispose()}}
}
function Invoke-OPTLegacyMigration($source,$catalog,$proof,$store,[bool]$confirmed,[bool]$failSecond=$false,[bool]$rollback=$false){
 if(!$simulation){throw 'Manuten~u00e7~u00e3o real bloqueada.'}
 if(!$confirmed){return}
 Invoke-OPTExclusive $store.LockName {
 $record=ReadOriginal $source $catalog $proof
 if(!$record.Trusted -or !$record.Legacy){throw '[UNCERTAIN] Origem incerta ou formato fora da migra~u00e7~u00e3o.'}
 if($record.Isolated.Count){throw '[OFFLINE] Recursos indispon~u00edveis.'}
 if($rollback){
 if(!$store.Active -or $store.Active.Evidence -ne $record.SnapshotHash+$record.JournalHash){throw 'Transa~u00e7~u00e3o diferente.'}
 $restore=$source.Clone();$restore.Files=$store.Active.Archive;$restore.Names=$restore.Files
 $null=ReadOriginal $restore $catalog $proof
 $store.Active=$null
 return
 }
 if($store.Active){throw 'Migra~u00e7~u00e3o j~u00e1 preparada.'}
 $stage=@{Archive=@{};Evidence=($record.SnapshotHash+$record.JournalHash)}
 WriteOriginal $stage $record
 Persist $stage $record $failSecond
 foreach($name in $source.Files.Keys){$stage.Archive[$name]=$source.Files[$name].Clone()}
 $candidate=$stage.Archive.Clone()
 $candidate['journal.json']=$stage.Journal
 $draft=$source.Clone();$draft.Files=$candidate;$draft.Names=$candidate
 $check=ReadOriginal $draft $catalog
 if(!$check.Journal.JournalRequired -or $check.SnapshotHash -ne $record.SnapshotHash){throw 'Preparo incompleto.'}
 foreach($leaf in $source.Files.Keys){
 if((Get-OPTByteHash $stage.Archive[$leaf]) -ne (Get-OPTByteHash $source.Files[$leaf])){throw '[ARCHIVE] C~u00f3pia divergente.'}
 }
 $baseCandidate=if($record.Journal){$record.Journal}else{$record.Snapshot}
 Assert-OPTImmutable $baseCandidate $check.Journal @('Entries','Plan','Tasks','Services','DNS')
 $null=ReadOriginal $source $catalog $proof
 $archived=$source.Clone();$archived.Files=$stage.Archive;$archived.Names=$stage.Archive
 $null=ReadOriginal $archived $catalog $proof
 $store.Active=$stage
 }
}
function Test-OPTGuidCases($sample,$catalog,$game){
 $d='12345678-1234-1234-1234-123456789abc';$b='{'+$d+'}'
 $other='12345678-1234-1234-1234-123456789abd'
 $checks=[Collections.Generic.List[string]]::new()
 function Confirm-OPTCase($label,$ok){
 if(!$ok){throw "Teste GUID/DNS: $label"}
 $checks.Add($label)
 }
 foreach($id in $d,$b,$d.ToUpperInvariant(),$b.ToUpperInvariant()){
 Confirm-OPTCase "Formato $($checks.Count)" ((ConvertTo-OPTGuid $id 'Teste') -ceq $d)
 }
 $src=$sample.Clone();$files=$sample.Files.Clone();$src.Files=$files;$src.Names=$files
 $v4=[pscustomobject]@{Guid=$b;Family='IPv4';Auto=$false;Servers=@('192.0.2.1','192.0.2.2')}
 $v6=[pscustomobject]@{Guid=$b;Family='IPv6';Auto=$false;Servers=@('2001:db8::1','2001:db8::2')}
 $s=ConvertFrom-OPTBackup $files['backup_state.json']
 $j=ConvertFrom-OPTBackup $files['journal.json']
 $s|Add-Member -NotePropertyName DNS -NotePropertyValue @($v4,$v6)
 $j|Add-Member -NotePropertyName DNS -NotePropertyValue @($v4,$v6)
 function Initialize-OPTSyntheticPair($first,$second){
 $files['backup_state.json']=ConvertTo-OPTFixtureBytes $first
 $second.SnapshotHash=Get-OPTByteHash $files['backup_state.json']
 $files['journal.json']=ConvertTo-OPTFixtureBytes $second
 }
 function New-OPTNetworkCatalog($form){
 foreach($item in $catalog){
 if($item.Kind -notin 'DNS','NIC','PM'){ $item;continue }
 if($item.Path -like '2222*'){continue}
 $copy=$item.PSObject.Copy();$copy.Path=$form;$copy.Key="$($copy.Kind)|$form|$($copy.Name)"
 $copy
 }
 }
 $catD=@(New-OPTNetworkCatalog $d);$catB=@(New-OPTNetworkCatalog $b)
 Initialize-OPTSyntheticPair $s $j
 $copies=@{};$hashes=@{}
 foreach($leaf in $files.Keys){$copies[$leaf]=$files[$leaf].Clone();$hashes[$leaf]=Get-OPTByteHash $files[$leaf]}
 $r=ReadOriginal $src $catD
 Confirm-OPTCase 'Legado B/B 1/5' ($r.Legacy -and !$r.Trusted -and !$r.Authorized -and $r.Snapshot.Entries.Count -eq 1 -and $r.Journal.Entries.Count -eq 5)
 Confirm-OPTCase 'Cat~u00e1logo D, documentos B' (!$r.Isolated.Count -and $r.Snapshot.DNS[0].Guid -ceq $b -and $r.Journal.DNS[1].Guid -ceq $b)
 Confirm-OPTCase 'Duas fam~u00edlias' ($r.Journal.DNS.Count -eq 2 -and $r.Journal.DNS[0].Family -eq 'IPv4' -and $r.Journal.DNS[1].Family -eq 'IPv6')
 Confirm-OPTCase 'Servidores IPv4' ($r.Snapshot.DNS[0].Servers.Count -eq 2)
 Confirm-OPTCase 'Servidores IPv6' ($r.Snapshot.DNS[1].Servers.Count -eq 2)
 $inventory=@(GetGameInventory $r $false @{Paths=@($game,'D:\Outro\Arena.exe');Policies=@()})
 Confirm-OPTCase 'Hist~u00f3rico ap~u00f3s DNS' ($r.GameEntries.Count -eq 1 -and $inventory.Count -eq 2 -and @($inventory|Where-Object History).Count -eq 1 -and !@($inventory|Where-Object {$_.Authorized -or $_.Trusted}).Count)
 $offline=ReadOriginal $src @($catD|Where-Object Kind -ne DNS)
 Confirm-OPTCase 'Desconectado' ($offline.Isolated.Count -eq 2 -and !$offline.Authorized)
 $removed=ReadOriginal $src @($catD|Where-Object {$_.Kind -notin "DNS","NIC","PM"})
 Confirm-OPTCase 'Removido' ($removed.Isolated.ContainsKey("DNS|$d|IPv4") -and !$removed.Authorized)
 foreach($leaf in $files.Keys){
 if(![Collections.StructuralComparisons]::StructuralEqualityComparer.Equals($copies[$leaf],$files[$leaf]) -or $hashes[$leaf] -ne (Get-OPTByteHash $files[$leaf])){throw 'Bytes de origem alterados.'}
 }
 $shared.GuidEvidence=@($hashes['backup_state.json'],$hashes['journal.json'],$files.Count,(Get-OPTByteHash $files['backup_state.json']),(Get-OPTByteHash $files['journal.json']))
 foreach($dns in $s.DNS){$dns.Guid=$d}
 Initialize-OPTSyntheticPair $s $j
 $r=ReadOriginal $src $catB
 Confirm-OPTCase 'Cat~u00e1logo B, documentos D' (!$r.Isolated.Count -and $r.Snapshot.DNS[0].Guid -ceq $d)
 $v6.Auto=$true;$v6.Servers=@()
 Initialize-OPTSyntheticPair $s $j
 $r=ReadOriginal $src $catD
 Confirm-OPTCase 'DNS autom~u00e1tico vazio' ($r.Journal.DNS[1].Auto -and !$r.Journal.DNS[1].Servers.Count)
 $v6.Auto=$false;$v6.Servers=@('2001:db8::1','2001:db8::2')
 foreach($dns in $s.DNS){$dns.Guid=$b}
 $ops=@(foreach($kind in 'DNS','NIC','PM'){
 $a=($catB|Where-Object Kind -eq $kind|Select-Object -First 1).PSObject.Copy()
 $old=switch($kind){DNS {$v4} NIC {'128'} PM {'Enabled'}}
 $a|Add-Member -NotePropertyMembers @{Old=$old;InterfaceGuid=$b;File='';Hash='';Live=$true}
 $a
 })
 $s.Entries=@($s.Entries)+$ops;$j.Entries=@($j.Entries)+$ops
 Initialize-OPTSyntheticPair $s $j
 $mixed=ConvertFrom-OPTBackup $files['journal.json']
 foreach($dns in $mixed.DNS){$dns.Guid=$d.ToUpperInvariant()}
 foreach($a in $mixed.Entries){
 if($a.Kind -in 'DNS','NIC','PM'){$a.Path=$d;$a.InterfaceGuid=$d;$a.Key="$($a.Kind)|$($b.ToUpperInvariant())|$($a.Name)"}
 }
 $files['journal.json']=ConvertTo-OPTFixtureBytes $mixed
 $good=$files['journal.json']
 $r=ReadOriginal $src $catD
 Confirm-OPTCase 'Path, Key, InterfaceGuid e Old.Guid' (!$r.Isolated.Count -and $r.Journal.Entries[5].Path -ceq $d -and $r.Journal.Entries[5].Old.Guid -ceq $b)
 Confirm-OPTCase 'NIC B' ($r.Snapshot.Entries[2].Path -ceq $b -and $r.Snapshot.Entries[2].Kind -eq 'NIC')
 Confirm-OPTCase 'PM B' ($r.Snapshot.Entries[3].Path -ceq $b -and $r.Snapshot.Entries[3].Kind -eq 'PM')
 $r=ReadOriginal $src @($catD|Where-Object {$_.Kind -notin 'NIC','PM','DNS'})
 Confirm-OPTCase 'NIC e PM ausentes' ($r.Isolated.ContainsKey("PM|$d|Energia") -and $r.Isolated.ContainsKey($catD.Where({$_.Kind -eq 'NIC'})[0].Key))
 $cases=[ordered]@{
 Empty='GUID_EMPTY';Null='GUID_EMPTY';Blank='GUID_EMPTY';Short='GUID_INVALID';Brace='GUID_INVALID';Text='GUID_INVALID';Number='GUID_TYPE';Space='GUID_INVALID';Compact='GUID_INVALID';Paren='GUID_INVALID';Suffix='GUID_INVALID'
 Other='GUID_MISMATCH';Duplicate='GUID_DUP';DupNIC='GUID_DUP';DupPM='GUID_DUP';DupOp='GUID_DUP';V4='DNS_MISMATCH';V6='DNS_MISMATCH';Auto='DNS_AUTO';Servers='DNS_SERVERS';Address='DNS_ADDRESS';Family='DNS_FAMILY';Changed='IMMUTABLE';Digest='SNAP_HASH';Target='DEST';Key='KEY_MISMATCH';Interface='GUID_MISMATCH';Old='GUID_MISMATCH'
 }
 $count=0
 foreach($test in $cases.Keys){
 $bad=ConvertFrom-OPTBackup $good
 $dns=$bad.DNS[0]
 switch($test){
 Empty {$dns.Guid=[guid]::Empty.ToString()}
 Null {$dns.Guid=$null}
 Blank {$dns.Guid=''}
 Short {$dns.Guid=$d.Substring(1)}
 Brace {$dns.Guid='{'+$d}
 Text {$dns.Guid='teste'}
 Number {$dns.Guid=10}
 Space {$dns.Guid=' '+$d+' '}
 Compact {$dns.Guid=$d.Replace('-','')}
 Paren {$dns.Guid='('+$d+')'}
 Suffix {$dns.Guid=$d+'x'}
 Other {$dns.Guid=$other}
 Duplicate {$dup=$dns.PSObject.Copy();$dup.Guid=$b;$bad.DNS+=@($dup)}
 {$_ -in 'DupNIC','DupPM','DupOp'} {
 $idx=@{DupNIC=6;DupPM=7;DupOp=5}[$test]
 $dup=$bad.Entries[$idx].PSObject.Copy();$dup.Path=$b;$dup.Key="$($dup.Kind)|$b|$($dup.Name)";$bad.Entries+=@($dup)
 }
 V4 {$dns.Servers=@('2001:db8::2')}
 V6 {$bad.DNS[1].Servers=@('192.0.2.2')}
 Auto {$dns.Auto='false'}
 Servers {$dns.Servers='192.0.2.1'}
 Address {$dns.Servers=@('invalido')}
 Family {$dns.Family='IP'}
 Changed {$dns.Servers[0]='192.0.2.50'}
 Digest {$bad.SnapshotHash='0'*64}
 Target {$bad.Entries[6].Name='Inexistente';$bad.Entries[6].Key="NIC|$d|Inexistente"}
 Key {$bad.Entries[5].Key="DNS|$other|IPv4"}
 Interface {$bad.Entries[7].InterfaceGuid=$other}
 Old {$bad.Entries[5].Old.Guid=$other}
 }
 $files['journal.json']=ConvertTo-OPTFixtureBytes $bad
 try{$null=ReadOriginal $src $catD;throw 'Recusa ausente.'}
 catch{if(!$_.Exception.Message.StartsWith('['+$cases[$test]+']')){throw "Teste $test esperado $($cases[$test]): $($_.Exception.Message)"};$count++}
 }
 if($count -ne $cases.Count){throw 'Testes GUID incompletos.'}
 $shared.GuidPassed=$checks.Count;$shared.GuidRejected=$count
}
function Test-OPTRepresentative($catalog,$template){
 $sample=$template.Clone();$files=@{};$sample.Files=$files;$sample.Names=$files
 $game='C:\Teste\Arena.exe'
 $start='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run'
 function New-OPTRegCase($id,$path,$name,$type,$oldType,$value){
 $old=[pscustomobject]@{Type=$oldType;Value=$value}
 $a=[pscustomobject]@{Id=$id;Path=$path;Name=$name;Type=$type;Kind='Reg';Key="Reg|$path|$name";Old=$old;Live=$true;File=([guid]::NewGuid().ToString()+'.reg');Hash=''}
 $files[$a.File]=Get-OPTRegBytes $a $old
 $a.Hash=Get-OPTByteHash $files[$a.File]
 $a
 }
 $rows=@(
 New-OPTRegCase "Jogo $game" $layers $game String String '~ TESTE'
 New-OPTRegCase 'Inicializa~u00e7~u00e3o' $start TesteA Binary Binary '2,0,0,0,0,0,0,0,0,0,0,0'
 New-OPTRegCase 'Inicializa~u00e7~u00e3o' $start TesteB Binary Absent $null
 New-OPTRegCase '8.4' 'HKCU:\Control Panel\Mouse' MouseSpeed String String '1'
 New-OPTRegCase '8.4' 'HKCU:\Control Panel\Keyboard' KeyboardDelay String Absent $null
 )
 $sn=@{Version=1;Owner=$sample.Sid;Entries=@($rows[0])}
 $files['backup_state.json']=ConvertTo-OPTFixtureBytes $sn
 $j=@{Version=1;Owner=$sample.Sid;Entries=$rows;SnapshotHash=(Get-OPTByteHash $files['backup_state.json'])}
 $files['journal.json']=ConvertTo-OPTFixtureBytes $j
 $r=ReadOriginal $sample $catalog
 if($r.References.Count -ne 5 -or $r.GameEntries.Count -ne 1 -or $r.Trusted -or !$r.Legacy -or $r.Journal.Entries.Count -ne 5 -or $r.Snapshot.Entries.Count -ne 1){throw 'Legado misto 1/5.'}
 $det=@{Paths=@($game,'D:\Outro\Arena.exe');Policies=@(@{Name='OPTManager_QoS_Arena.exe'})}
 $list=@(GetGameInventory $r $false $det)
 if($list.Count -ne 3 -or @($list|Where-Object History).Count -ne 1 -or @($list|Where-Object {$_.Authorized -or $_.Trusted -or $_.Target}).Count){throw 'Autoria indevida.'}
 $missing=@(GetGameInventory $null $false $det)
 $broken=@(GetGameInventory $null $true $det)
 if($missing.Count -ne 3 -or $broken.Count -ne 3 -or $missing[0].Status -eq $broken[0].Status){throw 'Invent~u00e1rio sem hist~u00f3rico.'}
 $proof=@{Line='A';PC=$sample.PC;Sid=$sample.Sid;SnapshotHash=$j.SnapshotHash;JournalHash=(Get-OPTByteHash $files['journal.json'])}
 $known=ReadOriginal $sample $catalog $proof
 $historic=@(GetGameInventory $known $false @{Paths=@();Policies=@()})
 if($historic.Count -ne 1 -or !$historic[0].Trusted -or !$historic[0].HistoryOnly -or $historic[0].Authorized){throw 'Hist~u00f3rico isolado.'}
 Test-OPTGuidCases $sample $catalog $game
 $rows+=New-OPTRegCase '8.5' 'HKLM:\SOFTWARE\Policies\Google\Chrome' BackgroundModeEnabled DWord DWord 1
 $rows+=New-OPTRegCase '8.5' 'HKLM:\SOFTWARE\Policies\Microsoft\Edge' BackgroundModeEnabled DWord Absent $null
 $svc=[pscustomobject]@{StartupType='Automatic';Running=$true;Delayed=0}
 $alternate='33333333-3333-3333-3333-333333333333'
 $pairs=@{}
 foreach($kind in 'Service','Task','DNS','Plan','AC','USB','NIC','PM','Trim','QoS','PBO'){
 $a=$catalog|Where-Object {$_.Kind -eq $kind -and ($kind -ne 'DNS' -or ($_.Name -eq 'IPv4' -and $_.Path -like '2222*'))}|Select-Object -First 1
 if($kind -in 'QoS','PBO'){
 $p=if($kind -eq 'QoS'){$game}else{'C:\Teste\PBO2 tuner.exe'}
 $n=if($kind -eq 'QoS'){'OPTManager_QoS_Arena.exe'}else{'PBO2 Tuner Undervolt'}
 $a=[pscustomobject]@{Id=$(if($kind -eq 'QoS'){"Jogo $game"}else{'PBO'});Kind=$kind;Path=$p;Name=$n;Key="$kind|$p|$n";Type=$(if($kind -eq 'QoS'){'DWord'}else{'String'})}
 }
 if(!$a){throw "Categoria ausente: $kind"}
 $copy=$a.PSObject.Copy()
 $old=switch($kind){
 Service {$svc}
 DNS {[pscustomobject]@{Guid=$a.Path;Family='IPv4';Auto=$false;Servers=@('192.0.2.1','192.0.2.2')}}
 Plan {$balanced}
 AC {120}
 Trim {1}
 NIC {'128'}
 PM {'Enabled'}
 default {$true}
 }
 $copy|Add-Member -NotePropertyMembers @{Old=$old;Live=$true;File='';Hash=''}
 $pairs[$kind]=$copy
 $rows+=$copy
 }
 $sn.Entries=$rows;$sn.Plan=$balanced;$sn.Services=@{lfsvc=$svc};$sn.DNS=@($pairs.DNS.Old)
 $sn.Tasks=@(@{Id=$pairs.Task.Id;Path=$pairs.Task.Path;Name=$pairs.Task.Name;Enabled=$true;State='Ready'})
 $files['backup_state.json']=ConvertTo-OPTFixtureBytes $sn
 $j=$sn.Clone();$j.SnapshotHash=Get-OPTByteHash $files['backup_state.json']
 $files['journal.json']=ConvertTo-OPTFixtureBytes $j
 $positive=ConvertFrom-OPTBackup $files['journal.json']
 $positive.Entries[0].Live=$false
 ($positive.Entries|Where-Object Kind -eq 'Service').Old=[pscustomobject]@{Running=$true;Delayed=0;StartupType='Automatic'}
 $files['journal.json']=ConvertTo-OPTFixtureBytes $positive
 $baseline=$files['journal.json']
 $r=ReadOriginal $sample $catalog
 if((Test-OPTEqualValue 1 '1') -or (Test-OPTEqualValue $true 1) -or (Test-OPTEqualValue @(1,2) @(2,1))){throw 'Tipos ou ordem ignorados.'}
 if($r.Journal.Entries.Count -ne $rows.Count -or $r.Journal.Entries[0].Live){throw 'Ciclo ou ordem de propriedades.'}
 $offline=@($catalog|Where-Object {$_.Kind -notin 'DNS','NIC','PM','USB','Service','Task','AC'})
 $oldActive=$active
 try{$active=$alternate;$r=ReadOriginal $sample $offline}finally{$active=$oldActive}
 if(!$r.Isolated.ContainsKey('Plan||Plano')){throw 'Plano anterior sem isolamento.'}
 foreach($kind in 'DNS','NIC','PM','USB','Task','Service','AC'){
 if(!$r.Isolated.ContainsKey($pairs[$kind].Key) -or $r.Authorized){throw "Isolamento: $kind"}
 }
 if($r.GameEntries.Count -ne 2){throw 'Hist~u00f3rico perdido.'}
 foreach($row in $rows){
 $negative=ConvertFrom-OPTBackup $baseline
 $entry=$negative.Entries|Where-Object Key -eq $row.Key
 $code='IMMUTABLE'
 switch($row.Kind){
 Service {$entry.Old.Running=$false}
 DNS {$entry.Old.Servers=@('192.0.2.2','192.0.2.1')}
 Plan {$entry.Old=$alternate}
 AC {$entry.Old=60}
 Trim {$entry.Old=0}
 NIC {$entry.Old='256'}
 PM {$entry.Old='Disabled'}
 Reg {
 $code='REG_CONTENT'
 switch($entry.Old.Type){
 String {$entry.Old.Value='Outra'}
 Binary {$entry.Old.Value='1,2'}
 DWord {$entry.Old.Value=0}
 Absent {$entry.Old=[pscustomobject]@{Type='DWord';Value=0}}
 }
 }
 default {$entry.Old=$false}
 }
 $files['journal.json']=ConvertTo-OPTFixtureBytes $negative
 try{$null=ReadOriginal $sample $catalog;throw 'Recusa ausente.'}catch{if(!$_.Exception.Message.StartsWith("[$code]")){throw "Teste $($row.Kind) / $code : $($_.Exception.Message)"}}
 }
 foreach($field in 'Plan','DNS','Services','Tasks','InvalidNIC','DeviceId','StringType'){
 $negative=ConvertFrom-OPTBackup $baseline
 $code='IMMUTABLE'
 switch($field){
 Plan {$negative.Plan=$alternate}
 DNS {$negative.DNS[0].Auto=$true}
 Services {$negative.Services.lfsvc.Running=$false}
 Tasks {$negative.Tasks[0].Enabled=$false}
 InvalidNIC {
 $bad=$negative.Entries|Where-Object Kind -eq 'NIC'
 $bad.Name='DriverArbitrario';$bad.Key="NIC|$($bad.Path)|$($bad.Name)";$code='DEST'
 }
 DeviceId {($negative.Entries|Where-Object Kind -eq 'USB')|Add-Member -NotePropertyName DeviceId -NotePropertyValue 'OUTRO'}
 StringType {($negative.Entries|Where-Object Kind -eq 'Service').Old.Running='true';$code='TYPE'}
 }
 $files['journal.json']=ConvertTo-OPTFixtureBytes $negative
 try{$null=ReadOriginal $sample $catalog;throw 'Falha de teste.'}catch{if(!$_.Exception.Message.StartsWith("[$code]")){throw "Campo $field - $($_.Exception.Message)"}}
 }
 $files['journal.json']=$baseline
 if((Get-OPTByteHash $files['backup_state.json']) -ne $j.SnapshotHash){throw 'Original alterado.'}
 $shared.Representative=$rows.Count
 $shared.BackupNegativeCount=($rows.Count+7+$codes.Count)
}
function Test-OPTBackupCases($catalog){
 $fixture=@{Root='C:\OPTManager-backup';Sid='S-1-5-21-11-22-33-1001';PC='A6-TESTE';Files=@{}}
 $files=$fixture.Files;$fixture.Names=$files
 $rows=@()
 foreach($a in @($catalog|Where-Object {$_.Kind -eq 'Reg' -and $_.Type -eq 'DWord'}|Select-Object -First 5)){
 $row=$a.PSObject.Copy()
 $old=[pscustomobject]@{Type='Absent';Value=$null}
 $file=[guid]::NewGuid().ToString()+'.reg'
 $files[$file]=Get-OPTRegBytes $row $old
 $row|Add-Member -NotePropertyMembers @{File=$file;Hash=(Get-OPTByteHash $files[$file]);Live=$true;Old=$old}
 $rows+=$row
 }
 function ConvertTo-OPTFixtureBytes($obj){return ,([Text.Encoding]::UTF8.GetBytes((ConvertTo-Json -InputObject $obj -Depth 12 -Compress)))}
 $sn=@{Version=1;Owner=$fixture.Sid;Entries=@($rows[0])}
 $files['backup_state.json']=ConvertTo-OPTFixtureBytes $sn
 $jh=@{Version=1;Owner=$fixture.Sid;Entries=$rows;SnapshotHash=(Get-OPTByteHash $files['backup_state.json'])}
 $files['journal.json']=ConvertTo-OPTFixtureBytes $jh
 $proof=@{Line='A';Sid=$fixture.Sid;PC=$fixture.PC;SnapshotHash=$jh.SnapshotHash;JournalHash=(Get-OPTByteHash $files['journal.json'])}
 $r=ReadOriginal $fixture $catalog
 if($r.Trusted -or !$r.Legacy -or $r.Snapshot.Entries.Count -ne 1 -or $r.Journal.Entries.Count -ne 5 -or $r.References.Count -ne 5){throw 'Legado 1/5 incorreto.'}
 $store=@{Active=$null;LockName=('OPTManager.A7.'+[guid]::NewGuid().ToString('N'))}
 Invoke-OPTLegacyMigration $fixture $catalog $proof $store $false
 if($store.Active){throw 'Cancelamento falhou.'}
 $codes=@{Truncated='JSON_TRUNCATED';Invalid='JSON_INVALID';Repeated='JSON_DUP';External='ROOT';Missing='MISSING';Denied='DENIED';PC='PC';SID='SID';Digest='SNAP_HASH';RegHash='REG_HASH';Duplicate='DUP';Destination='DEST';Type='TYPE';B='VERSION';Link='LINK';Second='SECOND';Uncertain='UNCERTAIN'}
 foreach($case in $codes.Keys){
 $sample=$fixture.Clone();$sample.Files=$files.Clone();$sample.Names=$sample.Files
 $j=$jh.Clone();$s=$sn.Clone()
 switch($case){
 Truncated {$sample.Files['journal.json']=[byte[]]@(123)}
 Invalid {$sample.Files['journal.json']=[Text.Encoding]::UTF8.GetBytes('{"Version":@}')}
 Repeated {$sample.Files['journal.json']=[Text.Encoding]::UTF8.GetBytes('{"Version":1,"version":2}')}
 External {$sample.Root='D:\Externo'}
 Missing {$s.JournalRequired=$true;$sample.Files['backup_state.json']=ConvertTo-OPTFixtureBytes $s;$sample.Files.Remove('journal.json')}
 Denied {$sample.Denied=$true}
 PC {$j.Computer='OUTRO'}
 SID {$j.Owner='S-1-5-18'}
 Digest {$j.SnapshotHash='0'*64}
 RegHash {$sample.Files[$rows[0].File]=[byte[]]@(1)}
 Duplicate {$j.Entries=$rows+@($rows[0])}
 Destination {$bad=$rows[1].PSObject.Copy();$bad.Path='HKLM:\Externo';$bad.Key="Reg|$($bad.Path)|$($bad.Name)";$j.Entries=@($bad)}
 Type {$j.JournalRequired='true'}
 B {$s.Version=2;$sample.Files['backup_state.json']=ConvertTo-OPTFixtureBytes $s}
 Link {$sample.Redirect=$true}
 }
 if($case -in 'PC','SID','Digest','Duplicate','Destination','Type'){$sample.Files['journal.json']=ConvertTo-OPTFixtureBytes $j}
 $failed=$false
 try{
 if($case -eq 'Second'){Invoke-OPTLegacyMigration $sample $catalog $proof $store $true $true}
 elseif($case -eq 'Uncertain'){Invoke-OPTLegacyMigration $sample $catalog $null $store $true}
 else{$null=ReadOriginal $sample $catalog}
 }catch{if(!$_.Exception.Message.StartsWith('['+$codes[$case]+']')){throw "Caso $case esperado $($codes[$case]): $($_.Exception.Message)"};$failed=$true}
 if(!$failed -or $store.Active){throw "Falha de isolamento: $case"}
 }
 $only=$fixture.Clone();$only.Files=@{'backup_state.json'=$files['backup_state.json']};$only.Files[$rows[0].File]=$files[$rows[0].File];$only.Names=$only.Files
 $solo=ReadOriginal $only $catalog
 if(!$solo.Legacy -or $solo.Journal -or $solo.Trusted){throw 'Original isolado incorreto.'}
 $modern=$fixture.Clone();$modern.Files=$files.Clone();$modern.Names=$modern.Files
 $s=$sn.Clone();$s.JournalRequired=$true;$modern.Files['backup_state.json']=ConvertTo-OPTFixtureBytes $s
 $j=$jh.Clone();$j.JournalRequired=$true;$j.SnapshotHash=Get-OPTByteHash $modern.Files['backup_state.json']
 $modern.Files['journal.json']=ConvertTo-OPTFixtureBytes $j
 if((ReadOriginal $modern $catalog).Legacy){throw 'Formato atual incorreto.'}
 Invoke-OPTLegacyMigration $fixture $catalog $proof $store $true
 if(!$store.Active -or $store.Active.Operations.Count -or (Get-OPTByteHash $store.Active.Archive['journal.json']) -ne $proof.JournalHash){throw 'Arquivo original divergente.'}
 Invoke-OPTLegacyMigration $fixture $catalog $proof $store $true $false $true
 if($store.Active){throw 'Desfazer falhou.'}
 $null=ReadOriginal $fixture $catalog $proof
 Test-OPTRepresentative $catalog $fixture
 $shared.BackupChecked=$true
}
function TestDenied($err){
 $ex=$err.Exception
 while($ex){
 if($ex -is [UnauthorizedAccessException] -or $ex.NativeErrorCode -eq 5 -or $ex.HResult -eq -2147024891){return $true}
 $ex=$ex.InnerException
 }
 return ($err.CategoryInfo.Category -eq 'PermissionDenied' -or "$err" -match 'acesso (~u00e9 )?negado|access (is )?denied|0x80070005')
}

# Read-only bridge. Windows PowerShell isolates the native cmdlet on both hosts.
$restoreQuery={
 $ErrorActionPreference='Stop'
 $ProgressPreference='SilentlyContinue'
 $WarningPreference='Stop'
 try{
 $rows=@(foreach($rp in (Get-ComputerRestorePoint -ErrorAction Stop)){
 $raw=$rp.CreationTime
 if($raw -is [datetime]){$raw=$raw.ToUniversalTime().ToString('o',[Globalization.CultureInfo]::InvariantCulture)}
 [pscustomobject]@{Seq=[string]$rp.SequenceNumber;Title=[string]$rp.Description;Stamp=[string]$raw}
 })
 $packet=@{Status='OK';Rows=$rows;Count=$rows.Count}
 }catch{
 $status=if($_.Exception -is [UnauthorizedAccessException] -or $_.CategoryInfo.Category -eq 'PermissionDenied' -or "$_" -match '0x80070005|0x80041003|access (is )?denied|acesso (~u00e9 )?negado'){'Denied'}
 elseif($_.Exception -is [Management.Automation.CommandNotFoundException] -or "$_" -match '0x80041010|0x80070422|0x81000203|disabled|desativad|unavailable|indispon~u00edvel'){'Unavailable'}else{'Failed'}
 $packet=@{Status=$status;Rows=@();Count=0}
 }
 [Console]::Out.Write([Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes((ConvertTo-Json -InputObject $packet -Compress -Depth 6))))
}
function Test-OPTNativePath([string]$path){
 $sep=[IO.Path]::DirectorySeparatorChar
 $base=[Environment]::SystemDirectory
 $relative='WindowsPowerShell','v1.0','powershell.exe' -join $sep
 $expected=if($base){$base.TrimEnd($sep)+$sep+$relative}else{$relative}
 return ($path -cnotmatch '[\x00-\x1f\x7f]' -and $path -ceq $expected -and [IO.Path]::GetFileName($path) -ceq 'powershell.exe')
}
function Get-OPTReadFixture($case){
 # Fixed code only. Never interpolate a request, path or response into a command.
 $stub={
 function Get-ComputerRestorePoint {
 [CmdletBinding()]param()
 [pscustomobject]@{SequenceNumber=8;Description='OPTManager_R24';CreationTime='20240101120000.000000-180'}
 [pscustomobject]@{SequenceNumber=9;Description='Atualiza~u00e7~u00e3o - R24';CreationTime='20240101160000.000000+000'}
 }
 }
 switch -Exact ($case){
 'Mixed' {}
 'Empty' {$stub={function Get-ComputerRestorePoint {[CmdletBinding()]param()}}}
 'Forbidden' {$stub={function Get-ComputerRestorePoint {[CmdletBinding()]param() throw [UnauthorizedAccessException]::new()}}}
 'Disabled' {$stub={function Get-ComputerRestorePoint {[CmdletBinding()]param() throw '0x80070422'}}}
 'Blank' {return 'exit 0'}
 'Base64' {return "[Console]::Out.Write('@@@')"}
 'Utf8' {return "[Console]::Out.Write('/w==')"}
 'Json' {return "[Console]::Out.Write('ew==')"}
 'Incomplete' {return { [Console]::Out.Write([Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes('{"Status":"OK","Rows":[]}'))) }.ToString()}
 'Array' {return { [Console]::Out.Write([Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes('[{"Status":"OK","Rows":[],"Count":0}]'))) }.ToString()}
 'Stderr' {$stub={ [Console]::Error.Write('R24');function Get-ComputerRestorePoint {[CmdletBinding()]param()}}}
 'Exit' {return 'exit 17'}
 'Timeout' {return 'Start-Sleep -Seconds 30'}
 'Cancel' {return 'Start-Sleep -Seconds 30'}
 'Closing' {return 'Start-Sleep -Seconds 30'}
 default {throw 'R24: caso desconhecido.'}
 }
 return $stub.ToString()+[Environment]::NewLine+$restoreQuery.ToString()
}
function Invoke-OPTNativeRead($clock,$limit,$case=''){
 $proc=[Diagnostics.Process]::new();$started=$false
 try{
 $si=$proc.StartInfo
 $si.FileName=[System.IO.Path]::Combine(
 [Environment]::SystemDirectory,
 'WindowsPowerShell',
 'v1.0',
 'powershell.exe'
 )
 if($env:OS -eq 'Windows_NT' -and (![Environment]::SystemDirectory -or ![IO.Path]::IsPathRooted($si.FileName))){return @{Status='Unavailable'}}
 if(!(Test-OPTNativePath $si.FileName)){return @{Status='Inconsistent'}}
 $code=$restoreQuery.ToString()
 if($case){
 if(!$simulation -or !$job.PointQuery -or $job.Mode -ne 'Scan'){throw 'R24: modo inv~u00e1lido.'}
 $shared.NativePath=$si.FileName
 $invalidSample=[Environment]::SystemDirectory+[IO.Path]::DirectorySeparatorChar+'WindowsPowerShell'+[char]11+'1.0powershell.exe'
 $shared.RejectedOld=!(Test-OPTNativePath $invalidSample)
 if($env:OS -ne 'Windows_NT'){
 $si.FileName=(Get-Process -Id $PID).Path
 if([IO.Path]::GetFileName($si.FileName) -cne 'pwsh'){throw 'R24: host inesperado.'}
 }
 if($case -eq 'Missing'){$si.FileName+=[guid]::NewGuid().ToString('N')}
 elseif($case -eq 'Denied'){throw [ComponentModel.Win32Exception]::new(5)}
 elseif($case -eq 'StartFailure'){$code='exit 17'}
 else{$code=Get-OPTReadFixture $case}
 }elseif($simulation -or ![IO.Path]::IsPathRooted($si.FileName) -or $env:OS -ne 'Windows_NT'){return @{Status='Unavailable'}}
 $null=[IO.File]::GetAttributes($si.FileName)
 if($case -eq 'Missing'){throw 'R24: o caminho de teste existe.'}
 $si.UseShellExecute=$false;$si.CreateNoWindow=$true
 $si.RedirectStandardOutput=$true;$si.RedirectStandardError=$true
 $encoded=[Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($code))
 $si.Arguments='-NoProfile -NonInteractive -NoLogo -EncodedCommand '+$encoded
 if($case){$shared.RoundTrip=([Text.Encoding]::Unicode.GetString([Convert]::FromBase64String($encoded)) -ceq $code)}
 if($shared.Cancel -or $shared.Closing){return @{Status='Cancelled'}}
 if($clock.ElapsedMilliseconds -ge $limit){return @{Status='Timeout'}}
 if($case -eq 'StartFailure'){$si.FileName=''}
 $started=$proc.Start()
 if(!$started){return @{Status='Failed'}}
 $outTask=$proc.StandardOutput.ReadToEndAsync()
 $errTask=$proc.StandardError.ReadToEndAsync()
 if($case){$shared.NativeStarted=$true}
 while(!$proc.HasExited -or !$outTask.IsCompleted -or !$errTask.IsCompleted){
 if($shared.Cancel -or $shared.Closing){return @{Status='Cancelled'}}
 if($clock.ElapsedMilliseconds -ge $limit){return @{Status='Timeout'}}
 [Threading.Thread]::Sleep(25)
 }
 $stdout=$outTask.GetAwaiter().GetResult()
 $stderr=$errTask.GetAwaiter().GetResult()
 if($case){$shared.OutputSize=$stdout.Length;$shared.ErrorSize=$stderr.Length;$shared.NativeExit=$proc.ExitCode}
 if($proc.ExitCode -ne 0 -or $stderr.Trim()){return @{Status='Failed'}}
 if(!$stdout.Trim() -or $stdout.Length -gt 4MB){return @{Status='Inconsistent'}}
 try{
 $json=[Text.UTF8Encoding]::new($false,$true).GetString([Convert]::FromBase64String($stdout.Trim())).Trim()
 if(!$json.StartsWith('{') -or !$json.EndsWith('}')){return @{Status='Inconsistent'}}
 $p=ConvertFrom-Json -InputObject $json -ErrorAction Stop
 if($p -isnot [pscustomobject] -or $p.Status -isnot [string] -or $p.Status -cnotin 'OK','Denied','Unavailable','Failed' -or !$p.PSObject.Properties['Count'] -or $p.Rows -isnot [array] -or ($p.Count -isnot [int] -and $p.Count -isnot [long]) -or $p.Count -ne $p.Rows.Length -or ($p.Status -cne 'OK' -and $p.Count -ne 0)){return @{Status='Inconsistent'}}
 return $p
 }catch{return @{Status='Inconsistent'}}
 }catch{
 $ex=$_.Exception.GetBaseException()
 if($ex -is [UnauthorizedAccessException] -or $ex -is [Security.SecurityException] -or $ex.NativeErrorCode -eq 5){return @{Status='Denied'}}
 if($ex -is [IO.FileNotFoundException] -or $ex -is [IO.DirectoryNotFoundException] -or $ex.NativeErrorCode -in 2,3){return @{Status='Unavailable'}}
 return @{Status='Failed'}
 }finally{
 try{
 if($started){
 if(!$proc.HasExited){$proc.Kill();if($case){$shared.Killed=$true}}
 if(!$proc.WaitForExit(750)){throw 'Processo auxiliar ainda ativo.'}
 if($case){$shared.NativeExited=$true}
 }
 }catch{if(!$started -or !$proc.HasExited){throw}}
 finally{$proc.Dispose();if($case){$shared.Disposed=$true}}
 }
}
function New-OPTPointSource {
 @{Rows=@();Protection=$true;Allowed=$true;Frequency=@{Type='Absent';Value=$null};PendingFrequency=$null;Requests=0;Reads=0}
}
function Get-OPTPointSource {
 if(!$simulation){throw '[BLOCKED] Provedor sint~u00e9tico indispon~u00edvel.'}
 if(!$model.ContainsKey('Restore')){$model.Restore=New-OPTPointSource}
 $model.Restore
}
function ConvertTo-OPTInstant($stamp){
 $culture=[Globalization.CultureInfo]::InvariantCulture
 try{
 if($stamp -is [datetimeoffset]){return $stamp.ToUniversalTime()}
 if($stamp -is [datetime] -and $stamp.Kind -ne 'Unspecified'){return [datetimeoffset]::new($stamp.ToUniversalTime())}
 if($stamp -isnot [string]){return}
 if($stamp -match '^(\d{14}\.\d{6})([+-])(\d{3})$'){
 $offset=[int]$matches[3]
 if($matches[2] -eq '-'){$offset=-$offset}
 $date=[datetime]::ParseExact($matches[1],'yyyyMMddHHmmss.ffffff',$culture)
 return [datetimeoffset]::new($date,[timespan]::FromMinutes($offset)).ToUniversalTime()
 }
 if($stamp -cmatch '^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d(\.\d{1,7})?(Z|[+-]\d\d:\d\d)$'){
 return [datetimeoffset]::Parse($stamp,$culture,[Globalization.DateTimeStyles]::AdjustToUniversal)
 }
 }catch{return}
}
function Get-OPTPointAge($span){
 if($span.TotalMinutes -lt 1){return 'h~u00e1 menos de 1 minuto'}
 if($span.TotalHours -lt 1){$n=$span.Minutes;$unit='minuto'}
 elseif($span.TotalDays -lt 1){$n=$span.Hours;$unit='hora'}
 else{$n=$span.Days;$unit='dia'}
 if($n -ne 1){$unit+='s'}
 "h~u00e1 $n $unit"
}
function New-OPTPointFailure($status){
 if($status -cnotin 'Unavailable','Denied','Failed','Timeout','Cancelled','Inconsistent'){$status='Inconsistent'}
 [pscustomobject]@{Status=$status;Failed=$true;HasApp=$false;DefaultPoint=$true;Latest=$null;App=$null;MaxSeq=0L;Rows=@();Invalid=0;Future=0}
}
function ConvertFrom-OPTPointPacket($packet,$now){
 if(!$packet -or $packet.Status -isnot [string]){return New-OPTPointFailure Inconsistent}
 if($packet.Status -cne 'OK'){return New-OPTPointFailure $packet.Status}
 if($packet -is [hashtable]){if(!$packet.ContainsKey('Count')){return New-OPTPointFailure Inconsistent}}
 elseif(!$packet.PSObject.Properties['Count']){return New-OPTPointFailure Inconsistent}
 if($packet.Rows -isnot [array] -or ($packet.Count -isnot [int] -and $packet.Count -isnot [long]) -or $packet.Count -ne $packet.Rows.Length -or $packet.Count -gt 4096){return New-OPTPointFailure Inconsistent}
 $seen=@{};$maxSeq=0L;$invalid=0;$future=0;$found=$false
 $list=[Collections.Generic.List[object]]::new()
 foreach($entry in $packet.Rows){
 if($entry.Title -isnot [string] -or [string]::IsNullOrWhiteSpace($entry.Title) -or $entry.Title.Length -gt 1024 -or $null -eq $entry.Stamp -or ($entry.Seq -isnot [int] -and $entry.Seq -isnot [long] -and $entry.Seq -isnot [string]) -or [string]$entry.Seq -cnotmatch '^[1-9][0-9]{0,9}$'){return New-OPTPointFailure Inconsistent}
 $seq=[long]$entry.Seq
 if($seq -gt 4294967295L -or $seen.ContainsKey($seq)){return New-OPTPointFailure Inconsistent}
 $seen[$seq]=$true
 if($seq -gt $maxSeq){$maxSeq=$seq}
 $ours=$entry.Title -match '(?i)(?<![\p{L}\p{N}])OPTManager(?![\p{L}\p{N}])'
 if($ours){$found=$true}
 $name=if($ours){'OPTManager'}else{(($entry.Title -replace '\s+',' ') -split '\s+-\s+|:',2)[0].Trim()}
 if(!$name){$name='Windows'}
 $chars=[Globalization.StringInfo]::new($name)
 if($chars.LengthInTextElements -gt 35){$name=$chars.SubstringByTextElements(0,32)+'~u2026'}
 $utc=ConvertTo-OPTInstant $entry.Stamp
 $valid=$false;$local=''
 if(!$utc){$invalid++;$age='data indispon~u00edvel'}
 elseif($utc -gt $now){$future++;$age='data futura'}
 else{$valid=$true;$age=Get-OPTPointAge ($now-$utc);$local=$utc.ToLocalTime().ToString('dd/MM/yyyy HH:mm zzz',[Globalization.CultureInfo]::InvariantCulture)}
 $list.Add([pscustomobject]@{Seq=$seq;Title=$entry.Title;Name=$name;Ours=$ours;Utc=$utc;Valid=$valid;Age=$age;Local=$local})
 }
 $ordered=@($list|Where-Object Valid|Sort-Object Utc,Seq -Descending)
 $latest=$ordered|Select-Object -First 1
 $app=$ordered|Where-Object Ours|Select-Object -First 1
 $status=if(!$list.Count){'Empty'}elseif($invalid -and $future){'InvalidAndFuture'}elseif($invalid){'InvalidDate'}elseif($future){'FutureDate'}elseif($app -and !$latest.Ours){'Mixed'}elseif($app){'App'}else{'External'}
 [pscustomobject]@{Status=$status;Failed=$false;HasApp=$found;DefaultPoint=(!$app -or $invalid -gt 0 -or $future -gt 0);Latest=$latest;App=$app;MaxSeq=$maxSeq;Rows=$list.ToArray();Invalid=$invalid;Future=$future}
}
function Read-OPTPoints($limit=8000){
 $clock=[Diagnostics.Stopwatch]::StartNew()
 try{
 if($shared.Cancel -or $shared.Closing){return New-OPTPointFailure Cancelled}
 if($simulation -and $job.PointQuery -and $job.R24Case){
 if($job.R24Case -eq 'Timeout'){$limit=600}
 $packet=Invoke-OPTNativeRead $clock $limit $job.R24Case
 }elseif($simulation){
 $src=Get-OPTPointSource
 $src.Reads++
 while($clock.ElapsedMilliseconds -lt $src.Delay){
 if($shared.Cancel -or $shared.Closing){return New-OPTPointFailure Cancelled}
 if($clock.ElapsedMilliseconds -ge $limit){return New-OPTPointFailure Timeout}
 [Threading.Thread]::Sleep(5)
 }
 if($src.Error){return New-OPTPointFailure $src.Error}
 if(!$src.Allowed){return New-OPTPointFailure Denied}
 if(!$src.Protection){return New-OPTPointFailure Unavailable}
 if($src.Waiting -and $src.Reads -ge $src.VisibleAt){
 $src.Rows+=@($src.Waiting);$src.Waiting=$null
 }
 $packet=[pscustomobject]@{Status='OK';Rows=$src.Rows;Count=$src.Rows.Count}
 }else{$packet=Invoke-OPTNativeRead $clock $limit}
 $result=ConvertFrom-OPTPointPacket $packet ([datetimeoffset]::UtcNow)
 if($shared.Cancel -or $shared.Closing){return New-OPTPointFailure Cancelled}
 if($clock.ElapsedMilliseconds -ge $limit){return New-OPTPointFailure Timeout}
 return $result
 }catch{return New-OPTPointFailure Failed}
 finally{$clock.Stop()}
}
# SystemRestorePointCreationFrequency is never changed. Reject unresolved maintenance.
function Test-OPTFrequency($src){
 if($src.PendingFrequency){throw '[FREQUENCY_PENDING] Existe uma pend~u00eancia de frequ~u00eancia. Nenhum ajuste iniciado.'}
 $f=$src.Frequency
 if($f.Type -ceq 'Absent' -and $null -eq $f.Value){return 'Absent'}
 if($f.Type -ceq 'DWord' -and ($f.Value -is [int] -or $f.Value -is [long] -or $f.Value -is [uint32]) -and $f.Value -ge 0 -and $f.Value -le 4294967295L){return "DWord|$($f.Value)"}
 throw '[FREQUENCY_TYPE] Configura~u00e7~u00e3o de frequ~u00eancia inv~u00e1lida. O valor foi preservado.'
}
function Submit-OPTPoint($src,$spec){
 if(!$simulation){throw '[BLOCKED] Cria~u00e7~u00e3o real bloqueada at~u00e9 a etapa 18.'}
 $src.Requests++
 $seq=$spec.Previous+1L
 $stamp=[datetimeoffset]::UtcNow.ToString('o')
 $new=[pscustomobject]@{Title=$spec.Description;Seq=$seq;Stamp=$stamp}
 switch($src.Behavior){
 'Throw' {throw '[CREATE] Falha na solicita~u00e7~u00e3o do ponto simulado.'}
 'Silent' {return}
 'Warning' {Note 'Pulado' 'Aviso de frequ~u00eancia na simula~u00e7~u00e3o. Aguardando confirma~u00e7~u00e3o.';return}
 'Old' {$src.Rows=@([pscustomobject]@{Title=$spec.Description;Seq=$spec.Previous;Stamp=$stamp});return}
 'External' {$new.Title='Windows - externo'}
 'Concurrent' {$src.Rows+=@([pscustomobject]@{Title='Externo';Seq=$seq;Stamp=$stamp});$new.Seq++}
 'Future' {$new.Stamp=[datetimeoffset]::UtcNow.AddDays(1).ToString('o')}
 'Invalid' {$new.Stamp='inv~u00e1lida'}
 'Delayed' {$src.Waiting=$new;$src.VisibleAt=$src.Reads+3;return}
 'Cancel' {$shared.Cancel=$true;return}
 'Drift' {$src.Frequency=@{Type='DWord';Value=211}}
 'ReadError' {$src.Error='Failed'}
 'Duplicate' {$src.Rows+=@([pscustomobject]@{Title=$spec.Description;Seq=($seq+1);Stamp=$stamp})}
 'Stale' {$new.Stamp=[datetimeoffset]::UtcNow.AddDays(-2).ToString('o')}
 }
 $src.Rows+=@($new)
}
function Complete-OPTProtection {
 [Threading.Monitor]::Enter($shared.SyncRoot)
 try{
 if($shared.Cancel -or $shared.Closing){throw '[CANCELLED] Prote~u00e7~u00e3o cancelada. Nenhum ajuste iniciado.'}
 $shared.Protecting=$false
 }finally{[Threading.Monitor]::Exit($shared.SyncRoot)}
}
function Checkpoint {
 if(!$simulation){throw '[BLOCKED] Cria~u00e7~u00e3o real bloqueada at~u00e9 a etapa 18.'}
 $shared.Stage='Confirmando ponto simulado'
 $src=Get-OPTPointSource
 $frequency=Test-OPTFrequency $src
 $before=Read-OPTPoints
 if($before.Failed){throw "[POINT_$($before.Status)] Consulta pr~u00e9via sem confirma~u00e7~u00e3o. Aplica~u00e7~u00e3o interrompida."}
 if($before.MaxSeq -ge 4294967295L){throw '[SEQUENCE] Sequ~u00eancia esgotada.'}
 do{$label='OPTManager_'+[guid]::NewGuid().ToString('N')}while($before.Rows.Title -contains $label)
 $spec=[pscustomobject]@{Description=$label;RestorePointType='MODIFY_SETTINGS';Previous=$before.MaxSeq;Started=[datetimeoffset]::UtcNow}
 if($shared.Cancel -or $shared.Closing){throw '[CANCELLED] Opera~u00e7~u00e3o cancelada.'}
 if(!$src.Protection -or !$src.Allowed){throw '[PREREQUISITE] Prote~u00e7~u00e3o indispon~u00edvel.'}
 Submit-OPTPoint $src $spec
 $clock=[Diagnostics.Stopwatch]::StartNew()
 try{
 for($poll=0;$poll -lt 8 -and $clock.ElapsedMilliseconds -lt 2000;$poll++){
 if($shared.Cancel -or $shared.Closing){throw '[CANCELLED] Confirma~u00e7~u00e3o cancelada.'}
 $after=Read-OPTPoints ([math]::Max(1,2000-[int]$clock.ElapsedMilliseconds))
 if($after.Failed){throw "[POINT_$($after.Status)] Falha ao verificar o ponto solicitado."}
 $matching=@($after.Rows|Where-Object {$_.Title -ceq $spec.Description -and $_.Seq -gt $spec.Previous})
 if($matching.Count -gt 1){throw '[AMBIGUOUS] Mais de um ponto corresponde ~u00e0 solicita~u00e7~u00e3o.'}
 if($matching.Count -eq 1 -and $matching[0].Valid -and $matching[0].Utc -ge $spec.Started.AddSeconds(-1)){
 if((Test-OPTFrequency $src) -cne $frequency){throw '[FREQUENCY_CHANGED] Frequ~u00eancia alterada externamente. Valor atual preservado.'}
 if($shared.Cancel -or $shared.Closing){throw '[CANCELLED] Opera~u00e7~u00e3o cancelada.'}
 Complete-OPTProtection
 $model.Point=$true
 $shared.PointReceipt=[pscustomobject]@{Sequence=$matching[0].Seq;Previous=$spec.Previous;Description=$label;Polls=($poll+1)}
 Note 'OK' "Simula~u00e7~u00e3o: ponto confirmado na mem~u00f3ria, sequ~u00eancia $($matching[0].Seq). Nenhum ponto real criado."
 return
 }
 [Threading.Thread]::Sleep(20)
 }
 throw '[UNCONFIRMED_POINT] Novo ponto n~u00e3o confirmado. Nenhuma otimiza~u00e7~u00e3o iniciada.'
 }finally{$clock.Stop()}
}
function Test-OPTPoints($catalog){
 $outer=$shared;$report=[Collections.Generic.List[object]]::new()
 $observed=[Collections.Generic.List[object]]::new()
 $a=$catalog|Where-Object {$_.Name -eq 'BackgroundModeEnabled' -and $_.Path -like '*\Chrome'}|Select-Object -First 1
 if(!$a){throw 'A11: Chrome ausente do cat~u00e1logo.'}
 function Assert-PointCase($id,$pass,$detail){
 if(!$pass){throw "A11 $id - $detail"}
 $observed.Add([pscustomobject]@{Id=$id;Result=$detail})
 }
 function Sample($seq,$title,$stamp){[pscustomobject]@{Seq=$seq;Title=$title;Stamp=$stamp}}
 $now=[datetimeoffset]::UtcNow
 $old=Sample 10 'OPTManager_PreTweak' ($now.AddDays(-8).ToString('o'))
 $external=Sample 12 'Windows Update - detalhe: teste' ($now.AddHours(-2).ToString('o'))
 $model=@{Values=@{}};$shared=@{};$src=Get-OPTPointSource
 $h=Read-OPTPoints
 Assert-PointCase Q01 ($h.Status -eq 'Empty' -and $h.DefaultPoint -and !$h.Failed) $h.Status
 $src.Rows=@($external);$h=Read-OPTPoints
 Assert-PointCase Q02 ($h.Status -eq 'External' -and $h.Latest.Name -ceq 'Windows Update' -and !$h.HasApp) $h.Latest.Name
 $src.Rows=@($old);$h=Read-OPTPoints
 Assert-PointCase Q03 ($h.Status -eq 'App' -and $h.App.Age -eq 'h~u00e1 8 dias' -and !$h.DefaultPoint) $h.App.Age
 $src.Rows=@($external,$old);$h=Read-OPTPoints
 Assert-PointCase Q04 ($h.Status -eq 'Mixed' -and $h.Latest.Seq -eq 12 -and $h.App.Seq -eq 10 -and $h.MaxSeq -eq 12) $h.Status
 $src.Rows=@((Sample 1 'Teste' '20240101120000.000000-180'),(Sample 2 'Outro' '2024-01-01T16:00:00+02:00'))
 $h=Read-OPTPoints
 Assert-PointCase Q05 ($h.Latest.Seq -eq 1 -and $h.Latest.Utc.Hour -eq 15 -and $h.MaxSeq -eq 2) "$($h.Latest.Utc.Hour) UTC"
 $src.Rows=@((Sample 9 'OPTManager' 'erro'));$h=Read-OPTPoints
 Assert-PointCase Q06 ($h.Status -eq 'InvalidDate' -and !$h.App -and $h.DefaultPoint) $h.Status
 $src.Rows=@((Sample 7 'OPTManager' ($now.AddDays(1).ToString('o'))));$h=Read-OPTPoints
 Assert-PointCase Q07 ($h.Status -eq 'FutureDate' -and !$h.Latest -and $h.DefaultPoint) $h.Status
 $src.Rows=@([pscustomobject]@{Title='Teste';Seq=10});$h=Read-OPTPoints
 Assert-PointCase Q08 ($h.Status -eq 'Inconsistent' -and $h.Failed) $h.Status
 $src.Rows=@($old,$old);$h=Read-OPTPoints
 Assert-PointCase Q09 ($h.Status -eq 'Inconsistent' -and $h.Failed) $h.Status
 $src.Rows=@($old)
 foreach($pair in 'Q10 Denied','Q11 Unavailable','Q12 Failed','Q13 App','Q14 Timeout','Q15 Cancelled','Q16 Cancelled'){
 $id,$expected=$pair.Split(' ')
 $src.Error=$null;$src.Delay=0;$src.Allowed=$true;$src.Protection=$true;$shared=@{};$limit=8000
 switch($id){
 Q10 {$src.Allowed=$false}
 Q11 {$src.Protection=$false}
 Q12 {$src.Error='Failed'}
 Q13 {$src.Delay=15}
 Q14 {$src.Delay=100;$limit=5}
 Q15 {$shared.Cancel=$true}
 Q16 {$shared.Closing=$true}
 }
 $h=Read-OPTPoints $limit
 Assert-PointCase $id ($h.Status -eq $expected -and $h.Failed -eq ($id -ne 'Q13')) $h.Status
 }
 $cases=@(
 'C01 Off OK','C02 Normal OK','C03 Repeat OK','C04 Silent UNCONFIRMED_POINT','C05 Warning UNCONFIRMED_POINT',
 'C06 Old UNCONFIRMED_POINT','C07 External UNCONFIRMED_POINT','C08 Concurrent OK','C09 Delayed OK','C10 Throw CREATE',
 'C11 Cancel CANCELLED','C12 Disabled POINT_Unavailable','C13 Denied POINT_Denied','C14 Failed POINT_Failed',
 'C15 Future UNCONFIRMED_POINT','C16 Invalid UNCONFIRMED_POINT','C17 Duplicate AMBIGUOUS','C18 Stale UNCONFIRMED_POINT','C19 ReadError POINT_Failed',
 'F01 Absent OK','F02 Zero OK','F03 Existing OK','F04 Unexpected FREQUENCY_TYPE','F05 Failure FREQUENCY_PENDING',
 'F06 Drift FREQUENCY_CHANGED','F07 Interrupted FREQUENCY_PENDING')
 foreach($line in $cases){
 $id,$behavior,$expected=$line.Split(' ')
 $model=[hashtable]::Synchronized(@{Values=@{}});Initialize-OPTCycles
 $src=Get-OPTPointSource;$src.Rows=@($old);$src.Behavior=$behavior
 $shared=@{};$code='OK'
 switch($behavior){
 Disabled {$src.Protection=$false}
 Denied {$src.Allowed=$false}
 Failed {$src.Error='Failed'}
 Zero {$src.Frequency=@{Type='DWord';Value=0}}
 Existing {$src.Frequency=@{Type='DWord';Value=1440}}
 Unexpected {$src.Frequency=@{Type='String';Value='0'}}
 {$_ -in 'Failure','Interrupted'} {
 $src.PendingFrequency=@{Reason=$behavior;OriginalType='DWord';OriginalValue=1440}
 if($behavior -eq 'Interrupted'){
 $image=Export-OPTSession;$model.Clear();$model=Import-OPTSession $image;$src=Get-OPTPointSource
 }
 }
 }
 $initialType=$src.Frequency.Type;$initialValue=$src.Frequency.Value
 try{
 Invoke-OPTCycleBatch @{Mode='Apply';Point=($behavior -ne 'Off')} @($a)
 if($behavior -eq 'Repeat'){
 $prior=$shared.PointReceipt
 Checkpoint
 if($prior.Sequence -ge $shared.PointReceipt.Sequence -or $prior.Description -eq $shared.PointReceipt.Description -or $src.Requests -ne 2){throw 'Sequ~u00eancia ou descri~u00e7~u00e3o repetida.'}
 }
 }catch{
 if($expected -eq 'OK' -or !$_.Exception.Message.StartsWith("[$expected]")){throw}
 $code=$expected
 }
 $ok=$code -ceq $expected
 if($expected -eq 'OK'){
 $ok=$ok -and $model.Writes -eq 1 -and (Equal $a (Current $a))
 if($behavior -eq 'Off'){$ok=$ok -and !$model.Point -and !$src.Requests}
 else{$ok=$ok -and $model.Point -and $shared.PointReceipt.Sequence -gt 10 -and $src.Reads -ge 2}
 if($behavior -eq 'Concurrent'){$ok=$ok -and $shared.PointReceipt.Sequence -eq 12}
 if($behavior -eq 'Delayed'){$ok=$ok -and $shared.PointReceipt.Polls -eq 3}
 }else{
 $ok=$ok -and !$model.Attempts -and !$model.Writes -and !$model.Ledger.Count -and !$model.Batches.Count -and !$shared.PointReceipt -and !$model.Point
 }
 if($behavior -eq 'Drift'){$ok=$ok -and $src.Frequency.Value -eq 211}
 else{$ok=$ok -and $initialType -ceq $src.Frequency.Type -and (Test-OPTEqualValue $initialValue $src.Frequency.Value)}
 if($behavior -in 'Failure','Interrupted'){$ok=$ok -and $src.PendingFrequency.Reason -eq $behavior -and !$src.Requests}
 Assert-PointCase $id $ok "$code / $($model.Writes) escrita(s)"
 }
 foreach($id in 'C20','C21','C22'){
 $model=[hashtable]::Synchronized(@{Values=@{}});Initialize-OPTCycles
 $shared=@{};$request=@{Mode='Apply';Point=$true}
 if($id -eq 'C22'){
 $shared.Cancel=$true
 try{Invoke-OPTCycleBatch $request @($a);throw 'Cancelamento ignorado.'}catch{if(!$_.Exception.Message.StartsWith('[CANCELLED]')){throw}}
 Assert-PointCase $id (!$model.Attempts -and !$model.Point -and !$model.Active) 'CANCELLED / 0 escritas'
 continue
 }
 $model.Fault='Before'
 try{Invoke-OPTCycleBatch $request @($a);throw 'Interrup~u00e7~u00e3o ausente.'}catch{if(!$_.Exception.Message.StartsWith('[BEFORE]')){throw}}
 $image=Export-OPTSession;$model.Clear();$model=Import-OPTSession $image;$shared=@{}
 $src=Get-OPTPointSource
 if($id -eq 'C21'){$src.Rows=@()}
 Sync-OPTCycles
 $resume=@{Mode='Recover';Choice='Continue';BatchId=$model.Active}
 if($id -eq 'C20'){
 Resolve-OPTBatch $resume
 Assert-PointCase $id ($model.Writes -eq 1 -and $src.Requests -eq 1 -and !$model.Active) '1 ponto / 1 escrita'
 }else{
 try{Resolve-OPTBatch $resume;throw 'Ponto ausente ignorado.'}catch{if(!$_.Exception.Message.StartsWith('[UNCONFIRMED_POINT]')){throw}}
 Assert-PointCase $id (!$model.Writes -and $src.Requests -eq 1 -and !!$model.Active) 'UNCONFIRMED_POINT / 0 escritas'
 }
 }
 $bad=ConvertFrom-OPTPointPacket ([pscustomobject]@{Status='OK';Rows=@($old)}) $now
 Assert-PointCase Q17 ($bad.Status -eq 'Inconsistent') $bad.Status
 $model=@{Values=@{}};$src=Get-OPTPointSource;$shared=@{}
 $src.Rows=@((Sample 1 'Fornecedor com um nome longo para teste de t~u00edtulos e s~u00edmbolos: vers~u00e3o' ($now.AddMinutes(-1).ToString('o'))))
 $h=Read-OPTPoints
 Assert-PointCase Q18 ($h.Latest.Name.Length -le 35 -and $h.Latest.Name.EndsWith('~u2026') -and $h.Latest.Age -eq 'h~u00e1 1 minuto') $h.Latest.Name
 Initialize-OPTCycles
 $src.PendingFrequency=@{Reason='Interrupted'}
 try{Invoke-OPTCycleBatch @{Mode='Apply';Point=$false} @($a);throw 'Pend~u00eancia ignorada.'}catch{if(!$_.Exception.Message.StartsWith('[FREQUENCY_PENDING]')){throw}}
 Assert-PointCase F08 (!$model.Writes -and !$src.Requests -and !!$src.PendingFrequency) 'FREQUENCY_PENDING / 0 escritas'
 $outer.PointTests=$observed.ToArray()
}
function Plan {
 $s=Native powercfg /getactivescheme
 if($s -notmatch '[\da-f]{8}-(?:[\da-f]{4}-){3}[\da-f]{12}'){throw 'Plano de energia n~u00e3o identificado'}
 ConvertTo-OPTGuid $matches[0] 'Plano ativo'
}
function Op($id,$kind,$path,$name,$value,$type='DWord',$extra=''){
 $actions.Add([pscustomobject]@{Id=$id;Kind=$kind;Path=$path;Name=$name;Desired=$value;Type=$type;Extra=$extra;Key="$kind|$path|$name"})
}
function Reg($id,$path,$name,$value,$type='DWord'){Op $id Reg $path $name $value $type}
function ReadReg($path,$name){
 if(Test-Path -LiteralPath $path){
 $key=Get-Item -LiteralPath $path
 if($key.GetValueNames() -contains $name){
 $t=$key.GetValueKind($name).ToString()
 $val=$key.GetValue($name,$null,[Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
 if($t -eq 'Binary'){$val=$val -join ','}
 return [pscustomobject]@{Type=$t;Value=$val}
 }
 }
 [pscustomobject]@{Type='Absent';Value=$null}
}
function Get-OPTRegBytes($a,$old){
 $path=$a.Path.Replace('HKCU:','HKEY_CURRENT_USER').Replace('HKLM:','HKEY_LOCAL_MACHINE')
 $name=$a.Name.Replace('\','\\').Replace('"','\"')
 if("$path$name" -match '[\r\n]'){throw 'Nome de valor inv~u00e1lido'}
 $v=switch($old.Type){
 Absent {'-'}
 DWord {'dword:{0:x8}' -f [int]$old.Value}
 Binary {'hex:'+(($old.Value.Split(',')|ForEach-Object {'{0:x2}' -f [byte]$_}) -join ',')}
 String {'hex(1):'+(([Text.Encoding]::Unicode.GetBytes("$($old.Value)`0")|ForEach-Object {'{0:x2}' -f $_}) -join ',')}
 default {throw "Tipo de Registro n~u00e3o previsto $($old.Type)"}
 }
 $bytes=[Text.Encoding]::Unicode.GetBytes(([string][char]0xfeff)+"Windows Registry Editor Version 5.00`r`n`r`n[$path]`r`n`"$name`"=$v`r`n")
 return ,$bytes
}
function RegBackup($a,$old,$file){
 if($simulation){
 $snapshotValue=Copy-OPTValue $old
 if($snapshotValue.Type -eq 'Binary'){$snapshotValue.Value=$snapshotValue.Value -join ','}
 return Get-OPTByteHash (Get-OPTRegBytes $a $snapshotValue)
 }
 throw 'Registro real bloqueado.'
}
function ServiceState($name){
 $s=Get-Service -Name $name
 $k=Get-ItemProperty -LiteralPath "HKLM:\SYSTEM\CurrentControlSet\Services\$name"
 $startup=switch([int]$k.Start){2{'Automatic'} 3{'Manual'} 4{'Disabled'} default{throw "Modo de servi~u00e7o n~u00e3o suportado: $name"}}
 [pscustomobject]@{StartupType=$startup;Running=($s.Status -eq 'Running');Delayed=$k.DelayedAutoStart}
}
function Adapter($guid){
 $wanted=ConvertTo-OPTGuid $guid 'Adaptador solicitado' -Native
 $net=Get-NetAdapter -Physical | Where-Object {(ConvertTo-OPTGuid $_.InterfaceGuid 'InterfaceGuid' -Native) -eq $wanted}|Select-Object -First 1
 if(!$net){throw '[OFFLINE] Adaptador indispon~u00edvel.'}
 $net
}
function DnsState($net,$family){
 $proto=if($family -eq 'IPv4'){'Tcpip'}else{'Tcpip6'}
 $interface=ConvertTo-OPTGuid $net.InterfaceGuid 'DNS.InterfaceGuid' -Native
 $key="HKLM:\SYSTEM\CurrentControlSet\Services\$proto\Parameters\Interfaces\$(([guid]::ParseExact($interface,'D')).ToString('B'))"
 $static=$null
 if(Test-Path -LiteralPath $key){$static=(Get-ItemProperty -LiteralPath $key).NameServer}
 $servers=(Get-DnsClientServerAddress -InterfaceIndex $net.ifIndex -AddressFamily $family).ServerAddresses
 [pscustomobject]@{Auto=![bool]$static;Servers=@($servers);Guid=$interface;Family=$family}
}
function Current($a){
 if($simulation){return Copy-OPTValue $model.Values[(Get-OPTCycleKey $a)].State}
 $p=$a.Path
 $n=$a.Name
 switch($a.Kind){
 Reg {ReadReg $p $n}
 Service {ServiceState $n}
 Plan {Plan}
 AC {
 $raw=Native powercfg /qh $p $a.Type
 $part=($raw -split $n,2)[1]
 $hex=[regex]::Matches(($part -split '[a-fA-F0-9]{8}-[a-fA-F0-9]{4}-')[0],'0x[0-9a-fA-F]+')
 if($hex.Count -lt 2){throw '~u00cdndice AC indispon~u00edvel'}
 [Convert]::ToInt32($hex[$hex.Count-2].Value,16)
 }
 DNS {DnsState (Adapter $p) $n}
 NIC {
 $prop=Get-NetAdapterAdvancedProperty -Name ([WildcardPattern]::Escape((Adapter $p).Name)) -AllProperties | Where-Object RegistryKeyword -eq $n
 if(!$prop){throw 'Propriedade ausente'}
 $prop.RegistryValue -join ','
 }
 PM {(Get-NetAdapterPowerManagement -Name ([WildcardPattern]::Escape((Adapter $p).Name))).AllowComputerToTurnOffDevice.ToString()}
 Task {
 $found=@(Get-ScheduledTask -TaskPath $p -TaskName $n | Where-Object {$_.TaskPath -eq $p -and $_.TaskName -eq $n})
 if($found.Count -ne 1 -or !$found[0].State -or $found[0].State -eq 'Unknown'){throw "Estado de tarefa indispon~u00edvel: $p$n"}
 $found[0].State -ne 'Disabled'
 }
 USB {
 $u=Get-CimInstance -Namespace root\wmi -ClassName MSPower_DeviceEnable|Where-Object InstanceName -eq $n
 if(!$u){throw 'Hub ausente'}
 $u.Enable
 }
 Trim {
 $raw=Native fsutil behavior query DisableDeleteNotify
 if($raw -notmatch 'NTFS[^\r\n]*?=\s*([01])'){throw 'TRIM NTFS indispon~u00edvel'}
 [int]$matches[1]
 }
 QoS {[bool](Get-NetQosPolicy -ErrorAction Stop | Where-Object Name -eq $n)}
 PBO {[bool](Get-ScheduledTask -TaskPath '\'|Where-Object TaskName -eq $pbo)}
 }
}
function Equal($a,$old,$target=$null){
 if($simulation){
 if($null -eq $target){$target=Get-OPTDesired $a}
 return Test-OPTEqualValue $old $target
 }
 switch($a.Kind){
 Reg {return ($old.Type -eq $a.Type -and [string]$old.Value -ceq [string]$a.Desired)}
 Service {return ($old.StartupType -eq $a.Desired -and ($a.Desired -ne 'Disabled' -or !$old.Running))}
 DNS {return (!$old.Auto -and ($old.Servers -join ',') -eq $a.Desired)}
 default {return ([string]$old -eq [string]$a.Desired)}
 }
}
function Invoke-PboOffset([string]$p,[int]$offset){
 throw 'Grava~u00e7~u00e3o real bloqueada na etapa 01.'
 if(!(Test-Path -LiteralPath $p -PathType Leaf)){throw 'PBO2 tuner.exe ausente. Confira a extra~u00e7~u00e3o e o hist~u00f3rico do Defender. N~u00e3o desative prote~u00e7~u00f5es.'}
 if(($offset -ne 0 -and ($offset -lt -30 -or $offset -gt -5)) -or $socket -ne 'AM4' -or (Split-Path $p -Leaf) -ne 'PBO2 tuner.exe' -or [int]$cpu.NumberOfCores -lt 1){throw 'Confira CPU, execut~u00e1vel e offset'}
 if($p -notmatch '^[a-zA-Z]:\\' -or [IO.Path]::GetFullPath($p) -ne $p){throw 'Escolha uma pasta local permanente.'}
 $params=(([string]$offset+' ')*[int]$cpu.NumberOfCores).Trim()
 $proc=Start-Process -FilePath $p -WorkingDirectory (Split-Path $p) -ArgumentList $params -PassThru -ErrorAction Stop
 try{
 if(!$proc.WaitForExit(30000)){throw 'O PBO2 n~u00e3o encerrou em 30 segundos. Confira o processo antes de repetir. Agendamento preservado.'}
 if($proc.ExitCode -ne 0){throw "PBO2 retornou c~u00f3digo $($proc.ExitCode). Agendamento preservado."}
 }finally{$proc.Dispose()}
 Note 'OK' "PBO2 ~u2022 comando $offset enviado para $($cpu.NumberOfCores) n~u00facleos. Confirme o ajuste no hardware."
 return $params
}
function Remove-PboSchedule {
 throw 'Grava~u00e7~u00e3o real bloqueada na etapa 01.'
 $existing=Get-ScheduledTask -TaskPath '\' -ErrorAction Stop | Where-Object TaskName -eq $pbo
 if($existing){
 Unregister-ScheduledTask -TaskName $pbo -TaskPath '\' -Confirm:$false -ErrorAction Stop
 if(Get-ScheduledTask -TaskPath '\' | Where-Object TaskName -eq $pbo){throw 'Remo~u00e7~u00e3o da tarefa n~u00e3o confirmada.'}
 Note 'OK' 'Tarefa PBO2 removida.'
 }else{Note 'Pulado' 'N~u00e3o havia tarefa PBO2.'}
 $changed=$false
 foreach($entry in $db.Entries){if($entry.Kind -eq 'PBO' -and $entry.Live){$entry.Live=$false;$changed=$true}}
 if($changed){Persist}
}
function WriteAction($a,$v,$undo){
 if($simulation){
 $key=Get-OPTCycleKey $a
 $model.Attempts++
 if($model.Fault -eq 'Denied'){throw '[DENIED] Acesso negado simulado.'}
 if($model.Fault -eq 'NoEffect'){return}
 if($v.Type -eq 'Absent'){$model.Values.Remove($key)}
 else{$model.Values[$key]=[pscustomobject]@{Id=$a.Id;Kind=$a.Kind;State=(Copy-OPTValue $v)}}
 $model.Writes++
 $model.Receipts[$key]=$model.Ledger[$key].Record.Pending.Sequence
 return
 }
 throw 'Grava~u00e7~u00e3o real bloqueada na etapa 01.'
 $n=$a.Name
 $p=$a.Path
 switch($a.Kind){
 Reg {
 if($undo){
 throw 'Restaura~u00e7~u00e3o real de Registro bloqueada.'
 }else{
 $root=if($p.StartsWith('HKCU:')){[Microsoft.Win32.Registry]::CurrentUser}else{[Microsoft.Win32.Registry]::LocalMachine}
 $k=$root.CreateSubKey($p.Substring(6))
 try{
 if($a.Type -eq 'Binary'){$v=[byte[]]$v.Split(',')}
 if($a.Type -eq 'DWord'){$v=[int]$v}
 $k.SetValue($n,$v,[Microsoft.Win32.RegistryValueKind]$a.Type)
 }finally{$k.Dispose()}
 }
 }
 Service {
 if($undo){
 Set-Service -Name $n -StartupType $v.StartupType
 if($v.StartupType -eq 'Automatic' -and $v.Delayed){$null=Native sc config $n 'start=' 'delayed-auto'}
 if($v.Running -and $v.StartupType -ne 'Disabled'){Start-Service $n}
 }else{
 if($v -eq 'Disabled'){Stop-Service -Name $n}
 Set-Service -Name $n -StartupType $v
 }
 }
 Plan {$null=Native powercfg /setactive $v}
 AC {
 $null=Native powercfg /setacvalueindex $p $a.Type $n $v
 if((Plan) -eq $p){$null=Native powercfg /setactive $p}
 }
 DNS {
 $iface=Get-DnsClientServerAddress -InterfaceIndex (Adapter $p).ifIndex -AddressFamily $n
 if($undo -and $v.Auto){$iface|Set-DnsClientServerAddress -ResetServerAddresses}
 else{
 if($undo){$servers=[string[]]$v.Servers}else{$servers=$v.Split(',')}
 $iface|Set-DnsClientServerAddress -ServerAddresses $servers
 }
 }
 NIC {Set-NetAdapterAdvancedProperty -Name ([WildcardPattern]::Escape((Adapter $p).Name)) -RegistryKeyword $n -RegistryValue ([string]$v).Split(',') -NoRestart}
 PM {
 $pm=Get-NetAdapterPowerManagement -Name ([WildcardPattern]::Escape((Adapter $p).Name))
 $pm.AllowComputerToTurnOffDevice=$v
 $pm | Set-NetAdapterPowerManagement -NoRestart
 }
 Task {if($v){Enable-ScheduledTask -TaskPath $p -TaskName $n}else{Disable-ScheduledTask -TaskPath $p -TaskName $n}}
 USB {Get-CimInstance -Namespace root\wmi -ClassName MSPower_DeviceEnable | Where-Object InstanceName -eq $n | Set-CimInstance -Property @{Enable=[bool]$v}}
 Trim {$null=Native fsutil behavior set DisableDeleteNotify NTFS $v}
 QoS {
 if($undo){
 if($n -notlike 'OPTManager_QoS_*'){throw 'Pol~u00edtica sem identifica~u00e7~u00e3o do OPTManager.'}
 Get-NetQosPolicy -ErrorAction Stop | Where-Object Name -eq $n | Remove-NetQosPolicy -Confirm:$false -ErrorAction Stop
 }
 else{New-NetQosPolicy -Name $n -AppPathNameMatchCondition (Split-Path $p -Leaf) -NetworkProfile All -IPProtocolMatchCondition Both -DSCPAction 46}
 }
 PBO {
 if($undo){
 if($a.Old -and $a.OriginalXml){Register-ScheduledTask -TaskPath '\' -TaskName $pbo -Xml $a.OriginalXml -Force -ErrorAction Stop}
 elseif(Current $a){Unregister-ScheduledTask -TaskName $pbo -TaskPath '\' -Confirm:$false}
 }
 else{
 $params=Invoke-PboOffset $p ([int]$a.Extra)
 if(!(Test-Path -LiteralPath $p -PathType Leaf)){throw 'Execut~u00e1vel ausente ap~u00f3s a aplica~u00e7~u00e3o. Confira o Defender.'}
 $act=New-ScheduledTaskAction -Execute $p -Argument $params -WorkingDirectory (Split-Path $p)
 $login=New-ScheduledTaskTrigger -AtLogOn -User $sid
 $wake=New-CimInstance -Namespace root/Microsoft/Windows/TaskScheduler -ClassName MSFT_TaskEventTrigger -ClientOnly -Property @{Enabled=$true;Subscription='<QueryList><Query Id="0" Path="System"><Select Path="System">*[System[Provider[@Name=''Microsoft-Windows-Power-Troubleshooter''] and (EventID=1)]]</Select></Query></QueryList>'}
 $settings=New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries
 $principal=New-ScheduledTaskPrincipal -UserId $sid -LogonType Interactive -RunLevel Highest
 Register-ScheduledTask -TaskPath '\' -TaskName $pbo -Action $act -Trigger @($login,$wake) -Principal $principal -Settings $settings -Force -ErrorAction Stop
 $registered=Get-ScheduledTask -TaskPath '\' -TaskName $pbo -ErrorAction Stop
 if(@($registered).Count -ne 1 -or $registered.Actions.Execute -ne $p -or $registered.Actions.Arguments -ne $params){throw 'Confira a tarefa. O caminho ou o valor n~u00e3o foi confirmado.'}
 }
 }
 }
}
function GetGameInventory($record,$unavailable=$false,$fixture=$null){
 $seen=@{};$layerError=$false;$qosError=$false
 function Add-OPTGameRow($key,$label){
 if(!$seen.ContainsKey($key)){
 $seen[$key]=[pscustomobject]@{Label=$label;Target='';Layer=$false;Qos=$false;History=$false;Integrity=($null -ne $record);Trusted=$false;Authorized=$false;Status='';HistoryOnly=$false}
 }
 }
 if($record -and !$unavailable){
 foreach($entry in $record.GameEntries){
 $path=$entry.Id.Substring(5)
 $key=$entry.Kind+'|'+$path
 Add-OPTGameRow $key $path
 $seen[$key].History=$true
 $seen[$key].Trusted=[bool]$record.Trusted
 }
 }
 try{
 if($simulation){$paths=$fixture.Paths}
 else{$paths=@(if(Test-Path -LiteralPath $layers){(Get-Item -LiteralPath $layers).GetValueNames()})}
 foreach($path in $paths){
 if($path -notmatch '\.exe$'){continue}
 if(!$simulation -and (ReadReg $layers $path).Value -notmatch '(?:^|\s)DISABLEDXMAXIMIZEDWINDOWEDMODE(?:\s|$)'){continue}
 $key="Reg|$path"
 Add-OPTGameRow $key $path
 $seen[$key].Layer=$true
 }
 }catch{$layerError=$true;Note 'Pulado' "Leitura de Layers ~u2022 $_"}
 try{
 if($simulation){$policies=$fixture.Policies}
 else{$policies=@(Get-NetQosPolicy -ErrorAction Stop|Where-Object Name -like 'OPTManager_QoS_*')}
 foreach($policy in $policies){
 $exe=$policy.Name.Substring('OPTManager_QoS_'.Length)
 # A rule by basename cannot prove a path or ownership.
 $key='Policy|'+$policy.Name
 if($policy.AppPathNameMatchCondition -match '^[a-z]:\\.+\.exe$' -and ($policy.AppPathNameMatchCondition -split '\\')[-1] -eq $exe){$key='QoS|'+$policy.AppPathNameMatchCondition}
 Add-OPTGameRow $key $exe
 $seen[$key].Qos=$true
 }
 }catch{$qosError=$true;Note 'Pulado' "Consulta de QoS indispon~u00edvel ~u2022 $_"}
 foreach($key in ($seen.Keys|Sort-Object)){
 $row=$seen[$key]
 $unknown=($key -like 'Reg|*' -and $layerError) -or ($key -like 'QoS|*' -and $qosError)
 $row.HistoryOnly=$row.History -and !$unknown -and !($row.Layer -or $row.Qos)
 $flag=if($row.Layer){'Tela inteira'}elseif($row.Qos){'QoS detectado'}elseif($unknown){'Consulta atual indispon~u00edvel'}elseif($key -like 'QoS|*'){'Somente no hist~u00f3rico por caminho (QoS)'}else{'Somente no hist~u00f3rico (tela inteira)'}
 $row.Label+=' ~u2022 '+$flag
 $row.Status=if($unavailable){'Hist~u00f3rico indispon~u00edvel ou inv~u00e1lido'}elseif(!$row.History){'Sem backup local identificado ~u2022 configura~u00e7~u00e3o externa ou sem autoria confirmada'}elseif($row.Trusted){'Hist~u00f3rico ~u00edntegro e origem comprovada'}else{'Hist~u00f3rico localizado, origem n~u00e3o comprovada'}
 $row.Status+=' ~u2022 somente leitura'
 $row
 }
}

function TestDedicatedGpu($device){
 if($device.PNPDeviceID -notlike 'PCI\*' -or $device.Name -match 'Basic Display|B~u00e1sico da Microsoft|Integrated|Integrada|UHD Graphics|Iris|Radeon\(TM\) Graphics'){return $false}
 return ($device.Name -match 'GeForce|Quadro|NVIDIA.*RTX|Radeon.*RX\s*[0-9]{4}|Arc.*\b[AB]\d{3}')
}
function GetTaskTargets {
 foreach($task in (Get-ScheduledTask -ErrorAction Stop)){
 $n=$task.TaskName
 if($n -match '^(PBO2 Tuner Undervolt|AMDRyzen|StartCN|WindhawkR|NahimicSvc)'){continue}
 $id=$null
 if($n -match '^(OneDrive.*|AMDInstallUEP|AMD Install Manager.*|ModifyLinkUpdate|PlatformExperiencesHelper.*|StartDVR|WindhawkU.*|MicrosoftEdgeUpdate.*)$'){$id='7.1'}
 if($n -in 'Microsoft Compatibility Appraiser','PcaPatchDbTask','StartupAppTask','Consolidator','UsbCeip' -and $task.TaskPath -like '\Microsoft\Windows\*'){$id='7.2'}
 if($id -and $task.State -and $task.State -ne 'Unknown'){
 [pscustomobject]@{Id=$id;Path=$task.TaskPath;Name=$n;Enabled=($task.State -ne 'Disabled');State=[string]$task.State}
 }
 }
}
function Build {
 foreach($gpu in $gpus){
 $base="HKLM:\SYSTEM\CurrentControlSet\Enum\$($gpu.PNPDeviceID)\Device Parameters\Interrupt Management"
 Reg '1.11' "$base\MessageSignaledInterruptProperties" MSISupported 1
 Reg '1.11' "$base\Affinity Policy" DevicePriority 3
 }
 Reg '2.1' "$ctl\GraphicsDrivers" HwSchMode 2
 $dx='HKCU:\Software\Microsoft\DirectX\UserGpuPreferences'
 $flags=[string](ReadReg $dx DirectXUserGlobalSettings).Value
 if($flags -match 'SwapEffectUpgradeEnable=\d+'){$flags=$flags -replace 'SwapEffectUpgradeEnable=\d+','SwapEffectUpgradeEnable=1'}
 else{$flags=($flags.TrimEnd(';')+';SwapEffectUpgradeEnable=1;').TrimStart(';')}
 Reg '2.1' $dx DirectXUserGlobalSettings $flags String
 Reg '2.4' 'HKCU:\System\GameConfigStore' 'GameDVR_Enabled' 0
 Reg '2.4' 'HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR' 'AppCaptureEnabled' 0
 Reg '2.4' 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR' 'AllowGameDVR' 0
 Reg '2.4' 'HKCU:\Software\Microsoft\GameBar' 'UseNexusForGameBarEnabled' 0
 Reg '2.4' 'HKCU:\Software\Microsoft\GameBar' 'AutoGameModeEnabled' 1
 Reg '2.5' 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects' 'VisualFXSetting' 1
 Reg '2.5' 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' 'EnableTransparency' 1
 Reg '2.6' 'HKLM:\SOFTWARE\Policies\Microsoft\Dsh' 'AllowNewsAndInterests' 0
 Reg '2.6' 'HKCU:\Software\Policies\Microsoft\Windows\WindowsCopilot' 'TurnOffWindowsCopilot' 1
 Reg '2.6' 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'ShowCopilotButton' 0
 Reg '2.6' 'HKCU:\Software\Microsoft\Windows\CurrentVersion\PushNotifications' 'ToastEnabled' 0
 Reg '2.7' 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power' 'HiberbootEnabled' 0
 Reg '4.1' 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy' 'LetAppsRunInBackground' 2
 Reg '4.1' 'HKCU:\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications' 'GlobalUserDisabled' 1
 Reg '8.1' 'HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity' 'Enabled' 0
 Reg '8.5' 'HKLM:\SOFTWARE\Policies\Google\Chrome' 'BackgroundModeEnabled' 0
 Reg '8.5' 'HKLM:\SOFTWARE\Policies\Microsoft\Edge' 'BackgroundModeEnabled' 0
 Reg '2.5' 'HKCU:\Control Panel\Desktop' UserPreferencesMask '158,62,7,128,18,0,0,0' Binary
 Reg '2.5' 'HKCU:\Control Panel\Desktop' FontSmoothing '2' String
 foreach($num in 338389,310093,338393){Reg '2.6' "$cv\ContentDeliveryManager" "SubscribedContent-$($num)Enabled" 0}
 Op '2.7' Plan '' 'Plano' $balanced
 Reg '2.8' "$pol\DataCollection" AllowTelemetry ([int]($os.Caption -match 'Home' -or $os.OperatingSystemSKU -in 98,99,100,101))
 Reg '2.8' "$cv\Privacy" TailoredExperiencesWithDiagnosticDataEnabled 0
 Reg '2.8' 'HKCU:\Software\Microsoft\Siuf\Rules' NumberOfSIUFInPeriod 0
 Reg '2.8' "$cv\AdvertisingInfo" Enabled 0
 $scheme=if($job.Mode -eq 'Apply' -and $job.Items -contains '2.7'){$balanced}else{$active}
 if($scheme){
 Op '2.9' AC $scheme '6738e2c4-e8a5-4a42-b16a-e040e769756e' 0 '0012ee47-9041-4b5d-9b77-535fba8b1442'
 Op '2.9' AC $scheme '48e6b7a6-50f5-4782-a5d4-53bb8f07e226' 0 '2a737441-1930-4402-8d77-b2bebba308a3'
 Op '2.9' AC $scheme 'ee12f906-d277-404b-b6da-e5fa1a576df5' 0 '501a4d13-42af-4429-9fd1-a8218c268e20'
 }
 Reg '3.1' "$pol\System" PublishUserActivities 0
 Reg '3.1' "$pol\CloudContent" DisableWindowsConsumerFeatures 1
 Reg '3.1' "$ctl\Session Manager" DisableWpbtExecution 1
 Reg '3.1' 'HKCU:\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\Bags\AllFolders\Shell' FolderType NotSpecified String
 if([int]$os.BuildNumber -ge 22621){Reg '3.1' "$cv\Explorer\Advanced\TaskbarDeveloperSettings" TaskbarEndTask 1}
 Op '3.1' Service '' lfsvc Disabled
 foreach($svc in $ManualServices){if($services.ContainsKey($svc)){Op '3.1' Service '' $svc Manual}}
 Reg '4.2' "$pol\WindowsUpdate\AU" NoAutoUpdate 0
 Reg '4.2' "$pol\WindowsUpdate\AU" AUOptions 2
 Reg '4.2' "$pol\WindowsUpdate\AU" NoAutoRebootWithLoggedOnUsers 1
 foreach($net in $nets){
 $g=ConvertTo-OPTGuid $net.InterfaceGuid 'Cat~u00e1logo.InterfaceGuid' -Native
 Op '5.1' DNS $g IPv4 '1.1.1.1,1.0.0.1'
 Op '5.1' DNS $g IPv6 '2606:4700:4700::1111,2606:4700:4700::1001'
 if($net.PhysicalMediaType -like '*802.3*' -or $net.ifType -eq 6){
 try{
 $available=Get-NetAdapterAdvancedProperty -Name ([WildcardPattern]::Escape($net.Name)) -AllProperties
 foreach($key in $Props.Keys){
 if($available.RegistryKeyword -contains $key){Op '5.2' NIC $g $key $Props[$key]}
 elseif($job.Items -contains '5.2'){Note 'Pulado' "$($net.Name) ~u2022 $key indispon~u00edvel"}
 }
 Op '5.2' PM $g 'Energia' Disabled
 }catch{Note 'Pulado' "5.2 ~u2022 $_"}
 }
 }
 Reg '6.1' $ms NetworkThrottlingIndex (-1)
 Reg '6.2' $ms SystemResponsiveness 10
 foreach($task in $targets){Op $task.Id Task $task.Path $task.Name $false}
 Reg '8.2' "$cv\StorageSense\Parameters\StoragePolicy" '01' 0
 Reg '8.2' "$pol\DeliveryOptimization" DODownloadMode 0
 Op '8.2S' Service '' WSearch Disabled
 foreach($n in 'MouseSensitivity','MouseSpeed','MouseThreshold1','MouseThreshold2'){Reg '8.4' 'HKCU:\Control Panel\Mouse' $n $(if($n -eq 'MouseSensitivity'){'10'}else{'0'}) String}
 Reg '8.4' 'HKCU:\Control Panel\Keyboard' KeyboardDelay '0' String
 Reg '8.4' 'HKCU:\Control Panel\Keyboard' KeyboardSpeed '31' String
 $acc=@{StickyKeys='506';ToggleKeys='58';'Keyboard Response'='122'}
 foreach($n in $acc.Keys){Reg '8.4' "HKCU:\Control Panel\Accessibility\$n" Flags $acc[$n] String}
 $hubs=@(Get-CimInstance Win32_USBHub -ErrorAction SilentlyContinue|ForEach-Object DeviceID)
 foreach($u in (Get-CimInstance -Namespace root\wmi -ClassName MSPower_DeviceEnable -ErrorAction SilentlyContinue)){
 if($u.InstanceName -like 'USB\*' -and ($u.InstanceName -replace '_\d+$','') -in $hubs){Op '8.4' USB '' $u.InstanceName $false}
 }
 Op '8.6' Service '' DiagTrack Disabled
 if($diskType -eq 'SSD'){
 Op '8.7' Trim '' NTFS 0
 Op '8.7' Task '\Microsoft\Windows\Defrag\' ScheduledDefrag $true
 }
}
function Startup {
 foreach($root in 'HKCU:','HKLM:','HKLM:\SOFTWARE\WOW6432Node'){
 $source="$root\Software\Microsoft\Windows\CurrentVersion\Run"
 $dest="$root\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run"
 if($root -like '*WOW*'){$source="$root\Microsoft\Windows\CurrentVersion\Run";$dest='HKLM:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run32'}
 if(Test-Path $source){
 foreach($n in (Get-Item $source).GetValueNames()){
 if($n){[pscustomobject]@{Path=$dest;Name=$n;Label="$n ~u2022 $root";Off=((ReadReg $dest $n).Value -match '^(3|7),')}}
 }
 }
 }
 foreach($f in 'Startup','CommonStartup'){
 $root=if($f -eq 'Startup'){'HKCU:'}else{'HKLM:'}
 $dest="$root\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\StartupFolder"
 foreach($item in (Get-ChildItem -LiteralPath ([Environment]::GetFolderPath($f)) -File -ErrorAction SilentlyContinue)){
 [pscustomobject]@{Path=$dest;Name=$item.Name;Label="$($item.Name) ~u2022 $f";Off=((ReadReg $dest $item.Name).Value -match '^(3|7),')}
 }
 }
}
function CleanTemp($folder){
 throw 'Grava~u00e7~u00e3o real bloqueada na etapa 01.'
 $removed=0
 $skip=0
 $stack=[Collections.Generic.Stack[string]]::new()
 $stack.Push($folder)
 while($stack.Count){
 foreach($item in (Get-ChildItem -LiteralPath $stack.Pop() -Force -ErrorAction SilentlyContinue)){
 if($item.Attributes -band [IO.FileAttributes]::ReparsePoint -or $item.Name -match 'D3DSCache|ShaderCache|DXCache'){continue}
 if($item.PSIsContainer){$stack.Push($item.FullName)}
 elseif($item.LastWriteTime -lt (Get-Date).AddDays(-1) -and $item.FullName -ne $job.SourceFile){
 try{Remove-Item -LiteralPath $item.FullName -Force;$removed++}catch{$skip++}
 }
 }
 }
 Note 'OK' "$folder ~u2022 $removed tempor~u00e1rios com mais de 24h exclu~u00eddos"
 if($skip){Note 'Pulado' "$folder ~u2022 $skip protegidos ou em uso"}
}
# A10. Private memory format with a closed set of types. No object activation.
function Write-OPTNode($writer,$node,$depth=0){
 if($depth -gt 36){throw '[FORMAT] Estrutura profunda demais.'}
 if($null -eq $node){$writer.Write('Null');return}
 $tag=$node.GetType().Name
 if($node -is [hashtable]){$tag='Map'}
 $writer.Write($tag)
 switch -Exact ($tag){
 'String' {$writer.Write([string]$node)}
 'Int32' {$writer.Write([int]$node)}
 'Int64' {$writer.Write([long]$node)}
 'UInt32' {$writer.Write([uint32]$node)}
 'Boolean' {$writer.Write([bool]$node)}
 'Byte[]' {$writer.Write([int]$node.Length);$writer.Write([byte[]]$node)}
 'Map' {
 $writer.Write([int]$node.Count)
 foreach($k in $node.psbase.Keys){$writer.Write([string]$k);Write-OPTNode $writer $node[$k] ($depth+1)}
 }
 'PSCustomObject' {
 $fields=@($node.PSObject.Properties)
 $writer.Write([int]$fields.Count)
 foreach($field in $fields){$writer.Write($field.Name);Write-OPTNode $writer $field.Value ($depth+1)}
 }
 default {
 if($tag -notin 'Object[]','String[]','Int32[]','Boolean[]'){throw "[FORMAT] Tipo inesperado: $tag"}
 $writer.Write([int]$node.Length)
 foreach($x in $node){Write-OPTNode $writer $x ($depth+1)}
 }
 }
}
function Read-OPTNode($reader,$depth=0){
 if($depth -gt 36){throw '[FORMAT] Profundidade inv~u00e1lida.'}
 $tag=$reader.ReadString()
 switch -Exact -CaseSensitive ($tag){
 'Null' {return $null}
 'String' {return $reader.ReadString()}
 'Int32' {return $reader.ReadInt32()}
 'Int64' {return $reader.ReadInt64()}
 'UInt32' {return $reader.ReadUInt32()}
 'Boolean' {$n=$reader.ReadByte();if($n -gt 1){throw '[FORMAT] Booleano inv~u00e1lido.'};return [bool]$n}
 }
 $n=$reader.ReadInt32()
 if($n -lt 0 -or $n -gt 65536 -or $n -gt ($reader.BaseStream.Length-$reader.BaseStream.Position)){throw '[FORMAT] Tamanho inv~u00e1lido.'}
 if($tag -ceq 'Byte[]'){return ,($reader.ReadBytes($n))}
 if($tag -cin 'Map','PSCustomObject'){
 $map=[ordered]@{}
 for($i=0;$i -lt $n;$i++){
 $key=$reader.ReadString()
 if(!$key -or $map.Contains($key)){throw '[FORMAT] Campo ou chave duplicada.'}
 $map.Add($key,(Read-OPTNode $reader ($depth+1)))
 }
 if($tag -ceq 'Map'){return [hashtable]$map}
 return [pscustomobject]$map
 }
 $types=@{'Object[]'=[object];'String[]'=[string];'Int32[]'=[int];'Boolean[]'=[bool]}
 if($tag -cnotin $types.Keys){throw '[FORMAT] Tipo n~u00e3o permitido.'}
 $list=[array]::CreateInstance($types[$tag],$n)
 for($i=0;$i -lt $n;$i++){
 $v=Read-OPTNode $reader ($depth+1)
 if($tag -ne 'Object[]' -and ($null -eq $v -or $v.GetType() -ne $types[$tag])){throw '[FORMAT] Tipo de elemento inv~u00e1lido.'}
 $list.SetValue($v,$i)
 }
 return ,$list
}
function ConvertTo-OPTImage($data){
 $stream=[IO.MemoryStream]::new()
 $writer=[IO.BinaryWriter]::new($stream,[Text.UTF8Encoding]::new($false,$true))
 try{Write-OPTNode $writer $data;$writer.Flush();return ,($stream.ToArray())}
 finally{$writer.Dispose();$stream.Dispose()}
}
function ConvertFrom-OPTImage([byte[]]$bytes){
 if(!$bytes.Length -or $bytes.Length -gt 32MB){throw '[FORMAT] Imagem inv~u00e1lida.'}
 $stream=[IO.MemoryStream]::new($bytes,$false)
 $reader=[IO.BinaryReader]::new($stream,[Text.UTF8Encoding]::new($false,$true))
 try{
 $result=Read-OPTNode $reader
 if($stream.Position -ne $stream.Length){throw '[FORMAT] Dados excedentes.'}
 return ,$result
 }finally{$reader.Dispose();$stream.Dispose()}
}
function Export-OPTSession {
 if(!$simulation){throw '[BLOCKED] Apenas simula~u00e7~u00e3o.'}
 Assert-OPTSession
 $journal=@{Version=10}
 foreach($k in 'Origin','User','View','Ledger','Originals','Sequence','Batches','Active','Audit'){$journal[$k]=$model[$k]}
 $external=@{Origin=$model.Origin;Values=$model.Values;Restore=(Get-OPTPointSource);Writes=$model.Writes;Attempts=$model.Attempts;Offline=$model.Offline;Point=$model.Point;Receipts=$model.Receipts}
 $j=ConvertTo-OPTImage $journal
 $e=ConvertTo-OPTImage $external
 [pscustomobject]@{Journal=$j;Provider=$e;Digest=(Get-OPTByteHash $j);ProviderDigest=(Get-OPTByteHash $e);Origin=$model.Origin;User=$model.User;View=$model.View}
}
function Import-OPTSession($image){
 if(!$simulation){throw '[BLOCKED] Apenas simula~u00e7~u00e3o.'}
 if((Get-OPTByteHash $image.Journal) -cne $image.Digest -or (Get-OPTByteHash $image.Provider) -cne $image.ProviderDigest){throw '[INTEGRITY] Imagem divergente.'}
 $j=ConvertFrom-OPTImage $image.Journal
 $e=ConvertFrom-OPTImage $image.Provider
 if($j -isnot [hashtable] -or $e -isnot [hashtable] -or $j.Version -isnot [int] -or $j.Version -ne 10 -or $j.Origin -cne $image.Origin -or $e.Origin -cne $image.Origin -or $j.User -cne $image.User -or $j.View -cne $image.View){throw '[IDENTITY] Sess~u00e3o incompat~u00edvel.'}
 $model=[hashtable]::Synchronized(@{})
 foreach($k in 'Origin','User','View','Ledger','Originals','Sequence','Batches','Active','Audit'){$model[$k]=$j[$k]}
 foreach($k in 'Values','Writes','Attempts','Offline','Point','Receipts','Restore'){$model[$k]=$e[$k]}
 Assert-OPTSession
 return $model
}
function Assert-OPTState($v){
 if($v -isnot [Management.Automation.PSCustomObject] -or !$v.PSObject.Properties['Extra'] -or !$v.PSObject.Properties['Value']){throw '[STATE] Estrutura inv~u00e1lida.'}
 $ok=switch -CaseSensitive ($v.Type){
 Absent {$null -eq $v.Value}
 DWord {$v.Value -is [int]}
 Binary {$v.Value -is [byte[]]}
 String {$v.Value -is [string]}
 default {$v.Type -cin 'Plan','AC','Service','DNS','NIC','PM','Task','USB','Trim','PboOffset','PBO','QoS' -and $null -ne $v.Value}
 }
 if(!$ok){throw '[STATE] Tipo de valor incompat~u00edvel.'}
}
function Assert-OPTSession {
 if(!$simulation -or $model.Origin -cnotmatch '^A10-SIM-[a-f0-9]{32}$' -or $model.User -cne 'S-1-5-21-11-22-33-1001' -or $model.View -cne '64'){throw '[IDENTITY] Identidade sint~u00e9tica inv~u00e1lida.'}
 foreach($k in 'Ledger','Originals','Batches','Values','Receipts','Offline'){if($model[$k] -isnot [hashtable]){throw '[INTEGRITY] Armazenamento ausente.'}}
 foreach($k in 'Writes','Attempts','Sequence'){if($model[$k] -isnot [int] -or $model[$k] -lt 0){throw '[INTEGRITY] Contador inv~u00e1lido.'}}
 if($model.Writes -gt $model.Attempts -or $model.Sequence -lt $model.Writes -or $model.Originals.Count -ne $model.Ledger.Count -or $model.Audit -isnot [array] -or ($model.Active -and !$model.Batches.ContainsKey($model.Active))){throw '[INTEGRITY] Di~u00e1rio incompleto.'}
 foreach($k in $model.Values.Keys){
 $value=$model.Values[$k]
 if(!$k.StartsWith((Get-OPTCycleKey $null).Split('|')[0]+'|') -or !$value.Id -or !$value.Kind){throw '[IDENTITY] Provedor incompat~u00edvel.'}
 Assert-OPTState $value.State
 }
 foreach($key in $model.Receipts.Keys){
 $stamp=$model.Receipts[$key]
 if($stamp -isnot [int] -or $stamp -le 0 -or $stamp -gt $model.Sequence -or !$model.Ledger.ContainsKey($key)){throw '[INTEGRITY] Recibo sem inten~u00e7~u00e3o v~u00e1lida.'}
 }
 $pendingCount=0
 foreach($key in $model.Ledger.Keys){
 $a=$model.Ledger[$key].Record.Action
 if(!$a -or (Get-OPTCycleKey $a) -cne $key){throw '[INTEGRITY] Chave divergente.'}
 $r=Read-OPTCycle $a
 Assert-OPTState $r.Original
 if($r.Last){Assert-OPTState $r.Last}
 if($r.Sequence -isnot [int] -or $r.Sequence -lt 0 -or $r.Verified -isnot [bool] -or ($r.Last -and !$r.Sequence)){throw '[INTEGRITY] Confirma~u00e7~u00e3o inv~u00e1lida.'}
 if($r.Stack -isnot [array] -or $r.Sequence -gt $model.Sequence -or ($r.Stack.Count -and !$r.Last)){throw '[INTEGRITY] Ciclo inconsistente.'}
 $lastSeq=0
 foreach($frame in $r.Stack){
 Assert-OPTState $frame.Before
 $owner=$model.Batches[$frame.Batch]
 if(!$owner -or $owner.Mode -ne 'Apply' -or $frame.Sequence -le $lastSeq -or $frame.Sequence -gt $r.Sequence -or $owner.Keys -cnotcontains $key){throw '[INTEGRITY] Autoria divergente.'}
 $ownerIndex=[array]::IndexOf($owner.Keys,$key)
 if($ownerIndex -lt 0 -or $owner.Rows[$ownerIndex].Status -ne 'Applied'){throw '[INTEGRITY] Autoria sem confirma~u00e7~u00e3o.'}
 $lastSeq=$frame.Sequence
 }
 if($r.Pending){
 $pendingCount++
 Assert-OPTState $r.Pending.From
 Assert-OPTState $r.Pending.To
 if(!$model.Active -or $r.Pending.Batch -cne $model.Active -or $r.Pending.Sequence -le $r.Sequence -or $r.Pending.Sequence -gt $model.Sequence){throw '[INTEGRITY] Inten~u00e7~u00e3o inconsistente.'}
 }
 }
 $openCount=0
 foreach($id in $model.Batches.Keys){
 $b=$model.Batches[$id]
 if($id -cne $b.Id -or $id -cnotmatch '^[a-f0-9]{32}$' -or $b.Mode -notin 'Apply','Original','Undo' -or !$b.Rows.Count -or $b.Rows.Count -ne $b.Keys.Count -or (Get-OPTBatchHash $b) -cne $b.Hash){throw '[INTEGRITY] Plano de lote divergente.'}
 if(($id -ceq $model.Active) -ne ($b.Result -eq 'Pending') -or $b.Result -notin 'Pending','Partial','Cancelled','Complete'){throw '[INTEGRITY] Resultado do lote inv~u00e1lido.'}
 $seen=@{}
 for($i=0;$i -lt $b.Rows.Count;$i++){
 $row=$b.Rows[$i];$p=$row.Plan
 if($seen.ContainsKey($p.Key) -or $p.Key -cne $b.Keys[$i] -or (Get-OPTCycleKey $p.Action) -cne $p.Key -or $p.Mode -ne $b.Mode){throw '[INTEGRITY] Ordem ou alvo incompat~u00edvel.'}
 if($p.Mode -eq 'Apply' -and !(Equal $p.Action (Get-OPTDesired $p.Action) $p.Destination)){throw '[INTEGRITY] Plano de aplica~u00e7~u00e3o inconsistente.'}
 if($row.Status -in 'Applied','Reverted' -and !$model.Ledger.ContainsKey($p.Key)){throw '[INTEGRITY] Resultado sem registro.'}
 $seen[$p.Key]=$true
 Assert-OPTState $p.Actual
 Assert-OPTState $p.Destination
 $pending=$model.Ledger[$p.Key].Record.Pending
 if($pending -and $pending.Batch -eq $id){
 $openCount++
 if($pending.Mode -ne $b.Mode -or !(Equal $p.Action $pending.To $p.Destination) -or $row.Status -notin 'Intent','Interrupted','Failed','Pending','Conflict'){throw '[INTEGRITY] Destino inconsistente.'}
 }
 if($row.Status -notin 'Applied','Same','Reverted','Cancelled','Kept'){
 if($id -cne $model.Active -or $row.Status -notin 'Intent','Interrupted','Failed','Pending','Conflict','New'){throw '[INTEGRITY] Estado do lote inv~u00e1lido.'}
 }
 }
 }
 if($openCount -ne $pendingCount -or $pendingCount -gt 1){throw '[INTEGRITY] Inten~u00e7~u00e3o sem plano.'}
}
function Initialize-OPTCycles {
 if(!$simulation -or !$model){throw '[BLOCKED] Somente simula~u00e7~u00e3o.'}
 if($model.ContainsKey('Origin') -and (!$model.ContainsKey('Ledger') -or !$model.ContainsKey('Originals'))){throw '[INTEGRITY] Armazenamento incompleto.'}
 if(!$model.ContainsKey('Ledger')){
 $model.Originals=@{}
 $model.Batches=@{};$model.Active='';$model.Offline=@{};$model.Audit=@();$model.Receipts=@{}
 $model.Point=[bool]$model.Point
 $model.Ledger=@{};$model.Sequence=0;$model.Writes=0;$model.Attempts=0
 $model.Origin='A10-SIM-'+[guid]::NewGuid().ToString('N')
 $model.User='S-1-5-21-11-22-33-1001';$model.View='64'
 }
}
function Get-OPTCycleKey($a){
 $view=if($a.Path -match '\\WOW6432Node\\' -or $a.Path -match '\\StartupApproved\\Run32$'){'32'}else{$model.View}
 $parts=foreach($part in $model.Origin,$model.User,$view,$a.Kind,$a.Path,$a.Name){
 $text=([string]$part).ToUpperInvariant()
 "$($text.Length):$text"
 }
 $parts -join '|'
}
function Copy-OPTValue($value){
 if($null -eq $value -or $value.Type -eq 'Absent'){return [pscustomobject]@{Type='Absent';Value=$null;Extra=''}}
 $data=$value.Value
 if($data -is [array] -or $data -is [Management.Automation.PSCustomObject]){$data=ConvertFrom-OPTImage (ConvertTo-OPTImage $data)}
 [pscustomobject]@{Type=$value.Type;Value=$data;Extra=$value.Extra}
}
function Get-OPTDesired($a){
 $type=$a.Type;$data=$a.Desired
 if($a.Kind -eq 'Reg'){
 switch($type){
 DWord {$data=[int]$data}
 String {$data=[string]$data}
 Binary {if($data -is [string]){$data=[byte[]]$data.Split(',')}else{$data=[byte[]]$data.Clone()}}
 default {throw '[TYPE] Tipo de Registro inesperado.'}
 }
 }else{$type=$a.Kind}
 [pscustomobject]@{Type=$type;Value=$data;Extra=$a.Extra}
}
function Get-OPTCycleHash($data){
 $json=ConvertTo-Json -InputObject $data -Depth 32 -Compress -WarningAction Stop
 Get-OPTByteHash ([Text.Encoding]::UTF8.GetBytes($json))
}
function Read-OPTCycle($a){
 $key=Get-OPTCycleKey $a
 if(!$model.Ledger.ContainsKey($key)){
 if($model.Originals.ContainsKey($key)){throw '[INTEGRITY] Di~u00e1rio ausente.'}
 return
 }
 $item=$model.Ledger[$key]
 if(!$item -or $item.Record.Key -cne $key -or !$item.Record.Verified -or (Get-OPTCycleHash $item.Record) -cne $item.Hash){throw '[INTEGRITY] Hist~u00f3rico indispon~u00edvel ou divergente.'}
 $anchor=$model.Originals[$key]
 if(!$anchor -or !(Test-OPTEqualValue $item.Record.Original $anchor.State) -or (Get-OPTCycleHash @($key,$anchor.State)) -cne $anchor.Hash){throw '[INTEGRITY] Original ausente ou divergente.'}
 if($a.Kind -eq 'Reg' -and (RegBackup $a $item.Record.Original '') -cne $item.Record.RegHash){throw '[REG_HASH] Original divergente.'}
 $item.Record
}
function Save-OPTCycle($record,$phase){
 if(!$simulation -or $model.Fault -eq 'Journal' -or ($model.Fault -eq $phase -and (!$model.FaultKey -or $record.Key -ceq $model.FaultKey))){throw "[JOURNAL] Di~u00e1rio indispon~u00edvel ($phase)."}
 $key=$record.Key
 $slot=[pscustomobject]@{Record=$record;Hash=(Get-OPTCycleHash $record)}
 if(!$model.Originals.ContainsKey($key)){
 if($phase -ne 'Intent' -or $model.Ledger.ContainsKey($key)){throw '[INTEGRITY] Original indispon~u00edvel.'}
 $state=Copy-OPTValue $record.Original
 $model.Originals.Add($key,[pscustomobject]@{State=$state;Hash=(Get-OPTCycleHash @($key,$state))})
 }
 $model.Ledger[$key]=$slot
}
function Complete-OPTCycle($record){
 $intent=$record.Pending
 $a=$record.Action
 $actual=Current $a
 if(!(Equal $a $actual $intent.To)){throw '[UNCONFIRMED] Destino sem confirma~u00e7~u00e3o. Pend~u00eancia preservada.'}
 $next=$record.PSObject.Copy()
 if($intent.Mode -eq 'Apply' -and $model.Receipts[$record.Key] -ne $intent.Sequence){
 $next.Pending=$null
 Persist $next 'Close' $false
 return
 }
 $next.Last=Copy-OPTValue $actual
 $next.Pending=$null
 $next.Sequence=$intent.Sequence
 if($intent.Mode -eq 'Apply'){
 $next.Stack=@($record.Stack)+@([pscustomobject]@{Before=$intent.From;Batch=$intent.Batch;Sequence=$intent.Sequence})
 }elseif($intent.Mode -eq 'Undo' -and $record.Stack.Count -gt 1){
 $next.Stack=@($record.Stack[0..($record.Stack.Count-2)])
 }else{$next.Stack=@()}
 Persist $next 'Close' $false
}

function Format-OPTValue($v){
 if($v.Type -eq 'Absent'){return 'Ausente'}
 $text=ConvertTo-Json -InputObject $v.Value -Depth 16 -Compress
 if($v.Extra -ne '' -and $null -ne $v.Extra){$text+=" ($($v.Extra))"}
 "$($v.Type) $text"
}
function New-OPTCyclePlan($a,$mode){
 $rec=Read-OPTCycle $a
 $actual=Current $a
 if($mode -eq 'Apply'){$dest=Get-OPTDesired $a}
 elseif(!$rec -or !$rec.Last){throw '[UNTRUSTED] Sem hist~u00f3rico confirmado.'}
 elseif($mode -eq 'Original'){$dest=$rec.Original}
 elseif($mode -eq 'Undo' -and $rec.Stack.Count){$dest=$rec.Stack[-1].Before}
 else{throw '[UNTRUSTED] Ciclo indispon~u00edvel.'}
 if($rec.Pending){
 if($rec.Pending.Mode -ne $mode -or !(Equal $a $dest $rec.Pending.To)){throw '[PENDING] Repita a opera~u00e7~u00e3o pendente antes de iniciar outra.'}
 }
 $same=Equal $a $actual $dest
 $expected=if($rec.Pending){$rec.Pending.From}elseif($rec.Last){$rec.Last}elseif($rec){$rec.Original}
 $conflict=!$same -and $rec -and !(Equal $a $actual $expected)
 $key=Get-OPTCycleKey $a
 $token=Get-OPTCycleHash @($key,$mode,$actual,$dest,$model.Ledger[$key].Hash)
 [pscustomobject]@{Action=$a;Mode=$mode;Actual=$actual;Destination=$dest;Conflict=$conflict;Same=$same;Token=$token;Key=$key}
}
function Execute($plan,$batch,$approved=$false,$batchRow=$null){
 if(!$simulation -or !$plan.Token){throw '[BLOCKED] Execu~u00e7~u00e3o real bloqueada.'}
 $a=$plan.Action
 $check=New-OPTCyclePlan $a $plan.Mode
 if($check.Token -cne $plan.Token -or ($check.Conflict -and !$approved)){throw '[CONFLICT] Estado alterado. Nova confirma~u00e7~u00e3o necess~u00e1ria.'}
 if(!$batchRow -or $batch -cne $model.Active -or $batchRow.Plan.Key -cne $check.Key){throw '[BATCH] Alvo sem plano registrado.'}
 if($model.Offline[$check.Key]){throw '[OFFLINE] Recurso indispon~u00edvel.'}
 $rec=Read-OPTCycle $a
 if($check.Same -and $plan.Mode -eq 'Apply' -and !$rec.Pending){return 'Same'}
 if(!$rec){
 $original=Copy-OPTValue $check.Actual
 $rec=[pscustomobject]@{Key=$check.Key;Action=$a.PSObject.Copy();Verified=$true;Original=$original;RegHash='';Stack=@();Last=$null;Sequence=0;Pending=$null}
 if($a.Kind -eq 'Reg'){$rec.RegHash=RegBackup $a $original ''}
 }
 $draft=$rec.PSObject.Copy()
 $model.Sequence++
 $draft.Pending=[pscustomobject]@{Mode=$plan.Mode;From=$check.Actual;To=(Copy-OPTValue $check.Destination);Batch=$batch;Sequence=$model.Sequence}
 $draft.Action=$a.PSObject.Copy()
 Persist $draft 'Intent' $false
 $batchRow.Status='Intent'
 if($model.Fault -eq 'Before' -and (!$model.FaultKey -or $model.FaultKey -ceq $check.Key)){throw '[BEFORE] Interrompido antes de escrever.'}
 $saved=Read-OPTCycle $a
 $fresh=Current $a
 if(!(Equal $a $fresh $saved.Pending.To)){
 if(!(Equal $a $fresh $saved.Pending.From)){throw '[CONFLICT] Estado mudou antes da escrita.'}
 if($model.Offline[$check.Key]){throw '[OFFLINE] Recurso indispon~u00edvel.'}
 WriteAction $a $saved.Pending.To ($plan.Mode -ne 'Apply')
 if($model.Fault -eq 'After' -and (!$model.FaultKey -or $model.FaultKey -ceq $check.Key)){throw '[AFTER] Interrompido depois de escrever.'}
 }
 Complete-OPTCycle $saved
 if($check.Same -or ($plan.Mode -eq 'Apply' -and $model.Receipts[$check.Key] -ne $saved.Pending.Sequence)){return 'Same'}
 'Confirmed'
}
function Get-OPTBatchHash($batch){
 Get-OPTCycleHash @($batch.Id,$batch.Mode,$batch.Keys,$batch.Rows,$batch.Point,$batch.Proof,$batch.Result)
}
function Get-OPTEligibility($a){
 $key=Get-OPTCycleKey $a
 $r=Read-OPTCycle $a
 $state=[pscustomobject]@{Undo=$false;Original=$false;Conflict=$false;Recovery=$false;Available=(!$model.Offline[$key]);Key=$key;Id=$a.Id}
 if(!$r -or !$state.Available){return $state}
 if($r.Pending){$state.Recovery=$true;return $state}
 if(!$r.Last -or $model.Active){return $state}
 $actual=Current $a
 $state.Conflict=!(Equal $a $actual $r.Last)
 $state.Undo=($r.Stack.Count -gt 0 -and !(Equal $a $actual $r.Stack[-1].Before))
 $state.Original=!(Equal $a $actual $r.Original)
 return $state
}
function Publish-OPTEligibility {
 $shared.CanUndo=@{};$shared.CanOriginal=@{};$shared.CanRemoveTask=$false;$shared.Recovery=$null
 $last=@{};$first=@{};$remove=$false
 foreach($slot in $model.Ledger.Values){
 $a=$slot.Record.Action
 $e=Get-OPTEligibility $a
 if($e.Undo){$last[$a.Id]=$true}
 if($e.Original){$first[$a.Id]=$true;if($a.Kind -eq 'PBO'){$remove=$true}}
 }
 if($model.Active){
 $b=$model.Batches[$model.Active]
 $shared.Recovery=[pscustomobject]@{Id=$b.Id;Mode=$b.Mode;Count=$b.Rows.Count;Done=@($b.Rows|Where-Object Status -in 'Applied','Reverted','Same').Count;Rollback=($b.Mode -eq 'Apply' -and $b.Rows.Status -contains 'Applied')}
 }
 $shared.CanUndo=$last;$shared.CanOriginal=$first;$shared.CanRemoveTask=$remove
}
function Close-OPTIntent($r,$reason){
 if(!$r.Pending){return}
 $a=$r.Action
 $now=Current $a
 if($model.Offline[$r.Key]){throw '[OFFLINE] Alvo indispon~u00edvel.'}
 if(Equal $a $now $r.Pending.To){throw '[CONFLICT] Destino atingido. Atualize a sess~u00e3o.'}
 $copy=$r.PSObject.Copy();$copy.Pending=$null
 Persist $copy 'Close' $false
 $model.Audit+=@([pscustomobject]@{Batch=$r.Pending.Batch;Key=$r.Key;Sequence=$r.Pending.Sequence;Mode=$r.Pending.Mode;Reason=$reason;Observed=$now})
}
function Update-OPTBatch($b){
 $left=@($b.Rows|Where-Object Status -notin 'Applied','Same','Kept','Cancelled','Reverted')
 if(!$left.Count){
 $b.Result=if($b.Rows.Status -contains 'Cancelled'){'Cancelled'}elseif($b.Rows.Status -contains 'Kept'){'Partial'}else{'Complete'}
 $model.Active=''
 }else{$b.Result='Pending'}
 $b.Hash=Get-OPTBatchHash $b
 $shared.BatchId=$b.Id;$shared.BatchResult=$b.Result
}
function Sync-OPTCycles {
 Assert-OPTSession
 if(!$model.Active){
 foreach($slot in @($model.Ledger.Values)){
 $r=$slot.Record
 if($model.Offline[$r.Key] -or !$r.Last){continue}
 while($r.Stack.Count -and (Equal $r.Action (Current $r.Action) $r.Stack[-1].Before)){
 $next=$r.PSObject.Copy()
 $next.Last=Copy-OPTValue $r.Stack[-1].Before
 $next.Stack=@()
 if($r.Stack.Count -gt 1){$next.Stack=@($r.Stack[0..($r.Stack.Count-2)])}
 if(!(Equal $r.Action (Current $r.Action) $next.Last)){throw '[CONFLICT] Valor mudou na reconcilia~u00e7~u00e3o.'}
 Persist $next 'Close' $false
 $model.Audit+=@([pscustomobject]@{Batch=$r.Stack[-1].Batch;Key=$r.Key;Sequence=$r.Stack[-1].Sequence;Mode='Undo';Reason='Already';Observed=$next.Last})
 $r=$next
 }
 }
 return
 }
 $b=$model.Batches[$model.Active]
 try{
 foreach($row in $b.Rows){
 $p=$row.Plan;$a=$p.Action;$rec=Read-OPTCycle $a
 if(!$rec.Pending -or $model.Offline[$p.Key]){continue}
 $actual=Current $a
 if(Equal $a $actual $rec.Pending.To){
 $owned=$model.Receipts[$p.Key] -eq $rec.Pending.Sequence
 Complete-OPTCycle $rec
 $row.Status=if($b.Mode -ne 'Apply'){'Reverted'}elseif($owned){'Applied'}else{'Same'}
 $shared.Reconciled=$true
 Note 'OK' "Destino confirmado sem repetir a escrita: $($a.Id) / $($a.Name)"
 }else{
 $row.Status=if(Equal $a $actual $rec.Pending.From){'Pending'}else{'Conflict'}
 Note 'Pulado' "Lote interrompido: $($a.Id) / $($a.Name). Revise a recupera~u00e7~u00e3o."
 }
 }
 }finally{Update-OPTBatch $b}
}
function Resolve-OPTBatch($request){
 $id=$request.BatchId
 if(!$id -or $id -cne $model.Active){throw '[BATCH] Lote indispon~u00edvel.'}
 $b=$model.Batches[$id]
 if((Get-OPTBatchHash $b) -cne $b.Hash){throw '[INTEGRITY] Lote alterado.'}
 if($request.Choice -eq 'Continue'){Invoke-OPTCycleBatch $request @();return}
 if($request.Choice -notin 'Stop','Rollback' -or ($request.Choice -eq 'Rollback' -and $b.Mode -ne 'Apply')){throw '[BATCH] Op~u00e7~u00e3o inv~u00e1lida.'}
 if($model.Fault -in 'Journal','Close'){throw '[JOURNAL] Encerramento indispon~u00edvel.'}
 foreach($row in $b.Rows){
 $r=Read-OPTCycle $row.Plan.Action
 if($r.Pending){Close-OPTIntent $r 'Cancelled'}
 }
 foreach($row in $b.Rows){
 if($row.Status -notin 'Applied','Reverted','Same','Kept'){$row.Status='Cancelled'}
 }
 Update-OPTBatch $b
 Note 'Pulado' 'Restante do lote encerrado sem novas escritas.'
 if($request.Choice -eq 'Rollback'){Invoke-OPTCycleBatch @{Mode='Undo';OnlyBatch=$id} @()}
}
function Get-OPTReversePlan($request,$mode){
 $eligible=@(foreach($slot in $model.Ledger.Values){
 $row=Read-OPTCycle $slot.Record.Action
 if($request.Target -and $row.Action.Id -ne $request.Target){continue}
 if($request.Kind -and $row.Action.Kind -ne $request.Kind){continue}
 if($request.OnlyBatch -and (!$row.Stack.Count -or $row.Stack[-1].Batch -cne $request.OnlyBatch)){continue}
 if($model.Offline[$row.Key]){Note 'Pulado' "Recurso indispon~u00edvel: $($row.Action.Name)";continue}
 if(($mode -eq 'Original' -and $row.Last) -or ($mode -eq 'Undo' -and $row.Stack.Count)){
 $order=if($mode -eq 'Undo'){$row.Stack[-1].Sequence}else{$row.Sequence}
 [pscustomobject]@{Order=$order;Row=$row;Useful=(Get-OPTEligibility $row.Action).$mode}
 }
 })
 $ordered=@($eligible|Sort-Object Order -Descending)
 if($mode -eq 'Undo' -and $ordered.Count){
 $useful=@($ordered|Where-Object Useful)
 $latest=if($useful.Count){$useful[0].Row.Stack[-1].Batch}else{$ordered[0].Row.Stack[-1].Batch}
 $ordered=@($ordered|Where-Object {$_.Row.Stack[-1].Batch -eq $latest})
 }
 foreach($item in $ordered){if($item.Useful -or $item.Row.Stack.Count){$item.Row.Action}}
}
function Invoke-OPTCycleBatch($request,$selection){
 $mode=$request.Mode
 if($mode -eq 'Undo' -and $request.Original){$mode='Original'}
 $continuing=[bool]$model.Active
 if($continuing){
 $b=$model.Batches[$model.Active]
 if(!$b -or $b.Hash -cne (Get-OPTBatchHash $b)){throw '[INTEGRITY] Plano de retomada divergente.'}
 if($mode -eq 'Recover'){
 if($request.BatchId -cne $b.Id -or $request.Choice -ne 'Continue'){throw '[BATCH] Retomada inv~u00e1lida.'}
 }elseif($mode -ne $b.Mode -or $b.Rows.Count -ne 1 -or ($request.Target -and $request.Target -ne $b.Rows[0].Plan.Action.Id) -or ($mode -eq 'Apply' -and ($selection.Count -ne 1 -or (Get-OPTCycleKey $selection[0]) -cne $b.Keys[0] -or !(Equal $selection[0] (Get-OPTDesired $selection[0]) $b.Rows[0].Plan.Destination)))){
 throw '[PENDING] Resolva primeiro o lote pendente em In~u00edcio.'
 }
 $batch=$b.Id;$mode=$b.Mode
 $todo=@($b.Rows|Where-Object Status -notin 'Applied','Same','Kept','Reverted','Cancelled')
 $selection=@(foreach($row in $todo){$row.Plan.Action})
 }else{
 if($mode -notin 'Apply','Undo','Original'){throw '[BATCH] Opera~u00e7~u00e3o inv~u00e1lida.'}
 if($mode -ne 'Apply'){$selection=@(Get-OPTReversePlan $request $mode)}
 $batch=if($request.Decision){$request.Proposal}else{[guid]::NewGuid().ToString('N')}
 }
 $shared.Plan=@($selection)
 if(!$selection.Count){Note 'Pulado' 'Sem hist~u00f3rico confirmado para esta a~u00e7~u00e3o.';return}
 $seen=@{};$idx=0
 $plans=@(foreach($a in $selection){
 $key=Get-OPTCycleKey $a
 if($seen.ContainsKey($key)){throw '[DUPLICATE] Alvo repetido no lote.'}
 $seen[$key]=$true
 if($model.Offline[$key]){throw '[OFFLINE] Recurso indispon~u00edvel.'}
 $plan=New-OPTCyclePlan $a $mode
 if($continuing){
 $prior=$todo[$idx].Plan
 if($prior.Key -cne $plan.Key -or !(Equal $a $prior.Destination $plan.Destination)){throw '[INTEGRITY] Destino modificado.'}
 if(!$plan.Same -and !(Equal $a $prior.Actual $plan.Actual)){$plan.Conflict=$true}
 }
 $idx++
 $plan
 })
 $conflicts=@($plans|Where-Object Conflict)
 $signature=Get-OPTCycleHash @($batch,$plans.Token,$request.OnlyBatch)
 if($request.Decision){
 $valid=$model.Challenge -ceq $signature -and $request.Signature -ceq $signature -and $request.Proposal -ceq $batch -and $request.Decision -in 'Keep','Restore'
 $model.Challenge=$null
 if(!$valid){throw '[CONFLICT] A sele~u00e7~u00e3o ou o estado mudou. Revise novamente.'}
 }else{$model.Challenge=$null}
 if($conflicts.Count -and !$request.Decision){
 $shared.Conflicts=@(foreach($p in $conflicts){
 "$($p.Action.Id) | $($p.Action.Path) | $($p.Action.Name) | Atual: $(Format-OPTValue $p.Actual) | Destino: $(Format-OPTValue $p.Destination)"
 })
 $model.Challenge=$signature
 $shared.Resume=$request.Clone();$shared.Resume.Signature=$signature;$shared.Resume.Proposal=$batch
 return
 }
 if($model.Fault -eq 'Journal'){throw '[JOURNAL] Di~u00e1rio indispon~u00edvel.'}
 $needsPoint=($mode -eq 'Apply' -and @($plans|Where-Object {!$_.Same -and (!$_.Conflict -or $request.Decision -eq 'Restore')}).Count -gt 0)
 if($shared.Cancel -or $shared.Closing){throw '[CANCELLED] Opera~u00e7~u00e3o cancelada.'}
 if($mode -eq 'Apply' -and $model.Restore.PendingFrequency){throw '[FREQUENCY_PENDING] Pend~u00eancia de frequ~u00eancia sem resolu~u00e7~u00e3o. Ajustes bloqueados.'}
 if($needsPoint -and $continuing -and $b.Point){
 $proof=$b.Proof
 $reread=Read-OPTPoints
 if(!$proof -or $reread.Failed -or @($reread.Rows|Where-Object {$_.Valid -and $_.Seq -eq $proof.Sequence -and $_.Title -ceq $proof.Description}).Count -ne 1){throw '[UNCONFIRMED_POINT] Ponto do lote n~u00e3o confirmado. Retomada interrompida.'}
 }elseif(!$continuing -and $needsPoint -and $request.Point){Checkpoint}
 if($shared.Cancel -or $shared.Closing){throw '[CANCELLED] Opera~u00e7~u00e3o cancelada.'}
 if(!$continuing){
 $savedPlans=ConvertFrom-OPTImage (ConvertTo-OPTImage $plans)
 $todo=@(foreach($p in $savedPlans){[pscustomobject]@{Plan=$p;Status='New'}})
 $b=[pscustomobject]@{Id=$batch;Mode=$mode;Keys=@($plans.Key);Rows=$todo;Point=($needsPoint -and [bool]$request.Point);Proof=$shared.PointReceipt;Result='Pending';Hash=''}
 $b.Hash=Get-OPTBatchHash $b
 $model.Batches.Add($batch,$b);$model.Active=$batch
 }
 try{
 for($idx=0;$idx -lt $plans.Count;$idx++){
 $p=$plans[$idx];$row=$todo[$idx];$a=$p.Action
 try{
 if($p.Conflict -and $request.Decision -ne 'Restore'){
 $r=Read-OPTCycle $a
 if($r.Pending){Close-OPTIntent $r 'Kept'}
 $row.Status='Kept';Note 'Pulado' "Conflito preservado: $($a.Id) / $($a.Name)";continue
 }
 $result=Execute $p $batch ($p.Conflict -and $request.Decision -eq 'Restore') $row
 $label="$($a.Id) | $($a.Name) | $($a.Path) = $(Format-OPTValue $p.Destination)"
 if($result -eq 'Same'){$row.Status='Same';Note 'Pulado' "Sem escrita: $label"}
 else{
 $row.Status=if($mode -eq 'Apply'){'Applied'}else{'Reverted'}
 Note 'OK' "Simulado e confirmado: $label"
 }
 }catch{
 $message=$_.Exception.Message
 $row.Status=if($message -match '^\[(BEFORE|AFTER)\]'){'Interrupted'}elseif($message.StartsWith('[CONFLICT]')){'Conflict'}elseif($message.StartsWith('[JOURNAL]') -and $model.Ledger[$p.Key].Record.Pending){'Pending'}else{'Failed'}
 throw
 }
 }
 }finally{Update-OPTBatch $b}
}
function Test-OPTCycles($catalog){
 $outer=$shared
 $report=[Collections.Generic.List[object]]::new()
 $results=[Collections.Generic.List[object]]::new()
 $delivery=($catalog|Where-Object Name -eq DODownloadMode|Select-Object -First 1)
 $chrome=($catalog|Where-Object Name -eq BackgroundModeEnabled|Select-Object -First 1)
 if(!$delivery -or !$chrome){throw 'Cat~u00e1logo de teste incompleto.'}
 function Set-Fixture($a,$type,$value){
 $key=Get-OPTCycleKey $a
 if($type -eq 'Absent'){$model.Values.Remove($key);return}
 $model.Values[$key]=[pscustomobject]@{Id=$a.Id;Kind=$a.Kind;State=[pscustomobject]@{Type=$type;Value=$value;Extra=''}}
 }
 function Assert-Fixture($label,$type,$value,$writes,$pending,$attempts=$writes){
 $actual=Current $a
 $open=[bool]$model.Ledger[(Get-OPTCycleKey $a)].Record.Pending
 if($actual.Type -cne $type -or !(Test-OPTEqualValue $actual.Value $value) -or $model.Writes -ne $writes -or $model.Attempts -ne $attempts -or $open -ne $pending){
 throw "A9 $label - $(Format-OPTValue $actual), escritas $($model.Writes), tentativas $($model.Attempts), pendente $open."
 }
 $results.Add([pscustomobject]@{Name=$label;State=(Format-OPTValue $actual);Writes=$model.Writes;Attempts=$model.Attempts;Pending=$open})
 }
 function Assert-Refusal($code,[scriptblock]$operation){
 try{& $operation}catch{if($_.Exception.Message.StartsWith("[$code]")){return};throw}
 throw "Falha esperada: $code."
 }
 $apply=@{Mode='Apply'};$undo=@{Mode='Undo'};$original=@{Mode='Undo';Original=$true}
 foreach($initial in 0,1,2,'Absent'){
 $model=[hashtable]::Synchronized(@{Values=@{}});Initialize-OPTCycles;$shared=@{};$a=$delivery
 if($initial -is [int]){Set-Fixture $a DWord $initial}
 Invoke-OPTCycleBatch $apply @($a)
 Invoke-OPTCycleBatch $undo @()
 if($initial -is [string]){Assert-Fixture '8.2 ausente' Absent $null 2 $false}
 else{Assert-Fixture "8.2 DWORD $initial" DWord $initial (2*[int]($initial -ne 0)) $false}
 }
 foreach($case in 'Repeat','ExternalDelete','ExternalString','Second','Binary','Journal','Intent','Before','After','Close','NoEffect','Denied','Hash','RegHash','UndoBefore','UndoAfter','UndoClose','UndoNoEffect','Already','Order','Selective','Group','Untrusted','Stack','Missing','Duplicate','Changed','Mixed','BadOriginal'){
 $model=[hashtable]::Synchronized(@{Values=@{}});Initialize-OPTCycles;$shared=@{};$a=$delivery.PSObject.Copy()
 $key=Get-OPTCycleKey $a
 Set-Fixture $a DWord 2
 switch($case){
 Duplicate {
 Assert-Refusal DUPLICATE {Invoke-OPTCycleBatch $apply @($a,$a)}
 Assert-Fixture 'Duplicata bloqueada' DWord 2 0 $false
 }
 Mixed {
 Invoke-OPTCycleBatch $apply @($a,$chrome)
 Set-Fixture $a DWord 1
 Invoke-OPTCycleBatch $undo @()
 $resume=$shared.Resume;$resume.Decision='Keep';Invoke-OPTCycleBatch $resume @()
 if((Current $chrome).Type -ne 'Absent'){throw 'Alvo sem conflito ignorado.'}
 Assert-Fixture 'Manter em lote misto' DWord 1 3 $false
 }
 Untrusted {
 Invoke-OPTCycleBatch $undo @()
 Assert-Refusal UNTRUSTED {New-OPTCyclePlan $a 'Original'}
 Assert-Fixture 'Sem hist~u00f3rico' DWord 2 0 $false
 }
 Binary {
 $a.Type='Binary';$a.Desired='3,0,0'
 $bytes=[byte[]](2,0,255);Set-Fixture $a Binary $bytes
 Invoke-OPTCycleBatch $apply @($a)
 $bytes[0]=9
 Invoke-OPTCycleBatch $undo @()
 Assert-Fixture 'Bin~u00e1rio isolado' Binary ([byte[]](2,0,255)) 2 $false
 }
 {$_ -in 'Journal','Intent','Before','After','Close','NoEffect','Denied','UndoBefore','UndoAfter','UndoClose','UndoNoEffect'} {
 $reverse=$case.StartsWith('Undo')
 if($reverse){Invoke-OPTCycleBatch $apply @($a)}
 $fault=$case -replace '^Undo',''
 $model.Fault=$fault
 $code=@{Journal='JOURNAL';Intent='JOURNAL';Before='BEFORE';After='AFTER';Close='JOURNAL';NoEffect='UNCONFIRMED';Denied='DENIED'}[$fault]
 $request=if($reverse){$undo}else{$apply}
 Assert-Refusal $code {Invoke-OPTCycleBatch $request @($a)}
 $done=$fault -in 'After','Close'
 $pending=$fault -notin 'Journal','Intent'
 $writes=[int]$reverse+[int]$done
 $tries=$writes+[int]($fault -in 'Denied','NoEffect')
 $currentValue=if($done -eq $reverse){2}else{0}
 Assert-Fixture $case DWord $currentValue $writes $pending $tries
 $model.Fault='';Sync-OPTCycles
 if(!$done){Invoke-OPTCycleBatch $request @($a)}
 Assert-Fixture "$case recuperado" DWord (2*[int]$reverse) (1+[int]$reverse) $false ($tries+[int](!$done))
 }
 {$_ -in 'Group','Order','Selective'} {
 Invoke-OPTCycleBatch $apply @($a,$chrome)
 if($case -eq 'Selective'){
 Invoke-OPTCycleBatch @{Mode='Undo';Target='8.2'} @()
 if(!(Equal $chrome (Current $chrome))){throw 'Alvo externo alterado.'}
 Assert-Fixture 'Seletiva' DWord 2 3 $false
 }elseif($case -eq 'Order'){
 Invoke-OPTCycleBatch $undo @()
 if($shared.Plan[0].Name -ne $chrome.Name -or (Read-OPTCycle $chrome).Sequence -ge (Read-OPTCycle $a).Sequence){throw 'Ordem inversa incorreta.'}
 Assert-Fixture 'Ordem inversa' DWord 2 4 $false
 }else{
 Set-Fixture $a String '0';Set-Fixture $chrome DWord 1
 Invoke-OPTCycleBatch $undo @()
 if($shared.Conflicts.Count -ne 2){throw 'Conflitos incompletos.'}
 Assert-Fixture 'Cancelar lote' String '0' 2 $false
 $resume=$shared.Resume;$resume.Decision='Restore'
 Set-Fixture $chrome DWord 5
 Assert-Refusal CONFLICT {Invoke-OPTCycleBatch $resume @()}
 Assert-Fixture 'Consentimento vencido' String '0' 2 $false
 Invoke-OPTCycleBatch $undo @()
 $resume=$shared.Resume;$resume.Decision='Restore';Invoke-OPTCycleBatch $resume @()
 Assert-Fixture 'Consentimento renovado' DWord 2 4 $false
 }
 }
 default {
 Invoke-OPTCycleBatch $apply @($a)
 switch($case){
 Missing {
 $model.Ledger.Remove($key)
 Assert-Refusal INTEGRITY {Sync-OPTCycles}
 Assert-Refusal INTEGRITY {Invoke-OPTCycleBatch $apply @($a)}
 Assert-Fixture 'Di~u00e1rio perdido' DWord 0 1 $false
 }
 Changed {
 $plan=New-OPTCyclePlan $a 'Undo'
 Set-Fixture $a DWord 1
 Assert-Refusal CONFLICT {Execute $plan 'test'}
 Assert-Fixture 'Releitura antes de gravar' DWord 1 1 $false
 }
 BadOriginal {
 $model.Originals[$key].State.Value=1
 Assert-Refusal INTEGRITY {Invoke-OPTCycleBatch $original @()}
 Assert-Fixture 'Original alterado' DWord 0 1 $false
 }
 Repeat {
 Invoke-OPTCycleBatch $apply @($a)
 Assert-Fixture 'Repeti~u00e7~u00e3o' DWord 0 1 $false
 Invoke-OPTCycleBatch $undo @();Invoke-OPTCycleBatch $undo @()
 Assert-Fixture 'Desfazer repetido' DWord 2 2 $false
 }
 Already {
 Set-Fixture $a DWord 2;Invoke-OPTCycleBatch $undo @()
 if((Read-OPTCycle $a).Stack.Count){throw 'Ciclo ainda aberto.'}
 Assert-Fixture 'Destino j~u00e1 atingido' DWord 2 1 $false
 }
 {$_ -in 'ExternalDelete','ExternalString'} {
 if($case -eq 'ExternalDelete'){Set-Fixture $a Absent $null}else{Set-Fixture $a String '0'}
 Invoke-OPTCycleBatch $undo @()
 if($shared.Conflicts.Count -ne 1){throw 'Conflito omitido.'}
 $resume=$shared.Resume;$resume.Decision='Keep';Invoke-OPTCycleBatch $resume @()
 if($case -eq 'ExternalDelete'){Assert-Fixture 'Exclus~u00e3o externa' Absent $null 1 $false}
 else{Assert-Fixture 'String externa' String '0' 1 $false}
 Invoke-OPTCycleBatch $original @()
 $resume=$shared.Resume;$resume.Decision='Restore';Invoke-OPTCycleBatch $resume @()
 Assert-Fixture "$case original" DWord 2 2 $false
 }
 Second {
 Invoke-OPTCycleBatch $undo @();Set-Fixture $a Absent $null
 Invoke-OPTCycleBatch $apply @($a)
 if($shared.Conflicts.Count -ne 1){throw 'Exclus~u00e3o externa sem confirma~u00e7~u00e3o.'}
 $resume=$shared.Resume;$resume.Decision='Restore'
 Invoke-OPTCycleBatch $resume @($a);Invoke-OPTCycleBatch $undo @()
 Assert-Fixture 'Segundo ciclo' Absent $null 4 $false
 Invoke-OPTCycleBatch $original @()
 Assert-Fixture 'Primeiro original' DWord 2 5 $false
 }
 Stack {
 $a.Desired=1;Invoke-OPTCycleBatch $apply @($a)
 Invoke-OPTCycleBatch $undo @()
 Assert-Fixture 'Desfazer ~u00faltimo' DWord 0 3 $false
 Invoke-OPTCycleBatch $undo @()
 Assert-Fixture 'Desfazer anterior' DWord 2 4 $false
 }
 Hash {
 $model.Ledger[$key].Hash='invalido'
 Assert-Refusal INTEGRITY {Invoke-OPTCycleBatch $undo @()}
 Assert-Fixture 'Hash do di~u00e1rio' DWord 0 1 $false
 }
 RegHash {
 $slot=$model.Ledger[$key];$slot.Record.RegHash='invalido';$slot.Hash=Get-OPTCycleHash $slot.Record
 Assert-Refusal REG_HASH {Invoke-OPTCycleBatch $original @()}
 Assert-Fixture 'Hash REG 8.2' DWord 0 1 $false
 }
 }
 }
 }
 }
 # A9: lifecycle reconstructed from the 8.5 observations, with independent assertions.
 $model=[hashtable]::Synchronized(@{Values=@{}});Initialize-OPTCycles;$shared=@{}
 $a=$chrome;$key=Get-OPTCycleKey $a
 Assert-Fixture 'C01 Chrome inicial' Absent $null 0 $false
 Invoke-OPTCycleBatch $undo @()
 Assert-Fixture 'C02 Sem ciclo' Absent $null 0 $false
 $model.Fault='Intent'
 Assert-Refusal JOURNAL {Invoke-OPTCycleBatch $apply @($a)}
 Assert-Fixture 'C03 Inten~u00e7~u00e3o recusada' Absent $null 0 $false
 $model.Fault='Before'
 Assert-Refusal BEFORE {Invoke-OPTCycleBatch $apply @($a)}
 Assert-Fixture 'C04 Antes da escrita' Absent $null 0 $true
 $model.Fault='NoEffect'
 Assert-Refusal UNCONFIRMED {Invoke-OPTCycleBatch $apply @($a)}
 Assert-Fixture 'C05 Sem efeito' Absent $null 0 $true 1
 $model.Fault='Denied'
 Assert-Refusal DENIED {Invoke-OPTCycleBatch $apply @($a)}
 Assert-Fixture 'C06 Acesso negado' Absent $null 0 $true 2
 $model.Fault='After'
 Assert-Refusal AFTER {Invoke-OPTCycleBatch $apply @($a)}
 Assert-Fixture 'C07 Depois da escrita' DWord 0 1 $true 3
 $model.Fault='Journal'
 Assert-Refusal JOURNAL {Sync-OPTCycles}
 Assert-Fixture 'C08 Falha na retomada' DWord 0 1 $true 3
 $model.Fault='';Sync-OPTCycles
 Assert-Fixture 'C09 Retomada' DWord 0 1 $false 3
 Invoke-OPTCycleBatch $apply @($a)
 Assert-Fixture 'C10 Repetido' DWord 0 1 $false 3
 $model.Fault='NoEffect'
 Assert-Refusal UNCONFIRMED {Invoke-OPTCycleBatch $undo @()}
 Assert-Fixture 'C11 Desfazer sem efeito' DWord 0 1 $true 4
 $model.Fault='';Sync-OPTCycles
 Assert-Fixture 'C12 Ainda pendente' DWord 0 1 $true 4
 $model.Fault='Close'
 Assert-Refusal JOURNAL {Invoke-OPTCycleBatch $undo @()}
 Assert-Fixture 'C13 Fechamento interrompido' Absent $null 2 $true 5
 $model.Fault='';Sync-OPTCycles
 Assert-Fixture 'C14 Aus~u00eancia confirmada' Absent $null 2 $false 5
 Invoke-OPTCycleBatch $undo @()
 Assert-Fixture 'C15 Desfazer novamente' Absent $null 2 $false 5
 Set-Fixture $a String '0'
 Invoke-OPTCycleBatch $apply @($a)
 if($shared.Conflicts.Count -ne 1){throw 'Conflito de tipo omitido.'}
 Assert-Fixture 'C16 Tipo externo' String '0' 2 $false 5
 $resume=$shared.Resume;$resume.Decision='Restore'
 Invoke-OPTCycleBatch $resume @($a)
 Assert-Fixture 'C17 Novo ciclo autorizado' DWord 0 3 $false 6
 Invoke-OPTCycleBatch $undo @()
 Assert-Fixture 'C18 Tipo anterior' String '0' 4 $false 7
 Invoke-OPTCycleBatch $original @()
 Assert-Fixture 'C19 Original ausente' Absent $null 5 $false 8
 $outer.CycleChecks=$results.ToArray()
}
function Test-OPTRevision($catalog){
 $outer=$shared;$shared=@{};$report=[Collections.Generic.List[object]]::new()
 $hist=[Collections.Generic.List[object]]::new();$suite=[Collections.Generic.List[object]]::new()
 $chrome=$catalog|Where-Object {$_.Name -eq 'BackgroundModeEnabled' -and $_.Path -like '*\Chrome'}|Select-Object -First 1
 $delivery=$catalog|Where-Object Name -eq DODownloadMode|Select-Object -First 1
 $apply=@{Mode='Apply'};$undo=@{Mode='Undo'};$original=@{Mode='Undo';Original=$true}
 function Fresh {
 $model=[hashtable]::Synchronized(@{Values=@{};Point=$false})
 Initialize-OPTCycles
 return $model
 }
 function Seed($a,$type,$data){
 $k=Get-OPTCycleKey $a
 if($type -eq 'Absent'){$model.Values.Remove($k);return}
 $model.Values[$k]=[pscustomobject]@{Id=$a.Id;Kind=$a.Kind;State=[pscustomobject]@{Type=$type;Value=$data;Extra=''}}
 }
 function Expect($code,[scriptblock]$op){
 try{$null=& $op}catch{if($_.Exception.Message.StartsWith("[$code]")){return};throw}
 throw "A10: recusa esperada [$code]."
 }
 function Check($category,$caseName,$condition){
 if(!$condition){throw "A10 $category - $caseName"}
 $suite.Add([pscustomobject]@{Category=$category;Name=$caseName})
 }
 function Restart-Fixture {
 $image=Export-OPTSession
 $model.Clear()
 $rebuilt=Import-OPTSession $image
 if([object]::ReferenceEquals($model,$rebuilt)){throw 'Modelo compartilhado.'}
 $image.Provider[0]=0;$image.Journal[0]=0
 return $rebuilt
 }
 function Assert-OPTHistory($id,$type,$data,$tries,$writes,$depth,$pending){
 $v=Current $a;$r=$model.Ledger[(Get-OPTCycleKey $a)].Record
 $got=[pscustomobject]@{Id=$id;Type=$v.Type;Value=$v.Value;Attempts=$model.Attempts;Writes=$model.Writes;Cycles=@($r.Stack|Where-Object {$_}).Count;Pending=[bool]$r.Pending}
 if($got.Type -cne $type -or !(Test-OPTEqualValue $got.Value $data) -or $got.Attempts -ne $tries -or $got.Writes -ne $writes -or $got.Cycles -ne $depth -or $got.Pending -ne $pending){throw "A10 $id - $(ConvertTo-Json $got -Compress)"}
 $hist.Add($got)
 }
 function Buttons($name,$a,$last,$first,$globalLast=$last,$globalFirst=$first){
 Publish-OPTEligibility
 $e=Get-OPTEligibility $a
 Check 'R22' $name ($e.Undo -eq $last -and $e.Original -eq $first -and [bool]$shared.CanUndo[$a.Id] -eq $last -and [bool]$shared.CanOriginal[$a.Id] -eq $first -and [bool]$shared.CanUndo.Count -eq $globalLast -and [bool]$shared.CanOriginal.Count -eq $globalFirst)
 }
 function Recover($choice){
 Resolve-OPTBatch @{Mode='Recover';Choice=$choice;BatchId=$model.Active}
 }
 function Consent($choice){
 $q=$shared.Resume.Clone();$q.Decision=$choice
 if($q.Mode -eq 'Recover'){Resolve-OPTBatch $q}else{Invoke-OPTCycleBatch $q @($a)}
 }
 $a=$chrome
 $model=Fresh;Seed $a DWord 1
 Buttons 'Sem hist~u00f3rico' $a $false $false
 Invoke-OPTCycleBatch $apply @($a)
 Assert-OPTHistory H01 DWord 0 1 1 1 $false
 Buttons 'Aplica~u00e7~u00e3o' $a $true $true
 Invoke-OPTCycleBatch $apply @($a)
 Assert-OPTHistory H02 DWord 0 1 1 1 $false
 Buttons 'Repeti~u00e7~u00e3o' $a $true $true
 $model.Fault='NoEffect';Expect UNCONFIRMED {Invoke-OPTCycleBatch $undo @()}
 Assert-OPTHistory H03 DWord 0 2 1 1 $true
 $model.Fault='';Recover Continue
 Assert-OPTHistory H04 DWord 1 3 2 0 $false
 Buttons 'Recupera~u00e7~u00e3o integral' $a $false $false
 Check R22 'Original preservado' ((Read-OPTCycle $a).Original.Value -eq 1)
 $model=Fresh
 Invoke-OPTCycleBatch $apply @($a)
 Assert-OPTHistory H05 DWord 0 1 1 1 $false
 Check R16 'Aus~u00eancia anterior' ((Read-OPTCycle $a).Stack[0].Before.Type -eq 'Absent')
 $model=Restart-Fixture
 Invoke-OPTCycleBatch $undo @()
 Assert-OPTHistory H06 Absent $null 2 2 0 $false
 Buttons 'Original ausente recuperado' $a $false $false
 $model=Fresh;Seed $a DWord 1;$model.Fault='NoEffect'
 Expect UNCONFIRMED {Invoke-OPTCycleBatch $apply @($a)}
 Assert-OPTHistory H07 DWord 1 1 0 0 $true
 $model=Fresh;Seed $a DWord 1;$model.Fault='Journal'
 Expect JOURNAL {Invoke-OPTCycleBatch $apply @($a)}
 Assert-OPTHistory H08 DWord 1 0 0 0 $false
 $model=Fresh;Seed $a DWord 1
 Invoke-OPTCycleBatch $apply @($a)
 Assert-OPTHistory H09 DWord 0 1 1 1 $false
 $r=Read-OPTCycle $a
 Check R16 'Hash anterior v~u00e1lido' ($r.Original.Value -eq 1 -and $r.RegHash -ceq (RegBackup $a $r.Original ''))
 $model.Ledger[$r.Key].Hash='alterado'
 Expect INTEGRITY {Invoke-OPTCycleBatch $undo @()}
 Expect INTEGRITY {Publish-OPTEligibility}
 Check R22 'Hist~u00f3rico inv~u00e1lido' (!$shared.CanUndo.Count -and !$shared.CanOriginal.Count)
 Assert-OPTHistory H10 DWord 0 1 1 1 $false
 $model=Fresh;Seed $a DWord 1
 Invoke-OPTCycleBatch $apply @($a)
 Assert-OPTHistory H11 DWord 0 1 1 1 $false
 Seed $a Absent $null
 $model=Restart-Fixture
 Invoke-OPTCycleBatch $undo @()
 Check R22 'Exclus~u00e3o detectada' ($shared.Conflicts.Count -eq 1 -and (Get-OPTEligibility $a).Conflict)
 Assert-OPTHistory H12 Absent $null 1 1 1 $false
 Buttons 'Cancelamento da proposta' $a $true $true
 Consent Keep
 Buttons 'Conflito preservado' $a $true $true
 $model=Fresh;Seed $a DWord 1
 Invoke-OPTCycleBatch $apply @($a);Invoke-OPTCycleBatch $undo @()
 Assert-OPTHistory H13 DWord 1 2 2 0 $false
 $model=Fresh;Seed $a DWord 1;$model.Fault='Before'
 Expect BEFORE {Invoke-OPTCycleBatch $apply @($a)}
 $model=Restart-Fixture;Sync-OPTCycles
 Buttons 'Antes da escrita' $a $false $false
 Check R18 'Recupera~u00e7~u00e3o dispon~u00edvel' ($shared.Recovery.Id -eq $model.Active -and !!$model.Active)
 $model.Fault='Close';Expect JOURNAL {Recover Stop}
 Check R18 'Falha de encerramento preserva inten~u00e7~u00e3o' (!!(Read-OPTCycle $a).Pending)
 $model.Fault='';Recover Stop
 Assert-OPTHistory H14 DWord 1 0 0 0 $false
 Check R18 'Encerramento auditado' ($model.Audit.Count -eq 1 -and $model.Audit[0].Reason -eq 'Cancelled' -and !(Read-OPTCycle $a).Last)
 $model=Fresh;Seed $a DWord 1;$model.Fault='After'
 Expect AFTER {Invoke-OPTCycleBatch $apply @($a)}
 $model=Restart-Fixture;Sync-OPTCycles
 Buttons 'Depois da escrita' $a $true $true
 Invoke-OPTCycleBatch $undo @()
 Assert-OPTHistory H15 DWord 1 2 2 0 $false
 $model=Fresh;Seed $a DWord 1;Invoke-OPTCycleBatch $apply @($a)
 $model.Fault='Close';Expect JOURNAL {Invoke-OPTCycleBatch $undo @()}
 $model=Restart-Fixture;Sync-OPTCycles
 Assert-OPTHistory H16 DWord 1 2 2 0 $false
 Buttons 'Original j~u00e1 recuperado' $a $false $false
 $model=Fresh;Seed $a DWord 1;Invoke-OPTCycleBatch $apply @($a)
 Seed $a String '0';$model=Restart-Fixture
 Invoke-OPTCycleBatch $undo @()
 Check R22 'Conflito de tipo' ((Get-OPTEligibility $a).Conflict -and $shared.Conflicts.Count -eq 1)
 Assert-OPTHistory H17 String '0' 1 1 1 $false
 Consent Restore
 Check R18 'Consentimento expl~u00edcito' ((Current $a).Type -eq 'DWord' -and (Current $a).Value -eq 1 -and $model.Writes -eq 2)
 $model=Fresh;Seed $a DWord 1;Invoke-OPTCycleBatch $apply @($a);Invoke-OPTCycleBatch $undo @()
 Seed $a Absent $null
 Invoke-OPTCycleBatch $apply @($a);Consent Restore
 $model=Restart-Fixture
 Invoke-OPTCycleBatch $undo @()
 Assert-OPTHistory H18 Absent $null 4 4 0 $false
 Buttons 'Somente original' $a $false $true
 Check R16 'Primeiro original independente' ((Read-OPTCycle $a).Original.Value -eq 1)
 $a=$delivery;$model=Fresh;Seed $a DWord 2;Invoke-OPTCycleBatch $apply @($a);Invoke-OPTCycleBatch $undo @()
 Assert-OPTHistory H19 DWord 2 2 2 0 $false
 $outer.History=$hist.ToArray()
 $a=$chrome
 $five=@(foreach($n in 'A','B','C','D','E'){
 $x=$chrome.PSObject.Copy();$x.Name=$n;$x.Key="Reg|$($x.Path)|$n";$x
 })
 foreach($fault in 'Before','After','Close'){
 foreach($choice in 'Continue','Stop','Rollback'){
 $model=Fresh;$shared=@{}
 $key=Get-OPTCycleKey $five[2]
 $model.FaultKey=$key;$model.Fault=$fault
 $expected=if($fault -eq 'Before'){2}else{3}
 $code=if($fault -eq 'Close'){'JOURNAL'}else{$fault.ToUpperInvariant()}
 Expect $code {Invoke-OPTCycleBatch $apply $five}
 $id=$model.Active;$batch=$model.Batches[$id]
 $interruption=if($fault -eq 'Close'){'Pending'}else{'Interrupted'}
 if(!$id -or $batch.Result -ne 'Pending' -or ($batch.Rows.Status -join ',') -ne "Applied,Applied,$interruption,New,New" -or $model.Writes -ne $expected -or !$model.Ledger[$key].Record.Pending){throw "Lote $fault inconsistente."}
 $model=Restart-Fixture;Sync-OPTCycles
 if($model.Active -cne $id -or $model.Writes -ne $expected){throw 'Retomada duplicada.'}
 Recover $choice
 $batch=$model.Batches[$id]
 $n=if($choice -eq 'Continue'){5}elseif($choice -eq 'Rollback'){2*$expected}else{$expected}
 $remaining=if($choice -eq 'Rollback'){0}else{$n}
 $status=if($choice -eq 'Continue'){'Complete'}else{'Cancelled'}
 if($choice -eq 'Rollback'){
 $order=if($expected -eq 2){'B,A'}else{'C,B,A'}
 if(($shared.Plan.Name -join ',') -ne $order){throw 'Desfazer fora da ordem do lote.'}
 }
 Assert-OPTSession
 Check R19 "$fault / $choice ($n)" (!$model.Active -and $model.Values.Count -eq $remaining -and $batch.Result -eq $status -and $model.Writes -eq $n -and $model.Attempts -eq $n -and $batch.Id -ceq $id)
 }
 }
 $model=Fresh;$shared=@{};Seed $five[0] DWord 0
 Invoke-OPTCycleBatch $apply @($delivery)
 $model.FaultKey=Get-OPTCycleKey $five[2];$model.Fault='Before'
 Expect BEFORE {Invoke-OPTCycleBatch $apply $five}
 $model=Restart-Fixture
 Seed $five[2] String '0';Seed $five[3] DWord 2
 Sync-OPTCycles;Recover Continue
 Check R19 'Conflitos em inten~u00e7~u00e3o e alvo n~u00e3o iniciado' ($shared.Conflicts.Count -eq 2 -and $model.Writes -eq 2)
 $oldApproval=$shared.Resume.Clone()
 Consent Keep
 Check R19 'Preserva~u00e7~u00e3o sem autoria' ($model.Writes -eq 3 -and !$model.Ledger[(Get-OPTCycleKey $five[0])] -and $shared.BatchResult -eq 'Partial' -and (Current $five[2]).Type -eq 'String' -and (Current $five[3]).Value -eq 2)
 $oldApproval.Decision='Restore'
 Expect BATCH {Resolve-OPTBatch $oldApproval}
 Invoke-OPTCycleBatch $undo @()
 Check R19 'Revers~u00e3o seletiva ap~u00f3s preserva~u00e7~u00e3o' ($model.Writes -eq 5 -and (Current $delivery).Type -eq 'DWord' -and ($shared.Plan.Name -join ',') -eq 'E,B')
 $model=Fresh;Invoke-OPTCycleBatch $apply @($chrome)
 $model.Fault='Before';Expect BEFORE {Invoke-OPTCycleBatch $undo @()}
 $model=Restart-Fixture;Sync-OPTCycles;Recover Stop
 Check R18 'Encerrar revers~u00e3o preserva ciclo' ((Read-OPTCycle $chrome).Stack.Count -eq 1 -and $model.Writes -eq 1 -and !$model.Active)
 $model.Fault='Before';Expect BEFORE {Invoke-OPTCycleBatch $undo @()}
 $model=Restart-Fixture;Seed $chrome String 'externo';Sync-OPTCycles;Recover Continue
 if($shared.Conflicts.Count -ne 1 -or $model.Writes -ne 1){throw 'Conflito de revers~u00e3o ignorado.'}
 Consent Restore
 Check R18 'Revers~u00e3o retomada com consentimento' ((Current $chrome).Type -eq 'Absent' -and $model.Writes -eq 2)
 $model=Fresh;$model.Fault='Before';Expect BEFORE {Invoke-OPTCycleBatch $apply @($chrome)}
 $model=Restart-Fixture;Seed $chrome DWord 0;Sync-OPTCycles
 Check R18 'Destino atingido externamente' (!(Read-OPTCycle $chrome).Stack.Count -and !$model.Writes -and !$model.Active)
 $model=Fresh
 $pbo=[pscustomobject]@{Kind='PboOffset';Name='Offset';Path='';Id='PBO';Desired=-5;Type='DWord';Extra='';Key='PboOffset||Offset'}
 Invoke-OPTCycleBatch $apply @($pbo)
 $second=$pbo.PSObject.Copy();$second.Desired=-10
 Invoke-OPTCycleBatch $apply @($second)
 $model=Restart-Fixture
 Buttons 'Dois ciclos PBO2' $pbo $true $true
 if((Current $pbo).Value -ne -10){throw 'PBO2: segundo valor.'}
 Invoke-OPTCycleBatch $undo @()
 Buttons '~u00daltimo ciclo PBO2' $pbo $true $true
 if((Current $pbo).Value -ne -5){throw 'PBO2: estado anterior.'}
 Invoke-OPTCycleBatch $original @()
 Buttons 'PBO2 recuperado' $pbo $false $false
 Check R22 'R23 preservado' ((Current $pbo).Type -eq 'Absent' -and $model.Writes -eq 4)
 $model=Fresh;Invoke-OPTCycleBatch $apply @($chrome,$delivery)
 $model.Offline[(Get-OPTCycleKey $chrome)]=$true
 Buttons 'Recurso indispon~u00edvel' $chrome $false $false $true $true
 Invoke-OPTCycleBatch @{Mode='Undo';Target='8.2'} @()
 Buttons 'Seletiva' $delivery $false $false
 $model.Offline.Clear()
 Buttons 'Recurso reconectado' $chrome $true $true
 Invoke-OPTCycleBatch $original @()
 Buttons 'Global' $chrome $false $false
 $model=Fresh;Invoke-OPTCycleBatch $apply $five
 $model.Offline[(Get-OPTCycleKey $five[1])]=$true
 Publish-OPTEligibility
 Check R22 'Grupo composto parcial' ($shared.CanUndo['8.5'] -and $shared.CanOriginal['8.5'] -and !(Get-OPTEligibility $five[1]).Undo)
 Invoke-OPTCycleBatch $undo @()
 Check R22 'Alvo indispon~u00edvel preservado' ($model.Writes -eq 9 -and $model.Values.Count -eq 1)
 $model=Fresh
 $blob=[byte[]](0,2,255)
 Seed $a Binary $blob
 Invoke-OPTCycleBatch $apply @($a)
 $image=Export-OPTSession
 $blob[0]=99
 $model.Originals[(Get-OPTCycleKey $a)].State.Value[0]=88
 $model=$null;$model=Import-OPTSession $image
 Invoke-OPTCycleBatch $original @()
 Check R16 'Bin~u00e1rio independente' (Test-OPTEqualValue (Current $a).Value ([byte[]](0,2,255)))
 $image.Journal[0]=0
 Expect INTEGRITY {Import-OPTSession $image}
 Check R16 'Imagem corrompida recusada' ($model.Writes -eq 2)
 $image=Export-OPTSession;$image.User='invalido'
 Expect IDENTITY {Import-OPTSession $image}
 Check R16 'Identidade recusada' ($model.Writes -eq 2)
 $image=Export-OPTSession;$image.Provider[0]=0
 Expect INTEGRITY {Import-OPTSession $image}
 Check R16 'Provedor corrompido recusado' ($model.Writes -eq 2)
 $model=Fresh
 $structures=[pscustomobject]@{Zero=0;Empty='';Disabled=$false;Missing=$null;EmptyList=@();One=@('a');Several=@(1,'0',$true);Bytes=[byte[]](255);EmptyBytes=[byte[]]@();Names=[string[]]@('X');Nested=[pscustomobject]@{Auto=$false;Servers=@('1.1.1.1','1.0.0.1')}}
 $dns=$catalog|Where-Object Kind -eq DNS|Select-Object -First 1
 Seed $dns DNS $structures
 Invoke-OPTCycleBatch $apply @($dns)
 $model=Restart-Fixture;Invoke-OPTCycleBatch $undo @()
 Check R16 'Valores nulos, booleanos e cole~u00e7~u00f5es tipadas' (Test-OPTEqualValue $structures (Current $dns).Value)
 $model=Fresh
 $cases=@($catalog|Group-Object Kind|ForEach-Object {$_.Group[0]})
 $cases+=@($pbo,[pscustomobject]@{Kind='PBO';Name='PBO2 Tuner Undervolt';Path='C:\Teste\PBO2 tuner.exe';Id='PBO';Desired=$true;Type='String';Extra='-5';Key='PBO'},[pscustomobject]@{Kind='QoS';Name='OPTManager_QoS_JogoTeste.exe';Path='C:\Jogo Teste.exe';Id='Jogo';Desired=$true;Type='DWord';Extra='';Key='QoS'})
 Invoke-OPTCycleBatch $apply $cases
 $model=Restart-Fixture
 foreach($sample in $cases){Check R16 "Modalidade $($sample.Kind)" ((Equal $sample (Current $sample)) -and (Read-OPTCycle $sample).Stack.Count -eq 1)}
 Invoke-OPTCycleBatch $original @()
 Check R16 'Modalidades revertidas' (!$model.Values.Count -and $model.Writes -eq 2*$cases.Count)
 $model=Fresh;$shared=@{};Seed $chrome DWord 1
 $model.Fault='Before';Expect BEFORE {Invoke-OPTCycleBatch $apply @($chrome)}
 $model.Fault='';Recover Stop
 Invoke-OPTCycleBatch $apply @($chrome)
 Check R18 'Reaplicar ap~u00f3s encerramento sem autoria' (!$shared.Conflicts.Count -and $model.Writes -eq 1 -and (Read-OPTCycle $chrome).Stack.Count -eq 1)
 Seed $chrome DWord 1;Sync-OPTCycles
 Buttons 'Destino externo j~u00e1 atingido' $chrome $false $false
 Check R22 'Ciclo encerrado sem escrita adicional' ($model.Writes -eq 1 -and !(Read-OPTCycle $chrome).Stack.Count -and (Read-OPTCycle $chrome).Original.Value -eq 1)
 $model=Fresh;$shared=@{}
 $copy=$chrome.PSObject.Copy()
 Invoke-OPTCycleBatch $apply @($copy)
 $copy.Desired=99
 $model=Restart-Fixture
 Check R16 'Plano independente do chamador' ((Read-OPTCycle $chrome).Action.Desired -eq 0)
 $model.Batches[(Read-OPTCycle $chrome).Stack[-1].Batch].Rows[0].Status='Kept'
 Expect INTEGRITY {Export-OPTSession}
 Check R16 'Plano adulterado recusado' ($model.Writes -eq 1)
 $model=Fresh;$shared=@{}
 $model.FaultKey=Get-OPTCycleKey $five[2];$model.Fault='Close'
 Expect JOURNAL {Invoke-OPTCycleBatch $apply $five}
 $model=Restart-Fixture;$model.Fault='Journal'
 Expect JOURNAL {Sync-OPTCycles}
 Check R19 'Falha repetida ao confirmar C' ($model.Writes -eq 3 -and !!(Read-OPTCycle $five[2]).Pending)
 $model=Restart-Fixture;Sync-OPTCycles;Recover Continue
 Check R19 'Retomada ap~u00f3s falha repetida' ($model.Attempts -eq 5 -and !$model.Active)
 $model=Fresh;$shared=@{}
 Invoke-OPTCycleBatch $apply @($chrome)
 Seed $chrome String '0'
 Invoke-OPTCycleBatch $undo @()
 $stale=$shared.Resume.Clone();$stale.Decision='Restore'
 Invoke-OPTCycleBatch $undo @()
 Expect CONFLICT {Invoke-OPTCycleBatch $stale @()}
 Check R19 'Consentimento n~u00e3o transfer~u00edvel' ($model.Writes -eq 1 -and (Current $chrome).Type -eq 'String')
 $outer.Suite=$suite.ToArray()
}
# A14 / 05. Catalog is an isolated simulation contract. Legacy cards keep their own selections.
function New-OPT5Inventory($pool){
 if(!$simulation){throw '[BLOCKED] Cat~u00e1logo em simula~u00e7~u00e3o.'}
 $i=@{Edition=$(if($os.Caption -match 'Home'){'Home'}elseif($os.Caption -match 'Pro'){'Pro'}else{'Unknown'});Build=[int]$os.BuildNumber;Disk=$diskType;Volume='C:';Mapped=$true;FileSystem='NTFS';Active=$active
 HAGS=$false;HVCI=$true;BalancedOnly=($job.Mode -eq 'Catalog' -and $job.PowerTarget -ceq 'Balanced');Facts=@{};Adapters=@{};Gpu=@{};Hub=@{};Tasks=@{}}
 foreach($n in $nets){
 $g=ConvertTo-OPTGuid $n.InterfaceGuid 'Etapa05' -Native
 $i.Adapters[$g]=@{Eligible=$true;Ethernet=($n.ifType -eq 6);IPv4=$true;IPv6=$true;Driver='SIM';Properties=$Props.Clone();PM=$true}
 }
 foreach($g in $gpus){if(TestDedicatedGpu $g){$i.Gpu[$g.PNPDeviceID]=@{Dedicated=$true;MSI=$true;Priority=$true}}}
 $i.Hub['USB\SIMULADO_0']='USB\SIMULADO'
 # Independent identity list of the synthetic provider. Never authorize a prefix.
 $i.Tasks['\OneDriveFixture']='7.1'
 $i.Tasks['\Microsoft\Windows\Application Experience\Microsoft Compatibility Appraiser']='7.2'
 $i.Tasks['\Microsoft\Windows\Defrag\ScheduledDefrag']='8.7'
 foreach($a in $pool){
 $i.Facts[$a.Key]=@{Exists=$true;Supported=$true;Managed=$false;Read='OK';Pending=$false}
 }
 $i
}
function Resolve-OPT5ReadId($c,[string]$id){
 if($c.Aliases.ContainsKey($id)){return $c.Aliases[$id]}
 if($c.Parents.Contains("auto:$id")){return $c.Parents["auto:$id"].ParentId}
 throw 'Grupo de leitura desconhecido.'
}
function Get-OPT5Catalog($pool){
 $parents=[ordered]@{}
 foreach($p in $ids){$parents["auto:$p"]=[pscustomobject]@{Namespace='auto';Id="auto:$p";ParentId=$p}}
 $c=@{Parents=$parents;Children=[ordered]@{};Assisted=@('assist:PBO','assist:Layer','assist:QoS','assist:Start')
 Guides=@('guide:1.1','guide:1.2','guide:1.3','guide:1.4','guide:1.5','guide:1.6','guide:1.7','guide:1.8','guide:1.9','guide:1.10','guide:1.12','guide:2.2','guide:2.5','guide:8.3','guide:8.4','guide:9.1','guide:9.2');Aliases=@{'WSearch'='8.2S';'8.2 (WSearch)'='8.2S';'8.2S'='8.2S'}
 Recommended=[ordered]@{}}
 $rules=@(
 '1.11|gpu|MSI e prioridade da GPU dedicada|MSISupported,DevicePriority|PCI|AR'
 '2.1|hags|Agendamento de GPU|HwSchMode|HAGS|MR'
 '2.1|window|Jogos em janela|DirectXUserGlobalSettings|Window|M'
 '2.4|game|Modo de Jogo|AutoGameModeEnabled|Feature|B'
 '2.4|capture|Capturas e GameDVR|GameDVR_Enabled,AppCaptureEnabled,AllowGameDVR|Feature|M'
 '2.4|bar|Abertura da Game Bar|UseNexusForGameBarEnabled|Feature|M'
 '2.5|effects|Efeitos visuais opcionais|VisualFXSetting,UserPreferencesMask|Feature|M'
 '2.5|transparency|Transpar~u00eancia|EnableTransparency|Feature|M'
 '2.5|fonts|Suaviza~u00e7~u00e3o de fontes|FontSmoothing|Feature|M'
 '2.6|widgets|Widgets|AllowNewsAndInterests|Win11|M'
 '2.6|copilot|Copilot e bot~u00e3o|TurnOffWindowsCopilot,ShowCopilotButton|Modern|M'
 '2.6|notifications|Notifica~u00e7~u00f5es globais|ToastEnabled|Feature|MI'
 '2.6|tips|Dicas e sugest~u00f5es|SubscribedContent-338389Enabled,SubscribedContent-310093Enabled,SubscribedContent-338393Enabled|Feature|B'
 '2.7|balanced|Plano Equilibrado|Plano|Feature|M'
 '2.7|fast|Inicializa~u00e7~u00e3o R~u00e1pida|HiberbootEnabled|Feature|MR'
 '2.8|diagnostics|Diagn~u00f3stico por edi~u00e7~u00e3o|AllowTelemetry|Edition|M'
 '2.8|tailored|Experi~u00eancias personalizadas|TailoredExperiencesWithDiagnosticDataEnabled|Feature|M'
 '2.8|ads|Identificador de publicidade|Enabled|Feature|M'
 '2.8|feedback|Solicita~u00e7~u00f5es de coment~u00e1rios|NumberOfSIUFInPeriod|Feature|M'
 '2.9|disk|Disco na tomada|6738e2c4-e8a5-4a42-b16a-e040e769756e|AC|M'
 '2.9|usb|Suspens~u00e3o seletiva USB na tomada|48e6b7a6-50f5-4782-a5d4-53bb8f07e226|AC|M'
 '2.9|pcie|PCIe Link State na tomada|ee12f906-d277-404b-b6da-e5fa1a576df5|AC|M'
 '3.1|activity|Publica~u00e7~u00e3o de atividades|PublishUserActivities|Feature|M'
 '3.1|consumer|Experi~u00eancias do consumidor|DisableWindowsConsumerFeatures|Policy|M'
 '3.1|wpbt|Pol~u00edtica WPBT|DisableWpbtExecution|Feature|AR'
 '3.1|explorer|Tipo de pasta no Explorador|FolderType|Feature|M'
 '3.1|endtask|Encerrar tarefa na barra|TaskbarEndTask|Modern|M'
 '3.1|location|Geolocaliza~u00e7~u00e3o|lfsvc|Service|MI'
 '3.1|service|Servi~u00e7o secund~u00e1rio individual|@Service|Service|AI'
 '3.1|cleanup|Limpeza opcional futura|@None|Deferred|AI'
 '4.1|policy|Pol~u00edtica de apps em segundo plano|LetAppsRunInBackground|Policy|M'
 '4.1|local|Prefer~u00eancia local de apps|GlobalUserDisabled|Feature|M'
 '4.2|update|Windows Update sob autoriza~u00e7~u00e3o|NoAutoUpdate,AUOptions,NoAutoRebootWithLoggedOnUsers|Policy|AI'
 '5.1|ipv4|DNS IPv4 por placa|IPv4|DNS|MI'
 '5.1|ipv6|DNS IPv6 por placa|IPv6|DNS|MI'
 '5.2|property|Propriedade Ethernet individual|@NIC|Driver|AI'
 '5.2|power|Energia da Ethernet|Energia|Driver|MI'
 '6.1|throttle|Limite de tr~u00e1fego|NetworkThrottlingIndex|Feature|AI'
 '6.2|response|Resposta do sistema|SystemResponsiveness|Feature|AI'
 '7.1|task|Tarefa de terceiros individual|@Task|Identity|AI'
 '7.2|task|Tarefa do Windows individual|@Task|Identity|AI'
 '8.1|hvci|Integridade da Mem~u00f3ria|Enabled|HVCI|ARI'
 '8.2|storage|Sensor de Armazenamento|01|Feature|M'
 '8.2|delivery|Otimiza~u00e7~u00e3o de Entrega|DODownloadMode|Feature|M'
 '8.2S|search|Windows Search|WSearch|Service|MI'
 '8.4|mouse|Mouse 6/11 e acelera~u00e7~u00e3o|MouseSensitivity,MouseSpeed,MouseThreshold1,MouseThreshold2|Feature|M'
 '8.4|keyboard|Repeti~u00e7~u00e3o do teclado|KeyboardDelay,KeyboardSpeed|Feature|M'
 '8.4|sticky|Teclas de ader~u00eancia|@StickyKeys|Feature|AI'
 '8.4|toggle|Teclas de altern~u00e2ncia|@ToggleKeys|Feature|AI'
 '8.4|filter|Teclas de filtragem|@Keyboard Response|Feature|AI'
 '8.4|hub|Energia de hub USB identificado|@USB|Hub|MI'
 '8.5|chrome|Pol~u00edtica de segundo plano do Chrome|@Chrome|Feature|M'
 '8.5|edge|Pol~u00edtica de segundo plano do Edge|@Edge|Feature|M'
 '8.6|diagtrack|Servi~u00e7o DiagTrack|DiagTrack|Service|MI'
 '8.7|trim|TRIM NTFS|NTFS|NTFS|M'
 '8.7|maintenance|Manuten~u00e7~u00e3o agendada do SSD|ScheduledDefrag|SSD|M'
 )
 $taken=@{}
 foreach($rule in $rules){
 $p,$slug,$title,$selector,$gate,$flags=$rule.Split('|')
 $names5=$selector.Split(',')
 $groups=[ordered]@{}
 $dynamic=$gate -in 'PCI','Driver','DNS','Hub','Identity' -or $slug -eq 'service'
 foreach($a in $pool){
 if($a.Id -cne $p){continue}
 $match=switch($selector){
 '@Service' {$a.Kind -eq 'Service' -and $a.Name -in $ManualServices}
 '@NIC' {$a.Kind -eq 'NIC' -and $Props.ContainsKey($a.Name)}
 '@Task' {$a.Kind -eq 'Task'}
 '@USB' {$a.Kind -eq 'USB'}
 '@Chrome' {$a.Name -eq 'BackgroundModeEnabled' -and $a.Path.EndsWith('\Google\Chrome')}
 '@Edge' {$a.Name -eq 'BackgroundModeEnabled' -and $a.Path.EndsWith('\Microsoft\Edge')}
 '@None' {$false}
 default {if($selector.StartsWith('@')){$a.Name -eq 'Flags' -and $a.Path.EndsWith('\'+$selector.Substring(1))}else{$a.Name -in $names5}}
 }
 if(!$match){continue}
 if($taken.ContainsKey($a.Key)){throw "Destino duplicado: $($a.Key)"}
 $taken[$a.Key]=$true
 $instance=''
 if($dynamic){
 $instance=switch($gate){
 'PCI' {($a.Path -split '\\Device Parameters\\')[0] -replace '^HKLM:\\SYSTEM\\CurrentControlSet\\Enum\\',''}
 'Identity' {$a.Path+$a.Name}
 'DNS' {$a.Path}
 'Driver' {$a.Path+'|'+$a.Name}
 default {$a.Name}
 }
 }
 if(!$groups.Contains($instance)){$groups[$instance]=@()}
 $groups[$instance]+=$a
 }
 if(!$groups.Count){$groups['']=@()}
 foreach($instance in $groups.Keys){
 $id="auto:$p/$slug"
 $label=$title
 if($instance){$id+='/'+[uri]::EscapeDataString($instance.ToUpperInvariant()).Replace('*','%2A').Replace('!','%21').Replace("'",'%27').Replace('(','%28').Replace(')','%29');$label+=' ~u2022 '+$instance}
 if(!$parents.Contains("auto:$p") -or $c.Children.Contains($id)){throw "Filho inv~u00e1lido: $id"}
 $expected=if($gate -eq 'PCI'){2}elseif($dynamic){1}else{$names5.Length}
 $risk=@{A='Alto';M='Moderado';B='Baixo'}[$flags.Substring(0,1)]
 $c.Children[$id]=[pscustomobject]@{Id=$id;Namespace='auto';ParentId=$p;Title=$label;Rule=$slug;Instance=$instance
 Prerequisites=$gate;Risk=$risk;Individual=($flags.Contains('I') -or $risk -eq 'Alto');Restart=$flags.Contains('R')
 Dependencies=@();Targets=$groups[$instance];Expected=$expected;Coverage=$null;Observations=@();State='N~u00e3o verificado';Origin='incerta';Reversible='requer hist~u00f3rico';Ready=$false}
 }
 }
 if($taken.Count -ne $pool.Count){throw "Destino sem inten~u00e7~u00e3o: $(@($pool|Where-Object {!$taken.ContainsKey($_.Key)}).Key -join ',')"}
 $c
}
function Test-OPT5Support($child,$a,$inv){
 $f=$inv.Facts[$a.Key]
 if(!$f -or $f.Exists -isnot [bool] -or !$f.Exists -or $f.Supported -isnot [bool] -or !$f.Supported -or $f.Managed -isnot [bool] -or $f.Managed -or $inv.Edition -notin 'Home','Pro' -or $inv.Build -lt 10240){return $false}
 $nic=$inv.Adapters[$a.Path]
 switch($child.Prerequisites){
 'Feature' {return $true}
 'Win11' {return $inv.Build -ge 22000}
 'Modern' {return $inv.Build -ge 22621}
 'Window' {return $inv.Build -ge 22621}
 'Policy' {return $inv.Edition -eq 'Pro'}
 'Edition' {return $a.Desired -eq [int]($inv.Edition -eq 'Home')}
 'HAGS' {return $inv.Build -ge 19041}
 'HVCI' {return $true}
 'PCI' {
 $card=$inv.Gpu[$child.Instance]
 return ($child.Instance -like 'PCI\*' -and $card.Dedicated -and $card.MSI -and $card.Priority)
 }
 'Service' {return $a.Kind -eq 'Service'}
 'AC' {
 $expectedScheme=if($inv.BalancedOnly){$balanced}else{$inv.Active}
 return ($a.Kind -eq 'AC' -and $expectedScheme -and $a.Path -eq $expectedScheme)
 }
 'DNS' {return ($nic.Eligible -and $nic[$a.Name] -eq $true)}
 'Driver' {
 if(!$nic.Ethernet -or !$nic.Eligible -or !$nic.Driver){return $false}
 if($a.Kind -eq 'PM'){return $nic.PM -eq $true}
 return ($nic.Properties.ContainsKey($a.Name) -and $nic.Properties[$a.Name] -eq $a.Desired)
 }
 'Identity' {return ($a.Path.StartsWith('\') -and $a.Path.EndsWith('\') -and $a.Name -notmatch '[\\/]' -and $inv.Tasks[$a.Path+$a.Name] -ceq $child.ParentId)}
 'Hub' {return ($a.Name -match '^USB\\.+_\d+$' -and $inv.Hub[$a.Name] -eq ($a.Name -replace '_\d+$',''))}
 'SSD' {return ($inv.Mapped -and $inv.Volume -eq 'C:' -and $inv.Disk -eq 'SSD' -and $inv.Tasks[$a.Path+$a.Name] -eq '8.7')}
 'NTFS' {return ($inv.Mapped -and $inv.Volume -eq 'C:' -and $inv.Disk -eq 'SSD' -and $inv.FileSystem -eq 'NTFS')}
 default {return $false}
 }
}
function Read-OPT5Child($child,$inv){
 $total=$child.Expected;$applicable=0;$verified=0;$met=0;$errors=0;$pending=0;$own=0;$undo=0;$unknown=0
 $observed=[Collections.Generic.List[object]]::new()
 foreach($a in $child.Targets){
 $o=[pscustomobject]@{Key=$a.Key;Actual=$null;Desired=(Get-OPTDesired $a);Status='Indispon~u00edvel';Origin='incerta';Reversible=$false}
 $observed.Add($o)
 try{
 if(!(Test-OPT5Support $child $a $inv) -or $model.Offline[(Get-OPTCycleKey $a)]){continue}
 $applicable++
 $f=$inv.Facts[$a.Key]
 if($f.Read -eq 'Error'){throw 'Leitura'}
 $o.Status='N~u00e3o verificado'
 if($f.Read -cne 'OK'){continue}
 $actual=Current $a;$o.Actual=$actual
 $rec=Read-OPTCycle $a
 if($rec.Pending){throw 'Pend~u00eancia'}
 $same=Equal $a $actual
 $runtime=$null
 if($child.Rule -in 'hags','hvci'){
 $runtime=$inv[$child.Prerequisites]
 if($runtime -isnot [bool] -or ($child.Rule -eq 'hags' -and $actual.Type -eq 'Absent')){continue}
 }
 $verified++
 if($rec -and $rec.Stack.Count -and $rec.Last -and (Equal $a $actual $rec.Last)){
 $o.Origin='pr~u00f3pria';$own++
 $e=Get-OPTEligibility $a
 if($e.Undo -or $e.Original){$o.Reversible=$true;$undo++}
 }elseif(!$rec -and $same){$o.Origin='preexistente'}else{$unknown++}
 if($f.Pending -or ($same -and $runtime -is [bool] -and $runtime -ne ($child.Rule -eq 'hags'))){$pending++;$o.Status='Rein~u00edcio pendente'}
 elseif($same){$met++;$o.Status='Aplicado'}
 else{$o.Status='N~u00e3o aplicado'}
 }catch{$errors++;$o.Status='Erro'}
 }
 $child.Coverage=[pscustomobject]@{Expected=$total;Applicable=$applicable;Verified=$verified;Matched=$met;Missing=($total-$child.Targets.Count);Unavailable=($child.Targets.Count-$applicable);Errors=$errors;Ratio="$met/$total"}
 $child.Observations=$observed.ToArray()
 $child.State=if($errors){'Erro'}elseif(!$applicable){'Indispon~u00edvel'}elseif(!$verified){'N~u00e3o verificado'}elseif($verified -ne $total){'Parcial'}elseif($pending){'Rein~u00edcio pendente'}elseif($met -eq $total){'Aplicado'}elseif($met){'Parcial'}else{'N~u00e3o aplicado'}
 $child.Origin=if($own -eq $total -and !$errors){'pr~u00f3pria'}elseif(!$unknown -and !$own -and $verified -eq $total){'preexistente'}else{'incerta'}
 $child.Reversible=if($undo -eq $total -and !$errors){'sim'}elseif($undo){'parcial'}elseif(!$verified -or $unknown -or $errors){'requer hist~u00f3rico'}else{'n~u00e3o'}
 $child.Ready=($verified -eq $total -and !$pending -and !$errors -and $child.Targets.Count -eq $total)
}
function Find-OPT5Targets($pool,$inv){
 if(!$simulation){throw '[BLOCKED]'}
 $resolved=@(foreach($a in $pool){
 if($a.Kind -eq 'AC' -and $inv.BalancedOnly){
 $copy=$a.PSObject.Copy()
 $copy.Path=$balanced
 $copy.Key="AC|$balanced|$($a.Name)"
 $copy
 }elseif($a.Id -eq '2.8' -and $a.Name -eq 'AllowTelemetry'){
 $copy=$a.PSObject.Copy()
 $copy.Desired=[int]($inv.Edition -eq 'Home')
 $copy
 }else{$a}
 })
 $c=Get-OPT5Catalog $resolved
 foreach($child in $c.Children.Values){
 if($child.Prerequisites -eq 'AC' -and $inv.BalancedOnly){
 $child.Dependencies=@('auto:2.7/balanced')
 }
 Read-OPT5Child $child $inv
 }
 $c
}
function New-OPT5Plan($c,$selection,$consent=@(),$recommendedOnly=$false){
 $wanted=@{};$direct=@{};$seen=@{};$blocked=@{};$chosen=@()
 $list=[Collections.Generic.List[object]]::new()
 if($recommendedOnly){$selection=@($c.Recommended.Keys)}
 if($consent -is [string]){$consent=@($consent)}
 foreach($key in $selection){
 if($key -isnot [string] -or !$key){throw 'Sele~u00e7~u00e3o inv~u00e1lida.'}
 if($c.Children.Contains($key)){$wanted[$key]=$true;$direct[$key]=$true}
 elseif(!$recommendedOnly -and $c.Parents.Contains($key)){
 foreach($ch in $c.Children.Values){if($ch.ParentId -eq $c.Parents[$key].ParentId){$wanted[$ch.Id]=$true}}
 }else{throw "ID autom~u00e1tico desconhecido: $key"}
 }
 foreach($ch in $c.Children.Values){
 $id=$ch.Id
 if(!$wanted[$id]){continue}
 if($ch.Prerequisites -eq 'AC' -and $wanted['auto:2.7/balanced'] -and $ch.Targets.Count -and $ch.Targets[0].Path -ne $balanced){
 $blocked[$id]='Confirme o plano de energia de destino';continue
 }
 if(!$ch.Ready){$blocked[$id]=$ch.State;continue}
 if($recommendedOnly -and ($ch.Risk -ne 'Baixo' -or $ch.Individual -or !$c.Recommended[$id])){$blocked[$id]='Sem autoriza~u00e7~u00e3o';continue}
 if($ch.Individual -and (!$direct[$id] -or $id -cnotin $consent)){$blocked[$id]='Consentimento individual';continue}
 if(@($ch.Dependencies|Where-Object {$_ -notin $chosen}).Count){$blocked[$id]='Depend~u00eancia pendente';continue}
 $chosen+=$id
 foreach($a in $ch.Targets){
 $k=Get-OPTCycleKey $a
 if($seen.ContainsKey($k)){continue}
 $seen[$k]=$true
 $o=$ch.Observations|Where-Object Key -eq $a.Key
 if($o.Status -eq 'Aplicado'){continue}
 $list.Add([pscustomobject]@{ChildId=$id;Key=$k;Before=$o.Actual;After=$o.Desired;Action=$a;Restart=$ch.Restart})
 }
 }
 [pscustomobject]@{Selected=$chosen;Blocked=$blocked;Actions=$list.ToArray()}
}
function Invoke-OPT5Plan($plan,$point){
 if(!$simulation -or $model.Active -or $shared.Cancel -or $shared.Closing){throw '[BLOCKED] Plano indispon~u00edvel.'}
 if(!$plan.Actions.Count){return}
 foreach($row in $plan.Actions){
 if(!(Equal $row.Action (Current $row.Action) $row.Before) -or !(Equal $row.Action (Get-OPTDesired $row.Action) $row.After)){throw '[STALE] Atualize a descoberta.'}
 }
 Invoke-OPTCycleBatch @{Mode='Apply';Point=[bool]$point} @($plan.Actions|ForEach-Object {$_.Action})
}
function Test-OPT5($pool){
 $outer=$shared
 $shared=[hashtable]::Synchronized(@{})
 $model=[hashtable]::Synchronized(@{Values=@{};Point=$false})
 $report=[Collections.Generic.List[object]]::new()
 Initialize-OPTCycles
 $checks=[Collections.Generic.List[string]]::new()
 function Assert5($name,$ok){
 if(!$ok){throw "Etapa 05 / $name"}
 $checks.Add($name)
 }
 function Seed5($a,$value){
 $model.Values[(Get-OPTCycleKey $a)]=[pscustomobject]@{Id=$a.Id;Kind=$a.Kind;State=$value}
 }
 $inv=New-OPT5Inventory $pool
 $c=Find-OPT5Targets $pool $inv
 $kids=$c.Children
 $all=@($kids.Values)
 Assert5 'Pais' ($c.Parents.Count -eq 24 -and @($all.ParentId|Sort-Object -Unique).Count -eq 24 -and '5.3' -notin $all.ParentId)
 Assert5 'Namespace' ($c.Assisted.Count -eq 4 -and $c.Guides.Count -eq 17 -and 'assist:Start' -in $c.Assisted -and 'guide:5.3' -notin $c.Guides -and @($all|Where-Object {$_.Namespace -ne 'auto' -or !$_.Title -or !$_.Risk -or !$_.Prerequisites}).Count -eq 0)
 $keys5=@($all.Id)+@($c.Parents.Keys)+$c.Assisted+$c.Guides
 Assert5 'Unicidade' (@($keys5|Sort-Object -Unique).Count -eq $keys5.Count -and @($all.Targets|Where-Object {$_}).Count -eq $pool.Count)
 Assert5 'Aliases' ($c.Aliases['8.2 (WSearch)'] -ceq '8.2S' -and $c.Aliases['WSearch'] -ceq '8.2S' -and !$c.Aliases.ContainsKey('8.2') -and $kids['auto:8.2S/search'].Targets[0].Name -ceq 'WSearch')
 Assert5 'Leitura' ((Resolve-OPT5ReadId $c 'WSearch') -ceq '8.2S' -and (Resolve-OPT5ReadId $c '8.2') -ceq '8.2')
 $empty=New-OPT5Plan $c @()
 Invoke-OPT5Plan $empty $false
 Assert5 'Vazio' (!$empty.Actions.Count -and !$model.Writes -and !$model.Batches.Count)
 $bad=$false
 try{$null=New-OPT5Plan $c @('auto:8.5','assist:Start')}catch{$bad=$true}
 Assert5 'Isolamento' ($bad -and !$model.Writes)
 $mouse=$kids['auto:8.4/mouse']
 $mp=New-OPT5Plan $c @($mouse.Id)
 Assert5 'Mouse' ($mp.Actions.Count -eq 4 -and ($mp.Actions.Action.Name -join ',') -eq 'MouseSensitivity,MouseSpeed,MouseThreshold1,MouseThreshold2' -and ($mp.Actions.After.Value -join ',') -eq '10,0,0,0')
 $win=New-OPT5Plan $c @('auto:2.1/window')
 Assert5 'Janela' ($win.Actions.Count -eq 1 -and $win.Actions[0].Action.Name -eq 'DirectXUserGlobalSettings' -and $win.Actions[0].After.Value -match 'SwapEffectUpgradeEnable=1')
 $both=New-OPT5Plan $c @('auto:8.5','auto:8.5/chrome','auto:8.5/chrome')
 Assert5 'Sobreposi~u00e7~u00e3o' ($both.Actions.Count -eq 2 -and @($both.Actions|Where-Object {$_.Action.Name -ne 'BackgroundModeEnabled' -or $_.After.Value -ne 0 -or $_.Action.Path -notmatch '\\(Chrome|Edge)$'}).Count -eq 0)
 $multi=New-OPT5Plan $c @('auto:2.6/tips','auto:8.2/delivery')
 Assert5 'M~u00faltipla' ($multi.Actions.Count -eq 4 -and 'ToastEnabled' -notin $multi.Actions.Action.Name -and 'DODownloadMode' -in $multi.Actions.Action.Name)
 $parent=New-OPT5Plan $c @('auto:8.4') @('auto:8.4/sticky')
 Assert5 'Acessibilidade' ($parent.Actions.Count -eq 6 -and 'Flags' -notin $parent.Actions.Action.Name -and $parent.Blocked.Count -eq 4)
 $one=New-OPT5Plan $c @('auto:8.4/filter') @('auto:8.4/filter')
 Assert5 'Consentimento' ($one.Actions.Count -eq 1 -and $one.Actions[0].Action.Path.EndsWith('\Keyboard Response') -and $one.Actions[0].After.Value -eq '122')
 $safe=New-OPT5Plan $c @('auto:8.1','auto:7.1','auto:7.2','auto:4.2','auto:3.1/cleanup')
 Assert5 'Sens~u00edveis' (!$safe.Actions.Count -and $safe.Blocked.Count -eq 5)
 $rec5=New-OPT5Plan $c @('auto:8.1/hvci') @('auto:8.1/hvci') $true
 Assert5 'Positiva' (!$c.Recommended.Count -and !$rec5.Actions.Count -and !$rec5.Selected.Count)
 $alt=New-OPT5Inventory $pool
 $alt.BalancedOnly=$true;$alt.Edition='Home'
 $altCatalog=Find-OPT5Targets $pool $alt
 Assert5 'Diagn~u00f3stico' ($altCatalog.Children['auto:2.8/diagnostics'].Targets[0].Desired -eq 1 -and $kids['auto:2.8/diagnostics'].Targets[0].Desired -eq 0)
 $disk=$altCatalog.Children['auto:2.9/disk']
 $dep=New-OPT5Plan $altCatalog @($disk.Id)
 Assert5 'Depend~u00eancia' (!$dep.Actions.Count -and $dep.Blocked[$disk.Id] -eq 'Depend~u00eancia pendente')
 $dep=New-OPT5Plan $altCatalog @($disk.Id,'auto:2.7/balanced')
 Assert5 'OrdemAC' (($dep.Actions.Action.Kind -join ',') -eq 'Plan,AC' -and $dep.Actions[1].After.Value -eq 0)
 $h=$kids['auto:2.1/hags']
 Assert5 'HagsAusente' ($h.State -eq 'N~u00e3o verificado' -and !$h.Ready)
 $hv=$kids['auto:8.1/hvci']
 Seed5 $hv.Targets[0] (Get-OPTDesired $hv.Targets[0])
 Read-OPT5Child $hv $inv
 Assert5 'Execu~u00e7~u00e3oHVCI' ($hv.State -eq 'Rein~u00edcio pendente' -and !$hv.Ready)
 $inv.HVCI=$null
 Read-OPT5Child $hv $inv
 Assert5 'SemRuntime' ($hv.State -eq 'N~u00e3o verificado')
 $a=$mouse.Targets[0]
 Assert5 'Inicial' ($mouse.State -eq 'N~u00e3o aplicado')
 Seed5 $a (Get-OPTDesired $a)
 Read-OPT5Child $mouse $inv
 Assert5 'Parcial' ($mouse.State -eq 'Parcial' -and $mouse.Coverage.Ratio -eq '1/4')
 $stale=$false
 try{Invoke-OPT5Plan $mp $false}catch{$stale=$_.Exception.Message -like '*STALE*'}
 Assert5 'Obsoleto' ($stale -and !$model.Writes)
 $inv.Facts[$a.Key].Read='Error'
 Read-OPT5Child $mouse $inv
 Assert5 'Erro' ($mouse.State -eq 'Erro' -and !$mouse.Ready)
 $inv.Facts[$a.Key].Read='OK'
 foreach($q in $mouse.Targets){Seed5 $q (Get-OPTDesired $q)}
 Read-OPT5Child $mouse $inv
 Assert5 'Preexistente' ($mouse.State -eq 'Aplicado' -and $mouse.Origin -eq 'preexistente' -and $mouse.Reversible -eq 'n~u00e3o' -and !(New-OPT5Plan $c @($mouse.Id)).Actions.Count)
 $inv.Facts[$a.Key].Exists=$false
 Read-OPT5Child $mouse $inv
 Assert5 'Cobertura' ($mouse.State -eq 'Parcial' -and $mouse.Coverage.Ratio -eq '3/4' -and !$mouse.Ready)
 $mouse.Targets=@()
 Read-OPT5Child $mouse $inv
 Assert5 'Zero' ($mouse.State -eq 'Indispon~u00edvel' -and $mouse.Coverage.Missing -eq 4)
 $update=$kids['auto:4.2/update']
 $au=$update.Targets|Where-Object Name -eq AUOptions
 Seed5 $au ([pscustomobject]@{Type='DWord';Value=4;Extra=''})
 Read-OPT5Child $update $inv
 Assert5 'AUOptions' ($au.Desired -eq 2 -and $update.State -eq 'N~u00e3o aplicado')
 $inv.Facts[$au.Key].Managed=$true
 Read-OPT5Child $update $inv
 Assert5 'Administrada' (!$update.Ready -and !(New-OPT5Plan $c @($update.Id) @($update.Id)).Actions.Count)
 $inv.Edition='Home'
 $policy=$kids['auto:4.1/policy']
 Read-OPT5Child $policy $inv
 Assert5 'Home' ($policy.State -eq 'Indispon~u00edvel')
 $inv.Build=19045
 $end=$kids['auto:3.1/endtask']
 Read-OPT5Child $end $inv
 Assert5 'Build' (!$end.Ready)
 $inv.Disk='Unspecified'
 $trim=$kids['auto:8.7/trim']
 Read-OPT5Child $trim $inv
 Assert5 'SSD' (!$trim.Ready)
 $gpu5=$all|Where-Object Rule -eq gpu
 $inv.Gpu[$gpu5.Instance].MSI=$false
 Read-OPT5Child $gpu5 $inv
 Assert5 'GPU' (!$gpu5.Ready -and ($gpu5.Targets.Desired -join ',') -eq '1,3')
 $dns=@($all|Where-Object ParentId -eq '5.1')
 $v6=$dns|Where-Object Rule -eq ipv6|Select-Object -First 1
 $sel=New-OPT5Plan $c @($v6.Id) @($v6.Id)
 Assert5 'IPv6' ($dns.Count -eq 4 -and $sel.Actions.Count -eq 1 -and $sel.Actions[0].Action.Name -eq 'IPv6' -and $sel.Actions[0].After.Value -eq '2606:4700:4700::1111,2606:4700:4700::1001')
 $inv.Adapters[$v6.Instance].IPv6=$false
 Read-OPT5Child $v6 $inv
 Assert5 'Placa' (!$v6.Ready)
 $prop=$all|Where-Object Rule -eq property|Select-Object -First 1
 $inv.Adapters[$prop.Targets[0].Path].Properties.Remove($prop.Targets[0].Name)
 Read-OPT5Child $prop $inv
 Assert5 'Driver' (!$prop.Ready)
 $task5=$all|Where-Object ParentId -eq '7.1'
 $explicit=New-OPT5Plan $c @($task5.Id) @($task5.Id)
 Assert5 'Candidata' ($explicit.Actions.Count -eq 1 -and $explicit.Actions[0].Action.Path -eq '\' -and $explicit.Actions[0].Action.Name -ceq 'OneDriveFixture' -and $explicit.Actions[0].After.Value -eq $false)
 $inv.Tasks=@{'\Outra\OneDriveFixture'='7.1'}
 Read-OPT5Child $task5 $inv
 Assert5 'Tarefa' (!$task5.Ready -and $task5.Instance -eq '\OneDriveFixture')
 $hub=$all|Where-Object Rule -eq hub
 $inv.Hub.Clear()
 Read-OPT5Child $hub $inv
 Assert5 'Hub' ($hub.State -eq 'Indispon~u00edvel' -and !$hub.Coverage.Errors)
 $model.Values.Clear()
 Invoke-OPT5Plan $both $false
 $chrome=$kids['auto:8.5/chrome']
 Read-OPT5Child $chrome $inv
 Assert5 'Execu~u00e7~u00e3o' ($model.Writes -eq 2 -and $model.Values.Count -eq 2 -and $chrome.State -eq 'Aplicado' -and $chrome.Origin -eq 'pr~u00f3pria' -and $chrome.Reversible -eq 'sim')
 Invoke-OPTCycleBatch @{Mode='Undo';Target='8.5'} @()
 Assert5 'Revers~u00e3o' (!$model.Values.Count -and $model.Writes -eq 4)
 $inv=New-OPT5Inventory $pool
 $c=Find-OPT5Targets $pool $inv
 $m5=$c.Children['auto:8.4/mouse']
 $fresh=New-OPT5Plan $c @($m5.Id)
 $shared.Cancel=$true
 $denied=$false
 try{Invoke-OPT5Plan $fresh $false}catch{$denied=$true}
 Assert5 'Cancelamento' ($denied -and $model.Writes -eq 4)
 $shared.Cancel=$false
 Seed5 $m5.Targets[0] (Get-OPTDesired $m5.Targets[0])
 Read-OPT5Child $m5 $inv
 $part=New-OPT5Plan $c @($m5.Id)
 Invoke-OPT5Plan $part $false
 Read-OPT5Child $m5 $inv
 Assert5 'AutoriaMista' ($part.Actions.Count -eq 3 -and $m5.State -eq 'Aplicado' -and $m5.Origin -eq 'incerta' -and $m5.Reversible -eq 'parcial')
 $new5=New-OPT5Inventory $pool
 $verified5=Find-OPT5Targets $pool $new5
 $kids5=$verified5.Children
 $ether=@($kids5.Values|Where-Object Rule -eq property)
 Assert5 'IdentidadeNIC' ($ether.Count -eq $Props.Count -and @($ether|Where-Object {$_.Id.Contains('*')}).Count -eq 0 -and @($ether|Where-Object {$_.Id.Contains('%2A')}).Count -gt 0)
 $new5.Mapped=$false
 $maint=$kids5['auto:8.7/maintenance']
 Read-OPT5Child $maint $new5
 Assert5 'Volume' (!$maint.Ready -and $maint.State -eq 'Indispon~u00edvel')
 $nic5=$kids5.Values|Where-Object Rule -eq power
 $new5.Adapters[$nic5.Targets[0].Path].PM=$false
 Read-OPT5Child $nic5 $new5
 Assert5 'EnergiaNIC' (!$nic5.Ready)
 $dvr=New-OPT5Plan $verified5 @('auto:2.4/capture')
 Assert5 'Captura' ($dvr.Actions.Count -eq 3 -and ($dvr.Actions.Action.Name -join ',') -ceq 'GameDVR_Enabled,AppCaptureEnabled,AllowGameDVR')
 $services5=New-OPT5Plan $verified5 @('auto:3.1')
 Assert5 'Servi~u00e7os' ('Service' -notin $services5.Actions.Action.Kind -and $services5.Blocked.ContainsKey('auto:3.1/cleanup'))
 $new5.HAGS=$true
 $hh=$kids5['auto:2.1/hags']
 Seed5 $hh.Targets[0] (Get-OPTDesired $hh.Targets[0])
 Read-OPT5Child $hh $new5
 Assert5 'HagsAtivo' ($hh.State -eq 'Aplicado' -and $hh.Origin -eq 'preexistente')
 $outer.Checks5=$checks.ToArray()
}

function Invoke-Synthetic {
 if(!$model){throw 'Modelo de simula~u00e7~u00e3o ausente.'}
 Initialize-OPTCycles
 if($job.Mode -eq 'Recover' -and !$job.Decision -and $model.Active){
 $image=Export-OPTSession
 $rebuilt=Import-OPTSession $image
 foreach($field in $rebuilt.psbase.Keys){$model[$field]=$rebuilt[$field]}
 $model.Challenge=$null
 }
 Sync-OPTCycles
 if(!$model.Active -and $shared.Reconciled -and $job.Mode -eq 'Recover'){$job=@{Mode='Scan'}}
 if($model.Active -and $job.Mode -notin 'Scan','Recover'){
 Note 'Pulado' 'Revise o lote interrompido em In~u00edcio antes de iniciar outra opera~u00e7~u00e3o.'
 $job=@{Mode='Scan'}
 }
 if($job.Mode -eq 'Scan'){$model.Challenge=$null}
 if($shared.Reconciled -and $job.Mode -notin 'Scan','Recover'){
 Note 'Pulado' 'Hist~u00f3rico reconciliado. Revise o estado antes de uma nova opera~u00e7~u00e3o.'
 $job=@{Mode='Scan'}
 }
 $shared.Stage='Simula~u00e7~u00e3o'
 $shared.HW=@{CPU='AMD Ryzen 7 5800X3D (teste)';Socket='AM4';GPU='AMD Radeon RX 7800 XT (teste)';OS='Windows 11 Pro (teste)';Form='Desktop';Disk='SSD';Network='Ethernet + Wi-Fi (teste)';Ram=32;Free=20;Total=1000;Available=640}
 $os=@{Caption='Windows 11 Pro';OperatingSystemSKU=48;BuildNumber=22631}
 $gpus=@(@{PNPDeviceID='PCI\VEN_1002&DEV_747E\SIMULADO';Name='Radeon RX 7800 XT'})
 $nets=@(@{Name='Ethernet';InterfaceGuid='11111111-1111-1111-1111-111111111111';PhysicalMediaType='802.3';ifType=6},@{Name='Wi-Fi';InterfaceGuid='22222222-2222-2222-2222-222222222222';PhysicalMediaType='802.11';ifType=71})
 $services=@{};foreach($n in $ManualServices){$services[$n]=$true}
 $active=$balanced;$diskType='SSD'
 $targets=@(@{Id='7.1';Path='\';Name='OneDriveFixture'},@{Id='7.2';Path='\Microsoft\Windows\Application Experience\';Name='Microsoft Compatibility Appraiser'})
 function ReadReg($path,$name){
 Current ([pscustomobject]@{Kind='Reg';Path=$path;Name=$name})
 }
 function Get-NetAdapterAdvancedProperty($Name,[switch]$AllProperties){foreach($key in $Props.Keys){[pscustomobject]@{RegistryKeyword=$key}}}
 function Get-CimInstance($ClassName,$Namespace,$ErrorAction){
 if($ClassName -eq 'Win32_USBHub'){[pscustomobject]@{DeviceID='USB\SIMULADO'}}
 elseif($ClassName -eq 'MSPower_DeviceEnable'){[pscustomobject]@{InstanceName='USB\SIMULADO_0';Enable=$true}}
 else{throw "Depend~u00eancia sint~u00e9tica n~u00e3o prevista: $ClassName"}
 }
 $originalJob=$job;$job=@{Mode='Scan';Items=@()}
 Build
 $catalog=$actions.ToArray();$actions.Clear();$job=$originalJob
 if($job.Mode -eq 'Catalog'){
 $facts5=New-OPT5Inventory $catalog
 $shared.Catalog5=Find-OPT5Targets $catalog $facts5
 $shared.Plan5=New-OPT5Plan $shared.Catalog5 $job.Selection $job.Consent $job.RecommendedOnly
 if($job.Execute -is [bool] -and $job.Execute){
 Invoke-OPT5Plan $shared.Plan5 $job.Point
 $shared.Catalog5=Find-OPT5Targets $catalog $facts5
 }
 return
 }
 if($job.CheckBackup){Test-OPT5 $catalog}
 if($job.CheckBackup){Test-OPTBackupCases $catalog;Test-OPTCycles $catalog;Test-OPTRevision $catalog;Test-OPTPoints $catalog}
 $shared.Plan=@()
 switch($job.Mode){
 'Recover' {Resolve-OPTBatch $job}
 'Scan' {}
 'Apply' {
 if($job.Items){
 $selected=@($job.Items|Select-Object -Unique)
 if(@($selected|Where-Object {$_ -notin $ids}).Count){throw 'ID n~u00e3o reconhecido.'}
 foreach($a in $catalog){if($a.Id -in $selected){$actions.Add($a)}}
 }elseif($job.Game -and ($job.Layer -or $job.Qos)){
 if($job.Layer){Reg "Jogo $($job.Game)" $layers $job.Game '~ DISABLEDXMAXIMIZEDWINDOWEDMODE' String}
 if($job.Qos){Op "Jogo $($job.Game)" QoS $job.Game 'OPTManager_QoS_JogoTeste.exe' $true}
 }elseif($job.Pbo -and $job.PboAction -in 'Once','Schedule'){
 if([string]$job.Offset -notmatch '^-(?:[5-9]|[12]\d|30)$'){throw 'Offset inv~u00e1lido.'}
 Op 'PBO' PboOffset '' 'Offset' ([int]$job.Offset)
 if($job.PboAction -eq 'Schedule'){Op 'PBO' PBO $job.Pbo $pbo $true String $job.Offset}
 }elseif($job.Startup){
 foreach($item in $job.Startup){Reg 'Inicializa~u00e7~u00e3o' $item.Path $item.Name '3,0,0,0,0,0,0,0,0,0,0,0' Binary}
 }
 if($actions.Count){
 Invoke-OPTCycleBatch $job ($actions.ToArray())
 if($job.Items -contains '3.1'){Note 'Pulado' 'Limpeza apenas prevista: nenhum arquivo foi exclu~u00eddo.'}
 }else{Note 'Pulado' 'Nenhuma a~u00e7~u00e3o selecionada.'}
 $shared.Plan=$actions.ToArray()
 }
 'Undo' {
 Invoke-OPTCycleBatch $job @()
 }
 'Point' {Checkpoint}
 'Download' {Note 'OK' 'Download simulado; nenhum arquivo foi criado.'}
 'PboRemove' {Invoke-OPTCycleBatch @{Mode='Undo';Original=$true;Target='PBO';Kind='PBO';Decision=$job.Decision;Signature=$job.Signature;Proposal=$job.Proposal} @()}
 'PboReset' {Invoke-OPTCycleBatch @{Mode='Undo';Original=$true;Target='PBO';Decision=$job.Decision;Signature=$job.Signature;Proposal=$job.Proposal} @()}
 default {throw 'Modo de teste desconhecido.'}
 }
 $status=@{}
 foreach($id in $ids){
 $group=@($catalog|Where-Object Id -eq $id)
 $missing=@($group|Where-Object {!(Equal $_ (Current $_))})
 $status[$id]=if(!$group.Count){'Indispon~u00edvel'}elseif(!$missing.Count){'Aplicado'}else{'Padr~u00e3o'}
 }
 $shared.Status=$status
 $shared.Starts=@(foreach($n in 'ProgramaTeste','ProgramaInativo'){
 $path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run'
 $value=ReadReg $path $n
 [pscustomobject]@{Path=$path;Name=$n;Label=$n;Off=($n -eq 'ProgramaInativo' -or ($value.Type -eq 'Binary' -and $value.Value[0] -eq 3))}
 })
 $shared.Games=@(foreach($group in @($model.Values.Values|Where-Object Id -like 'Jogo *'|Group-Object Id)){
 [pscustomobject]@{Label=$group.Name.Substring(5);Target=$group.Name;Layer=($group.Group.Kind -contains 'Reg');Qos=($group.Group.Kind -contains 'QoS')}
 })
 Publish-OPTEligibility
}
if($job.Mode -eq 'Scan' -and $job.PointQuery){
 $shared.Stage='Consultando pontos de restaura~u00e7~u00e3o'
 $shared.Ticket=$job.Ticket
 $locked=$false
 try{
 if($simulation){
 $locked=[Threading.Monitor]::TryEnter($model.SyncRoot,0)
 if(!$locked){throw '[BUSY] Sess~u00e3o ocupada.'}
 }
 $shared.History=Read-OPTPoints
 }catch{$shared.History=New-OPTPointFailure Failed}
 finally{if($locked){[Threading.Monitor]::Exit($model.SyncRoot)}}
 return
}
if($simulation){
 $locked=$false
 try{
 $locked=[Threading.Monitor]::TryEnter($model.SyncRoot,0)
 if(!$locked){throw '[BUSY] Sess~u00e3o ocupada.'}
 Invoke-Synthetic
 }catch{
 Note Falha $_.Exception.Message;$shared.Failed=$true
 if($locked){
 try{Assert-OPTSession;Publish-OPTEligibility}catch{Note 'Falha' $_.Exception.Message;$shared.CanUndo=@{};$shared.CanOriginal=@{};$shared.Recovery=$null}
 }
 }
 finally{if($locked){[Threading.Monitor]::Exit($model.SyncRoot)};$shared.Report=$report.ToArray()}
 return
}
try{
 $shared.Stage='Lendo o sistema'
 if($dir -ine 'C:\OPTManager-backup'){throw 'Raiz externa recusada.'}
 if($job.Mode -eq 'Download'){
 $folder=(New-Object -ComObject Shell.Application).NameSpace('shell:Downloads').Self.Path
 $zip=Join-Path $folder 'PBO2-Tuner.zip'
 if(Test-Path -LiteralPath $zip){$zip=Join-Path $folder "PBO2-Tuner-$([guid]::NewGuid()).zip"}
 Invoke-WebRequest -UseBasicParsing -Uri 'https://github.com/GuizinWall/OPTManager/releases/download/assets/PBO2-Tuner.zip' -OutFile $zip
 Start-Process explorer.exe "/select,`"$zip`""
 $shared.Download=$true
 Note 'OK' $zip
 return
 }
 if($job.Mode -ne 'Scan'){Add-Content -LiteralPath $log -Encoding UTF8 -Value "$(Get-Date -Format s) ~u2022 $($job.Mode)"}
 if($job.Mode -eq 'Point'){$shared.Stage='Criando ponto de restaura~u00e7~u00e3o';Checkpoint;return}
 $cpu=Get-CimInstance Win32_Processor|Select-Object -First 1
 $os=Get-CimInstance Win32_OperatingSystem
 $pc=Get-CimInstance Win32_ComputerSystem
 $socket='Outro'
 if($cpu.Name -match 'Intel.*Core'){$socket='Intel Core'}
 elseif($cpu.Name -match 'Ryzen'){
 $socket='Ryzen'
 if($cpu.SocketDesignation -match 'AM[45]'){$socket=$matches[0].ToUpper()}
 elseif($pc.PCSystemType -ne 2 -and $cpu.Name -match 'Ryzen\s+[3579]\s+([1-5789])\d{3}(X3D|XT|X|G|GE|F|GT)?\s*(?:$|with|Processor|\d+-Core)'){$socket=if([int]$matches[1] -ge 7){'AM5'}else{'AM4'}}
 }
 $gpus=@(Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue | Where-Object {TestDedicatedGpu $_})
 $nets=@(Get-NetAdapter -Physical -ErrorAction SilentlyContinue|Where-Object {$_.Status -eq 'Up' -and ($_.PhysicalMediaType -match '802\.3|802\.11' -or $_.ifType -in 6,71 -or $_.InterfaceDescription -match 'Wi-Fi|Wireless|Ethernet')})
 $diskType='Indeterminado'
 try{
 $disk=Get-Partition -DriveLetter C|Get-Disk
 $media=Get-PhysicalDisk|Where-Object DeviceId -eq $disk.Number|Select-Object -First 1
 if($media.MediaType -eq 'SSD' -or $disk.BusType -eq 'NVMe'){$diskType='SSD'}elseif($media.MediaType -eq 'HDD'){$diskType='HD'}
 }catch{}
 $services=@{}
 foreach($s in (Get-Service -ErrorAction SilentlyContinue)){$services[$s.Name]=$true}
 $active=$null
 try{$active=Plan}catch{Note 'Falha' "$_"}
 $gpuNames=foreach($gpu in $gpus){
 $family=if($gpu.Name -match 'RX\s*([679])\d{3}'){"RX $($matches[1])000"}elseif($gpu.Name -match 'RTX'){'NVIDIA RTX'}else{''}
 if($family){"$($gpu.Name) ~u2022 $family"}else{$gpu.Name}
 }
 $shared.HW=@{CPU=$cpu.Name;Socket=$socket;GPU=($gpuNames -join ' + ');OS=$os.Caption;Form=$(if($pc.PCSystemType -eq 2){'Notebook'}else{'Desktop'});Disk=$diskType;Network=($nets.Name -join ', ');Ram=$os.TotalVisibleMemorySize/1MB;Free=$os.FreePhysicalMemory/1MB}
 $targets=@()
 try{$targets=@(GetTaskTargets)}catch{Note 'Pulado' "Tarefas indispon~u00edveis ~u2022 $_"}
 # Mutable operation state remains isolated from the validated read-only history.
 $db=[pscustomobject]@{Entries=@()}
 if($job.Mode -eq 'PboRemove'){
 Remove-PboSchedule
 }elseif($job.Mode -eq 'PboReset'){
 $null=Invoke-PboOffset $job.Pbo 0
 Remove-PboSchedule
 }else{
 if($job.Mode -eq 'Undo'){
 $shared.Stage='Restaurando o backup'
 $list=@($db.Entries|Where-Object {$_.Live -and (!$job.Target -or $_.Id -eq $job.Target)})
 [array]::Reverse($list)
 if(!$list.Count){Note 'Pulado' 'Nenhuma altera~u00e7~u00e3o registrada para reverter.'}
 foreach($a in $list){Execute $a $true}
 }elseif($job.Mode -eq 'Apply'){
 if($job.Point){$shared.Stage='Criando ponto de restaura~u00e7~u00e3o';Checkpoint}
 $shared.Stage='Aplicando ajustes'
 if($job.Items -contains '3.1'){
 $missing=@($ManualServices|Where-Object {!$services.ContainsKey($_)})
 if($missing.Count){Note 'Pulado' "3.1 ~u2022 servi~u00e7os ausentes ~u2022 $($missing -join ', ')"}
 }
 if($job.Items -contains '8.4' -and !(Get-CimInstance -Namespace root\wmi -ClassName MSPower_DeviceEnable -ErrorAction SilentlyContinue)){Note 'Pulado' '8.4 ~u2022 gerenciamento de energia USB indispon~u00edvel'}
 if($job.Game){
 $game=$job.Game
 if($job.Layer){
 $p=$layers
 $val=[string](ReadReg $p $game).Value
 if($val -notmatch 'DISABLEDXMAXIMIZEDWINDOWEDMODE'){
 if(!$val){$val='~'}
 $val+=' DISABLEDXMAXIMIZEDWINDOWEDMODE'
 }
 Reg "Jogo $game" $p $game $val String
 }
 if($job.Qos){Op "Jogo $game" QoS $game "OPTManager_QoS_$(Split-Path $game -Leaf)" $true}
 }elseif($job.Pbo){
 if($job.PboAction -eq 'Once'){$null=Invoke-PboOffset $job.Pbo ([int]$job.Offset)}
 elseif($job.PboAction -eq 'Schedule'){Op 'PBO' PBO $job.Pbo $pbo $true String $job.Offset}
 else{throw 'A~u00e7~u00e3o PBO2 inv~u00e1lida.'}
 }
 elseif($job.Startup){
 foreach($item in $job.Startup){Reg 'Inicializa~u00e7~u00e3o' $item.Path $item.Name '3,0,0,0,0,0,0,0,0,0,0,0' Binary}
 }else{
 Build
 foreach($id in $job.Items){if($actions.Id -notcontains $id){Note 'Pulado' "$id ~u2022 sem dispositivo ou tarefa compat~u00edvel"}}
 }
 foreach($a in $actions){if(!$job.Items -or $job.Items -contains $a.Id){Execute $a $false}}
 if($job.Items -contains '3.1'){
 foreach($folder in @($env:TEMP,"$env:SystemRoot\Temp")|Select-Object -Unique){
 if($folder -and (Split-Path $folder -Leaf) -match '^(Temp|Tmp)$' -and !( (Get-Item -LiteralPath $folder).Attributes -band [IO.FileAttributes]::ReparsePoint)){CleanTemp $folder}
 }
 }
 }
 $shared.Stage='Verificando configura~u00e7~u00f5es'
 }
 $record=$null;$historyFailed=$false
 try{$shared.Starts=@(Startup)}catch{Note 'Pulado' "Inicializa~u00e7~u00e3o ~u2022 $_";$shared.Starts=@()}
 $actions.Clear()
 $job.Mode='Scan'
 $job.Items=@()
 try{$active=Plan}catch{}
 try{Build}catch{Note 'Pulado' "Cat~u00e1logo parcial: $($_.Exception.Message)"}
 try{
 if(Test-Path -LiteralPath $dir -ErrorAction Stop){
 $origin=@{Root=$dir;Names=@{};Sid=$sid;PC=$env:COMPUTERNAME}
 $record=ReadOriginal $origin ($actions.ToArray())
 $format=if($record.Legacy){'legado v1'}else{'v1'}
 $journalCount=if($record.Journal){$record.Journal.Entries.Count}else{'ausente'}
 Note 'Pulado' "Backup $format em somente leitura. Original: $($record.Snapshot.Entries.Count). Di~u00e1rio: $journalCount. Origem sem comprova~u00e7~u00e3o independente."
 if($record.Isolated.Count){Note 'Pulado' "Recursos isolados ou indispon~u00edveis: $($record.Isolated.Count)."}
 foreach($place in $record.Isolated.Values){if($place -is [string]){Note 'Pulado' "[OFFLINE] $place - recurso indispon~u00edvel no cat~u00e1logo atual."}}
 }
 }catch{$historyFailed=$true;$record=$null;Note 'Pulado' "Backup isolado, somente leitura: $($_.Exception.Message)"}
 $shared.Games=@(GetGameInventory $record $historyFailed)
 $status=@{}
 foreach($id in $ids){
 $group=@($actions|Where-Object Id -eq $id)
 $status[$id]=if($group.Count){'Aplicado'}else{'Indispon~u00edvel'}
 foreach($a in $group){
 try{if(!(Equal $a (Current $a))){$status[$id]='Padr~u00e3o';break}}catch{$status[$id]='Indispon~u00edvel';break}
 }
 }
 $shared.Status=$status
}catch{Note 'Falha' "$($shared.Stage) ~u2022 $_ ~u2022 linha $($_.InvocationInfo.ScriptLineNumber)"}
finally{$shared.Report=$report.ToArray()}
}
$xaml=@"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml" Title="OPTManager" Width="960" Height="720" MinWidth="780" MinHeight="520" WindowStartupLocation="CenterScreen" FontFamily="Segoe UI" FontSize="14" Foreground="#F8FAFC" Background="#05070D" UseLayoutRounding="True">
 <Window.Resources>
 <LinearGradientBrush x:Key="Glow" StartPoint="0,0" EndPoint="1,0.5"><GradientStop Color="#00BFFF" Offset="0"/><GradientStop Color="#2858F5" Offset=".52"/><GradientStop Color="#9333EA" Offset="1"/></LinearGradientBrush>
 <Style TargetType="Button">
 <Setter Property="Background" Value="#172339"/><Setter Property="Foreground" Value="#F8FAFC"/><Setter Property="Cursor" Value="Hand"/><Setter Property="Margin" Value="0,3,6,4"/><Setter Property="Padding" Value="13,10"/><Setter Property="FontWeight" Value="SemiBold"/>
 <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button"><Border x:Name="rim" Background="{TemplateBinding Background}" CornerRadius="7" BorderThickness="1" BorderBrush="#303E59" Padding="{TemplateBinding Padding}"><ContentPresenter VerticalAlignment="Center" HorizontalAlignment="{TemplateBinding HorizontalContentAlignment}"/></Border><ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="rim" Property="BorderBrush" Value="#00BFFF"/></Trigger><Trigger Property="IsPressed" Value="True"><Setter TargetName="rim" Property="Opacity" Value="0.7"/></Trigger><Trigger Property="IsEnabled" Value="False"><Setter TargetName="rim" Property="Opacity" Value="0.45"/></Trigger></ControlTemplate.Triggers></ControlTemplate></Setter.Value></Setter>
 </Style>
 </Window.Resources>
 <DockPanel>
 <Border DockPanel.Dock="Bottom" Background="#0C111B" Padding="20,10">
 <DockPanel><TextBlock Name="Stage" Foreground="#94A3B8" Width="280" Text="Lendo o sistema"/><ProgressBar Name="Progress" Height="5" Foreground="{StaticResource Glow}" Background="#202942" BorderThickness="0"/></DockPanel>
 </Border>
 <Border DockPanel.Dock="Left" Width="228" Background="#0C111B" BorderBrush="#1D293C" BorderThickness="0,0,1,0" Padding="14,26">
 <DockPanel>
 <StackPanel DockPanel.Dock="Top" Margin="9,0,0,36">
 <TextBlock FontSize="26" FontWeight="Bold"><Run Foreground="#00BFFF">OPT</Run><Run>Manager</Run></TextBlock>
 <Border Height="3" Background="{StaticResource Glow}" Margin="0,12,20,0"><Border.Effect><DropShadowEffect BlurRadius="9" ShadowDepth="0" Color="#00BFFF" Opacity=".4"/></Border.Effect></Border>
 </StackPanel>
 <StackPanel DockPanel.Dock="Bottom" Margin="8,0"><TextBlock Foreground="#00E676" Text="&#x25CF;   SISTEMA LOCAL" FontWeight="SemiBold" FontSize="11"/><TextBlock Name="Edition" TextWrapping="Wrap" Foreground="#94A3B8" Margin="0,7,0,0"/></StackPanel>
 <StackPanel Name="Nav"/>
 </DockPanel>
 </Border>
 <Border Padding="24,20,16,8"><DockPanel>
 <TextBlock DockPanel.Dock="Top" Name="TitleText" FontSize="26" FontWeight="SemiBold" Margin="0,0,0,14"/>
 <ScrollViewer Name="Scroll" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled"><StackPanel Margin="0,0,9,12"><StackPanel Name="Result" Visibility="Collapsed"/><StackPanel Name="Page"/></StackPanel></ScrollViewer>
 </DockPanel></Border>
 </DockPanel>
</Window>
"@
[xml]$validatedXaml=$xaml
if($validatedXaml.DocumentElement.LocalName -ne 'Window'){throw 'XAML inv~u00e1lido'}
$Window=[Windows.Markup.XamlReader]::Parse($xaml)
foreach($n in 'Page','Scroll','Nav','Stage','Progress','Edition','TitleText','Result'){Set-Variable -Name $n -Value $Window.FindName($n)}
if($CheckOnly){
 foreach($element in 'Page','Scroll','Nav','Stage','Progress','Edition','TitleText','Result'){
 if(!$Window.FindName($element)){throw "Controle ausente: $element"}
 }
 $probe=[Windows.Controls.Button]::new()
 $probe.Style=$Window.Resources[[Windows.Controls.Button]]
 $null=$probe.ApplyTemplate()
 $Window.Dispatcher.VerifyAccess()
}
$ui=@{Busy=$false;Index=0;Buttons=@();Checks=@{};Badges=@{};Manual=@{};Game='';Pbo='';Filter=$false;Startup=@();TestButtons=@{};TestRuns=0}
$ui.ReverseButtons=@{};$ui.CanUndo=@{};$ui.CanOriginal=@{}
$ui.AssistedUndo=@{};$ui.Recovery=$null
$model=if($simulation){[hashtable]::Synchronized(@{Values=@{};Point=$false})}else{$null}
$Window.Title=if($simulation){'OPTManager - SIMULA~u00c7~u00c3O'}else{'OPTManager - Desenvolvimento (somente leitura)'}
$cyan='#00BFFF'
$gray='#94A3B8'
$white='#F8FAFC'
$green='#00E676'
function AddChild($parent,$child){$null=$parent.Children.Add($child)}
function Panel($parent,$kind='StackPanel'){
 $obj=New-Object "System.Windows.Controls.$kind"
 AddChild $parent $obj
 $obj
}
function Card($parent){
 $border=[Windows.Controls.Border]::new()
 $border.Margin='0,2,0,10';$border.CornerRadius=11;$border.BorderThickness=1
 $border.Background='#0C111B';$border.BorderBrush='#1D293C';$border.Padding=15
 $box=[Windows.Controls.StackPanel]::new()
 $border.Child=$box
 AddChild $parent $border
 $box
}
function Txt($parent,$value,$size=14,$color='#F8FAFC'){
 $t=[Windows.Controls.TextBlock]::new()
 $t.Text=[string]$value;$t.TextWrapping='Wrap';$t.FontSize=$size;$t.Foreground=$color;$t.Margin='0,4,0,6'
 if($size -gt 15){$t.FontWeight='SemiBold'}
 AddChild $parent $t
 $t
}
$itemHelp=@{
 '1.11'='Sem baixar MSI_util_v3.exe, o OPTManager localiza a GPU dedicada no barramento PCI (filtrando iGPUs e Microsoft Basic Display Adapter) e, somente se o usu~u00e1rio marcar manualmente, grava os dois valores:

1. MSI: MSISupported = 1.

2. Interrupt Priority = High: DevicePriority = 3.

Requer reinicializa~u00e7~u00e3o do PC. Este item inteiro fica fora do bot~u00e3o "Marcar Recomendadas".|Qual ~u00e9 o impacto: Reduz lat~u00eancia de interrup~u00e7~u00e3o (DPC/ISR) entre GPUs modernas e CPUs modernas.

Aviso: Em alguns PCs, prioridade High pode gerar chiado em ~u00e1udio USB ou atraso de perif~u00e9ricos sob carga m~u00e1xima da GPU.

Por que acontece: No modelo antigo (Line-Based IRQ), dispositivos compartilham linhas f~u00edsicas de interrup~u00e7~u00e3o e a CPU precisa consultar o dispositivo para saber o motivo do sinal. No modo MSI/MSI-X (identificado por n~u00fameros negativos de IRQ no Gerenciador de Dispositivos), a placa de v~u00eddeo escreve a mensagem diretamente em um endere~u00e7o espec~u00edfico da mem~u00f3ria do processador alvo, sem filas compartilhadas.|Restaure os dois valores com Reverter e reinicie.'
 '2.1'='1. Pressione Win + I > Sistema > Tela > Elementos gr~u00e1ficos > Alterar configura~u00e7~u00f5es gr~u00e1ficas padr~u00e3o.

2. Ative Agendamento de GPU acelerado por hardware (HAGS) e Otimiza~u00e7~u00f5es para jogos em janela.

3. Reinicie o computador para aplicar.|Qual ~u00e9 o impacto: Reduz o input lag em jogos rodando em Tela Cheia sem Bordas (Borderless Windowed), alivia a sobrecarga da CPU no envio de quadros e habilita suporte completo a tecnologias modernas de Frame Generation.

Por que acontece: O HAGS transfere o gerenciamento da fila de mem~u00f3ria de v~u00eddeo (VRAM) da CPU diretamente para o processador dedicado dentro das GPUs modernas. J~u00e1 as Otimiza~u00e7~u00f5es para jogos em janela ativam o modelo moderno Flip Model no DirectX 10/11, permitindo que o jogo contorne o compositor de janelas (DWM) do Windows mesmo sem estar em tela cheia exclusiva.

Por que voc~u00ea poderia querer reverter: Se voc~u00ea gravar ou transmitir a tela via OBS Studio enquanto a placa de v~u00eddeo estiver em 99% de uso em um jogo pesado, o HAGS ativo pode causar engasgos na grava~u00e7~u00e3o por dar prioridade absoluta ao jogo sobre o encoder do OBS.|Use Reverter e reinicie.'
 '2.4'='1. Pressione Win + I > Jogos.

2. Desative a abertura do Game Bar pelo controle e desative Gravar o que aconteceu (capturas cont~u00ednuas em 2~u00ba plano).

3. Mantenha o Modo de Jogo em Ativado.|Qual ~u00e9 o impacto: Elimina engasgos de disco/VRAM causados pela grava~u00e7~u00e3o oculta de clipes e impede que o Windows Update instale drivers ou reinicie o sistema durante partidas.

Por que acontece: O recurso de capturas mant~u00e9m o servi~u00e7o BroadcastDVR codificando v~u00eddeo continuamente em segundo plano. J~u00e1 o Modo de Jogo suspende tarefas de manuten~u00e7~u00e3o do Windows Update e estabiliza a taxa de quadros.

Por que voc~u00ea poderia querer reverter: Se voc~u00ea quiser usar o atalho Win + Alt + G para salvar retroativamente os ~u00faltimos 30 segundos de uma jogada sem instalar nenhum programa externo.|Use Reverter para recuperar as prefer~u00eancias.'
 '2.5'='1. Autom~u00e1tico (1-Clique): O script garante Ajustar para obter uma melhor apar~u00eancia (VisualFXSetting = 1), ativa Efeitos de transpar~u00eancia (EnableTransparency = 1) e ativa o suavizador de fontes (FontSmoothing = 2).|Qual ~u00e9 o impacto: Devolve toda a fluidez, sombras, efeito Mica/vidro e nitidez tipogr~u00e1fica do Windows 11 com 0% de perda de FPS nos jogos.

Por que acontece: Esses efeitos controlam apenas a interface do desktop (DWM). Quando voc~u00ea entra em um jogo, o Windows suspende a composi~u00e7~u00e3o visual da ~u00e1rea de trabalho; al~u00e9m disso, esses efeitos consomem menos de 150 MB de VRAM ~u2014 algo irrelevante frente ~u00e0 capacidade das GPUs modernas.|Use Reverter e entre novamente na sess~u00e3o se necess~u00e1rio.'
 '2.6'='Desativa Widgets via pol~u00edtica de m~u00e1quina (o bot~u00e3o fica cinza em Configura~u00e7~u00f5es at~u00e9 reverter), desativa bot~u00e3o do Copilot, notifica~u00e7~u00f5es globais e as 3 caixas de dicas e sugest~u00f5es do Windows.|Qual ~u00e9 o impacto: Encerra processos ocultos do WebView2 que atualizam not~u00edcias e clima na internet em segundo plano e impede que pop-ups roubem o foco da janela do jogo.

Por que acontece: O painel de Widgets mant~u00e9m inst~u00e2ncias permanentes do Microsoft Edge WebView2 na RAM fazendo requisi~u00e7~u00f5es HTTP peri~u00f3dicas para feeds da MSN, gerando uso intermitente de CPU e rede.

Por que voc~u00ea poderia querer reverter: Com as notifica~u00e7~u00f5es globais desligadas, voc~u00ea n~u00e3o ver~u00e1 avisos visuais na tela quando conectar um pen drive, receber e-mails ou alertas de aplicativos na ~u00e1rea de trabalho.|Use Reverter para recuperar as pol~u00edticas e prefer~u00eancias.'
 '2.7'='1. Ativar o plano de energia nativo Equilibrado (SCHEME_BALANCED).

2. Desmarcar Ligar inicializa~u00e7~u00e3o r~u00e1pida (HiberbootEnabled = 0).|Qual ~u00e9 o impacto: Permite que CPUs modernas atinjam o boost m~u00e1ximo nos jogos sem gerar calor ocioso desnecess~u00e1rio na ~u00e1rea de trabalho, al~u00e9m de impedir que o painel do driver de v~u00eddeo resete perfis personalizados de Undervolt ao desligar e ligar o PC.

Por que acontece: O plano Equilibrado permite que n~u00facleos ociosos entrem em estados profundos de repouso (C-States), reduzindo temperatura e consumo parado e liberando margem t~u00e9rmica/el~u00e9trica para os n~u00facleos ativos subirem ao clock m~u00e1ximo em milissegundos. J~u00e1 desativar a Inicializa~u00e7~u00e3o R~u00e1pida impede que o Windows carregue sess~u00f5es hibernadas do kernel e drivers, evitando o bug cl~u00e1ssico de reset de ajustes da GPU.

Por que voc~u00ea poderia querer reverter: Desligar a Inicializa~u00e7~u00e3o R~u00e1pida adiciona apenas ~2 a 4 segundos no tempo de boot em um SSD NVMe ~u2014 voc~u00ea s~u00f3 reverteria caso priorize velocidade m~u00e1xima ao ligar o PC acima da estabilidade dos perfis de driver.|Use Reverter para recuperar o plano e a inicializa~u00e7~u00e3o anteriores.'
 '2.8'='Desativar dados de diagn~u00f3stico opcionais, experi~u00eancias personalizadas, ID de publicidade e definir frequ~u00eancia de coment~u00e1rios como Nunca.|Qual ~u00e9 o impacto: Reduz o envio cont~u00ednuo de dados de uso em segundo plano e corta recomenda~u00e7~u00f5es autom~u00e1ticas do sistema sem afetar o Windows Update, o Microsoft Defender, a Microsoft Store/Xbox, os drivers ou o Ambiente de Recupera~u00e7~u00e3o do Windows (WinRE).

Por que acontece: Mant~u00e9m a telemetria b~u00e1sica obrigat~u00f3ria intacta enquanto interrompe os coletores opcionais de hist~u00f3rico, sugest~u00f5es personalizadas e relat~u00f3rios extras.

Por que voc~u00ea poderia querer reverter: Com essas op~u00e7~u00f5es desligadas, voc~u00ea perde o envio autom~u00e1tico de relat~u00f3rios detalhados de falhas/telas azuis para a Microsoft e sugest~u00f5es personalizadas de recursos.|Use Reverter para restaurar as prefer~u00eancias.'
 '2.9'='No plano ativo, ajustar somente os valores Na tomada / AC, preservando a bateria:

~u2022 Disco r~u00edgido > Desligar o disco r~u00edgido ap~u00f3s: 0 (Nunca).

~u2022 Configura~u00e7~u00f5es USB > Configura~u00e7~u00e3o de suspens~u00e3o seletiva USB: Desabilitado (0).

~u2022 PCI Express > Gerenciamento de energia do estado da conex~u00e3o: Desligado (0).|Qual ~u00e9 o impacto: N~u00e3o aumenta o FPS m~u00e1ximo, mas elimina engasgos repentinos (stuttering), atrasos de 1 a 2 segundos ao carregar arquivos/mapas e micro-desconex~u00f5es ou atrasos de resposta em perif~u00e9ricos USB durante as partidas.

Por que acontece: Impede que unidades secund~u00e1rias adorme~u00e7am, evita cortes breves de energia nas portas USB e mant~u00e9m o link PCIe da GPU moderna e do SSD NVMe sempre em velocidade m~u00e1xima sem transi~u00e7~u00f5es de economia de energia (ASPM).

Por que voc~u00ea poderia querer reverter: Com esses estados de economia desligados, o PC consome um pouco mais de energia el~u00e9trica mesmo parado na ~u00e1rea de trabalho.|Use Reverter para restaurar os ~u00edndices do plano alterado.'
 '3.1'='Activity History: Desativa hist~u00f3rico de atividades (PublishUserActivities = 0). Impede o Windows de registrar e sincronizar o hist~u00f3rico de aplicativos e arquivos abertos.

Location Tracking: Desabilita geolocaliza~u00e7~u00e3o (lfsvc).

Consumer Features: DisableWindowsConsumerFeatures = 1 (efeito pleno no Pro/Enterprise; inofensivo no Home, complementado pelas dicas em 2.6). Bloqueia a instala~u00e7~u00e3o silenciosa de aplicativos patrocinados/jogos da Microsoft Store em contas novas ou atualiza~u00e7~u00f5es.

WPBT: Impede a placa-m~u00e3e de injetar software propriet~u00e1rio no boot (DisableWpbtExecution = 1).

Explorer Auto Discovery: Acelera abertura de pastas (FolderType = NotSpecified). Impede o Explorador de Arquivos de escanear o conte~u00fado de pastas para tentar adivinhar o tipo de m~u00eddia, tornando a abertura de diret~u00f3rios instant~u00e2nea.

Servi~u00e7os Secund~u00e1rios para Manual: Aplica apenas a lista fechada de servi~u00e7os secund~u00e1rios (preservando Bluetooth, Xbox, Impressora e ~u00e1udio). Muda dezenas de servi~u00e7os n~u00e3o essenciais do Windows de Autom~u00e1tico para Manual (com verifica~u00e7~u00e3o pr~u00e9via Get-Service -ErrorAction SilentlyContinue para pular servi~u00e7os inexistentes no Windows Home, como CscService).

Limpeza de Tempor~u00e1rios: Remove arquivos tempor~u00e1rios ociosos com mais de 24 horas em $env:TEMP e C:\Windows\Temp (sem tocar em Shader Cache DirectX).

Finalizar Tarefa na Barra de Tarefas (Win 11): TaskbarEndTask = 1. Adiciona a op~u00e7~u00e3o nativa de encerrar processos travados diretamente ao clicar com o bot~u00e3o direito no ~u00edcone do app na barra de tarefas.|Qual ~u00e9 o impacto: Reduz processos em segundo plano sem quebrar recursos essenciais do Windows.

Por que acontece: Alterar servi~u00e7os secund~u00e1rios para Manual faz com que eles carreguem apenas sob demanda real de algum programa, liberando mem~u00f3ria RAM e ciclos de CPU na inicializa~u00e7~u00e3o sem quebrar nenhuma fun~u00e7~u00e3o nativa do sistema.

Por que voc~u00ea poderia querer reverter: Se utilizar recursos que dependam de geolocaliza~u00e7~u00e3o no navegador/mapas do Windows (lfsvc) ou sincroniza~u00e7~u00e3o de linha do tempo entre dispositivos Microsoft.|Reverter recupera valores e servi~u00e7os. Arquivos exclu~u00eddos n~u00e3o s~u00e3o recuper~u00e1veis pelo aplicativo.'
 '4.1'='Aplica a pol~u00edtica global For~u00e7ar Negar (Force Deny) para execu~u00e7~u00e3o de aplicativos UWP em segundo plano diretamente via Registro (equivalente ~u00e0 diretiva de grupo em Privacidade do Aplicativo).|Qual ~u00e9 o impacto: Impede que aplicativos UWP (Calculadora, Fotos, Loja, Clima, Xbox, Cortana) fiquem abertos em suspens~u00e3o consumindo RAM e ciclos de CPU enquanto voc~u00ea joga.

Por que acontece: A diretiva GlobalUserDisabled = 1 instrui o gerenciador de ciclo de vida do Windows a encerrar esses processos assim que suas janelas s~u00e3o fechadas.

Por que voc~u00ea poderia querer reverter: Se voc~u00ea baixar jogos pelo aplicativo Xbox (Game Pass) ou aplicativos na Microsoft Store e notar que o download pausa quando voc~u00ea minimiza a janela da loja, reverter essa regra devolve o funcionamento em segundo plano.|Use Reverter para recuperar as permiss~u00f5es anteriores.'
 '4.2'='Configura a pol~u00edtica do Windows Update para o modo 2 - Notificar para baixar e instalar (AUOptions = 2) e bloqueia reinicializa~u00e7~u00f5es autom~u00e1ticas com usu~u00e1rios conectados (NoAutoRebootWithLoggedOnUsers = 1).|Qual ~u00e9 o impacto: Evita picos repentinos de ping (downloads de gigabytes em segundo plano no meio de uma partida) e impede reinicializa~u00e7~u00f5es for~u00e7adas.

Por que acontece: O Windows Update deixa de iniciar downloads silenciosos automaticamente e passa a apenas avisar que h~u00e1 atualiza~u00e7~u00f5es dispon~u00edveis, aguardando sua autoriza~u00e7~u00e3o manual.

Por que voc~u00ea poderia querer reverter: Se voc~u00ea costuma esquecer de abrir o Windows Update manualmente para instalar patches mensais de seguran~u00e7a, reverter faz o sistema voltar a se atualizar sozinho.|Use Reverter para restaurar as pol~u00edticas anteriores.'
 '5.1'='O script detecta os adaptadores de rede Ethernet e Wi-Fi ativos e aplica os servidores DNS da Cloudflare:

~u2022 IPv4: Preferencial 1.1.1.1; Alternativo 1.0.0.1.

~u2022 IPv6: Preferencial 2606:4700:4700::1111; Alternativo 2606:4700:4700::1001.|Qual ~u00e9 o impacto: Acelera a abertura de sites, lojas de jogos, login e busca de partidas (matchmaking), al~u00e9m de evitar falhas de resolu~u00e7~u00e3o de nomes comuns nos servidores das operadoras.

Por que acontece: A rede Anycast da Cloudflare possui servidores locais com tempo de resposta de ~1~u20134 ms, muito superior aos servidores DNS sobrecarregados de provedores residenciais. (Se sua operadora n~u00e3o usar IPv6, o Windows ignora o DNS IPv6 sem conflito).

Por que voc~u00ea poderia querer reverter: Apenas se voc~u00ea precisar acessar portais internos espec~u00edficos da sua operadora ou redes privadas corporativas/universit~u00e1rias que dependam do DNS interno para resolver endere~u00e7os locais.|Use Reverter com os adaptadores dispon~u00edveis para recuperar DNS autom~u00e1tico ou manual.'
 '5.2'='O script aplica as propriedades avan~u00e7adas usando o RegistryKeyword universal do driver (funcionando em Realtek, Intel e Killer independentemente do idioma do Windows) e desliga o gerenciamento de energia do adaptador:

~u2022 Desabilitar (0): Energy-Efficient Ethernet (*EEE), Green Ethernet (GreenEthernet), Power Saving Mode (PowerSavingMode), Gigabit Lite (GigaLite), Interrupt Moderation (*InterruptModeration), Flow Control (*FlowControl), Wake on Magic Packet (*WakeOnMagicPacket), Wake on Pattern Match (*WakeOnPattern) e Shutdown Wake-On-Lan (S5WakeOnLan).

~u2022 WOL & Shutdown Link Speed (WolShutdownLinkSpeed): N~u00e3o Diminuir Velocidade (2; varia por driver).

~u2022 Buffers: Receive Buffers (*ReceiveBuffers = 512) e Transmit Buffers (*TransmitBuffers = 512).

~u2022 Habilitar (1 / 3): Receive Side Scaling (*RSS = 1), Checksum Offloads IPv4/TCP/UDP (*IPChecksumOffloadIPv4, *TCPChecksumOffloadIPv4, *UDPChecksumOffloadIPv4 = 3) e Large Send Offload v2 (*LsoV2IPv4 = 1, *LsoV2IPv6 = 1).

~u2022 Gerenciamento de Energia: Desabilitar AllowComputerToTurnOffDevice.|Qual ~u00e9 o impacto: Elimina micro-travamentos de rede (jitter), impede perda de pacotes (packet loss) em lutas intensas e garante entrega imediata dos comandos de tiro/constru~u00e7~u00e3o.

Por que acontece: Desativar EEE/Green Ethernet impede o chip f~u00edsico (PHY) de entrar em baixo consumo entre pacotes. Desativar Interrupt Moderation for~u00e7a o envio imediato de cada pacote ~u00e0 CPU sem acumular fila (reduzindo 1~u20132 ms de lat~u00eancia local). Desativar Flow Control evita pausas na transmiss~u00e3o, enquanto Buffers em 512 absorvem rajadas de dados e o RSS/Offloads distribuem o c~u00e1lculo entre os m~u00faltiplos n~u00facleos das CPUs modernas.

Por que voc~u00ea poderia querer reverter: Se voc~u00ea utiliza o recurso Wake-on-LAN para ligar o PC remotamente pelo celular ou se notar alto uso de CPU durante downloads gigantes em velocidades acima de 1 Gbps (caso em que reativar *InterruptModeration alivia o processador).|Use Reverter para recuperar os valores registrados para cada adaptador.'
 '6.1'='Definir NetworkThrottlingIndex como 0xffffffff (DWORD) no caminho HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile.|Qual ~u00e9 o impacto: Impede saltos repentinos de ping (jitter) quando voc~u00ea joga enquanto est~u00e1 em chamada de voz, ouvindo m~u00fasica ou com abas do navegador abertas.

Por que acontece: Por padr~u00e3o, o Windows limita o processamento de rede n~u00e3o multim~u00eddia a 10 pacotes por milissegundo (valor 10 / 0x0a) sempre que detecta reprodu~u00e7~u00e3o de ~u00e1udio/v~u00eddeo ativa. O valor 0xffffffff desativa essa limita~u00e7~u00e3o.

Por que voc~u00ea poderia querer reverter: Em CPUs modernas multi-core n~u00e3o h~u00e1 nenhum problema; apenas se voc~u00ea notar chiados ou falhas no ~u00e1udio de chamadas durante downloads pesados simult~u00e2neos, o padr~u00e3o 10 volta a proteger a prioridade do ~u00e1udio.|Use Reverter para restaurar o limite anterior.'
 '6.2'='Definir SystemResponsiveness como 10 (DWORD) no caminho HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile.|Qual ~u00e9 o impacto: Aumenta de 80% para 90% a fatia de recursos de CPU garantida pelo agendador multim~u00eddia aos jogos em primeiro plano.

Por que acontece: O servi~u00e7o MMCSS reserva por padr~u00e3o 20% do tempo de processamento (valor 20 decimal) para tarefas de baixa prioridade em segundo plano. O valor 10 ~u00e9 o menor limite oficial aceito pelo kernel do Windows.

Por que voc~u00ea poderia querer reverter: N~u00e3o causa problemas em jogos; voc~u00ea s~u00f3 reverteria se precisasse renderizar v~u00eddeos ou compilar arquivos pesados em segundo plano enquanto navega.|Use Reverter para recuperar o valor anterior.'
 '7.1'='O script busca e desabilita tarefas agendadas de atualiza~u00e7~u00e3o e telemetria, preservando explicitamente os servi~u00e7os essenciais:

DESABILITAR: OneDrive*, AMDInstallUEP, AMD Install Manager*, ModifyLinkUpdate, PlatformExperiencesHelper*, StartDVR, WindhawkU* e MicrosoftEdgeUpdate*.

PRESERVAR: PBO2 Tuner Undervolt, AMDRyzen*, StartCN*, WindhawkR* e NahimicSvc*.|Qual ~u00e9 o impacto: Elimina micro-travamentos repentinos (stuttering) que acontecem a cada hora exata durante as partidas.

Por que acontece: Atualizadores silenciosos do Edge, OneDrive e m~u00f3dulos de telemetria possuem gatilhos agendados de hora em hora que abrem processos execut~u00e1veis, leem o disco e acessam a rede no meio do jogo.

Por que voc~u00ea poderia querer reverter (e cuidado importante): Com MicrosoftEdgeUpdate* desabilitado, o Edge e o WebView2 Runtime deixam de atualizar sozinhos ~u2014 abra o Edge manualmente uma vez por m~u00eas em Configura~u00e7~u00f5es > Sobre o Microsoft Edge para atualizar.|Use Reverter para recuperar apenas tarefas alteradas.'
 '7.2'='Desabilitar as tarefas nativas:

~u2022 Em \Microsoft\Windows\Application Experience\: Microsoft Compatibility Appraiser, PcaPatchDbTask e StartupAppTask.

~u2022 Em \Microsoft\Windows\Customer Experience Improvement Program\: Consolidator e UsbCeip.|Qual ~u00e9 o impacto: Elimina varreduras silenciosas de disco e picos inesperados de uso de CPU causados pelo processo CompatTelRunner.exe durante o uso do computador, sem comprometer a seguran~u00e7a de futuras atualiza~u00e7~u00f5es do Windows.

Por que acontece: O instalador do Windows Update realiza obrigatoriamente a verifica~u00e7~u00e3o de compatibilidade no momento em que voc~u00ea baixa uma grande atualiza~u00e7~u00e3o anual, dispensando as varreduras cont~u00ednuas durante o ano.

Por que voc~u00ea poderia querer reverter: Sem essa checagem pr~u00e9via, uma futura atualiza~u00e7~u00e3o grande anual pode exigir clicar manualmente em Verificar se h~u00e1 atualiza~u00e7~u00f5es.|Use Reverter para recuperar as tarefas modificadas.'
 '8.1'='Desativar a Integridade da Mem~u00f3ria (HVCI) definindo Enabled = 0 em HypervisorEnforcedCodeIntegrity e reiniciar o PC.

Fora de Recomendadas.|Qual ~u00e9 o impacto: Recupera de 5% a 10% de desempenho puro de processador (FPS) em CPUs modernas em jogos competitivos, mantendo o antiv~u00edrus Microsoft Defender ativo.

Por que acontece: A Integridade da Mem~u00f3ria utiliza Seguran~u00e7a Baseada em Virtualiza~u00e7~u00e3o (VBS/Hyper-V) para rodar o n~u00facleo do Windows dentro de uma m~u00e1quina virtual isolada, penalizando a lat~u00eancia de acesso ao cache dos processadores.

Por que voc~u00ea poderia querer reverter (Aviso de seguran~u00e7a): Desativar o HVCI reduz a prote~u00e7~u00e3o baseada em virtualiza~u00e7~u00e3o contra ataques de n~u00edvel de kernel. Se voc~u00ea costuma baixar execut~u00e1veis de fontes n~u00e3o verificadas ou algum anti-cheat futuro exigir HVCI ativo, reative-o.|Use Reverter e reinicie para restaurar a configura~u00e7~u00e3o anterior.'
 '8.2'='1. Autom~u00e1tico (1-Clique): Desativar o Sensor de Armazenamento e a Otimiza~u00e7~u00e3o de Entrega (P2P) (DODownloadMode = 0), mantendo intacto o Cache de Sombreador DirectX.|Qual ~u00e9 o impacto: Poupa ciclos de escrita no SSD NVMe, evita exclus~u00f5es em hor~u00e1rios imprevis~u00edveis e impede o upload oculto de atualiza~u00e7~u00f5es do Windows pela sua internet.

Por que acontece: O Sensor de Armazenamento roda tarefas peri~u00f3dicas de disco e a Otimiza~u00e7~u00e3o de Entrega transforma seu PC em servidor Peer-to-Peer de updates.|Reverter restaura o sensor e o estado anterior ou original da pol~u00edtica de entrega. A pol~u00edtica s~u00f3 ~u00e9 removida se estava ausente no destino escolhido.'
 '8.2S'='2. Op~u00e7~u00e3o Extra (Desmarcada por padr~u00e3o no app): Caixa opcional para desativar o servi~u00e7o Windows Search (WSearch) ~u2014 aplicada apenas se o usu~u00e1rio marcar explicitamente (em SSDs NVMe modernos o impacto em jogos ~u00e9 desprez~u00edvel, enquanto desligar o servi~u00e7o deixa a busca dentro de arquivos e Outlook mais lenta).|Em SSDs NVMe modernos o impacto em jogos ~u00e9 desprez~u00edvel, enquanto desligar o servi~u00e7o deixa a busca dentro de arquivos e Outlook mais lenta.|Use Reverter para recuperar o modo de in~u00edcio e o servi~u00e7o.'
 '8.4'='1. Autom~u00e1tico (1-Clique):

~u2022 Mouse Windows: Velocidade exata em 6/11 (MouseSensitivity = "10") e acelera~u00e7~u00e3o desativada (MouseSpeed = "0", MouseThreshold1 = "0", MouseThreshold2 = "0").

~u2022 Teclado: Intervalo de repeti~u00e7~u00e3o curto (KeyboardDelay = "0"), Taxa de repeti~u00e7~u00e3o r~u00e1pida (KeyboardSpeed = "31") e desativa~u00e7~u00e3o de Teclas de Ader~u00eancia, Altern~u00e2ncia e Filtro (incluindo atalho de 5x Shift).

~u2022 Portas USB: Desativa a economia de energia nos USB Root Hubs por WMI (MSPower_DeviceEnable).|Qual ~u00e9 o impacto: Garante mira 1:1 consistente para mem~u00f3ria muscular, elimina atraso de resposta de teclas, evita minimiza~u00e7~u00f5es acidentais ao apertar Shift 5 vezes e impede micro-travadas no sensor do mouse sem fio ou chiados no headset USB.|Use Reverter para recuperar as configura~u00e7~u00f5es dos dispositivos dispon~u00edveis.'
 '8.5'='1. Autom~u00e1tico (1-Clique ~u2014 Chrome e Edge): Desativa o modo residente em segundo plano do Google Chrome e Microsoft Edge quando todas as janelas s~u00e3o fechadas (BackgroundModeEnabled = 0).|Qual ~u00e9 o impacto: Garante boot mais r~u00e1pido, economiza mem~u00f3ria RAM e assegura a aus~u00eancia de processos ociosos ap~u00f3s fechar o navegador enquanto voc~u00ea joga, sem desligar programas que o usu~u00e1rio realmente utiliza ao ligar o PC.|Use Reverter e reabra os navegadores.'
 '8.6'='Parar e desabilitar o servi~u00e7o DiagTrack (Experi~u00eancias de Usu~u00e1rio Conectado e Telemetria).|Qual ~u00e9 o impacto: Encerra o motor nativo de coleta/envio de pacotes de telemetria em segundo plano, evitando picos peri~u00f3dicos de CPU e disco sem bloquear Windows Update, Microsoft Defender ou Microsoft Store.|Use Reverter para recuperar a inicializa~u00e7~u00e3o anterior.'
 '8.7'='O script verifica via fsutil se o comando TRIM est~u00e1 ativo (DisableDeleteNotify = 0) e garante que a tarefa \Microsoft\Windows\Defrag\ScheduledDefrag esteja habilitada para executar o TRIM semanalmente em ociosidade nos SSDs (sem desfragmenta~u00e7~u00e3o f~u00edsica).|Qual ~u00e9 o impacto: Mant~u00e9m a velocidade m~u00e1xima de leitura/grava~u00e7~u00e3o do SSD ao longo dos anos (evitando lentid~u00e3o ao instalar jogos, baixar atualiza~u00e7~u00f5es ou carregar mapas) e prolonga a vida ~u00fatil das c~u00e9lulas NAND sem consumir recursos durante os jogos.

Por que N~u00c3O desabilitar?

Desligar o TRIM agendado n~u00e3o libera FPS nem CPU durante jogos e provoca queda progressiva de velocidade de escrita e desgaste prematuro do SSD conforme o disco enche.|Use Reverter para restaurar TRIM e a tarefa.'
 'PBO'='A. Modo Semi-Autom~u00e1tico no OPTManager ~u2014 AMD Ryzen AM4 (S~u00e9ries 5000 / 5800X3D):

1. Clique no bot~u00e3o Baixar PBO2 Tuner (.zip) na aba Otimiza~u00e7~u00f5es Semi-Autom~u00e1ticas. Antes de iniciar o download, o app exibe um pop-up personalizado no tema do OPTManager alertando que o driver WinRing0 pode gerar alerta no Microsoft Defender (VulnerableDriver:WinNT/Winring0) e ser bloqueado/sinalizado por anti-cheats de kernel (como FACEIT Anti-Cheat).

2. O script baixa o arquivo direto do reposit~u00f3rio oficial (https://github.com/GuizinWall/OPTManager/releases/download/assets/PBO2-Tuner.zip) para a pasta Downloads, abre o Explorador de Arquivos com o .zip selecionado e exibe a mensagem no estilo do app: "Depois de baixar, clique com o bot~u00e3o direito no arquivo .zip e selecione Extrair tudo..." (compat~u00edvel nativamente com Windows 10 e 11 sem 7-Zip/WinRAR).

3. Ap~u00f3s extrair para uma pasta fixa (ex.: C:\PBO2 Tuner), o usu~u00e1rio informa o valor negativo desejado (ex.: -20 ou -25) e clica em Aplicar e Criar Tarefa. O OPTManager detecta o n~u00famero exato de n~u00facleos f~u00edsicos (NumberOfCores), aplica o offset e cria a tarefa agendada PBO2 Tuner Undervolt com privil~u00e9gios elevados, disparador Ao fazer logon e disparador XML para retorno da suspens~u00e3o (Power-Troubleshooter EventID=1).|Qual ~u00e9 o impacto: Reduz a temperatura da CPU entre 10~u00b0C e 15~u00b0C sob carga, diminui o consumo el~u00e9trico e mant~u00e9m o boost m~u00e1ximo constante sem alterar a qualidade gr~u00e1fica.

Por que acontece: Cada unidade negativa no Curve Optimizer reduz cerca de 3 a 5 mV da curva tens~u00e3o/frequ~u00eancia, aumentando a margem t~u00e9rmica para os GHz m~u00e1ximos.

Aviso de estabilidade: Se o valor negativo for agressivo demais e causar reinicializa~u00e7~u00f5es bruscas, suavize o valor imediatamente para evitar corrup~u00e7~u00e3o de arquivos do Windows.|Reverter envia zero e remove a tarefa. Remover Tarefa conserva o valor em mem~u00f3ria.'
 'Layer'='Na aba Otimiza~u00e7~u00f5es Semi-Autom~u00e1ticas, clique em Selecionar .exe do jogo (abre OpenFileDialog nativo), marque se deseja desabilitar Otimiza~u00e7~u00f5es de Tela Inteira, QoS DSCP 46 (4.3) ou ambos. Equivalente manual: bot~u00e3o direito no .exe > Propriedades > Compatibilidade > Desabilitar otimiza~u00e7~u00f5es de tela inteira.|Qual ~u00e9 o impacto: Reduz input lag em jogos competitivos baseados em APIs legadas.

Por que acontece: As "Otimiza~u00e7~u00f5es de Tela Inteira" do Windows convertem o modo Tela Cheia Exclusiva em um modo h~u00edbrido gerenciado pelo compositor DWM para acelerar o Alt+Tab e mostrar barras de volume. Desmarcar essa caixa for~u00e7a o jogo a assumir controle direto exclusivo da sa~u00edda do monitor.

Por que voc~u00ea poderia querer reverter: Com o modo exclusivo for~u00e7ado, dar Alt + Tab para outros aplicativos far~u00e1 a tela piscar em preto por 1 a 2 segundos, e jogos nativos em DirectX 12 j~u00e1 operam com Flip Model nativo sem depender dessa op~u00e7~u00e3o.|Use Remover na linha do jogo. Isso tamb~u00e9m desfaz o QoS registrado para ele.'
 'QoS'='Integrado ao mesmo seletor de execut~u00e1veis do Item 2.3: ao escolher o .exe do jogo competitivo e marcar a op~u00e7~u00e3o Prioridade de Rede DSCP 46, o script cria uma pol~u00edtica QoS via PowerShell marcando pacotes TCP e UDP daquele execut~u00e1vel com DSCP = 46 (Expedited Forwarding).|Qual ~u00e9 o impacto: Prioriza os pacotes do jogo dentro da sua rede local (entre seu PC e o roteador) caso o seu roteador suporte WMM/DSCP.

Por que acontece: O Windows carimba o cabe~u00e7alho IP dos pacotes do execut~u00e1vel com a tag DSCP 46 (prioridade m~u00e1xima de tempo real), fazendo com que switches e roteadores compat~u00edveis encaminhem esses pacotes antes de downloads ou v~u00eddeos na mesma rede.

Por que voc~u00ea poderia querer reverter: Alguns modems/roteadores b~u00e1sicos de operadoras interpretam tags DSCP 46 de forma incorreta ou descartam pacotes marcados fora do padr~u00e3o de telefonia VoIP, o que pode gerar perda de pacotes (packet loss) em vez de melhorar.|Use Remover na linha do jogo para desfazer os ajustes registrados.'
 'Start'='2. Assistido (Leitura Autom~u00e1tica do Boot): O PowerShell l~u00ea automaticamente as entradas ativas de inicializa~u00e7~u00e3o do Windows (Run e StartupApproved) e exibe na tela uma lista pronta com caixinhas de sele~u00e7~u00e3o (ex.: OneDrive, Epic Games, Riot, Spotify, Discord) para o usu~u00e1rio marcar quais deseja desativar no boot.

A leitura inclui WOW6432Node e as pastas Startup do usu~u00e1rio e comum (shell:startup e common startup).|Qual ~u00e9 o impacto: Garante boot mais r~u00e1pido, economiza mem~u00f3ria RAM e assegura a aus~u00eancia de processos ociosos ap~u00f3s fechar o navegador enquanto voc~u00ea joga, sem desligar programas que o usu~u00e1rio realmente utiliza ao ligar o PC.|Reative em Aplicativos de inicializa~u00e7~u00e3o do Windows ou use Reverter Tudo para desfazer tamb~u00e9m os demais ajustes.'
}
function AddItemDetails($container,$id,$caption){
 $parts=$itemHelp[$id].Split('|')
 $exp=[Windows.Controls.Expander]::new()
 $exp.Header=$caption;$exp.Foreground=$gray;$exp.FontSize=12
 $exp.HorizontalContentAlignment='Stretch'
 $box=[Windows.Controls.StackPanel]::new()
 $exp.Content=$box
 $labels='O que faz','Impacto real','Como reverter'
 foreach($i in 0..2){$null=Txt $box "$($labels[$i]) ~u2014 $($parts[$i])" 13 '#CBD5E1'}
 AddChild $container $exp
}
$actionHelp=@{
 'In~u00edcio'='Veja os recursos do computador e as a~u00e7~u00f5es globais. Navegar n~u00e3o aplica altera~u00e7~u00f5es.'
 'Otimiza~u00e7~u00f5es Autom~u00e1ticas'='Escolha ajustes do Windows. S~u00f3 h~u00e1 mudan~u00e7as ao aplicar ou reverter.'
 'Otimiza~u00e7~u00f5es Semi-Autom~u00e1ticas'='Configure PBO2, jogos ou inicializa~u00e7~u00e3o. Abrir a aba n~u00e3o muda o sistema.'
 'Otimiza~u00e7~u00f5es Manuais'='Consulte guias e atalhos. As mudan~u00e7as manuais ficam fora do backup autom~u00e1tico.'
 'Aplicar Recomendadas'='Aplica 21 op~u00e7~u00f5es compat~u00edveis ap~u00f3s confirma~u00e7~u00e3o. Inclui limpeza irrevers~u00edvel de tempor~u00e1rios e altera~u00e7~u00f5es de rede, servi~u00e7os e atualiza~u00e7~u00f5es.'
 'Reverter Tudo'='Escolha entre desfazer o lote mais recente e recuperar os originais confirmados da sess~u00e3o.'
 'Desfazer ~u00faltima aplica~u00e7~u00e3o'='Retorna ao estado imediatamente anterior ao ciclo mais recente da sele~u00e7~u00e3o.'
 'Recuperar original'='Retorna ao primeiro estado preservado de cada alvo selecionado.'
 'Manter atuais'='Preserva todos os valores em conflito. Os demais alvos seguem o plano.'
 'Restaurar destinos exibidos'='Autoriza somente os conflitos apresentados, ap~u00f3s nova leitura.'
 'Revisar lote interrompido'='Continuar, encerrar sem novas escritas ou desfazer apenas o que foi confirmado.'
 'Continuar lote'='Rel~u00ea os alvos restantes sem repetir os que foram confirmados.'
 'Encerrar restante'='Preserva as altera~u00e7~u00f5es confirmadas e cancela o restante do lote.'
 'Desfazer confirmados'='Encerra o restante e desfaz somente as altera~u00e7~u00f5es confirmadas deste lote em ordem inversa.'
 'Abrir Pasta de Backup'='Consulte hist~u00f3rico e arquivos originais. Edit~u00e1-los pode impedir a revers~u00e3o.'
 'Criar Ponto de Restaura~u00e7~u00e3o Manual'='Consulta o hist~u00f3rico e solicita um ponto sem aplicar ajustes. Na simula~u00e7~u00e3o, o resultado existe apenas na mem~u00f3ria.'
 'Atualizar'='Rel~u00ea hardware, rede, listas e status. Use ao trocar de adaptador. As sele~u00e7~u00f5es assistidas podem ser reconstru~u00eddas.'
 'Marcar Todas'='Seleciona tamb~u00e9m MSI, HVCI e Search. Revise os riscos antes de aplicar.'
 'Desmarcar Todas'='Limpa a sele~u00e7~u00e3o sem desfazer ajustes j~u00e1 aplicados.'
 'Marcar Recomendadas'='Seleciona 21 op~u00e7~u00f5es. Mant~u00e9m MSI, HVCI e Windows Search desmarcados. N~u00e3o aplica nada.'
 'Aplicar Selecionadas'='Aplica s~u00f3 as caixas marcadas ap~u00f3s confirma~u00e7~u00e3o. Verifique o impacto de cada item antes de continuar.'
 'Baixar PBO2 Tuner (.zip)'='Salva o ZIP em Downloads sem executar. Defender e FACEIT podem bloquear o driver.'
 'Selecionar PBO2 tuner.exe'='Indique o arquivo extra~u00eddo de fonte confi~u00e1vel. Selecionar n~u00e3o inicia o programa.'
 'Apenas Aplicar'='Envia o valor agora. Pode causar travamentos. Uma tarefa existente poder~u00e1 reaplicar o valor antigo.'
 'Aplicar e Criar Tarefa'='Envia o valor agora e substitui a tarefa ~u00fanica para logon e retorno da suspens~u00e3o. Use apenas ap~u00f3s testar a estabilidade.'
 'Remover Tarefa'='Interrompe as pr~u00f3ximas aplica~u00e7~u00f5es autom~u00e1ticas. N~u00e3o altera o valor atual.'
 'Reverter PBO2'='Envia zero a todos os n~u00facleos e exclui a tarefa ap~u00f3s sucesso do processo. N~u00e3o restaura ajustes da BIOS.'
 'Selecionar .exe do jogo'='Escolhe o execut~u00e1vel sem inici~u00e1-lo. Prefira o jogo ao lan~u00e7ador.'
 'Aplicar ao jogo'='Salva somente as op~u00e7~u00f5es marcadas. Tela inteira usa o caminho e QoS usa o nome do arquivo.'
 'Remover'='Restaura os ajustes registrados para esse jogo. Pode remover a pol~u00edtica de rede compartilhada pelo mesmo nome.'
 'Aplicar'='Desabilita a abertura autom~u00e1tica dos itens marcados no pr~u00f3ximo logon. N~u00e3o desinstala programas.'
 'Atualizar Lista'='Rel~u00ea programas e status. Marca~u00e7~u00f5es ainda n~u00e3o aplicadas podem ser perdidas.'
 'Filtrar Recomendadas'='Alterna entre guias compat~u00edveis e a lista completa. N~u00e3o modifica o hardware.'
 'Mostrar todos os guias'='Exibe tamb~u00e9m op~u00e7~u00f5es que podem n~u00e3o se aplicar ao computador.'
 'Abrir Tela / Escala'='Abre Tela para conferir resolu~u00e7~u00e3o e escala. S~u00f3 uma mudan~u00e7a manual afeta a imagem.'
 'Abrir Taxa de Atualiza~u00e7~u00e3o (Hz)'='Abre Tela avan~u00e7ada. Alterar a frequ~u00eancia pode apagar a tela por alguns instantes.'
 'Abrir ClearType'='Abre o assistente de nitidez de texto. Concluir salva a calibra~u00e7~u00e3o escolhida.'
 'Abrir Som'='Abre os dispositivos de ~u00e1udio. Alterar o formato pode interromper a reprodu~u00e7~u00e3o.'
 'Reiniciar na BIOS/UEFI'='Reinicia imediatamente ap~u00f3s confirma~u00e7~u00e3o. Salve o trabalho antes de entrar no firmware.'
 'O que fazer'='Abre as instru~u00e7~u00f5es deste guia sem executar os passos.'
 'Impacto Real'='Mostra poss~u00edveis benef~u00edcios e limita~u00e7~u00f5es antes da decis~u00e3o. N~u00e3o altera configura~u00e7~u00f5es.'
 'Como reverter?'='Mostra como desfazer manualmente o ajuste. A leitura n~u00e3o executa a revers~u00e3o.'
 'Fechar diagn~u00f3stico'='Oculta o resumo. O hist~u00f3rico permanece em log.txt.'
 'Reabrir'='Solicita eleva~u00e7~u00e3o pelo Windows. Confirme apenas se confiar no arquivo.'
 'Reiniciar'='Reinicia imediatamente no firmware. Trabalho n~u00e3o salvo pode ser perdido.'
 'Reiniciar agora'='Reinicia o Windows imediatamente para concluir altera~u00e7~u00f5es. Salve os arquivos antes.'
 'Depois'='Adia o rein~u00edcio. Algumas mudan~u00e7as ficam pendentes at~u00e9 reiniciar.'
 'Fechar'='Fecha apenas esta mensagem. N~u00e3o desfaz opera~u00e7~u00f5es conclu~u00eddas.'
 'Cancelar'='Fecha a confirma~u00e7~u00e3o sem iniciar a a~u00e7~u00e3o proposta.'
 'Desativar'='Prossegue para a confirma~u00e7~u00e3o de HVCI. Desativ~u00e1-lo reduz a prote~u00e7~u00e3o do kernel.'
 'Reverter HVCI'='Abre a restaura~u00e7~u00e3o da Integridade da Mem~u00f3ria. Pode exigir rein~u00edcio.'
 'Baixar'='Inicia o download do ZIP. N~u00e3o desative o antiv~u00edrus caso ele sinalize o arquivo.'
 'Reverter'='Confirma a restaura~u00e7~u00e3o indicada. Arquivos tempor~u00e1rios apagados n~u00e3o s~u00e3o recuperados.'
}
function ShowButtonHelp($button){
 $name=$button.Content.Text
 $message=$actionHelp[$name]
 if($name -eq 'Reverter' -and $button.Tag -eq 'Reverter'){$message=$actionHelp['Reverter PBO2']}
 elseif($name -eq 'Reverter' -and $button.Tag){$message="Restaura apenas $($button.Tag) pelo backup. "+$itemHelp[$button.Tag].Split('|')[2]}
 elseif($name -like '*Ver detalhes'){$message='Exibe ou recolhe as opera~u00e7~u00f5es desta categoria. N~u00e3o repete comandos.'}
 elseif($button.DataContext -is [string] -and $button.DataContext){$message=$button.DataContext}
 $tip=[Windows.Controls.Primitives.Popup]::new()
 $tip.PlacementTarget=$button;$tip.Placement='Bottom';$tip.StaysOpen=$false
 $panel=[Windows.Controls.StackPanel]::new();$panel.Width=305
 $card=Card $panel
 $null=Txt $card $name 14 $cyan
 $null=Txt $card $message 13
 $tip.Child=$panel
 $tip.IsOpen=$true
}
function Btn($parent,$value,$handler,$primary=$false,$tag=$null){
 $b=[Windows.Controls.Button]::new()
 $t=[Windows.Controls.TextBlock]::new();$t.Text=$value;$t.TextWrapping='Wrap'
 $b.Content=$t;$b.Tag=$tag
 if($primary){$b.Background=$Window.Resources['Glow']}
 $b.Add_Click($handler)
 if($CheckOnly){$ui.TestButtons[$value]=$b}
 $pair=Panel $parent DockPanel
 $help=[Windows.Controls.Button]::new()
 $help.Content='?';$help.Foreground=$gray;$help.Background='#0C111B'
 $help.Padding='2,0';$help.Width=21;$help.Height=23;$help.FontSize=12
 $help.Tag=$b;$help.ToolTip="Ajuda ~u2022 $value"
 $help.Add_Click({ShowButtonHelp $this.Tag})
 [Windows.Controls.DockPanel]::SetDock($help,'Right')
 AddChild $pair $help
 AddChild $pair $b
 $b
}
function Check($parent,$value,$on=$false){
 $b=[Windows.Controls.CheckBox]::new();$b.Foreground=$white;$b.IsChecked=$on;$b.Margin='0,8,4,8';$b.VerticalContentAlignment='Center'
 $t=[Windows.Controls.TextBlock]::new();$t.Text=$value;$t.TextWrapping='Wrap';$b.Content=$t
 AddChild $parent $b
 $b
}
function Get-OPTDialogBounds($owner){
 $handle=[Windows.Interop.WindowInteropHelper]::new($owner).Handle
 $monitor=[System.Windows.Forms.Screen]::FromHandle($handle).WorkingArea
 $source=[Windows.PresentationSource]::FromVisual($owner)
 $scale=$source.CompositionTarget.TransformToDevice
 $center=$owner.PointToScreen([Windows.Point]::new($owner.ActualWidth/2,$owner.ActualHeight/2))
 [pscustomobject]@{Area=$monitor;X=$scale.M11;Y=$scale.M22;Center=$center}
}
function Set-OPTDialogBounds($dialog,$owner){
 if(!$owner.IsVisible){return}
 $bounds=Get-OPTDialogBounds $owner
 $area=$bounds.Area
 $dialog.MaxHeight=[math]::Max(1.0,($area.Height-24)/$bounds.Y)
 $dialog.Width=[math]::Min(500.0,($area.Width-24)/$bounds.X)
 if(!$dialog.IsLoaded){return}
 $dialog.UpdateLayout()
 $w=$dialog.ActualWidth*$bounds.X;$h=$dialog.ActualHeight*$bounds.Y
 $px=[math]::Max([double]$area.Left+6,[math]::Min($bounds.Center.X-$w/2,$area.Right-$w-6))
 $py=[math]::Max([double]$area.Top+6,[math]::Min($bounds.Center.Y-$h/2,$area.Bottom-$h-6))
 $dialog.Left=$px/$bounds.X;$dialog.Top=$py/$bounds.Y
}
function Restore-OPTFocus($control,$offset){
 if(!$Window.IsVisible){return}
 if($Window.IsActive -and $control -is [Windows.UIElement] -and $control.IsVisible -and $control.IsEnabled -and $control.Focusable){
 $null=$control.Focus()
 }
 if($null -ne $offset){$Scroll.ScrollToVerticalOffset([double]$offset)}
}
function Show-OPTModal($dialog,$initial,$viewport){
 $Window.Dispatcher.VerifyAccess()
 if(!$Window.IsActive -or !$Window.IsVisible){return}
 $oldEffect=$Window.Content.Effect
 $focus=[Windows.Input.Keyboard]::FocusedElement
 $offset=$Scroll.VerticalOffset
 $blur=[Windows.Media.Effects.BlurEffect]::new();$blur.Radius=5
 try{
 Set-OPTDialogBounds $dialog $Window
 $dialog.Add_SizeChanged({
 if($this.IsLoaded -and $this.IsVisible){Set-OPTDialogBounds $this $Window}
 })
 $dialog.Add_ContentRendered({
 Set-OPTDialogBounds $this $Window
 if($this.IsActive){$null=$initial.Focus()}
 $viewport.ScrollToTop()
 })
 $dialog.Add_PreviewKeyDown({param($sender,$eventArgs)
 if($eventArgs.Key -eq 'Escape'){$eventArgs.Handled=$true;$sender.Tag='Cancel';$sender.Close()}
 })
 $Window.Content.Effect=$blur
 $null=$dialog.ShowDialog()
 }finally{
 $Window.Content.Effect=$oldEffect
 Restore-OPTFocus $focus $offset
 }
}
function Popup($title,$msg,$ok='Continuar',$point=$false,$individual='',$cancel='Cancelar',$history=$null,$rollback=$false){
 $d=[Windows.Window]::new()
 $d.Title='OPTManager';$d.Background='#05070D';$d.Foreground=$white;$d.Width=500;$d.SizeToContent='Height';$d.ResizeMode='NoResize';$d.WindowStartupLocation='CenterScreen'
 if($Window.IsVisible){$d.Owner=$Window;$d.WindowStartupLocation='CenterOwner'}
 $d.Resources=$Window.Resources
 $scoped=($point -or $null -ne $history -or $title -in 'Integridade da Mem~u00f3ria','Conflitos detectados')
 $wrap=[Windows.Controls.StackPanel]::new();$wrap.Margin=22
 if($scoped){
 $viewport=[Windows.Controls.ScrollViewer]::new()
 $viewport.HorizontalScrollBarVisibility='Disabled';$viewport.VerticalScrollBarVisibility='Auto'
 $viewport.Content=$wrap;$d.Content=$viewport
 }else{$d.Content=$wrap}
 $null=Txt $wrap $title 22 $cyan
 if($simulation){
 $notice=if($scoped){'SIMULA~u00c7~u00c3O ~u2014 Nenhum ponto real ser~u00e1 criado e nenhuma otimiza~u00e7~u00e3o real ser~u00e1 aplicada. Os dados s~u00e3o fict~u00edcios.'}else{'SIMULA~u00c7~u00c3O - Nenhuma altera~u00e7~u00e3o real.'}
 $msg=$notice+[Environment]::NewLine+[Environment]::NewLine+$msg.Replace('C:\OPTManager-backup','mem~u00f3ria da sess~u00e3o')
 }
 $null=Txt $wrap $msg 15
 if($point -and $history -and !$history.DefaultPoint){
 $link=Txt $wrap "For~u00e7ar cria~u00e7~u00e3o de novo ponto de restaura~u00e7~u00e3o (~u00faltimo ponto: $($history.Latest.Name) ~u2014 $($history.Latest.Age))" 13 '#00BFFF'
 $link.Cursor=[Windows.Input.Cursors]::Hand;$link.Focusable=$true
 $option=Check $wrap 'Criar um novo Ponto de Restaura~u00e7~u00e3o do Windows' $false
 $option.Visibility='Collapsed';$link.Tag=$option
 $link.Add_MouseLeftButtonUp({$this.Tag.Visibility='Visible';$null=$this.Tag.Focus();$this.Tag.BringIntoView()})
 $link.Add_KeyDown({param($sender,$e) if($e.Key -in 'Enter','Space'){$sender.Tag.Visibility='Visible';$null=$sender.Tag.Focus();$sender.Tag.BringIntoView();$e.Handled=$true}})
 }elseif($point){
 $option=Check $wrap 'Criar Ponto de Restaura~u00e7~u00e3o do Windows' $true
 }
 $row=Panel $wrap WrapPanel
 if($scoped){
 $limitWidth=if($Window.IsVisible){[math]::Min(430.0,([double]$Window.ActualWidth-72))}else{430.0}
 $row.MaxWidth=$limitWidth
 }
 $d.Tag='Cancel'
 $confirmButton=Btn $row $ok {$d.Tag='OK';$d.Close()} $true
 if($title -eq 'Escolha a revers~u00e3o'){$confirmButton.IsEnabled=$canLast}
 if($title -eq 'Conflitos detectados'){$confirmButton.IsDefault=$false}
 if($ok -eq 'Aplicar'){$confirmButton.DataContext='Confirma a sele~u00e7~u00e3o exibida. S~u00f3 solicita um ponto se a caixa estiver marcada. Em simula~u00e7~u00e3o n~u00e3o altera o Windows.'}
 if($ok -eq 'Reverter'){$confirmButton.DataContext=$msg}
 if($individual){
 $secondary=Btn $row $individual {$d.Tag='Undo';$d.Close()}
 if($individual -eq 'Reverter HVCI'){$secondary.IsEnabled=($ui.CanUndo['8.1'] -or $ui.CanOriginal['8.1'])}
 if($title -eq 'Escolha a revers~u00e3o'){$secondary.IsEnabled=$canOriginal}
 }
 if($rollback){$null=Btn $row 'Desfazer confirmados' {$d.Tag='Rollback';$d.Close()}}
 $initial=$confirmButton
 if($cancel){$initial=Btn $row $cancel {$d.Close()}}
 if($scoped){
 foreach($pair in $row.Children){$pair.MaxWidth=$limitWidth}
 if($history -and !$point){$confirmButton.DataContext='Solicita um ponto independente das otimiza~u00e7~u00f5es, somente em mem~u00f3ria na simula~u00e7~u00e3o.'}
 if($history -and !$point -and !$simulation -and !$releaseReal){$confirmButton.DataContext='Fecha a consulta de leitura. Nenhum ponto foi criado.'}
 }
 if($CheckOnly){
 $d.Tag=if($ui.TestAnswer){$ui.TestAnswer}else{'Cancel'}
 }elseif($scoped){Show-OPTModal $d $initial $viewport}
 else{$null=$d.ShowDialog()}
 if($point){$ui.Point=[bool]$option.IsChecked}
 $d.Tag
}
function Info($title,$msg){$null=Popup $title $msg 'Fechar' $false '' ''}
function Test-OPTExternal($action){
 if($simulation){Info 'Simula~u00e7~u00e3o' "Atalho previsto: $action. Nenhum processo externo iniciado.";return $false}
 if(!$releaseReal){Info 'Modo de desenvolvimento' 'A~u00e7~u00e3o externa bloqueada at~u00e9 a etapa 18.';return $false}
 return $true
}
if(!$simulation -and $releaseReal){
if(!$admin){
 if($LocalFile){
 if((Popup 'Permiss~u00e3o de administrador' 'Deseja reabrir o OPTManager como administrador com a mesma conta?' 'Reabrir') -eq 'OK'){
 try{Start-Process -FilePath (Get-Process -Id $PID).Path -ArgumentList "-NoProfile -STA -File `"$LocalFile`"" -Verb RunAs}catch{Info 'Eleva~u00e7~u00e3o cancelada' $_.Exception.Message}
 }
 }else{Info 'Permiss~u00e3o necess~u00e1ria' 'Abra o PowerShell como Administrador e execute o comando novamente.'}
 return
}
# A6: no ACL maintenance or persistent session lock on startup.
}
$pages=@()
$tabs='In~u00edcio','Otimiza~u00e7~u00f5es Autom~u00e1ticas','Otimiza~u00e7~u00f5es Semi-Autom~u00e1ticas','Otimiza~u00e7~u00f5es Manuais'
function Navigate($index){
 $ui.Index=$index
 foreach($i in 0..3){
 $pages[$i].Visibility=if($i -eq $index){'Visible'}else{'Collapsed'}
 $ui.Buttons[$i].Background=if($i -eq $index){$Window.Resources['Glow']}else{'#0C111B'}
 }
 $TitleText.Text=$tabs[$index]
 $Scroll.ScrollToTop()
}
foreach($i in 0..3){
 $pages+=Panel $Page
 $b=Btn $Nav $tabs[$i] {Navigate $this.Tag} $false $i
 $b.HorizontalContentAlignment='Left';$b.MinHeight=50
 $ui.Buttons+=$b
}
function Update-OPTButtons($state){
 $Window.Dispatcher.VerifyAccess()
 $ui.CanUndo=@{};$ui.CanOriginal=@{};$ui.Recovery=$null
 if($simulation -and $null -ne $state.CanOriginal){
 $ui.CanUndo=$state.CanUndo;$ui.CanOriginal=$state.CanOriginal;$ui.Recovery=$state.Recovery
 }
 foreach($key in $ui.ReverseButtons.Keys){$ui.ReverseButtons[$key].IsEnabled=($ui.CanUndo[$key] -or $ui.CanOriginal[$key])}
 foreach($key in $ui.AssistedUndo.Keys){$ui.AssistedUndo[$key].IsEnabled=($ui.CanUndo[$key] -or $ui.CanOriginal[$key])}
 if($ui.RemoveTask){$ui.RemoveTask.IsEnabled=[bool]$state.CanRemoveTask}
 if($ui.ResetPbo){$ui.ResetPbo.IsEnabled=[bool]$ui.CanOriginal['PBO']}
 if($ui.AllUndo){$ui.AllUndo.IsEnabled=($ui.CanUndo.Count -or $ui.CanOriginal.Count)}
}
function Show-OPTRecovery {
 $Window.Dispatcher.VerifyAccess()
 $r=$ui.Recovery
 if(!$r -or $ui.Busy -or !$simulation){return}
 $answer=Popup 'Lote interrompido' "Lote $($r.Id). Alvos conclu~u00eddos ou j~u00e1 no destino: $($r.Done) de $($r.Count). Continuar rel~u00ea o restante. Encerrar preserva os valores atuais e cancela as inten~u00e7~u00f5es restantes. Cancelar deixa a decis~u00e3o para depois." 'Continuar lote' $false 'Encerrar restante' 'Cancelar' $null $r.Rollback
 if($answer -in 'OK','Undo','Rollback'){
 $choice=@{OK='Continue';Undo='Stop';Rollback='Rollback'}[$answer]
 StartWork @{Mode='Recover';Choice=$choice;BatchId=$r.Id}
 }
}
function StartWork($request){
 $Window.Dispatcher.VerifyAccess()
 if($ui.Busy){return}
 if(!$simulation -and $request.Mode -ne 'Scan'){Info 'Modo de desenvolvimento' 'Opera~u00e7~u00e3o real bloqueada at~u00e9 a etapa 18.';return}
 if($request.Mode -eq 'Apply' -and !($request.Items -or $request.Game -or $request.Pbo -or $request.Startup)){return}
 if($CheckOnly){
 $ui.TestRuns++;$ui.TestState=[hashtable]::Synchronized(@{})
 & $worker $request $ui.TestState $null @($names.Keys) $true $model
 Update-OPTButtons $ui.TestState
 return
 }
 $ui.Busy=$true;foreach($i in 0..2){$pages[$i].IsEnabled=$false};$Result.Visibility='Collapsed'
 $Window.Dispatcher.VerifyAccess()
 $Progress.Value=0;$Progress.IsIndeterminate=$true;$Stage.Text='Preparando'
 # Only plain data crosses threads. The DispatcherTimer reads results after EndInvoke.
 $ui.State=[hashtable]::Synchronized(@{});$ui.State.Stage='Preparando'
 if($request.Point -and $request.Mode -in 'Point','Apply'){
 $ui.State.Protecting=$true
 $cancelRead.Content='Cancelar prote~u00e7~u00e3o';$cancelRead.IsEnabled=$true;$cancelRead.Visibility='Visible'
 }
 if($request.PointQuery){$ui.State.Ticket=$request.Ticket;$Stage.Text='Consultando pontos de restaura~u00e7~u00e3o'}
 try{
 $ui.PS=[PowerShell]::Create()
 $request.SourceFile=$LocalFile
 $null=$ui.PS.AddScript($worker.ToString()).AddArgument($request).AddArgument($ui.State).AddArgument($dir).AddArgument(@($names.Keys)).AddArgument($simulation).AddArgument($model)
 $ui.Handle=$ui.PS.BeginInvoke();$timer.Start()}catch{$cancelRead.Visibility='Collapsed';$ui.Busy=$false;foreach($i in 0..2){$pages[$i].IsEnabled=$true};$Progress.IsIndeterminate=$false;$Stage.Text='Falha ao iniciar';if($ui.PS){$ui.PS.Dispose();$ui.PS=$null;$ui.Handle=$null};Info 'Falha ao iniciar' $_.Exception.Message}
}
function Undo($target=''){
 if(!$simulation -or $ui.Busy){return}
 $canLast=if($target){[bool]$ui.CanUndo[$target]}else{$ui.CanUndo.Count -gt 0}
 $canOriginal=if($target){[bool]$ui.CanOriginal[$target]}else{$ui.CanOriginal.Count -gt 0}
 if(!$canLast -and !$canOriginal){return}
 $scope=if($target){$target}else{'todos os grupos'}
 $choice=Popup 'Escolha a revers~u00e3o' "Sele~u00e7~u00e3o: $scope. Desfazer retorna ao estado anterior ao ~u00faltimo lote da sele~u00e7~u00e3o. Recuperar original retorna ao primeiro estado salvo de cada alvo." 'Desfazer ~u00faltima aplica~u00e7~u00e3o' $false 'Recuperar original'
 if($choice -in 'OK','Undo'){StartWork @{Mode='Undo';Target=$target;Original=($choice -eq 'Undo')}}
}
function Get-OPTQueryStep($ticket,$response,$cancelled,$active){
 if(!$ticket -or $ticket -cne $response -or $cancelled){return 'Drop'}
 if(!$active){return 'Wait'}
 return 'Confirm'
}
function Test-OPTCanQuery {
 return (!$ui.Busy -and !$ui.PendingPoint -and !$ui.Confirming -and !$ui.Closing)
}
function Format-OPTPointInfo($history){
 if($history.Failed){
 $why=switch($history.Status){
 'Unavailable' {'recurso indispon~u00edvel ou prote~u00e7~u00e3o desativada'}
 'Denied' {'permiss~u00e3o insuficiente'}
 'Timeout' {'tempo limite excedido'}
 'Inconsistent' {'dados incompletos ou inconsistentes'}
 default {'falha na consulta'}
 }
 return "Hist~u00f3rico n~u00e3o confirmado ($why). N~u00e3o foi poss~u00edvel determinar se h~u00e1 pontos no Windows ou do OPTManager."
 }
 if($history.Status -eq 'Empty'){return 'Nenhum ponto de restaura~u00e7~u00e3o encontrado no Windows.'}
 $lines=@()
 if($history.Latest){
 $prefix=if($history.Future -or $history.Invalid){'~u00daltimo ponto com data v~u00e1lida'}else{'~u00daltimo ponto geral do Windows'}
 $lines+="$prefix ~u2014 $($history.Latest.Name), $($history.Latest.Age) ($($history.Latest.Local))."
 }
 if($history.App){$lines+="~u00daltimo ponto identificado como OPTManager ~u2014 $($history.App.Age) ($($history.App.Local))."}
 elseif($history.HasApp){$lines+='H~u00e1 uma descri~u00e7~u00e3o do OPTManager, mas a data n~u00e3o ~u00e9 confi~u00e1vel.'}
 else{$lines+='Nenhum ponto identificado como OPTManager.'}
 if($history.Invalid){$lines+="Data inv~u00e1lida em $($history.Invalid) registro(s)."}
 if($history.Future){$lines+="Data futura em $($history.Future) registro(s)."}
 if($history.Invalid -or $history.Future){$lines+='Esses registros n~u00e3o comprovam prote~u00e7~u00e3o recente.'}
 $lines -join [Environment]::NewLine
}
function New-OPTConfirmation($request,$history){
 $items=$request.Items
 $title=if($request.Manual -or $history.DefaultPoint){'Ponto de Restaura~u00e7~u00e3o'}else{'Confirmar Altera~u00e7~u00f5es'}
 $lines=@()
 if($request.Manual){$lines+='Criar um novo ponto de restaura~u00e7~u00e3o do Windows sem aplicar ajustes?'}
 elseif($items){
 $lines+="Otimiza~u00e7~u00f5es autom~u00e1ticas selecionadas ($($items.Count))"
 foreach($id in $items){$lines+="$id  $($names[$id])"}
 }elseif($request.Pbo){
 $task=if($request.PboAction -eq 'Schedule'){'aplicar e criar ou atualizar a tarefa de logon e retorno da suspens~u00e3o'}else{'apenas aplicar, sem mudar tarefas existentes'}
 $lines+="A~u00e7~u00e3o assistida ~u2014 PBO2, ajuste $($request.Offset), $task."
 $lines+='Use um execut~u00e1vel verificado. O undervolt pode causar travamentos e perda de dados. Defender ou FACEIT podem bloquear o WinRing0.'
 }elseif($request.Game){
 $options=@(if($request.Layer){'desabilitar otimiza~u00e7~u00f5es de tela inteira'};if($request.Qos){'QoS por nome do execut~u00e1vel'})
 $lines+="A~u00e7~u00e3o assistida ~u2014 $($request.Game) ~u2014 $($options -join ' e ')."
 }elseif($request.Startup){
 $lines+='A~u00e7~u00e3o assistida ~u2014 desabilitar na inicializa~u00e7~u00e3o'
 foreach($entry in $request.Startup){$lines+="$($entry.Name) ~u2014 $($entry.Path)"}
 }else{throw 'Sele~u00e7~u00e3o vazia.'}
 if($items -contains '3.1'){$lines+='O plano inclui servi~u00e7os, localiza~u00e7~u00e3o e limpeza irrevers~u00edvel de tempor~u00e1rios com mais de 24 horas.'}
 if($items -contains '7.1' -or $items -contains '4.2'){$lines+='Atualiza~u00e7~u00f5es autom~u00e1ticas podem ser adiadas. Verifique o Windows e os aplicativos.'}
 if($items -contains '5.2'){$lines+='As altera~u00e7~u00f5es do driver podem exigir reconex~u00e3o da Ethernet.'}
 $lines+='';$lines+=Format-OPTPointInfo $history
 if(!$request.Manual -and $history.DefaultPoint){$lines+='Recomendamos solicitar um novo ponto antes dos ajustes.'}
 $lines+='O ponto do Windows n~u00e3o garante recupera~u00e7~u00e3o integral. Ele n~u00e3o valida o backup original nem o di~u00e1rio de altera~u00e7~u00f5es. A revers~u00e3o por ciclo e a recupera~u00e7~u00e3o do original exigem hist~u00f3rico pr~u00f3prio verificado.'
 $lines+='Backups legados sem comprova~u00e7~u00e3o de origem permanecem somente para leitura.'
 if(!$request.Manual -and !$history.DefaultPoint){$lines+='Por padr~u00e3o, nenhum ponto novo ser~u00e1 solicitado. Use o link e marque a caixa para solicitar.'}
 if(!$request.Manual){$lines+='Apenas a caixa marcada solicita um novo ponto. Se solicitado e n~u00e3o confirmado, nenhum ajuste ser~u00e1 iniciado.'}
 $lines+='A prote~u00e7~u00e3o do sistema e a frequ~u00eancia configurada no Windows ser~u00e3o preservadas.'
 [pscustomobject]@{Title=$title;Text=($lines -join [Environment]::NewLine)}
}
function Get-OPTConfirmedRequest($request,$answer,$checked){
 if($answer -cne 'OK'){return}
 $copy=$request.Clone()
 $copy.Point=($copy.Manual -or [bool]$checked)
 $copy.Mode=if($copy.Manual){'Point'}else{'Apply'}
 $copy
}
function Cancel-OPTRead {
 if(!$ui.State -or !$ui.Busy){return}
 $state=$ui.State
 [Threading.Monitor]::Enter($state.SyncRoot)
 try{
 if(!$ui.PendingPoint -and !$state.Protecting){return}
 $state.Cancel=$true
 }finally{[Threading.Monitor]::Exit($state.SyncRoot)}
 $Stage.Text='Cancelando'
 $cancelRead.IsEnabled=$false
}
function Start-OPTRestoreQuery($request){
 $Window.Dispatcher.VerifyAccess()
 if(!(Test-OPTCanQuery)){return}
 $ticket=[guid]::NewGuid().ToString('N')
 $focus=if(!$CheckOnly){[Windows.Input.Keyboard]::FocusedElement}
 $ui.PendingPoint=@{Ticket=$ticket;Request=$request.Clone();Focus=$focus;Offset=$Scroll.VerticalOffset;Clock=[Diagnostics.Stopwatch]::StartNew()}
 $query=@{Mode='Scan';PointQuery=$true;Ticket=$ticket}
 if($CheckOnly){
 $status=[hashtable]::Synchronized(@{})
 $reader=[PowerShell]::Create()
 try{
 if($ui.R24Case){$query.R24Case=$ui.R24Case}
 $null=$reader.AddScript($worker.ToString()).AddArgument($query).AddArgument($status).AddArgument($null).AddArgument(@($names.Keys)).AddArgument($true).AddArgument($model)
 if($ui.R24Case){
 $op=$reader.BeginInvoke()
 if($ui.R24Case -in 'Cancel','Closing'){
 while(!$op.IsCompleted -and !$status.NativeStarted -and $ui.PendingPoint.Clock.ElapsedMilliseconds -lt 10000){[Threading.Thread]::Sleep(5)}
 $status[$ui.R24Case]=$true
 }
 if(!$op.AsyncWaitHandle.WaitOne(12000)){$status.Cancel=$true;throw 'R24: consulta sem resposta.'}
 $null=$reader.EndInvoke($op)
 $ui.R24Result=$status
 }else{$null=$reader.Invoke()}
 if($reader.HadErrors -or !$status.History){throw 'Falha ao testar a consulta.'}
 }finally{$reader.Dispose()}
 Complete-OPTRestoreQuery $status
 return
 }
 $cancelRead.Content='Cancelar consulta';$cancelRead.IsEnabled=$true;$cancelRead.Visibility='Visible'
 StartWork $query
 if(!$ui.Busy){$cancelRead.Visibility='Collapsed';$ui.PendingPoint=$null}
}
function Complete-OPTRestoreQuery($state){
 $Window.Dispatcher.VerifyAccess()
 $pending=$ui.PendingPoint
 if(!$pending -or $pending.Ticket -cne $state.Ticket){return}
 $step=Get-OPTQueryStep $pending.Ticket $state.Ticket ($state.Cancel -or $ui.Closing -or $state.History.Status -eq 'Cancelled') ($CheckOnly -or $Window.IsActive)
 if($step -eq 'Wait'){
 $ui.PendingPoint.Deferred=$true
 $ui.ReadyPoint=$state;$ui.Busy=$true
 $Stage.Text='Consulta pronta. Volte ~u00e0 janela.'
 $timer.Start()
 return
 }
 $ui.PendingPoint=$null;$cancelRead.Visibility='Collapsed'
 $pending.Clock.Stop()
 if(!$CheckOnly){Restore-OPTFocus $pending.Focus $pending.Offset}
 if($step -eq 'Drop'){$Stage.Text='Consulta cancelada';return}
 if(!$state.History){throw 'Consulta sem resposta v~u00e1lida. Nenhum ajuste iniciado.'}
 if(!$CheckOnly -and $pending.Deferred -and $pending.Clock.Elapsed.TotalSeconds -gt 5){
 Start-OPTRestoreQuery $pending.Request
 return
 }
 if($pending.Request.ReadOnly){
 $text=(Format-OPTPointInfo $state.History)+[Environment]::NewLine+'Somente leitura. A cria~u00e7~u00e3o real est~u00e1 bloqueada at~u00e9 a etapa 18. Use -Simular para testar.'
 if($CheckOnly -and $ui.R24Case){$ui.R24Text=$text}
 $null=Popup 'Ponto de Restaura~u00e7~u00e3o' $text 'Fechar' $false '' '' $state.History
 return
 }
 $ui.Confirming=$true
 try{ApplyChanges $pending.Request $state.History}
 finally{$ui.Confirming=$false}
}
function Test-OPTConfirmation {
 $results=[Collections.Generic.List[string]]::new()
 $r=@{Items=@('8.5')}
 $testHistory=[pscustomobject]@{Status='App';HasApp=$true;Failed=$false;DefaultPoint=$false;Latest=@{Name='OPTManager';Age='h~u00e1 1 dia';Local='01/01/2026'};App=@{Age='h~u00e1 1 dia';Local='01/01/2026'}}
 $before=$ui.TestRuns
 $ui.Busy=$true
 try{Start-OPTRestoreQuery $r;if($ui.PendingPoint -or $ui.TestRuns -ne $before){throw 'U01'}}finally{$ui.Busy=$false}
 $results.Add('U01')
 if((Get-OPTQueryStep 'nova' 'antiga' $false $true) -ne 'Drop'){throw 'U02'}
 $results.Add('U02')
 if((Get-OPTConfirmedRequest $r 'Cancel' $true) -or (Get-OPTConfirmedRequest $r '' $true)){throw 'U03'}
 $results.Add('U03')
 if((Get-OPTConfirmedRequest $r 'OK' $false).Point -or !(Get-OPTConfirmedRequest $r 'OK' $true).Point){throw 'U04'}
 $results.Add('U04')
 $preview=New-OPTConfirmation $r $testHistory
 if($preview.Title -ne 'Confirmar Altera~u00e7~u00f5es' -or $preview.Text -notlike '*somente para leitura*' -or $preview.Text -match 'permanece protegido' -or $preview.Text -notlike '*Chrome*Edge*'){throw 'U05'}
 $results.Add('U05')
 if((Get-OPTQueryStep 'atual' 'atual' $false $false) -ne 'Wait' -or (Get-OPTQueryStep 'atual' 'atual' $false $true) -ne 'Confirm'){throw 'U06'}
 $results.Add('U06')
 return $results.ToArray()
}
function Test-OPTAsyncPoint {
 $passed=[Collections.Generic.List[string]]::new()
 foreach($scenario in 'Cancel','Closing','Protection'){
 $src=[hashtable]::Synchronized(@{Rows=@();Allowed=$true;Protection=$true;Frequency=@{Type='Absent';Value=$null};Reads=0;Requests=0;Delay=4000})
 $fixture=[hashtable]::Synchronized(@{Restore=$src;Values=@{};Point=$false})
 $state=[hashtable]::Synchronized(@{})
 $query=@{Mode='Scan';PointQuery=$true;Ticket=$scenario}
 if($scenario -eq 'Protection'){$query=@{Mode='Apply';Items=@('8.5');Point=$true};$state.Protecting=$true}
 $ps=[powershell]::Create()
 try{
 $null=$ps.AddScript($worker.ToString()).AddArgument($query).AddArgument($state).AddArgument($null).AddArgument(@($names.Keys)).AddArgument($true).AddArgument($fixture)
 $op=$ps.BeginInvoke()
 $clock=[Diagnostics.Stopwatch]::StartNew()
 while(!$op.IsCompleted -and !$src.Reads -and $clock.ElapsedMilliseconds -lt 12000){[Threading.Thread]::Sleep(5)}
 if(!$src.Reads -or $op.IsCompleted){throw "Consulta ass~u00edncrona n~u00e3o iniciada: $scenario"}
 if($scenario -eq 'Closing'){$state.Closing=$true}else{$state.Cancel=$true}
 if(!$op.AsyncWaitHandle.WaitOne(5000)){throw 'Cancelamento sem resposta.'}
 $null=$ps.EndInvoke($op)
 if($ps.Streams.Error.Count -or $fixture.Writes -or $fixture.Attempts -or $src.Requests -or $fixture.Values.Count){throw "Falha ass~u00edncrona: $scenario"}
 if($scenario -eq 'Protection'){
 if(!$state.Failed -or !(@($state.Report|Where-Object {$_.Level -eq 'Falha' -and $_.Text -match '^\[POINT_Cancelled\]'}).Count)){throw 'Prote~u00e7~u00e3o cancelada sem bloqueio.'}
 }elseif($state.History.Status -ne 'Cancelled' -or $state.Ticket -cne $scenario){throw "Resposta inesperada: $scenario"}
 $passed.Add($scenario)
 }finally{$ps.Dispose()}
 }
 $passed.ToArray()
}
function Test-OPTR24 {
 if(!$CheckOnly -or !$simulation){throw 'R24: use -Verificar.'}
 $cases=[ordered]@{
 Mixed='Mixed';Empty='Empty';Forbidden='Denied';Disabled='Unavailable'
 Missing='Unavailable';Denied='Denied';StartFailure='Failed'
 Blank='Inconsistent';Base64='Inconsistent';Utf8='Inconsistent';Json='Inconsistent'
 Incomplete='Inconsistent';Array='Inconsistent';Stderr='Failed';Exit='Failed'
 Timeout='Timeout';Cancel='Cancelled';Closing='Cancelled'
 }
 $before=$ui.TestRuns
 $passed=[Collections.Generic.List[string]]::new()
 try{
 foreach($key in $cases.Keys){
 $ui.R24Case=$key;$ui.R24Result=$null;$ui.R24Text=$null
 Start-OPTRestoreQuery @{ReadOnly=$true}
 $s=$ui.R24Result
 $started=$key -notin 'Missing','Denied','StartFailure'
 if(!$s.NativePath -or !$s.RejectedOld -or !$s.Disposed -or $s.History.Status -cne $cases[$key] -or $ui.PendingPoint -or $ui.TestRuns -ne $before){throw "R24 $key / resposta $($s.History.Status)"}
 if([bool]$s.NativeStarted -ne $started -or ($started -and (!$s.NativeExited -or !$s.RoundTrip))){throw "R24 $key / processo"}
 if($key -in 'Timeout','Cancel','Closing' -and !$s.Killed){throw "R24 $key / encerramento"}
 if($key -in 'Cancel','Closing'){
 if($ui.R24Text){throw "R24 $key / di~u00e1logo indevido"}
 }elseif(!$ui.R24Text -or ($s.History.Failed -and $ui.R24Text -notlike '*Hist~u00f3rico n~u00e3o confirmado*')){throw "R24 $key / interface"}
 if($key -eq 'Mixed' -and (!$s.OutputSize -or $s.ErrorSize -or $s.History.App.Seq -ne 8 -or $s.History.Latest.Seq -ne 9 -or $ui.R24Text -notlike '*Atualiza~u00e7~u00e3o*OPTManager*')){throw 'R24 / hist~u00f3rico'}
 if($key -eq 'Stderr' -and (!$s.ErrorSize -or !$s.OutputSize -or $s.NativeExit -ne 0)){throw 'R24 / stderr'}
 if($key -eq 'Exit' -and $s.NativeExit -ne 17){throw 'R24 / c~u00f3digo de sa~u00edda'}
 $passed.Add($key)
 }
 $ui.PendingPoint=@{Ticket='nova'}
 Complete-OPTRestoreQuery @{Ticket='antiga'}
 if($ui.PendingPoint.Ticket -cne 'nova'){throw 'R24 / consulta antiga descartou a atual'}
 $passed.Add('Obsolete')
 }finally{$ui.PendingPoint=$null;$ui.R24Case=$null;$ui.R24Result=$null;$ui.R24Text=$null}
 $passed.ToArray()
}
function ApplyChanges($request,$history=$null){
 $items=$request.Items
 if(!$history -and !(Test-OPTCanQuery)){return}
 if(!$simulation -and !$releaseReal){Info 'Modo de desenvolvimento' 'Aplica~u00e7~u00e3o real bloqueada at~u00e9 a etapa 18. Use -Simular.';return}
 if(!($items -or $request.Game -or $request.Pbo -or $request.Startup -or $request.Manual)){return}
 if(!$history -and $items -contains '8.1'){
 $choice=Popup 'Integridade da Mem~u00f3ria' 'Desativar HVCI reduz a prote~u00e7~u00e3o do kernel oferecida pela seguran~u00e7a baseada em virtualiza~u00e7~u00e3o (VBS). Drivers vulner~u00e1veis podem causar danos. O ajuste s~u00f3 entra em vigor ap~u00f3s reiniciar.' 'Desativar' $false 'Reverter HVCI'
 if($choice -eq 'Undo'){Undo '8.1';return}
 if($choice -ne 'OK'){return}
 }
 if(!$history){Start-OPTRestoreQuery $request;return}
 $preview=New-OPTConfirmation $request $history
 $action=if($request.Manual){'Criar ponto'}else{'Aplicar'}
 $answer=Popup $preview.Title $preview.Text $action (!$request.Manual) '' 'Cancelar' $history
 $confirmed=Get-OPTConfirmedRequest $request $answer $ui.Point
 if($confirmed){StartWork $confirmed}
}
function Meter($parent,$value){
 $bar=[Windows.Controls.ProgressBar]::new();$bar.Height=6;$bar.Margin='0,10,0,5';$bar.Background='#1B2941';$bar.BorderThickness=0;$bar.Foreground=$Window.Resources['Glow'];$bar.Value=$value
 $bar.Effect=[Windows.Media.Effects.DropShadowEffect]::new();$bar.Effect.Color='#00BFFF';$bar.Effect.BlurRadius=7;$bar.Effect.ShadowDepth=0;$bar.Effect.Opacity=.35
 AddChild $parent $bar
 $bar
}
function Overview($hw){
 $p=$pages[0];$p.Children.Clear()
 $Edition.Text=if($simulation){'SIMULA~u00c7~u00c3O | dados fict~u00edcios'}else{$hw.OS+' | somente leitura'}
 $description=if($simulation){'Sess~u00e3o de simula~u00e7~u00e3o. Hardware, ajustes e hist~u00f3rico s~u00e3o fict~u00edcios e mantidos apenas em mem~u00f3ria.'}elseif(!$releaseReal){'Revis~u00e3o de desenvolvimento: leitura do sistema sem altera~u00e7~u00f5es. Use -Simular para testar os bot~u00f5es.'}else{'O ponto do Windows ~u00e9 opcional. O backup original e o di~u00e1rio s~u00e3o validados separadamente.'}
 $null=Txt $p $description 14 $gray
 $grid=[Windows.Controls.Primitives.UniformGrid]::new();$grid.Columns=2;$grid.Margin='0,12,0,6';AddChild $p $grid
 if($simulation){$total=$hw.Total;$used=$total-$hw.Available}
 else{$drive=[IO.DriveInfo]::new('C');$total=$drive.TotalSize/1GB;$used=$total-$drive.AvailableFreeSpace/1GB}
 $values=[ordered]@{'PROCESSADOR'=$hw.CPU;'GPU DEDICADA'=$hw.GPU;'MEM~u00d3RIA RAM'=('{0:N1} / {1:N1} GB' -f ($hw.Ram-$hw.Free),$hw.Ram);"DISCO C:   /   $($hw.Disk)"=('{0:N1} / {1:N1} GB' -f $used,$total);'SISTEMA'="$($hw.Form) ~u2022 $($hw.OS)";'REDE ATIVA'=$hw.Network}
 foreach($k in $values.Keys){
 $c=Card $grid;$c.Parent.Margin='0,0,8,8'
 $null=Txt $c $k 11 $cyan
 $metric=Txt $c $(if($values[$k]){$values[$k]}else{'N~u00e3o detectada'}) 16
 if($k -like 'DISCO*'){$ui.DiskLabel=$metric;$ui.DiskBar=Meter $c (100*$used/$total)}
 if($k -eq 'MEM~u00d3RIA RAM' -and $hw.Ram){$ui.RamLabel=$metric;$ui.RamBar=Meter $c (100*(1-$hw.Free/$hw.Ram))}
 }
 $row=Panel $p WrapPanel
 $null=Btn $row 'Aplicar Recomendadas' {ApplyChanges @{Items=$recommended}} $true
 $ui.AllUndo=Btn $row 'Reverter Tudo' {Undo}
 $ui.AllUndo.IsEnabled=($simulation -and ($ui.CanUndo.Count -or $ui.CanOriginal.Count))
 if($simulation -and $ui.Recovery){$null=Btn $row 'Revisar lote interrompido' {Show-OPTRecovery}}
 $null=Btn $row 'Abrir Pasta de Backup' {if(Test-OPTExternal 'Pasta de backup'){Start-Process explorer.exe $dir}}
 $null=Btn $row 'Criar Ponto de Restaura~u00e7~u00e3o Manual' {if(!$simulation -and !$releaseReal){Start-OPTRestoreQuery @{ReadOnly=$true}}else{ApplyChanges @{Manual=$true}}}
 $null=Btn $row 'Atualizar' {StartWork @{Mode='Scan'}}
}
$p=$pages[1]
$row=Panel $p WrapPanel
foreach($cmd in 'Marcar Todas','Desmarcar Todas','Marcar Recomendadas'){
 $null=Btn $row $cmd {foreach($k in $ui.Checks.Keys){$ui.Checks[$k].IsChecked=($this.Tag -eq 'Marcar Todas' -or ($this.Tag -eq 'Marcar Recomendadas' -and $recommended -contains $k))}} $false $cmd
}
function Selected {
 $selected=@($names.Keys|Where-Object {$ui.Checks[$_].IsChecked})
 if(!$selected.Count){Info 'Nenhum ajuste selecionado' 'Marque pelo menos uma op~u00e7~u00e3o.';return}
 ApplyChanges @{Items=$selected}
}
$null=Btn $row 'Aplicar Selecionadas' {Selected} $true
$groups='','Hardware','Windows e imagem','Servi~u00e7os e privacidade','Aplicativos e atualiza~u00e7~u00f5es','Rede','Multim~u00eddia','Tarefas agendadas','Sistema e perif~u00e9ricos'
$last=''
foreach($k in $names.Keys){
 if($last -ne $k[0]){$last=$k[0];$c=Card $p;$null=Txt $c $groups[[int][string]$last] 17 $cyan}
 $line=Panel $c DockPanel
 $badge=Txt $line 'Aguardando' 12 $gray;$badge.Width=92;$badge.TextAlignment='Right'
 [Windows.Controls.DockPanel]::SetDock($badge,'Right');$ui.Badges[$k]=$badge
 $undoButton=Btn $line 'Reverter' {Undo $this.Tag} $false $k
 $undoButton.IsEnabled=$false;$ui.ReverseButtons[$k]=$undoButton
 $undoButton.Padding='7,3'
 [Windows.Controls.DockPanel]::SetDock($undoButton.Parent,'Right')
 $ui.Checks[$k]=Check $line "$k   $($names[$k])"
 AddItemDetails $c $k 'O que faz, impacto e revers~u00e3o'
}
$null=Btn $p 'Aplicar Selecionadas' {Selected} $true
function Pick($which){
 if($simulation){
 $ui[$which]=if($which -eq 'Pbo'){'C:\Simulacao\PBO2 tuner.exe'}else{'C:\Simulacao\JogoTeste.exe'}
 $ui["$($which)Text"].Text=$ui[$which]
 return
 }
 if(!(Test-OPTExternal 'Selecionar execut~u00e1vel')){return}
 $dialog=[Microsoft.Win32.OpenFileDialog]::new()
 $dialog.Filter=if($which -eq 'Pbo'){'PBO2 Tuner|PBO2 tuner.exe'}else{'Execut~u00e1veis|*.exe'}
 if($dialog.ShowDialog($Window)){
 $ui[$which]=$dialog.FileName
 $ui["$($which)Text"].Text=$dialog.FileName
 }
}
function Assisted($state){
 $p=$pages[2];$p.Children.Clear()
 $c=Card $p
 $null=Txt $c "01    PBO2 Tuner   /   $($state.HW.Socket)" 17 $cyan
 AddItemDetails $c 'PBO' 'Entenda o ajuste por n~u00facleo'
 if($state.HW.Socket -eq 'AM4'){
 $ui.AssistedUndo=@{};$ui.RemoveTask=$null;$ui.ResetPbo=$null
 $null=Txt $c 'Confirme a compatibilidade do seu Ryzen. Use um valor inteiro de -5 a -30. Ao salvar novamente, a mesma tarefa ser~u00e1 atualizada.' 14 $gray
 $ui.Offset=Panel $c TextBox
 $ui.Offset.Text='-5';$ui.Offset.Background='#172339';$ui.Offset.Foreground=$white;$ui.Offset.Padding=8
 $row=Panel $c WrapPanel
 $null=Btn $row 'Baixar PBO2 Tuner (.zip)' {
 if((Popup 'WinRing0 e anti-cheat' 'O Microsoft Defender pode sinalizar WinRing0 como driver vulner~u00e1vel. Um alerta pode ser leg~u00edtimo, mesmo se o arquivo for aut~u00eantico. O FACEIT Anti-Cheat pode bloquear ou sinalizar o driver. N~u00e3o desative as prote~u00e7~u00f5es. O download n~u00e3o ser~u00e1 executado automaticamente.' 'Baixar') -eq 'OK'){StartWork @{Mode='Download'}}
 }
 $null=Btn $row 'Selecionar PBO2 tuner.exe' {Pick 'Pbo'}
 $ui.PboText=Txt $c $ui.Pbo 13 $gray
 $row=Panel $c WrapPanel
 foreach($action in 'Apenas Aplicar','Aplicar e Criar Tarefa','Remover Tarefa','Reverter'){
 $pboButton=Btn $row $action {
 $choice=$this.Tag
 if($choice -eq 'Remover Tarefa'){
 if((Popup 'Remover Tarefa' 'Excluir a tarefa PBO2 Tuner Undervolt sem alterar o valor atual do controlador?' 'Remover Tarefa') -eq 'OK'){StartWork @{Mode='PboRemove'}}
 return
 }
 if(!$ui.Pbo -or (!$simulation -and !(Test-Path -LiteralPath $ui.Pbo -PathType Leaf))){Info 'Execut~u00e1vel ausente' 'Selecione o PBO2 tuner.exe extra~u00eddo. Confira o hist~u00f3rico do Defender. N~u00e3o desative o antiv~u00edrus.';return}
 if($choice -eq 'Reverter'){
 if((Popup 'Reverter PBO2' 'Executar o PBO2 com zero em todos os n~u00facleos e depois remover a tarefa? Use um arquivo verificado. O Defender ou FACEIT pode bloquear o driver.' 'Reverter PBO2') -eq 'OK'){StartWork @{Mode='PboReset';Pbo=$ui.Pbo}}
 return
 }
 if($ui.Offset.Text -notmatch '^-(?:[5-9]|[12]\d|30)$'){Info 'Confira os dados' 'Informe um inteiro entre -5 e -30.';return}
 $mode=if($choice -eq 'Apenas Aplicar'){'Once'}else{'Schedule'}
 ApplyChanges @{Pbo=$ui.Pbo;Offset=$ui.Offset.Text;PboAction=$mode}
 } ($action -eq 'Aplicar e Criar Tarefa') $action
 if($action -eq 'Remover Tarefa'){$ui.RemoveTask=$pboButton;$pboButton.IsEnabled=[bool]$state.CanRemoveTask}
 if($action -eq 'Reverter'){$ui.ResetPbo=$pboButton;$pboButton.IsEnabled=($simulation -and [bool]$ui.CanOriginal['PBO'])}
 }
 }else{$null=Txt $c 'O PBO2 Tuner exige Ryzen AM4 identificado. Consulte Otimiza~u00e7~u00f5es Manuais, item 1.5 para AM5 ou 1.4 para Intel Core.' 14 $gray}
 $c=Card $p
 $null=Txt $c '02    Jogos competitivos' 17 $cyan
 $null=Btn $c 'Selecionar .exe do jogo' {Pick 'Game'}
 $ui.GameText=Txt $c $ui.Game 13 $gray
 $ui.Layer=Check $c 'Desabilitar Otimiza~u00e7~u00f5es de Tela Inteira'
 AddItemDetails $c 'Layer' 'Entenda a tela inteira'
 $ui.Qos=Check $c 'QoS DSCP 46 ~u2022 por nome de execut~u00e1vel'
 AddItemDetails $c 'QoS' 'Entenda a prioridade de rede'
 $null=Btn $c 'Aplicar ao jogo' {
 if(!$ui.Game -or !($ui.Layer.IsChecked -or $ui.Qos.IsChecked)){Info 'Sele~u00e7~u00e3o incompleta' 'Escolha o execut~u00e1vel e pelo menos um ajuste.';return}
 ApplyChanges @{Game=$ui.Game;Layer=$ui.Layer.IsChecked;Qos=$ui.Qos.IsChecked}
 } $true
 foreach($game in $state.Games){
 $line=Panel $c DockPanel
 if($game.Target){$b=Btn $line 'Remover' {Undo $this.Tag} $false $game.Target
 $b.IsEnabled=($ui.CanUndo[$game.Target] -or $ui.CanOriginal[$game.Target])
 $ui.AssistedUndo[$game.Target]=$b
 [Windows.Controls.DockPanel]::SetDock($b.Parent,'Right')}else{$null=Txt $line $game.Status 12 $gray}
 $null=Txt $line $game.Label 13
 }
 $c=Card $p
 $null=Txt $c '03    Programas de inicializa~u00e7~u00e3o' 17 $cyan
 AddItemDetails $c 'Start' 'Entenda a inicializa~u00e7~u00e3o'
 $null=Txt $c 'Marque os programas que devem deixar de abrir ao entrar no Windows.' 14 $gray
 $row=Panel $c WrapPanel
 $null=Btn $row 'Aplicar' {
 $list=@($ui.Startup|Where-Object IsChecked|ForEach-Object Tag)
 if($list.Count){ApplyChanges @{Startup=$list}}else{Info 'Inicializa~u00e7~u00e3o' 'Selecione pelo menos um programa.'}
 } $true
 $null=Btn $row 'Atualizar Lista' {StartWork @{Mode='Scan'}}
 $ui.Startup=@()
 foreach($item in $state.Starts){
 $b=Check $c ($item.Label+$(if($item.Off){' ~u2022 desativado'}))
 $b.Tag=$item;$b.IsEnabled=!$item.Off;$ui.Startup+=$b
 }
}
$guides=ConvertFrom-Json '[{"id":"1.1","title":"1.1 BIOS ~u2014 Perfil XMP / EXPO / DOCP da Mem~u00f3ria RAM","sections":[{"label":"O que fazer","parts":[{"text":"Reinicie o PC e pressione Delete ou F2 para entrar na BIOS da placa-m~u00e3e. V~u00e1 at~u00e9 a aba de configura~u00e7~u00e3o de mem~u00f3ria (ex: OC Tweaker / Ai Tweaker), localize DRAM Configuration > Load XMP / EXPO Setting e selecione o perfil Profile 1 (na frequ~u00eancia m~u00e1xima anunciada dos seus pentes, ex: 3200MHz, 3600MHz ou 6000MHz). Pressione F10 para salvar e sair."}]},{"label":"Impacto Real","parts":[{"text":"Qual ~u00e9 o impacto: Aumenta a taxa de FPS m~u00e9dio e principalmente os 1% Lows (estabilidade contra engasgos) em todos os jogos e acelera o carregamento de aplicativos."},{"text":"Por que acontece: Por padr~u00e3o de seguran~u00e7a JEDEC, toda mem~u00f3ria DDR4/DDR5 roda capada em frequ~u00eancias b~u00e1sicas (ex: 2133MHz ou 4800MHz) at~u00e9 que o perfil XMP/EXPO seja ativado. Em CPUs modernas, o barramento interno de comunica~u00e7~u00e3o entre n~u00facleos e o controlador de mem~u00f3ria sincronizam diretamente com a frequ~u00eancia da RAM; operar na velocidade m~u00e1xima elimina gargalos de largura de banda entre a mem~u00f3ria e o cache do processador."},{"text":"Por que voc~u00ea poderia querer reverter: Se voc~u00ea instalar pentes de mem~u00f3ria de marcas/frequ~u00eancias diferentes no futuro ou se o controlador de mem~u00f3ria apresentar instabilidade (telas azuis com erro MEMORY_MANAGEMENT ou falha no boot), voltar para Auto resolve imediatamente."}]},{"label":"Como reverter?","parts":[{"text":"Passo a passo: Entre na BIOS (Del/F2) > aba de mem~u00f3ria > Load XMP / EXPO Setting > mude para Auto e pressione F10."},{"text":"Por que voc~u00ea poderia querer reverter: Se voc~u00ea instalar pentes de mem~u00f3ria de marcas/frequ~u00eancias diferentes no futuro ou se o controlador de mem~u00f3ria apresentar instabilidade (telas azuis com erro MEMORY_MANAGEMENT ou falha no boot), voltar para Auto resolve imediatamente."}]}]},{"id":"1.2","title":"1.2 BIOS ~u2014 Above 4G Decoding & Re-Size BAR Support (SAM / ReBAR)","sections":[{"label":"O que fazer","parts":[{"text":"Na BIOS da placa-m~u00e3e, v~u00e1 na aba Advanced > PCI Configuration (ou PCI Subsystem Settings). Mude Above 4G Decoding para Enabled. Logo abaixo, a op~u00e7~u00e3o Re-Size BAR Support aparecer~u00e1 ~u2014 mude-a para Enabled. (Nota: certifique-se de que o CSM (Compatibility Support Module) na aba Boot esteja Disabled). Salve com F10."}]},{"label":"Impacto Real","parts":[{"text":"Qual ~u00e9 o impacto: Ganho gratuito de 5% a 15% de FPS em jogos modernos (especialmente em motores Vulkan e DirectX 12) e redu~u00e7~u00e3o de engasgos ao carregar texturas pesadas, sem perda alguma de qualidade visual."},{"text":"Por que acontece: Sem o Resizable BAR (chamado de Smart Access Memory em ecossistemas AMD), o processador s~u00f3 consegue acessar a VRAM da placa de v~u00eddeo em pequenos blocos de 256 MB por vez devido a uma limita~u00e7~u00e3o herdada da arquitetura antiga de 32 bits. Ativ~u00e1-lo abre uma via direta PCIe para CPUs modernas lerem e gravarem dados em toda a VRAM das GPUs modernas simultaneamente."},{"text":"Por que voc~u00ea poderia querer reverter: Em rar~u00edssimos jogos antigos mal otimizados (DirectX 9/11 legados), o ReBAR/SAM ativo pode causar aloca~u00e7~u00e3o excessiva de VRAM ou leves engasgos pontuais ~u2014 embora nesse caso voc~u00ea possa deslig~u00e1-lo apenas no painel do driver de v~u00eddeo sem precisar voltar na BIOS."}]},{"label":"Como reverter?","parts":[{"text":"Passo a passo: Entre na BIOS > Advanced > PCI Configuration > mude Re-Size BAR Support para Disabled e salve (F10)."},{"text":"Por que voc~u00ea poderia querer reverter: Em rar~u00edssimos jogos antigos mal otimizados (DirectX 9/11 legados), o ReBAR/SAM ativo pode causar aloca~u00e7~u00e3o excessiva de VRAM ou leves engasgos pontuais ~u2014 embora nesse caso voc~u00ea possa deslig~u00e1-lo apenas no painel do driver de v~u00eddeo sem precisar voltar na BIOS."}]}]},{"id":"1.3","title":"1.3 BIOS ~u2014 Curva de Ventoinhas e Bomba do Water Cooler (H/W Monitor)","sections":[{"label":"O que fazer","parts":[{"text":"Na BIOS da placa-m~u00e3e, abra a aba H/W Monitor (ou Q-Fan Control) > Fan Configuration:"},{"text":"1. Localize o conector onde a bomba do Water Cooler est~u00e1 ligada (geralmente CPU_FAN2/WP ou AIO_PUMP) e configure como Water Pump ou modo Full Speed (100% constante de rota~u00e7~u00e3o)."},{"text":"2. Nas ventoinhas do radiador/air cooler (CPU_FAN1) e gabinete (CHA_FAN), selecione Customize e ajuste uma curva progressiva vinculada ~u00e0 temperatura da CPU (CPU Temperature) que atinja 80%~u2013100% ao chegar em 75~u00b0C~u201380~u00b0C. Salve com F10."}]},{"label":"Impacto Real","parts":[{"text":"Qual ~u00e9 o impacto: Mant~u00e9m CPUs modernas abaixo da barreira t~u00e9rmica de 80~u00b0C~u201385~u00b0C, impedindo quedas de clock (thermal throttling / redu~u00e7~u00e3o de boost) durante sess~u00f5es longas e prolongando a vida ~u00fatil da bomba do Water Cooler."},{"text":"Por que acontece: Processadores modernos de alta densidade t~u00e9rmica escalam suas frequ~u00eancias dinamicamente conforme a margem de temperatura dispon~u00edvel. Bombas de Water Cooler foram projetadas para trabalhar em fluxo cont~u00ednuo de 12V (100%); variar a voltagem da bomba conforme a temperatura gera desgaste prematuro no rotor e cria bolhas de ar que reduzem a troca t~u00e9rmica."},{"text":"Por que voc~u00ea poderia querer reverter: N~u00e3o causa problemas t~u00e9cnicos, mas se voc~u00ea achar o ru~u00eddo das ventoinhas ou o zumbido da bomba em 100% inc~u00f4modo durante tarefas silenciosas ~u00e0 noite, pode suavizar a curva ou baixar a bomba para ~80%~u201385%."}]},{"label":"Como reverter?","parts":[{"text":"Passo a passo: Entre na BIOS > H/W Monitor > retorne os perfis de CPU_FAN e CHA_FAN para Standard Mode ou Silent Mode e pressione F10."},{"text":"Por que voc~u00ea poderia querer reverter: N~u00e3o causa problemas t~u00e9cnicos, mas se voc~u00ea achar o ru~u00eddo das ventoinhas ou o zumbido da bomba em 100% inc~u00f4modo durante tarefas silenciosas ~u00e0 noite, pode suavizar a curva ou baixar a bomba para ~80%~u201385%."}]}]},{"id":"1.4","title":"1.4 Intel Core ~u2022 undervolt manual e orienta~u00e7~u00e3o para AM4","sections":[{"label":"O que fazer","parts":[{"text":"A. Modo Semi-Autom~u00e1tico no OPTManager ~u2014 AMD Ryzen AM4 (S~u00e9ries 5000 / 5800X3D):"},{"text":"1. Clique no bot~u00e3o Baixar PBO2 Tuner (.zip) na aba Otimiza~u00e7~u00f5es Semi-Autom~u00e1ticas. Antes de iniciar o download, o app exibe um pop-up personalizado no tema do OPTManager alertando que o driver WinRing0 pode gerar alerta no Microsoft Defender (VulnerableDriver:WinNT/Winring0) e ser bloqueado/sinalizado por anti-cheats de kernel (como FACEIT Anti-Cheat)."},{"text":"2. O script baixa o arquivo direto do reposit~u00f3rio oficial (https://github.com/GuizinWall/OPTManager/releases/download/assets/PBO2-Tuner.zip) para a pasta Downloads, abre o Explorador de Arquivos com o .zip selecionado e exibe a mensagem no estilo do app: \"Depois de baixar, clique com o bot~u00e3o direito no arquivo .zip e selecione Extrair tudo...\" (compat~u00edvel nativamente com Windows 10 e 11 sem 7-Zip/WinRAR)."},{"text":"3. Ap~u00f3s extrair para uma pasta fixa (ex.: C:\\PBO2 Tuner), o usu~u00e1rio informa o valor negativo desejado (ex.: -20 ou -25) e clica em Aplicar e Criar Tarefa. O OPTManager detecta o n~u00famero exato de n~u00facleos f~u00edsicos (NumberOfCores), aplica o offset e cria a tarefa agendada PBO2 Tuner Undervolt com privil~u00e9gios elevados, disparador Ao fazer logon e disparador XML para retorno da suspens~u00e3o (Power-Troubleshooter EventID=1)."},{"text":"B. Passo a passo manual de refer~u00eancia (Agendador de Tarefas taskschd.msc):"},{"text":"1. Na aba Geral: marque Executar estando o usu~u00e1rio conectado ou n~u00e3o e Executar com privil~u00e9gios mais altos."},{"text":"2. Na aba Disparadores: Ao fazer logon + Em um evento (Personalizado > XML) com o filtro abaixo:\n<QueryList>\n<Query Id=\"0\" Path=\"System\">\n<Select Path=\"System\">*[System[Provider[@Name=''Microsoft-Windows-Power-Troubleshooter''] and (EventID=1)]]</Select>\n</Query>\n</QueryList>"},{"text":"3. Na aba A~u00e7~u00f5es: aponte para PBO2 tuner.exe com o argumento negativo repetido pelo n~u00famero de n~u00facleos. Na aba Condi~u00e7~u00f5es: desmarque Iniciar somente se conectado ~u00e0 energia."},{"text":"B. Modo Guia Visual (Manual) ~u2014 Processadores Intel Core (12~u00aa, 13~u00aa, 14~u00aa Gera~u00e7~u00e3o e Core Ultra 200S):"},{"text":"1. Para CPUs Intel, o ajuste deve ser feito manualmente na BIOS da placa-m~u00e3e (aba OC / Tweaker > CPU Core Voltage Offset > Adaptive / Offset Mode > sinal -) ou via utilit~u00e1rios dedicados como Intel Extreme Tuning Utility (XTU) / ThrottleStop, respeitando os limites de energia PL1/PL2 originais da Intel."}]},{"label":"Impacto Real","parts":[{"text":"Qual ~u00e9 o impacto: Reduz a temperatura da CPU entre 10~u00b0C e 15~u00b0C sob carga, diminui o consumo el~u00e9trico e mant~u00e9m o boost m~u00e1ximo constante sem alterar a qualidade gr~u00e1fica."},{"text":"Por que acontece: Cada unidade negativa no Curve Optimizer reduz cerca de 3 a 5 mV da curva tens~u00e3o/frequ~u00eancia, aumentando a margem t~u00e9rmica para os GHz m~u00e1ximos."},{"text":"Aviso de estabilidade: Se o valor negativo for agressivo demais e causar reinicializa~u00e7~u00f5es bruscas, suavize o valor imediatamente para evitar corrup~u00e7~u00e3o de arquivos do Windows."}]},{"label":"Como reverter?","parts":[{"text":"Em AM4, use Remover Tarefa e reinicie o computador. Para Intel Core, retorne o offset para Auto / 0 na BIOS ou no XTU/ThrottleStop."},{"text":"Por que voc~u00ea poderia querer reverter (Aviso de estabilidade): Embora o undervolt n~u00e3o cause danos f~u00edsicos ao processador, se a sua amostra de sil~u00edcio n~u00e3o suportar o valor escolhido (gerando telas azuis ou reinicializa~u00e7~u00f5es bruscas), essas reinicializa~u00e7~u00f5es inesperadas podem corromper arquivos do Windows. Caso ocorra qualquer reinicializa~u00e7~u00e3o, suavize o valor imediatamente."}]}]},{"id":"1.5","title":"1.5 Processadores AMD Ryzen AM5 (S~u00e9ries 7000 e 9000) ~u2014 Undervolt via Curve Optimizer na BIOS","sections":[{"label":"O que fazer","parts":[{"text":"Em plataformas AMD Ryzen AM5 (Ryzen 7000 / 9000), o ajuste ~u00e9 feito diretamente no firmware da placa-m~u00e3e sem necessidade de utilit~u00e1rios externos:"},{"text":"1. Reinicie o PC e pressione Delete ou F2 para entrar na BIOS."},{"text":"2. Acesse a aba avan~u00e7ada de overclock da placa-m~u00e3e (Advanced > AMD Overclocking > aceite o aviso > Precision Boost Overdrive)."},{"text":"3. Mude Precision Boost Overdrive de Auto para Advanced (mantenha PBO Limits em Auto para respeitar os limites t~u00e9rmicos e el~u00e9tricos originais de f~u00e1brica)."},{"text":"4. Entre em Curve Optimizer:"},{"text":"~u2022 Em Curve Optimizer, selecione All Cores."},{"text":"~u2022 Em All Core Curve Optimizer Sign, selecione Negative."},{"text":"~u2022 Em All Core Curve Optimizer Magnitude, digite [Valor a definir pelo usu~u00e1rio] (recomenda-se iniciar de forma conservadora, como 15 ou 20, e testar a estabilidade antes de tentar valores maiores)."},{"text":"5. Pressione F10 para salvar e sair."}]},{"label":"Impacto Real","parts":[{"text":"Qual ~u00e9 o impacto: Reduz significativamente a temperatura sob carga cont~u00ednua, melhora a efici~u00eancia energ~u00e9tica e permite que os processadores Ryzen 7000 e 9000 sustentem clocks de boost mais altos e est~u00e1veis em jogos sem perda de qualidade gr~u00e1fica."},{"text":"Por que acontece: As arquiteturas Zen 4 e Zen 5 operam buscando agressivamente o teto t~u00e9rmico de projeto para maximizar frequ~u00eancias. Aplicar uma curva negativa de tens~u00e3o diretamente no SMU via BIOS reduz o calor gerado por ciclo, ampliando a margem t~u00e9rmica para o algoritmo de boost manter os GHz elevados sem depender de softwares rodando no Windows."},{"text":"Qual ~u00e9 o impacto: Reduz temperatura sob carga e permite que Ryzen 7000/9000 sustentem boosts mais altos sem depender de utilit~u00e1rios residentes no Windows."},{"text":"Por que voc~u00ea poderia querer reverter (Aviso de estabilidade): Embora n~u00e3o danifique fisicamente o processador, um valor negativo excessivo pode causar reinicializa~u00e7~u00f5es repentinas ou falhas em cargas leves/altern~u00e2ncia de n~u00facleos ~u2014 e reinicializa~u00e7~u00f5es bruscas repetidas podem corromper arquivos do sistema operacional. Se notar qualquer instabilidade, reduza a magnitude (ex: de 20 para 10 ou 15) ou retorne para Auto."}]},{"label":"Como reverter?","parts":[{"text":"Passo a passo: Reinicie e entre na BIOS (Del/F2) > Advanced > AMD Overclocking > Precision Boost Overdrive > retorne para Auto (ou mude Curve Optimizer para Disable) e salve com F10."},{"text":"Por que voc~u00ea poderia querer reverter (Aviso de estabilidade): Embora n~u00e3o danifique fisicamente o processador, um valor negativo excessivo pode causar reinicializa~u00e7~u00f5es repentinas ou falhas em cargas leves/altern~u00e2ncia de n~u00facleos ~u2014 e reinicializa~u00e7~u00f5es bruscas repetidas podem corromper arquivos do sistema operacional. Se notar qualquer instabilidade, reduza a magnitude (ex: de 20 para 10 ou 15) ou retorne para Auto."}]}]},{"id":"1.6","title":"1.6 Placas de V~u00eddeo AMD Radeon ~u2014 Undervolt via Painel Adrenalin (Tabela por Fam~u00edlia)","sections":[{"label":"O que fazer","parts":[{"text":"1. Abra o Software AMD Adrenalin (Alt + R) > aba Desempenho > Ajustando."},{"text":"2. Em Controle de Ajuste, selecione Personalizado, ative Ajuste da GPU e depois ative Controle Avan~u00e7ado."},{"text":"3. Ajuste a tens~u00e3o conforme a gera~u00e7~u00e3o da sua placa AMD Radeon na tabela de faixas seguras abaixo, clique em Aplicar Altera~u00e7~u00f5es e salve o backup em ~u22ee > Exportar Perfil (.xml):"},{"table":[["Fam~u00edlia / Modelo AMD Radeon","Tipo de Controle no Adrenalin","Faixa Segura para Reduzir","Exemplo Pr~u00e1tico e Observa~u00e7~u00e3o"],["S~u00e9rie RX 6000 (RDNA 2) RX 6600 / 6650 XT / 6700 XT / 6750 XT","Voltagem Absoluta (mV)","Baixar 50 a 75 mV abaixo do padr~u00e3o","Se o padr~u00e3o mostrar 1150 mV (ou 1200 mV na 6700/6750 XT), teste 1085 a 1135 mV ."],["S~u00e9rie RX 6000 High-End (RDNA 2) RX 6800 / 6800 XT / 6900 XT / 6950 XT","Voltagem Absoluta (mV)","Baixar 50 a 80 mV abaixo do padr~u00e3o","Reduza gradualmente de 15 em 15 mV (ex.: 1150 mV ~u2192 1075 mV )."],["S~u00e9rie RX 7000 (RDNA 3) RX 7600 / 7600 XT / 7700 XT / 7800 XT","Voltagem Absoluta (mV)","Baixar 60 a 80 mV abaixo do padr~u00e3o","Ex.: RX 7800 XT ( 1150 ~u2192 1075 mV ); RX 7600 ( 1200 ~u2192 1130 mV )."],["S~u00e9rie RX 7000 High-End (RDNA 3) RX 7900 GRE / 7900 XT / 7900 XTX","Voltagem Absoluta (mV)","Baixar 50 a 75 mV abaixo do padr~u00e3o","Ex.: se o padr~u00e3o for 1100~u20131150 mV , testar entre 1040 e 1080 mV ."],["S~u00e9rie RX 9000 (RDNA 4) RX 9060 / 9060 XT / 9070 / 9070 XT","Voltage Offset (mV) (Deslocamento Negativo)","Aplicar -20 mV a -40 mV inicialmente","Faixa inicial mais segura (relatos de travamento em -50 mV em alguns jogos na RX 9070 / 9070 XT). Descer at~u00e9 -50 mV apenas se est~u00e1vel. Opcional: Power Limit em -10% ."]]}]},{"label":"Impacto Real","parts":[{"text":"Qual ~u00e9 o impacto: Reduz a temperatura do Hot Spot e da GPU, diminui a rota~u00e7~u00e3o/ru~u00eddo das ventoinhas e frequentemente entrega de 2% a 5% mais FPS est~u00e1veis sem comprometer 1 pixel da qualidade gr~u00e1fica."},{"text":"Por que acontece: As GPUs modernas operam por curva din~u00e2mica de pot~u00eancia/frequ~u00eancia. Ao baixar o teto de tens~u00e3o, o chip dissipa menos Watts para atingir a mesma frequ~u00eancia; sobrando margem dentro do limite de energia (TBP/TDP) da placa, o controlador interno sobe os MHz efetivos automaticamente."},{"text":"Por que voc~u00ea poderia querer reverter: Embora o undervolt n~u00e3o queime nem danifique o chip gr~u00e1fico, se em algum jogo extremamente pesado a placa apresentar falha de driver (Driver Timeout) ou travar o sistema (reinicializa~u00e7~u00f5es bruscas podem corromper arquivos do Windows), significa que aquele motor gr~u00e1fico exige um pouco mais de tens~u00e3o no pico de carga ~u2014 basta subir levemente a voltagem ou restaurar o padr~u00e3o."}]},{"label":"Como reverter?","parts":[{"text":"Passo a passo: Abra o painel da GPU (Alt + R) > Desempenho > Ajustando > clique em Padr~u00e3o (Default) ou suba a voltagem em +15 a +25 mV."},{"text":"Por que voc~u00ea poderia querer reverter: Embora o undervolt n~u00e3o queime nem danifique o chip gr~u00e1fico, se em algum jogo extremamente pesado a placa apresentar falha de driver (Driver Timeout) ou travar o sistema (reinicializa~u00e7~u00f5es bruscas podem corromper arquivos do Windows), significa que aquele motor gr~u00e1fico exige um pouco mais de tens~u00e3o no pico de carga ~u2014 basta subir levemente a voltagem ou restaurar o padr~u00e3o."}]}]},{"id":"1.7","title":"1.7 Painel da GPU ~u2014 Smart Access Memory (SAM) / Resizable BAR","sections":[{"label":"O que fazer","parts":[{"text":"No painel de controle da GPU (ex: Software AMD Adrenalin Alt + R > Desempenho > Ajustando, ou Informa~u00e7~u00f5es do Sistema no Painel NVIDIA), confirme que Smart Access Memory / Resizable BAR est~u00e1 ativo. Caso apare~u00e7a desativado/esmaecido, retorne ao passo 1.2 na BIOS."}]},{"label":"Impacto Real","parts":[{"text":"Qual ~u00e9 o impacto: Confirma a ativa~u00e7~u00e3o no n~u00edvel do driver de v~u00eddeo para ganho direto de FPS (5%~u201315%) e menor lat~u00eancia de transfer~u00eancia de texturas entre RAM e VRAM."},{"text":"Por que acontece: O driver WDDM moderno habilita o mapeamento direto de endere~u00e7amento completo (BAR) do barramento PCIe 4.0/5.0 x16 entre CPUs modernas e GPUs modernas, eliminando c~u00f3pias intermedi~u00e1rias na mem~u00f3ria do sistema."},{"text":"Por que voc~u00ea poderia querer reverter: ~u00datil apenas para testar se algum jogo muito antigo ou aplicativo espec~u00edfico apresenta vazamento de VRAM ou engasgos incompat~u00edveis com o gerenciamento de mem~u00f3ria estendida."}]},{"label":"Como reverter?","parts":[{"text":"Passo a passo: No painel da GPU > Desempenho > Ajustando > alterne a chave Smart Access Memory para Desativado (ou desative na BIOS)."},{"text":"Por que voc~u00ea poderia querer reverter: ~u00datil apenas para testar se algum jogo muito antigo ou aplicativo espec~u00edfico apresenta vazamento de VRAM ou engasgos incompat~u00edveis com o gerenciamento de mem~u00f3ria estendida."}]}]},{"id":"1.8","title":"1.8 Painel da GPU ~u2014 Tela e Qualidade Visual (Full RGB 4:4:4 e Cor Personalizada)","sections":[{"label":"O que fazer","parts":[{"text":"Abra o painel da placa de v~u00eddeo (ex: AMD Adrenalin Alt + R > Jogos > Tela, ou Painel NVIDIA > Mudar resolu~u00e7~u00e3o):"},{"text":"1. Mude Formato de Pixel / Intervalo din~u00e2mico de sa~u00edda para RGB 4:4:4 Pixel Format PC Standard (Full RGB / Completo)."},{"text":"2. (Opcional para cores mais vivas) Ative Cor Personalizada e ajuste a Satura~u00e7~u00e3o / Vibrance Digital para 105 a 110 (ou +5% a +10%)."}]},{"label":"Impacto Real","parts":[{"text":"Qual ~u00e9 o impacto: Elimina o aspecto \"lavado/acinzentado\" da tela, entregando pretos profundos, textos com contorno perfeitamente n~u00edtido e cores vibrantes sem consumir 0,1 de FPS."},{"text":"Por que acontece: Em conex~u00f5es HDMI, os drivers costumam assumir por padr~u00e3o o formato de TV (YCbCr 4:4:4 ou alcance limitado 16~u2013235), comprimindo os n~u00edveis de preto e branco. O modo RGB Full (0~u2013255) envia a gama completa de cores nativa para monitores de PC diretamente pelo controlador de sa~u00edda de v~u00eddeo."},{"text":"Por que voc~u00ea poderia querer reverter: Se voc~u00ea ligar o PC em uma TV antiga que n~u00e3o suporte gama completa (onde ~u00e1reas escuras ficariam excessivamente pretas perdendo detalhes nas sombras ~u2014 \"black crush\") ou se precisar de fidelidade de cor estrita (sRGB 100%) para edi~u00e7~u00e3o profissional de fotos/v~u00eddeos sem satura~u00e7~u00e3o extra."}]},{"label":"Como reverter?","parts":[{"text":"Passo a passo: Em Jogos > Tela, desative Cor Personalizada e retorne o Formato de Pixel para YCbCr 4:4:4 (ou Limitado)."},{"text":"Por que voc~u00ea poderia querer reverter: Se voc~u00ea ligar o PC em uma TV antiga que n~u00e3o suporte gama completa (onde ~u00e1reas escuras ficariam excessivamente pretas perdendo detalhes nas sombras ~u2014 \"black crush\") ou se precisar de fidelidade de cor estrita (sRGB 100%) para edi~u00e7~u00e3o profissional de fotos/v~u00eddeos sem satura~u00e7~u00e3o extra."}]}]},{"id":"1.9","title":"1.9 Painel da GPU ~u2014 Perfis Individuais por Jogo (Windows / Global vs. Competitivos vs. Campanha)","sections":[{"label":"O que fazer","parts":[{"text":"Abra o painel da GPU (ex: AMD Adrenalin Alt + R):"},{"text":"1. Na aba global Jogos > Placa Gr~u00e1fica, deixe a configura~u00e7~u00e3o neutra do perfil Windows / Global para uso di~u00e1rio, ~u00e1rea de trabalho e navegador."},{"text":"2. Na aba Jogos (onde ficam listados seus t~u00edtulos), clique em cada jogo individualmente e configure seu perfil personalizado conforme o estilo (Somente Desempenho para jogos competitivos ou Somente Qualidade para jogos de campanha):"},{"table":[["Configura~u00e7~u00e3o no Driver","Windows / Global","Somente Desempenho (Competitivos)","Somente Qualidade (Campanha)"],["Experi~u00eancia de jogo","Personalizado","Personalizado","Personalizado"],["Radeon~u2122 Super Resolution","Desativado","Desativado","Desativado"],["AMD Fluid Motion Frames 2.1","Desativado","Desativado (lat~u00eancia)","Desativado (ative s~u00f3 sem FG nativo, FPS base ~u2265 55~u201360 + Anti-Lag)"],["Upscaling do AMD FSR","Desativado","Desativado","Ativado"],["Radeon~u2122 Anti-Lag","Desativado","Ativado","Desativado (ou Ativado se usar AFMF)*"],["Radeon~u2122 Boost / Chill","Desativado","Desativado","Desativado"],["Radeon~u2122 Image Sharpening (RIS)","Desativado","Desativado","Ativado (50~u201370%; zere nitidez TAA no jogo)"],["Radeon~u2122 Enhanced Sync","Desativado","Desativado","Desativado"],["Aguardar atualiza~u00e7~u00e3o vertical (V-Sync)","Desativado, a menos que o app especifique","Sempre desativado","Desativado, a menos que o app especifique"],["FRTC","Desativado","Desativado","Desativado"],["Anti-aliasing / M~u00e9todo","Usar app / Multiamostragem","Usar app / Multiamostragem","Usar app / Multiamostragem"],["Anti-aliasing morfol~u00f3gico","Desativado","Desativado","Desativado"],["Filtragem anisotr~u00f3pica**","Desativado","Desativado","Ativado ~u2192 16x"],["Qualidade filtragem textura","Padr~u00e3o","Desempenho","Qualidade (ou Alta)"],["Otimiza~u00e7~u00e3o formato superf~u00edcie","Ativado","Ativado","Desativado"],["Modo de mosaicos (Tessellation)**","AMD otimizado","Substituir ~u2192 Desativado (ou 8x)","AMD otimizado (ou Usar app)"],["Buffer triplo OpenGL","Desativado","Desativado","Desativado"],["Formato de pixel 10 bits","Desativado","Desativado","Desativado (s~u00f3 10-bit + HDR)"]]},{"text":"*Nota t~u00e9cnica: o Radeon Anti-Lag foi projetado justamente para cen~u00e1rios limitados por GPU (~99% de uso), mas deslig~u00e1-lo no driver em campanhas espec~u00edficas evita oscila~u00e7~u00f5es ocasionais de frametime."},{"text":"**Nota de API: Overrides de Filtragem Anisotr~u00f3pica 16x e Tessellation for~u00e7ados no driver costumam atuar em DirectX 9/11 e podem ser ignorados por jogos modernos em DirectX 12 e Vulkan (ajuste tamb~u00e9m dentro do jogo)."}]},{"label":"Impacto Real","parts":[{"text":"Qual ~u00e9 o impacto: Automa~u00e7~u00e3o completa entre os tr~u00eas ambientes: o perfil neutro em Placa Gr~u00e1fica (Windows / Global) evita serrilhado ou borr~u00e3o em fontes do sistema e consumo desnecess~u00e1rio de energia na ~u00e1rea de trabalho; nos jogos competitivos voc~u00ea obt~u00e9m o menor input lag poss~u00edvel, zero altera~u00e7~u00e3o din~u00e2mica de resolu~u00e7~u00e3o na mira e m~u00e1ximo FPS com CPUs e GPUs modernas; nos jogos de campanha voc~u00ea extrai nitidez m~u00e1xima em superf~u00edcies distantes (Filtragem Anisotr~u00f3pica 16x), relevo completo e imagem limpa sem o aspecto borrado do TAA."},{"text":"Por que acontece: Manter filtros 3D agressivos desligados na aba global impede interfer~u00eancias em aplicativos leves e navegadores. Nos competitivos, o Anti-Lag sincroniza o ritmo de envio da CPU com a GPU para eliminar filas de quadros pr~u00e9-renderizados, e em campanhas espec~u00edficas deslig~u00e1-lo pode reduzir oscila~u00e7~u00f5es de frametime. Nos jogos de hist~u00f3ria, o RIS somado ~u00e0 Filtragem Anisotr~u00f3pica 16x e ~u00e0 Otimiza~u00e7~u00e3o de formato de superf~u00edcie desativada preserva toda a precis~u00e3o original das texturas sem custo relevante para placas modernas."},{"text":"Por que voc~u00ea poderia querer reverter: Se voc~u00ea notar serrilhado excessivo ou cintila~u00e7~u00e3o (\"shimmering\") na vegeta~u00e7~u00e3o/cabelos com o RIS ativado (caso esque~u00e7a de zerar a nitidez TAA dentro do jogo), ou se algum jogo antigo em OpenGL precisar de Buffer Triplo com V-Sync."}]},{"label":"Como reverter?","parts":[{"text":"Passo a passo: Abra o painel da GPU > Jogos > clique no jogo desejado (ou na aba Placa Gr~u00e1fica) > role at~u00e9 o final e clique em Redefinir configura~u00e7~u00f5es (ou Restaurar)."},{"text":"Por que voc~u00ea poderia querer reverter: Se voc~u00ea notar serrilhado excessivo ou cintila~u00e7~u00e3o (\"shimmering\") na vegeta~u00e7~u00e3o/cabelos com o RIS ativado (caso esque~u00e7a de zerar a nitidez TAA dentro do jogo), ou se algum jogo antigo em OpenGL precisar de Buffer Triplo com V-Sync."}]}]},{"id":"1.10","title":"1.10 Painel da GPU ~u2014 Desativar Sobreposi~u00e7~u00e3o e Grava~u00e7~u00e3o em Segundo Plano","sections":[{"label":"O que fazer","parts":[{"text":"1. No painel da placa de v~u00eddeo (ex: AMD Adrenalin Alt + R), clique na Engrenagem (Configura~u00e7~u00f5es) no canto superior direito > aba Prefer~u00eancias > desative Sobreposi~u00e7~u00e3o no Jogo (In-Game Overlay)."},{"text":"2. V~u00e1 na aba superior Gravar e Transmitir > Configura~u00e7~u00f5es > deixe Repeti~u00e7~u00e3o Instant~u00e2nea (Instant Replay) e GIF Instant~u00e2neo em Desativado."}]},{"label":"Impacto Real","parts":[{"text":"Qual ~u00e9 o impacto: Libera mem~u00f3ria VRAM e RAM reservadas para buffer de v~u00eddeo, evita escritas cont~u00ednuas no SSD NVMe e impede que atalhos como Alt + R ou Alt + Z abram menus acidentais durante partidas."},{"text":"Por que acontece: Com a Repeti~u00e7~u00e3o Instant~u00e2nea ligada, os blocos codificadores de m~u00eddia (VCN / NVENC) das GPUs modernas permanecem gravando continuamente em um buffer circular na mem~u00f3ria, al~u00e9m de a camada de overlay interceptar a fila de renderiza~u00e7~u00e3o DirectX/Vulkan do jogo."},{"text":"Por que voc~u00ea poderia querer reverter: Sem a Sobreposi~u00e7~u00e3o no Jogo, voc~u00ea n~u00e3o poder~u00e1 abrir o painel do driver ou a contagem de FPS na tela (Ctrl + Shift + O / Alt + R) por cima do jogo sem dar Alt+Tab."}]},{"label":"Como reverter?","parts":[{"text":"Passo a passo: Abra o painel da GPU > Engrenagem > Prefer~u00eancias > reative Sobreposi~u00e7~u00e3o no Jogo e, se quiser salvar clipes retroativos, ative Repeti~u00e7~u00e3o Instant~u00e2nea em Gravar e Transmitir."},{"text":"Por que voc~u00ea poderia querer reverter: Sem a Sobreposi~u00e7~u00e3o no Jogo, voc~u00ea n~u00e3o poder~u00e1 abrir o painel do driver ou a contagem de FPS na tela (Ctrl + Shift + O / Alt + R) por cima do jogo sem dar Alt+Tab."}]}]},{"id":"1.12","title":"1.12 Painel da GPU ~u2014 Aba Tela (FreeSync, Escala) e Aba V~u00eddeo (Video Upscale)","sections":[{"label":"O que fazer","parts":[{"text":"1. Aba Tela (Alt + R > Jogos > Tela): Configure os par~u00e2metros globais para o Windows e personalize por jogo (na aba Jogos) conforme a tabela abaixo:"},{"table":[["Configura~u00e7~u00e3o (Aba Tela)","Windows / Global","Competitivos","Campanha"],["AMD FreeSync","Otimizado para AMD","Desativado (FPS > Hz) ou Otimizado (-3 FPS)","Otimizado para AMD"],["Escala de GPU","Desativado","Desativado (ative s~u00f3 p/ 4:3 esticado)","Desativado"],["Modo de Escala","Preservar propor~u00e7~u00e3o","Painel inteiro (4:3) ou Preservar","Preservar propor~u00e7~u00e3o"],["Escala Inteira","Desativado","Desativado","Desativado (s~u00f3 pixel art 2D)"]]},{"text":"2. Aba V~u00eddeo (Alt + R > V~u00eddeo): Em placas RX 7000 / RX 9000, ative AMD Video Upscale (Nitidez 50%). Ressalva real de compatibilidade: n~u00e3o existe na s~u00e9rie RX 6000; o Google removeu a flag Media Foundation for Clear nas vers~u00f5es atuais do Chrome (fazendo o recurso falhar/n~u00e3o ativar no Chrome sem ajustes de backend DX11/ANGLE); e o Edge j~u00e1 traz upscaler pr~u00f3prio integrado. N~u00e3o h~u00e1 suporte nativo no Firefox."}]},{"label":"Impacto Real","parts":[{"text":"Qual ~u00e9 o impacto: Elimina cortes horizontais na imagem (screen tearing) sem o atraso do V-Sync tradicional, mant~u00e9m o menor tempo de resposta e Alt+Tab instant~u00e2neo nos competitivos, e melhora visivelmente a nitidez de v~u00eddeos em baixa resolu~u00e7~u00e3o (720p/1080p) em players compat~u00edveis em GPUs RX 7000/9000 sem pesar na placa."},{"text":"Por que acontece: O modo Otimizado para AMD segue estritamente o perfil certificado de f~u00e1brica do monitor (menor consumo e m~u00e1xima estabilidade), enquanto o modo Ativado for~u00e7a o VRR em monitores \"G-Sync Compatible\" sem selo oficial da AMD ou jogos antigos em janela. Manter a Escala de GPU desativada delega o trabalho ao chip nativo do monitor sem etapas extras no driver, a Escala Inteira multiplica pixels exatos (2x/3x) apenas em jogos retr~u00f4 2D sem borrar a pixel art, e o AMD Video Upscale utiliza o pipeline de m~u00eddia moderno das arquiteturas RDNA 3 e RDNA 4 para aplicar reconstru~u00e7~u00e3o e nitidez direta nos players de v~u00eddeo acelerados por hardware compat~u00edveis."},{"text":"Por que voc~u00ea poderia querer reverter: Em alguns monitores com painel VA ou OLED, o FreeSync/VRR pode causar leve cintila~u00e7~u00e3o de brilho (VRR flicker) em telas de carregamento escuras com FPS oscilante; j~u00e1 no AMD Video Upscale, voc~u00ea pode deslig~u00e1-lo se notar contornos levemente artificiais em rostos ou legendas em algum streaming espec~u00edfico."}]},{"label":"Como reverter?","parts":[{"text":"Passo a passo: Em Jogos > Tela, mude AMD FreeSync para Desativado e mantenha Escala de GPU e Escala Inteira desativados; na aba V~u00eddeo, desative o AMD Video Upscale."},{"text":"Por que voc~u00ea poderia querer reverter: Em alguns monitores com painel VA ou OLED, o FreeSync/VRR pode causar leve cintila~u00e7~u00e3o de brilho (VRR flicker) em telas de carregamento escuras com FPS oscilante; j~u00e1 no AMD Video Upscale, voc~u00ea pode deslig~u00e1-lo se notar contornos levemente artificiais em rostos ou legendas em algum streaming espec~u00edfico."}]}]},{"id":"2.2","title":"2.2 Taxa de Atualiza~u00e7~u00e3o (Hz), Escala DPI e HDR / Gerenciamento de Cores","sections":[{"label":"O que fazer","parts":[{"text":"1. Pressione Win + I > Sistema > Tela > Exibi~u00e7~u00e3o avan~u00e7ada e selecione a taxa m~u00e1xima de atualiza~u00e7~u00e3o do monitor (ex: 144 Hz, 165 Hz ou 240 Hz)."},{"text":"2. Volte em Tela > Escala > ative Permitir que o Windows tente corrigir aplicativos para que n~u00e3o fiquem desfocados."},{"text":"3. Em Tela > HDR (se o monitor suportar) ative Auto HDR; em Gerenciamento de cores, ative Gerenciar automaticamente a cor dos aplicativos."}]},{"label":"Impacto Real","parts":[{"text":"Qual ~u00e9 o impacto: Garante que o monitor exiba todos os quadros reais gerados por GPUs modernas (reduzindo o tempo de quadro de 16,6 ms em 60Hz para 4,1 ms em 240Hz), impede que janelas de programas antigos fiquem borradas e melhora o alcance din~u00e2mico e precis~u00e3o de cores."},{"text":"Por que acontece: O Windows inicia por padr~u00e3o em 60Hz ap~u00f3s instala~u00e7~u00f5es limpas ou troca de cabos. O gerenciamento autom~u00e1tico de cores (ACM) do Windows 11 usa o pipeline de 10-bit/16-bit da GPU para mapear cores sRGB em monitores wide-gamut sem supersatura~u00e7~u00e3o artificial."},{"text":"Por que voc~u00ea poderia querer reverter: Se o seu monitor tiver certificado HDR b~u00e1sico (HDR400 sem local dimming), ativar o HDR/Auto HDR no Windows pode deixar a ~u00e1rea de trabalho lavada e com contraste fraco ~u2014 nesse caso, desligue o HDR e use apenas o RGB Full 4:4:4 do painel da GPU."}]},{"label":"Como reverter?","parts":[{"text":"Passo a passo: Em Win + I > Sistema > Tela, desative o HDR / Auto HDR e o Gerenciar automaticamente a cor dos aplicativos."},{"text":"Por que voc~u00ea poderia querer reverter: Se o seu monitor tiver certificado HDR b~u00e1sico (HDR400 sem local dimming), ativar o HDR/Auto HDR no Windows pode deixar a ~u00e1rea de trabalho lavada e com contraste fraco ~u2014 nesse caso, desligue o HDR e use apenas o RGB Full 4:4:4 do painel da GPU."}]}]},{"id":"2.5","title":"2.5 Calibrar o ClearType","sections":[{"label":"O que fazer","parts":[{"text":"1. Autom~u00e1tico (1-Clique): O script garante Ajustar para obter uma melhor apar~u00eancia (VisualFXSetting = 1), ativa Efeitos de transpar~u00eancia (EnableTransparency = 1) e ativa o suavizador de fontes (FontSmoothing = 2)."},{"text":"2. Guia Visual (Manual + Atalho): Para calibrar o ClearType conforme a submatriz de pixels do seu monitor, clique no bot~u00e3o de atalho do aplicativo para abrir cttune.exe e avance at~u00e9 concluir."}]},{"label":"Impacto Real","parts":[{"text":"Qual ~u00e9 o impacto: Devolve toda a fluidez, sombras, efeito Mica/vidro e nitidez tipogr~u00e1fica do Windows 11 com 0% de perda de FPS nos jogos."},{"text":"Por que acontece: Esses efeitos controlam apenas a interface do desktop (DWM). Quando voc~u00ea entra em um jogo, o Windows suspende a composi~u00e7~u00e3o visual da ~u00e1rea de trabalho; al~u00e9m disso, esses efeitos consomem menos de 150 MB de VRAM ~u2014 algo irrelevante frente ~u00e0 capacidade das GPUs modernas."},{"text":"Por que voc~u00ea poderia querer reverter: N~u00e3o causa problemas de desempenho, mas se voc~u00ea preferir que as pastas e janelas do Windows abram de forma \"seca\" e instant~u00e2nea sem a transi~u00e7~u00e3o suave de anima~u00e7~u00e3o, desativar as anima~u00e7~u00f5es cria essa sensa~u00e7~u00e3o visual."}]},{"label":"Como reverter?","parts":[{"text":"Passo a passo: Abra sysdm.cpl > Avan~u00e7ado > Configura~u00e7~u00f5es > marque Ajustar para obter um melhor desempenho."},{"text":"Por que voc~u00ea poderia querer reverter: N~u00e3o causa problemas de desempenho, mas se voc~u00ea preferir que as pastas e janelas do Windows abram de forma \"seca\" e instant~u00e2nea sem a transi~u00e7~u00e3o suave de anima~u00e7~u00e3o, desativar as anima~u00e7~u00f5es cria essa sensa~u00e7~u00e3o visual."}]}]},{"id":"8.3","title":"8.3 ~u00c1udio ~u2014 Taxa de Amostragem e Som Espacial (mmsys.cpl)","sections":[{"label":"O que fazer","parts":[{"text":"1. Clique no bot~u00e3o de atalho do aplicativo para abrir mmsys.cpl."},{"text":"2. Na aba Reprodu~u00e7~u00e3o, clique com o bot~u00e3o direito no seu Fone/Headset principal > Propriedades."},{"text":"3. V~u00e1 na aba Avan~u00e7ado: selecione 24 bits, 48000 Hz (Qualidade de Est~u00fadio) e desmarque Permitir que aplicativos assumam o controle exclusivo deste dispositivo."},{"text":"4. V~u00e1 na aba Som Espacial (e Aprimoramentos, se houver) e deixe em Desativado > OK."}]},{"label":"Impacto Real","parts":[{"text":"Qual ~u00e9 o impacto: Reduz a lat~u00eancia do ~u00e1udio (passos e tiros chegam sem atraso de processamento) e evita estalos/chiados ou uso desnecess~u00e1rio de CPU."},{"text":"Por que acontece: Os motores de ~u00e1udio da maioria dos jogos s~u00e3o nativos em 48 kHz; taxas maiores exigem reamostragem em tempo real e efeitos espaciais atrasam e distorcem a dire~u00e7~u00e3o real do som est~u00e9reo."},{"text":"Por que voc~u00ea poderia querer reverter: Se voc~u00ea utiliza DAWs profissionais em modo WASAPI Exclusivo ou prefere a simula~u00e7~u00e3o virtual surround ao assistir filmes."}]},{"label":"Como reverter?","parts":[{"text":"Passo a passo: Abra mmsys.cpl > Propriedades do headset > marque novamente o controle exclusivo ou ative Windows Sonic para Fones de Ouvido."},{"text":"Por que voc~u00ea poderia querer reverter: Se voc~u00ea utiliza DAWs profissionais em modo WASAPI Exclusivo ou prefere a simula~u00e7~u00e3o virtual surround ao assistir filmes."}]}]},{"id":"8.4","title":"8.4 Mouse ~u2022 polling rate de 1000 Hz","sections":[{"label":"O que fazer","parts":[{"text":"1. Autom~u00e1tico (1-Clique):"},{"text":"~u2022 Mouse Windows: Velocidade exata em 6/11 (MouseSensitivity = \"10\") e acelera~u00e7~u00e3o desativada (MouseSpeed = \"0\", MouseThreshold1 = \"0\", MouseThreshold2 = \"0\")."},{"text":"~u2022 Teclado: Intervalo de repeti~u00e7~u00e3o curto (KeyboardDelay = \"0\"), Taxa de repeti~u00e7~u00e3o r~u00e1pida (KeyboardSpeed = \"31\") e desativa~u00e7~u00e3o de Teclas de Ader~u00eancia, Altern~u00e2ncia e Filtro (incluindo atalho de 5x Shift)."},{"text":"~u2022 Portas USB: Desativa a economia de energia nos USB Root Hubs por WMI (MSPower_DeviceEnable)."},{"text":"2. Aviso Visual (Manual): Lembrete exibido no app para o usu~u00e1rio abrir o software do pr~u00f3prio mouse (Logitech, Razer, etc.), definir o Polling Rate em 1000Hz (1 ms), salvar na mem~u00f3ria interna do mouse e fechar o software."}]},{"label":"Impacto Real","parts":[{"text":"Qual ~u00e9 o impacto: Garante mira 1:1 consistente para mem~u00f3ria muscular, elimina atraso de resposta de teclas, evita minimiza~u00e7~u00f5es acidentais ao apertar Shift 5 vezes e impede micro-travadas no sensor do mouse sem fio ou chiados no headset USB."}]},{"label":"Como reverter?","parts":[{"text":"Volte ao software do mouse e restaure a taxa anterior. Use Reverter Tudo para os ajustes autom~u00e1ticos."}]}]},{"id":"9.1","title":"9.1 Ferramentas Visuais Opcionais (ReShade, Lossless Scaling e Windhawk)","sections":[{"label":"O que fazer","parts":[{"text":"~u2022 ReShade (Gratuito ~u2014 Jogos Single-Player): Instale apontando para o execut~u00e1vel apenas de jogos offline/campanha para aplicar filtros leves de nitidez, contraste (Fake HDR) e curvas de cor."},{"text":"~u2022 Lossless Scaling (Steam ~u2014 Jogos Antigos/Travados): Utilize os algoritmos LS1 ou FSR para dar nitidez e escala a jogos antigos que n~u00e3o possuem suporte nativo."},{"text":"~u2022 Windhawk (Gratuito ~u2014 Interface do Windows): Mantenha os mods visuais leves (como Taskbar Styler / Start Menu Styler) ativos pelo servi~u00e7o WindhawkR* para efeito transl~u00facido na interface do Windows 11."},{"text":"ReShade (apenas single-player; nunca em jogos online com anti-cheat)."}]},{"label":"Impacto Real","parts":[{"text":"Qual ~u00e9 o impacto: Permite personalizar a est~u00e9tica do Windows 11 e aprimorar a ilumina~u00e7~u00e3o/cores de jogos single-player sem afetar o desempenho competitivo."},{"text":"Por que acontece: O Windhawk injeta modifica~u00e7~u00f5es apenas nos processos da interface do Windows (explorer.exe), que ficam inativos durante jogos em tela cheia, enquanto o ReShade roda apenas nos execut~u00e1veis em que for instalado manualmente."},{"text":"Por que voc~u00ea poderia querer reverter (Aviso cr~u00edtico): Nunca instale ReShade em jogos competitivos online, pois sistemas anti-cheat (EAC/BattlEye/Vanguard) bloqueiam a inje~u00e7~u00e3o de DLLs gr~u00e1ficas na renderiza~u00e7~u00e3o do jogo."}]},{"label":"Como reverter?","parts":[{"text":"Passo a passo: No ReShade, execute o instalador novamente sobre o jogo e clique em Uninstall; no Windhawk, desative os mods ou desinstale o programa."},{"text":"Por que voc~u00ea poderia querer reverter (Aviso cr~u00edtico): Nunca instale ReShade em jogos competitivos online, pois sistemas anti-cheat (EAC/BattlEye/Vanguard) bloqueiam a inje~u00e7~u00e3o de DLLs gr~u00e1ficas na renderiza~u00e7~u00e3o do jogo."}]}]},{"id":"9.2","title":"9.2 Upscaling (FSR / DLSS / XeSS / RSR / AFMF 2.1) e Nitidez por Resolu~u00e7~u00e3o","sections":[{"label":"O que fazer","parts":[{"text":"1. Regra de Ouro e Prioridade: Se o jogo rodar liso na resolu~u00e7~u00e3o nativa do seu monitor, mantenha todos os upscalers desligados para ter a imagem mais pura poss~u00edvel. Quando precisar de desempenho extra, priorize sempre o AMD FSR (ou NVIDIA DLSS / Intel XeSS) integrado dentro do menu do pr~u00f3prio jogo em vez de solu~u00e7~u00f5es via driver ou sistema operacional (o Auto SR nativo do Windows 11 funciona apenas em notebooks Copilot+ ARM com NPU dedicada e n~u00e3o se aplica a PCs gamer tradicionais)."},{"text":"2. Escolha por Cen~u00e1rio de Uso:"},{"table":[["Cen~u00e1rio","Melhor Tecnologia","Recomendado","Evitar"],["Campanha","FSR 3.1/4 (ou DLSS/XeSS no jogo)","Qualidade / Nativo AA + FG nativo (ou AFMF 2.1 ~u2265 55~u201360 FPS + Anti-Lag)","RSR (borra HUD)"],["Competitivos","Nativo (ou FSR no jogo)","Nativo + Anti-Lag","Qualquer Frame Generation"],["Jogos Antigos","RSR","Perfil individual + Tela Cheia Exclusiva","RSR global"]]},{"text":"3. Regras Pr~u00e1ticas do AMD Fluid Motion Frames 2.1 (AFMF): Mantenha OFF no perfil global. Ligue ON apenas no perfil individual de jogos de campanha que n~u00e3o possuam Frame Generation nativo (nunca ative AFMF junto com FSR 3/4 Frame Generation nativo do jogo), garantindo que o jogo j~u00e1 rode a pelo menos 55~u201360 FPS base e mantendo o Radeon Anti-Lag ativado junto para compensar o atraso."},{"text":"4. Valores de Nitidez (Sharpening) sem Duplica~u00e7~u00e3o: Nunca some nitidez dentro do menu do jogo (FSR/TAA Sharpening) com o Radeon Image Sharpening (RIS) ativado no driver ao mesmo tempo ~u2014 use apenas um deles conforme a resolu~u00e7~u00e3o do monitor:"},{"table":[["Resolu~u00e7~u00e3o","Nitidez (RIS / RSR)","Equivalente no Jogo (FSR)"],["1080p","75% a 80% (baixe p/ 50~u201365% se houver halos)","0.75 a 0.80"],["1440p","60% a 75%","0.60 a 0.75"],["4K","40% a 60%","0.40 a 0.60"],["Video Upscale","50% (Padr~u00e3o)","N/A"]]},{"text":"Recupera detalhes perdidos quando a resolu~u00e7~u00e3o interna base ~u00e9 menor (ex: 720p). Se surgirem halos brancos (oversharpening) ao redor de objetos/textos, baixe para 50% a 65% (0.50 a 0.65)."},{"text":"Ponto de equil~u00edbrio ideal para manter texturas definidas sem criar serrilhado artificial."},{"text":"Alta densidade nativa de pixels exige apenas um toque leve para remover suavidade excessiva."},{"text":"2. Aba V~u00eddeo (Alt + R > V~u00eddeo): Em placas RX 7000 / RX 9000, ative AMD Video Upscale (Nitidez 50%). Ressalva real de compatibilidade: n~u00e3o existe na s~u00e9rie RX 6000; o Google removeu a flag Media Foundation for Clear nas vers~u00f5es atuais do Chrome (fazendo o recurso falhar/n~u00e3o ativar no Chrome sem ajustes de backend DX11/ANGLE); e o Edge j~u00e1 traz upscaler pr~u00f3prio integrado. N~u00e3o h~u00e1 suporte nativo no Firefox."}]},{"label":"Impacto Real","parts":[{"text":"Qual ~u00e9 o impacto: Aumenta drasticamente a taxa de quadros e a fluidez visual em campanhas pesadas preservando textos e menus cristalinos, mant~u00e9m a menor lat~u00eancia poss~u00edvel em jogos competitivos e evita artefatos granulados ou contornos brancos causados por excesso de nitidez."},{"text":"Por que acontece: O FSR/DLSS/XeSS integrado no jogo atua antes da renderiza~u00e7~u00e3o da interface (HUD/legendas) e utiliza vetores de movimento da engine para reconstruir detalhes com precis~u00e3o temporal, ao passo que o RSR escala o quadro inteiro j~u00e1 pronto (afetando textos). J~u00e1 respeitar o m~u00ednimo de 55~u201360 FPS base no AFMF garante que o interpolador tenha quadros reais suficientes para gerar quadros intermedi~u00e1rios sem sensa~u00e7~u00e3o de \"arrasto\" no mouse ou controle."},{"text":"Por que voc~u00ea poderia querer reverter: Se o seu FPS nativo j~u00e1 estiver sobrando acima da taxa de atualiza~u00e7~u00e3o do monitor, se voc~u00ea sentir peso/atraso na c~u00e2mera ao usar gerador de quadros ou se notar granula~u00e7~u00e3o excessiva (oversharpening) em folhagens e cabelos."}]},{"label":"Como reverter?","parts":[{"text":"Passo a passo: No menu gr~u00e1fico do jogo, mude o modo de FSR/DLSS para Desligado (ou Nativo AA) e desative o Frame Generation; no painel da GPU (Alt + R), certifique-se de que RSR, AFMF 2.1 e RIS estejam em Desativado."},{"text":"Por que voc~u00ea poderia querer reverter: Se o seu FPS nativo j~u00e1 estiver sobrando acima da taxa de atualiza~u00e7~u00e3o do monitor, se voc~u00ea sentir peso/atraso na c~u00e2mera ao usar gerador de quadros ou se notar granula~u00e7~u00e3o excessiva (oversharpening) em folhagens e cabelos."}]}]}]'
function TableRows($parent,$rows){
 $idx=0
 foreach($r in $rows){
 $grid=[Windows.Controls.Primitives.UniformGrid]::new()
 $grid.Columns=$r.Count;$grid.Background=if(!$idx){'#213459'}elseif($idx%2){'#121F32'}else{'#101723'}
 AddChild $parent $grid
 foreach($cell in $r){$t=Txt $grid $cell 12 $(if(!$idx){$cyan}else{$white});$t.Margin=7}
 $idx++
 }
}
function FilterManual {
 foreach($k in $ui.Manual.Keys){
 $hide=$false
 if($ui.Filter){
 $hide=($k -eq '9.1' -or ($k -eq '1.4' -and $ui.HW.Socket -ne 'Intel Core') -or ($k -eq '1.5' -and $ui.HW.Socket -ne 'AM5') -or ($k -in '1.6','1.9','1.12' -and $ui.HW.GPU -notmatch 'RX\s*[679]\d{3}'))
 }
 $ui.Manual[$k].Visibility=if($hide){'Collapsed'}else{'Visible'}
 }
}
$p=$pages[3]
$null=Btn $p 'Filtrar Recomendadas' {$ui.Filter=!$ui.Filter;$this.Content.Text=if($ui.Filter){'Mostrar todos os guias'}else{'Filtrar Recomendadas'};FilterManual} $true
function AddManualLinks($c,$id){
 if($id -notin '1.1','1.2','1.3','1.5','2.2','2.5','8.3'){return}
 $row=Panel $c WrapPanel
foreach($link in @('Abrir Tela / Escala','ms-settings:display'),@('Abrir Taxa de Atualiza~u00e7~u00e3o (Hz)','ms-settings:display-advanced'),@('Abrir ClearType','cttune.exe'),@('Abrir Som','mmsys.cpl'),@('Reiniciar na BIOS/UEFI','UEFI')){
 if($link[1] -eq 'UEFI' -and $id -notin '1.1','1.2','1.3','1.5'){continue}
 if($link[1] -like 'ms-settings:*' -and $id -ne '2.2'){continue}
 if($link[1] -eq 'cttune.exe' -and $id -ne '2.5'){continue}
 if($link[1] -eq 'mmsys.cpl' -and $id -ne '8.3'){continue}
 $null=Btn $row $link[0] {
 if(!(Test-OPTExternal $this.Tag)){return}
 try{
 if($this.Tag -eq 'UEFI'){
 if($ui.Busy){Info 'Opera~u00e7~u00e3o em curso' 'Aguarde a conclus~u00e3o antes de reiniciar.';return}
 if((Popup 'Reiniciar na BIOS/UEFI?' 'Salve todos os arquivos. O computador ser~u00e1 reiniciado imediatamente.' 'Reiniciar') -eq 'OK'){Start-Process "$env:SystemRoot\System32\shutdown.exe" '/r /fw /t 0'}
 }elseif($this.Tag -eq 'mmsys.cpl'){Start-Process "$env:SystemRoot\System32\control.exe" 'mmsys.cpl'}
 elseif($this.Tag -eq 'cttune.exe'){Start-Process "$env:SystemRoot\System32\cttune.exe"}
 else{Start-Process -FilePath $this.Tag}
 }catch{Info 'Atalho indispon~u00edvel' $_.Exception.Message}
 } $false $link[1]
}
}
$null=Txt $p 'Os ganhos citados nos guias s~u00e3o estimativas. Confira o suporte do hardware e teste a estabilidade ap~u00f3s cada mudan~u00e7a. A revers~u00e3o global n~u00e3o desfaz ajustes manuais.' 13 $gray
foreach($guide in $guides){
 $c=Card $p
 $ui.Manual[$guide.id]=$c.Parent
 $null=Txt $c $guide.title 16 $cyan
 AddManualLinks $c $guide.id
 $row=Panel $c WrapPanel
 $box=Panel $c
 $box.Visibility='Collapsed'
 foreach($section in $guide.sections){
 $pane=Panel $box
 $pane.Visibility='Collapsed'
 $null=Btn $row $section.label {
 $pane=$this.Tag;$parent=$pane.Parent;$was=$pane.Visibility -eq 'Visible'
 foreach($child in $parent.Children){$child.Visibility='Collapsed'}
 $parent.Visibility=if($was){'Collapsed'}else{'Visible'}
 if(!$was){$pane.Visibility='Visible'}
 } $false $pane
 foreach($part in $section.parts){
 if($part.table){TableRows $pane $part.table}else{$null=Txt $pane $part.text 14 '#CBD5E1'}
 }
 }
}
$c=Card $p
$null=Txt $c '10    O que N~u00c3O fazer ~u2022 mitos descartados' 14 $gray
$null=Txt $c '1. Argumentos -LANPLAY e -LIMITCLIENTTICKS (n~u00e3o reduzem ping).
2. Chaves TCPNoDelay / TcpAckFrequency (placebo para jogos UDP).
3. netsh int tcp set global autotuninglevel=disabled (prejudica velocidade de download).
4. Comandos legados (chimney, ctcp, dca, rsc).
5. Desativar IPv6 ou Teredo (quebra roteamento direto no Brasil e chat Xbox).
6. Plano oculto Ultimate Performance ou planos baixados de terceiros.
7. Rodar MSI Afterburner junto com outro painel de controle de GPU (ex.: Adrenalin).' 12 $gray
$cancelRead=[Windows.Controls.Button]::new()
$cancelRead.Content='Cancelar consulta';$cancelRead.Visibility='Collapsed'
$cancelRead.Padding='8,2';$cancelRead.Margin='0,0,10,0'
$cancelRead.Add_Click({Cancel-OPTRead})
$Stage.Parent.Children.Insert(1,$cancelRead)
$Window.Add_PreviewKeyDown({param($sender,$eventArgs)
 if($eventArgs.Key -eq 'Escape' -and ($ui.PendingPoint -or ($ui.Busy -and $ui.State.Protecting))){$eventArgs.Handled=$true;Cancel-OPTRead}
})
function Finish {
 $Window.Dispatcher.VerifyAccess()
 if($ui.ReadyPoint){
 if(!$ui.Closing -and !$ui.ReadyPoint.Cancel -and !$Window.IsActive){return}
 $timer.Stop()
 $state=$ui.ReadyPoint;$ui.ReadyPoint=$null;$ui.Busy=$false
 if($ui.Closing){$ui.PendingPoint=$null;$Window.Close();return}
 $Stage.Text='Pronto'
 Complete-OPTRestoreQuery $state
 return
 }
 $s=$ui.State
 $Stage.Text=$s.Stage
 if(!$ui.PendingPoint -and !$s.Protecting){$cancelRead.Visibility='Collapsed'}
 if(!$ui.Handle.IsCompleted){return}
 $timer.Stop()
 try{
 $null=$ui.PS.EndInvoke($ui.Handle)
 if($ui.PS.HadErrors -and $ui.PS.Streams.Error.Count){throw ($ui.PS.Streams.Error -join "`n")}
 }catch{$s.Failed=$true;$s.Conflicts=@();$s.CanOriginal=$null;$s.Cancel=$true;if(!$ui.Closing){Info 'Erro na opera~u00e7~u00e3o' $_.Exception.Message}}
 finally{$ui.PS.Dispose();$ui.PS=$null;$ui.Handle=$null;$ui.Busy=$false;foreach($i in 0..2){$pages[$i].IsEnabled=$true};$Progress.IsIndeterminate=$false;$Progress.Value=100;$Stage.Text='Pronto'}
 $cancelRead.Visibility='Collapsed'
 if($ui.Closing){$ui.PendingPoint=$null;$Window.Close();return}
 if($ui.PendingPoint){
 $cancelRead.Visibility='Visible'
 Complete-OPTRestoreQuery $s
 return
 }
 Update-OPTButtons $s
 if($s.HW){$ui.HW=$s.HW;Overview $s.HW;FilterManual}
 elseif($simulation -and $ui.HW){Overview $ui.HW}
 if($s.Cancel){$s.Conflicts=@()}
 if($s.Conflicts.Count){
 $answer=Popup 'Conflitos detectados' ("Revise os valores antes de continuar. Cancelar interrompe todo o lote. Manter atuais preserva os conflitos e continua nos demais alvos."+[Environment]::NewLine+($s.Conflicts -join [Environment]::NewLine)) 'Manter atuais' $false 'Restaurar destinos exibidos'
 if($answer -in 'OK','Undo'){
 $resume=$s.Resume;$resume.Decision=if($answer -eq 'Undo'){'Restore'}else{'Keep'}
 StartWork $resume
 }else{StartWork @{Mode='Scan'}}
 return
 }

 if($s.Status){
 foreach($k in $names.Keys){
 $ui.Badges[$k].Text=$s.Status[$k]
 $ui.Badges[$k].Foreground=if($s.Status[$k] -eq 'Aplicado'){$green}else{$gray}
 }
 Assisted $s
 }
 if($s.Report.Count){
 $Result.Children.Clear();$Result.Visibility='Visible'
 $card=Card $Result
 $null=Txt $card 'Diagn~u00f3stico da opera~u00e7~u00e3o' 18
 if($s.PointReceipt){$null=Txt $card "SIMULA~u00c7~u00c3O ~u2014 Ponto confirmado em mem~u00f3ria. Sequ~u00eancia $($s.PointReceipt.Sequence). Nenhum ponto real foi criado." 14 $cyan}
 elseif($s.Failed -and $simulation){
 $failure=$s.Report|Where-Object Level -eq 'Falha'|Select-Object -First 1
 if($failure.Text -match '^\[(POINT_|FREQUENCY|UNCONFIRMED_POINT|AMBIGUOUS|CREATE|CANCELLED|PREREQUISITE|SEQUENCE)'){$null=Txt $card $failure.Text 14 '#FB7185'}
 }
 foreach($level in 'Falha','Pulado','OK'){
 $lines=@($s.Report|Where-Object Level -eq $level|ForEach-Object Text)
 if(!$lines.Count){continue}
 $color=if($level -eq 'Falha'){'#FB7185'}elseif($level -eq 'OK'){$green}else{$gray}
 $details=[Windows.Controls.TextBlock]::new();$details.TextWrapping='Wrap';$details.Text=$lines -join "`n";$details.Foreground=$color;$details.FontSize=12;$details.Visibility='Collapsed'
 $null=Btn $card "$level   ~u2022   $($lines.Count)     Ver detalhes" {$this.Tag.Visibility=if($this.Tag.Visibility -eq 'Visible'){'Collapsed'}else{'Visible'}} $false $details
 AddChild $card $details
 }
 $null=Btn $card 'Fechar diagn~u00f3stico' {$Result.Visibility='Collapsed'}
 if($s.PointReceipt -or $s.Failed -or @($s.Report|Where-Object Level -eq 'OK').Count){$Scroll.ScrollToTop()}
 }
 if($s.LogError){Info 'N~u00e3o foi poss~u00edvel gravar o log' $s.LogError}
 if($s.Download){Info 'Extra~u00e7~u00e3o do PBO2 Tuner' 'Depois de baixar, clique com o bot~u00e3o direito no arquivo .zip e selecione Extrair tudo...'}
 if($s.Restart -and (Test-OPTExternal 'Reiniciar') -and (Popup 'Reiniciar agora ou depois?' 'Salve seu trabalho antes de reiniciar.' 'Reiniciar agora' $false '' 'Depois') -eq 'OK'){Start-Process "$env:SystemRoot\System32\shutdown.exe" '/r /t 0'}
}
if($CheckOnly){
 StartWork @{Mode='Scan';CheckBackup=$true}
 if(!$ui.TestState.BackupChecked){throw ('Backup: '+($ui.TestState.Report.Text -join ' / '))}
 if($ui.TestState.Representative -lt 18 -or $ui.TestState.BackupNegativeCount -lt 42 -or $ui.TestState.GuidRejected -lt 28 -or $ui.TestState.GuidPassed -lt 18){throw 'Cobertura de backup incompleta.'}
 "OK - A12 / backup: $($ui.TestState.Representative) entradas mistas, $($ui.TestState.BackupNegativeCount) recusas anteriores, jogos, legado e migra~u00e7~u00e3o simulada."
 "GUID/DNS: $($ui.TestState.GuidPassed) positivos, $($ui.TestState.GuidRejected) recusas adicionais, $($ui.TestState.BackupNegativeCount+$ui.TestState.GuidRejected) recusas no total. Bytes e hashes preservados."
 if($ui.TestState.CycleChecks.Count -lt 70){throw ('Verifica~u00e7~u00e3o de ciclos incompleta. '+($ui.TestState.Report.Text -join ' / '))}
 "OK - A12 / ciclos: $($ui.TestState.CycleChecks.Count) testes de ciclo, conflitos e pend~u00eancias." 
 if(($ui.TestState.History.Id -join ',') -cne ((1..19|ForEach-Object {'H{0:00}' -f $_}) -join ',')){throw 'Matriz hist~u00f3rica incompleta.'}
 "OK - H01 a H19: $($ui.TestState.History.Count) cen~u00e1rios hist~u00f3ricos."
 $labels=[ordered]@{R16='Reconstru~u00e7~u00e3o independente';R18='Encerramento de inten~u00e7~u00f5es';R19='Recupera~u00e7~u00e3o de lotes';R22='Elegibilidade de revers~u00f5es'}
 foreach($category in $labels.Keys){
 $count=@($ui.TestState.Suite|Where-Object Category -eq $category).Count
 if(!$count){throw "Cobertura ausente: $category. $($ui.TestState.Report.Text -join ' / ')"}
 "OK - $category / $($labels[$category]): $count verifica~u00e7~u00f5es."
 }
 if($ui.TestState.Report.Level -contains 'Falha'){throw ($ui.TestState.Report.Text -join '; ')}
 if($ui.TestState.Checks5.Count -ne 50){throw 'Etapa 05 incompleta.'}
 "OK - Etapa 05 / cat~u00e1logo, cobertura e planejamento: $($ui.TestState.Checks5.Count) verifica~u00e7~u00f5es. Lista positiva vazia."
 $pointChecks=$ui.TestState.PointTests
 $dialogChecks=@(Test-OPTConfirmation)
 foreach($prefix in 'Q','C','F'){
 $subset=@($pointChecks|Where-Object {$_.Id.StartsWith($prefix)})
 $min=@{Q=18;C=22;F=8}[$prefix]
 for($i=1;$i -le $min;$i++){if($subset.Id -notcontains ('{0}{1:00}' -f $prefix,$i)){throw "Cobertura incompleta: $prefix$i"}}
 $topic=@{Q='consulta';C='cria~u00e7~u00e3o e confirma~u00e7~u00e3o';F='frequ~u00eancia'}[$prefix]
 "OK - Etapa 04 / $topic ~u2014 $($subset.Count) verifica~u00e7~u00f5es."
 }
 "OK - Etapa 04 / decis~u00f5es dos di~u00e1logos ~u2014 $($dialogChecks.Count) verifica~u00e7~u00f5es." 
 $asyncCases=@(Test-OPTAsyncPoint)
 "OK - Etapa 04 / cancelamento e fechamento ass~u00edncronos ~u2014 $($asyncCases.Count) verifica~u00e7~u00f5es." 
 $r24=@(Test-OPTR24)
 if($r24.Count -ne 19){throw 'R24 incompleta.'}
 "OK - Etapa 04 / R24 ~u2014 $($r24.Count) verifica~u00e7~u00f5es. Caminho A11 recusado e caminho A12 aceito." 
 Overview $ui.TestState.HW
 Assisted $ui.TestState
 if($ui.AllUndo.IsEnabled -or $ui.ReverseButtons['8.5'].IsEnabled){throw 'Revers~u00e3o habilitada sem hist~u00f3rico.'}
 if($ui.TestState.Status.Count -ne 24 -or @('PBO','Layer','QoS','Start'|Where-Object {$itemHelp.ContainsKey($_)}).Count -ne 4){throw 'Invent~u00e1rio incompleto.'}
 if($recommended.Count -ne 21 -or @($recommended|Where-Object {$_ -in '1.11','8.1','8.2S'}).Count){throw 'Recomendadas inv~u00e1lidas.'}
 function ClickTest($label){
 if(!$ui.TestButtons.ContainsKey($label)){throw "Bot~u00e3o ausente: $label"}
 $ui.TestButtons[$label].RaiseEvent([Windows.RoutedEventArgs]::new([Windows.Controls.Button]::ClickEvent))
 }
 $before=$ui.TestRuns
 ClickTest 'Desmarcar Todas';ClickTest 'Aplicar Selecionadas'
 if($ui.TestRuns -ne $before -or $model.Values.Count){throw 'Sele~u00e7~u00e3o vazia incorreta.'}
 $ui.Checks['8.5'].IsChecked=$true
 $ui.TestAnswer='Cancel';ClickTest 'Aplicar Selecionadas'
 if($ui.TestRuns -ne $before -or $model.Values.Count -or $model.Point){throw 'Cancelamento incorreto.'}
 $ui.TestAnswer='OK';ClickTest 'Aplicar Selecionadas'
 if($ui.TestState.Report.Level -contains 'Falha' -or $ui.TestState.Plan.Count -ne 2 -or @($ui.TestState.Plan|Where-Object {$_.Id -ne '8.5' -or $_.Kind -ne 'Reg' -or $_.Name -ne 'BackgroundModeEnabled' -or $_.Desired -ne 0 -or $_.Path -notin 'HKLM:\SOFTWARE\Policies\Google\Chrome','HKLM:\SOFTWARE\Policies\Microsoft\Edge'}).Count -or @($ui.TestState.Plan.Path|Select-Object -Unique).Count -ne 2){throw 'Plano 8.5 incorreto.'}
 foreach($a in $ui.TestState.Plan){"Plano: $($a.Path) | $($a.Name) = $($a.Desired)"}
 if(!$ui.AllUndo.IsEnabled -or !$ui.ReverseButtons['8.5'].IsEnabled){throw 'Revers~u00e3o indispon~u00edvel ap~u00f3s aplica~u00e7~u00e3o.'}
 $ui.TestAnswer='Cancel';$runs=$ui.TestRuns
 $ui.ReverseButtons['8.5'].RaiseEvent([Windows.RoutedEventArgs]::new([Windows.Controls.Button]::ClickEvent))
 if($ui.TestRuns -ne $runs -or !$ui.ReverseButtons['8.5'].IsEnabled){throw 'Cancelamento da revers~u00e3o falhou.'}
 $ui.TestAnswer='OK'
 ClickTest 'Marcar Recomendadas';ClickTest 'Aplicar Selecionadas'
 if($ui.TestState.Report.Level -contains 'Falha' -or @($ui.TestState.Plan.Id|Select-Object -Unique).Count -ne 21){throw 'Lote simulado incorreto.'}
 StartWork @{Mode='Undo';Target='8.5'}
 if($ui.TestState.Status['8.5'] -ne 'Padr~u00e3o'){throw 'Revers~u00e3o simulada incorreta.'}
 if($ui.ReverseButtons['8.5'].IsEnabled -or !$ui.AllUndo.IsEnabled){throw 'Elegibilidade seletiva incorreta.'}
 StartWork @{Mode='Undo';Original=$true}
 if($ui.TestState.Failed -or $ui.AllUndo.IsEnabled -or @($ui.ReverseButtons.Values|Where-Object IsEnabled).Count){throw 'Revers~u00e3o global incompleta.'}
 ClickTest 'Selecionar PBO2 tuner.exe';ClickTest 'Selecionar .exe do jogo'
 if(!$ui.Pbo -or !$ui.Game){throw 'Seletores simulados incompletos.'}
 ClickTest 'Abrir Som'

 foreach($i in 0..3){
 Navigate $i
 $Window.Content.Measure([Windows.Size]::new(960,720))
 $Window.Content.Arrange([Windows.Rect]::new(0,0,960,720))
 }
 if($ui.Checks.Count -ne 24 -or $ui.Manual.Count -ne 17){throw 'Controles incompletos'}
 $Window.Close()
 'OK - XML, WPF, 4 abas, 24 grupos, 4 assistidas, 17 guias; 0/1/21 selecoes, cancelamento e plano 8.5 simulados.'
 return
}
$timer=[Windows.Threading.DispatcherTimer]::new()
$timer.Interval=[timespan]::FromMilliseconds(250)
$timer.Add_Tick({
 $null=$Window.Dispatcher.Invoke([Action]{
 try{Finish}catch{
 if(!$ui.Busy){$timer.Stop()}
 Info 'Erro na interface' $_.Exception.Message
 }
 })
})
# One asynchronous sample at a time. No WPF object is passed to the sampler.
$sampleCode={
 $ErrorActionPreference='Stop'
 $memory=Get-CimInstance -ClassName Win32_OperatingSystem -Property TotalVisibleMemorySize,FreePhysicalMemory -OperationTimeoutSec 3
 $drive=[IO.DriveInfo]::new('C')
 [pscustomobject]@{Ram=$memory.TotalVisibleMemorySize/1MB;Free=$memory.FreePhysicalMemory/1MB;Total=$drive.TotalSize/1GB;Available=$drive.AvailableFreeSpace/1GB}
}
$liveTimer=[System.Windows.Threading.DispatcherTimer]::new()
$liveTimer.Interval=[TimeSpan]::FromSeconds(1)
$liveTimer.Add_Tick({
 $null=$Window.Dispatcher.Invoke([Action]{
 if($Window.WindowState -eq 'Minimized' -or !$ui.DiskBar){return}
 try{
 if($ui.Sample){
 if(!$ui.Sample.IsCompleted){return}
 try{$reading=$ui.Reader.EndInvoke($ui.Sample)[0]}finally{$ui.Sample=$null}
 if($reading.Ram -gt 0 -and $ui.RamBar){
 $ui.RamLabel.Text='{0:N1} / {1:N1} GB' -f ($reading.Ram-$reading.Free),$reading.Ram
 $ui.RamBar.Value=100*(1-$reading.Free/$reading.Ram)
 }
 if($reading.Total -gt 0){
 $ui.DiskLabel.Text='{0:N1} / {1:N1} GB' -f ($reading.Total-$reading.Available),$reading.Total
 $ui.DiskBar.Value=100*(1-$reading.Available/$reading.Total)
 }
 }
 if(!$ui.Reader){
 $ui.Reader=[PowerShell]::Create()
 $null=$ui.Reader.AddScript($sampleCode.ToString())
 }
 $ui.Reader.Streams.ClearStreams()
 $ui.Sample=$ui.Reader.BeginInvoke()
 }catch{$Stage.Text='Telemetria indispon~u00edvel ~u2022 nova tentativa autom~u00e1tica'}
 })
})
if(!$simulation){$liveTimer.Start()}
$Window.Add_Closing({param($sender,$e)
 if($ui.Busy){
 $e.Cancel=$true
 if($ui.PendingPoint -or $ui.State.Protecting){
 Cancel-OPTRead
 if($ui.State.Cancel){$ui.Closing=$true;$ui.State.Closing=$true}
 }
 return
 }
 $ui.Closing=$true;$liveTimer.Stop()
})
$Window.Add_ContentRendered({if(!$ui.Opened){$ui.Opened=$true;StartWork @{Mode='Scan'}}})
Navigate 0
try{$null=$Window.ShowDialog()}finally{
 $liveTimer.Stop();$timer.Stop()
 if($ui.PendingPoint -and $ui.State){$ui.State.Cancel=$true;$ui.State.Closing=$true}
 try{
 if($ui.PS){try{$ui.PS.Stop()}finally{$ui.PS.Dispose()}}
 }finally{
 try{if($ui.Reader){try{$ui.Reader.Stop()}finally{$ui.Reader.Dispose()}}}finally{if($lock){$lock.Dispose()}}
 }
}
}
if($ConcurrencyTest){
 if($CheckOnly -or $SimulateOnly){throw 'Execute -TestarConcorrencia separadamente.'}
 $ErrorActionPreference='Stop'
 $definition=$program.Ast.Find({param($n) $n -is [Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -eq 'Invoke-OPTExclusive'},$true).Extent.Text
 . ([scriptblock]::Create($definition))
 $name='OPTManager.A7.'+[guid]::NewGuid().ToString('N')
 $engine=(Get-Process -Id $PID).Path
 if([IO.Path]::GetFileNameWithoutExtension($engine) -notin 'powershell','pwsh'){throw 'Use powershell.exe ou pwsh.exe.'}
 $childCode={
 $ErrorActionPreference='Stop'
 try{
 Invoke-OPTExclusive $name {
 [Console]::WriteLine("HELD $PID")
 $signal=[Console]::In.ReadLineAsync()
 if(!$signal.Wait(12000)){throw 'TIMEOUT'}
 if($signal.Result -eq 'fail'){throw 'EXPECTED'}
 if($signal.Result -ne 'release'){throw 'UNEXPECTED'}
 }
 exit 0
 }catch{if($_.Exception.Message -eq 'EXPECTED'){exit 17};[Console]::Error.WriteLine($_.Exception.Message);exit 2}
 }
 $store=@{Count=0}
 foreach($scenario in 'release','fail','abandon'){
 $keep=[Threading.Mutex]::new($false,$name)
 $proc=[Diagnostics.Process]::new()
 try{
 $payload=$definition+[Environment]::NewLine+'$name='+"'$name'"+[Environment]::NewLine+$childCode.ToString()
 $proc.StartInfo.FileName=$engine
 $proc.StartInfo.Arguments='-NoProfile -NoLogo -NonInteractive -EncodedCommand '+[Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($payload))
 $proc.StartInfo.UseShellExecute=$false
 $proc.StartInfo.CreateNoWindow=$true
 $proc.StartInfo.RedirectStandardInput=$true
 $proc.StartInfo.RedirectStandardOutput=$true
 $proc.StartInfo.RedirectStandardError=$true
 if(!$proc.Start()){throw 'Falha no processo de teste.'}
 $err=$proc.StandardError.ReadToEndAsync()
 $hello=$proc.StandardOutput.ReadLineAsync()
 if(!$hello.Wait(10000) -or $hello.Result -ne "HELD $($proc.Id)" -or $proc.Id -eq $PID){throw 'Exclusividade inicial sem confirmacao.'}
 $before=$store.Count
 $busy=$false
 try{Invoke-OPTExclusive $name {$store.Count++}}catch{if(!$_.Exception.Message.StartsWith('[BUSY]')){throw};$busy=$true}
 if(!$busy -or $store.Count -ne $before){throw 'Alteracao simultanea.'}
 if($scenario -eq 'abandon'){$proc.Kill()}else{$proc.StandardInput.WriteLine($scenario);$proc.StandardInput.Flush()}
 if(!$proc.WaitForExit(10000)){throw 'Tempo de espera excedido.'}
 if(($scenario -eq 'release' -and $proc.ExitCode -ne 0) -or ($scenario -eq 'fail' -and $proc.ExitCode -ne 17)){throw "Saida inesperada: $($proc.ExitCode)"}
 if($scenario -eq 'abandon'){
 $refused=$false
 try{Invoke-OPTExclusive $name {$store.Count++}}catch{if(!$_.Exception.Message.StartsWith('[ABANDONED]')){throw};$refused=$true}
 if(!$refused -or $store.Count -ne $before){throw 'Abandono sem recusa conservadora.'}
 }
 Invoke-OPTExclusive $name {$store.Count++}
 if($store.Count -ne ($before+1)){throw 'Nova tentativa falhou.'}
 "$scenario | titular=$($proc.Id) concorrente=$PID | BUSY, estado preservado | saida=$($proc.ExitCode) | nova tentativa OK"
 }finally{
 try{if($proc.StartTime -and !$proc.HasExited){$proc.Kill();$null=$proc.WaitForExit(3000)}}catch{}
 $proc.Dispose();$keep.Dispose()
 }
 }
 return
}
$source=[regex]::Replace($program.ToString(),'~u([0-9a-f]{4})',{param($m) [char][Convert]::ToInt32($m.Groups[1].Value,16)})
if($CheckOnly -and ($source -match '[\x00-\x08\x0b\x0c\x0e-\x1f\x7f-\x9f]' -or ($SourceFile -and [IO.File]::ReadAllText($SourceFile) -match '[\x00-\x08\x0b\x0c\x0e-\x1f\x7f-\x9f]'))){throw 'R24: caractere de controle inesperado.'}
if($ReadPointsOnly){
 $ErrorActionPreference='Stop'
 $tree=[scriptblock]::Create($source).Ast
 $assign=$tree.Find({param($n) $n -is [Management.Automation.Language.AssignmentStatementAst] -and $n.Left.Extent.Text -eq '$worker'},$true)
 if(!$assign){throw 'Executor ausente.'}
 . ([scriptblock]::Create($assign.Extent.Text))
 $result=[hashtable]::Synchronized(@{})
 $ticket=[guid]::NewGuid().ToString('N')
 & $worker @{Mode='Scan';PointQuery=$true;Ticket=$ticket} $result $null @() $false $null
 if($result.Ticket -cne $ticket -or !$result.History){throw 'Consulta sem resposta.'}
 $history=$result.History
 if($history.Failed){throw "Consulta sem confirmacao: $($history.Status)"}
 [pscustomobject]@{Status=$history.Status;Total=$history.Rows.Count;Ultimo=$history.Latest.Local;OPTManager=$history.App.Local;Invalidas=$history.Invalid;Futuras=$history.Future}
 return
}
$run=[runspacefactory]::CreateRunspace()
$run.ApartmentState='STA'
$run.ThreadOptions='ReuseThread'
$ps=[PowerShell]::Create()
try{
 $run.Open()
 $ps.Runspace=$run
 $null=$ps.AddScript($source).AddArgument($SourceFile).AddArgument($CheckOnly).AddArgument($SimulateOnly)
 $ps.Invoke()
 if($ps.HadErrors){throw ($ps.Streams.Error -join [Environment]::NewLine)}
}finally{$ps.Dispose();$run.Dispose()}
}catch{
 Write-Error -ErrorRecord $_ -ErrorAction Continue
 exit 1
}
} $PSCommandPath $Verificar.IsPresent $Simular.IsPresent $TestarConcorrencia.IsPresent $ConsultarPontos.IsPresent

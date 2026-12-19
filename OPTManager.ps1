# OPTManager | Windows x64 | PowerShell 5.1 / 7
param([switch]$Verificar,[switch]$Simular)
& {
param($SourceFile,$CheckOnly,$SimulateOnly)
if($env:OS -ne 'Windows_NT' -or ![Environment]::Is64BitProcess){throw 'Abra o PowerShell de 64 bits no Windows 10 ou 11.'}
# A5: based on A4 SHA-256 61f2036010f66d2b9ba75b3a5cad603ec6a328672a0141e0178a47ec41552a0e.
# ASCII subset of UTF-8 for legacy hosts and HTTP text decoding.
$program={
param($LocalFile,$CheckOnly,$SimulateOnly)
# A5 / etapa 01: no real mutations are authorized. CheckOnly uses the synthetic executor.
$simulation=[bool]($CheckOnly -or $SimulateOnly)
$releaseReal=$false
$ErrorActionPreference='Stop'
Add-Type -AssemblyName PresentationFramework,PresentationCore,WindowsBase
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
if(!$simulation){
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
function WriteOriginal($path,$data){
 throw 'Grava~u00e7~u00e3o real bloqueada na etapa 01.'
 $tmp="$path.$([guid]::NewGuid()).tmp"
 try{
 [IO.File]::WriteAllText($tmp,($data|ConvertTo-Json -Depth 14),[Text.UTF8Encoding]::new($true))
 # Move without replacement: an existing snapshot must never be truncated.
 [IO.File]::Move($tmp,$path)
 }finally{if([IO.File]::Exists($tmp)){[IO.File]::Delete($tmp)}}
}
function ReadOriginal {
 $data=Get-Content -LiteralPath $snapshot -Raw -Encoding UTF8|ConvertFrom-Json
 if(!$data -or $data.Owner -ne $sid -or $data.Version -ne 1){throw 'Backup de outro usu~u00e1rio ou formato inv~u00e1lido.'}
 $fingerprint=(Get-FileHash -LiteralPath $snapshot -Algorithm SHA256).Hash
 if([IO.File]::Exists($state)){
 $journal=Get-Content -LiteralPath $state -Raw -Encoding UTF8|ConvertFrom-Json
 if(!$journal -or $journal.Owner -ne $sid -or $journal.SnapshotHash -ne $fingerprint -or $journal.Version -ne 1){throw 'O hist~u00f3rico n~u00e3o corresponde ao backup. Nenhuma altera~u00e7~u00e3o foi feita.'}
 return $journal
 }
 if([IO.File]::Exists("$state.previous") -or ($data.JournalRequired -and (Get-ChildItem -LiteralPath $dir -Filter '*.reg' -File))){throw 'Hist~u00f3rico ausente. Preserve a pasta para recupera~u00e7~u00e3o.'}
 # A legacy snapshot already includes the entries written by the previous release.
 $data|Add-Member -NotePropertyName SnapshotHash -NotePropertyValue $fingerprint
 return $data
}
function TestDenied($err){
 $ex=$err.Exception
 while($ex){
 if($ex -is [UnauthorizedAccessException] -or $ex.NativeErrorCode -eq 5 -or $ex.HResult -eq -2147024891){return $true}
 $ex=$ex.InnerException
 }
 return ($err.CategoryInfo.Category -eq 'PermissionDenied' -or "$err" -match 'acesso (~u00e9 )?negado|access (is )?denied|0x80070005')
}
function Persist {
 throw 'Grava~u00e7~u00e3o real bloqueada na etapa 01.'
 $tmp="$state.$([guid]::NewGuid()).tmp"
 [IO.File]::WriteAllText($tmp,($db|ConvertTo-Json -Depth 14),[Text.UTF8Encoding]::new($true))
 if([IO.File]::Exists($state)){[IO.File]::Replace($tmp,$state,"$state.previous")}else{[IO.File]::Move($tmp,$state)}
}
function Checkpoint {
 throw 'Grava~u00e7~u00e3o real bloqueada na etapa 01.'
 $code={
 $ErrorActionPreference='Stop'
 Enable-ComputerRestore -Drive 'C:\'
 $key='HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SystemRestore'
 $n='SystemRestorePointCreationFrequency'
 $previous=Get-ItemProperty -LiteralPath $key
 $hadFrequency=(Get-Item $key).GetValueNames() -contains $n
 if($hadFrequency -and (Get-Item $key).GetValueKind($n) -ne 'DWord'){throw 'Tipo de frequ~u00eancia de restaura~u00e7~u00e3o inesperado.'}
 $label="OPTManager_$(Get-Date -Format yyyyMMdd_HHmmss)"
 try{
 New-ItemProperty $key -Name $n -PropertyType DWord -Value 0 -Force -ErrorAction Stop | Out-Null
 Checkpoint-Computer -Description $label -RestorePointType MODIFY_SETTINGS
 if(!(Get-ComputerRestorePoint | Where-Object Description -eq $label)){throw 'Ponto n~u00e3o confirmado'}
 }finally{
 if((Get-Item $key).GetValueNames() -contains $n){Remove-ItemProperty -LiteralPath $key -Name $n -ErrorAction Stop}
 if($hadFrequency){New-ItemProperty -Path $key -Name $n -PropertyType DWord -Value $previous.$n -Force | Out-Null}
 }
 }
 if($PSVersionTable.PSVersion.Major -gt 5){
 $enc=[Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($code.ToString()))
 $null=Native 'WindowsPowerShell\v1.0\powershell' -NoProfile -NonInteractive -EncodedCommand $enc
 }else{& $code}
 Note 'OK' 'Ponto de restaura~u00e7~u00e3o criado'
}
function Plan {
 $s=Native powercfg /getactivescheme
 if($s -notmatch '[\da-f]{8}-(?:[\da-f]{4}-){3}[\da-f]{12}'){throw 'Plano de energia n~u00e3o identificado'}
 $matches[0]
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
function RegBackup($a,$old,$file){
 throw 'Grava~u00e7~u00e3o real bloqueada na etapa 01.'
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
 $stream=[IO.File]::Open((Join-Path $dir $file),'CreateNew','Write','None')
 try{$stream.Write($bytes,0,$bytes.Length)}finally{$stream.Dispose()}
}
function ServiceState($name){
 $s=Get-Service -Name $name
 $k=Get-ItemProperty -LiteralPath "HKLM:\SYSTEM\CurrentControlSet\Services\$name"
 $startup=switch([int]$k.Start){2{'Automatic'} 3{'Manual'} 4{'Disabled'} default{throw "Modo de servi~u00e7o n~u00e3o suportado: $name"}}
 [pscustomobject]@{StartupType=$startup;Running=($s.Status -eq 'Running');Delayed=$k.DelayedAutoStart}
}
function Adapter($guid){
 $net=Get-NetAdapter -Physical | Where-Object {([guid]$_.InterfaceGuid) -eq [guid]$guid}|Select-Object -First 1
 if(!$net){throw 'Adaptador ausente'}
 $net
}
function DnsState($net,$family){
 $proto=if($family -eq 'IPv4'){'Tcpip'}else{'Tcpip6'}
 $key="HKLM:\SYSTEM\CurrentControlSet\Services\$proto\Parameters\Interfaces\$(([guid]$net.InterfaceGuid).ToString('B'))"
 $static=$null
 if(Test-Path -LiteralPath $key){$static=(Get-ItemProperty -LiteralPath $key).NameServer}
 $servers=(Get-DnsClientServerAddress -InterfaceIndex $net.ifIndex -AddressFamily $family).ServerAddresses
 [pscustomobject]@{Auto=![bool]$static;Servers=@($servers);Guid=$net.InterfaceGuid.ToString();Family=$family}
}
function Current($a){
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
function Equal($a,$old){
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
 throw 'Grava~u00e7~u00e3o real bloqueada na etapa 01.'
 $n=$a.Name
 $p=$a.Path
 switch($a.Kind){
 Reg {
 if($undo){
 if($n -eq 'DODownloadMode'){
 if((ReadReg $p $n).Type -ne 'Absent'){Remove-ItemProperty -LiteralPath $p -Name $n}
 }else{$null=Native reg import (Join-Path $dir $a.File)}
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
function GetGameInventory {
 $seen=@{}
 foreach($entry in $db.Entries){
 if($entry.Live -and $entry.Id -like 'Jogo *'){
 $seen[$entry.Id]=[pscustomobject]@{Label=$entry.Id.Substring(5);Target=$entry.Id;Layer=$false;Qos=$false}
 }
 }
 try{
 if(Test-Path -LiteralPath $layers){
 foreach($path in (Get-Item -LiteralPath $layers).GetValueNames()){
 if($path -notmatch '\.exe$' -or (ReadReg $layers $path).Value -notmatch '(?:^|\s)DISABLEDXMAXIMIZEDWINDOWEDMODE(?:\s|$)'){continue}
 $id="Jogo $path"
 if(!$seen.ContainsKey($id)){$seen[$id]=[pscustomobject]@{Label=$path;Target='';Layer=$false;Qos=$false}}
 $seen[$id].Layer=$true
 }
 }
 }catch{Note 'Pulado' "Leitura de Layers ~u2022 $_"}
 try{
 foreach($policy in (Get-NetQosPolicy -ErrorAction Stop | Where-Object Name -like 'OPTManager_QoS_*')){
 $exe=$policy.Name.Substring('OPTManager_QoS_'.Length)
 $links=@($seen.Values|Where-Object { [IO.Path]::GetFileName($_.Label) -eq $exe })
 if(!$links.Count){$seen[$policy.Name]=[pscustomobject]@{Label=$exe;Target='';Layer=$false;Qos=$true}}
 foreach($row in $links){$row.Qos=$true}
 }
 }catch{Note 'Pulado' "Consulta de QoS indispon~u00edvel ~u2022 $_"}
 foreach($row in ($seen.Values|Sort-Object Label)){
 $flags=@(if($row.Layer){'Tela inteira'};if($row.Qos){'QoS por nome'})
 if(!$flags.Count){$flags=@('Somente no hist~u00f3rico')}
 $row.Label+=' ~u2022 '+($flags -join ' + ')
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
 $g=$net.InterfaceGuid.ToString()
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
function Execute($a,$undo){
 throw 'Grava~u00e7~u00e3o real bloqueada na etapa 01.'
 $label="$($a.Id) ~u2022 $($a.Name) $($a.Path)"
 $pending=$null
 $priorLive=$false
 try{
 if($undo){
 $before=Current $a
 $same=($before | ConvertTo-Json -Depth 6 -Compress) -ceq ($a.Old | ConvertTo-Json -Depth 6 -Compress)
 if($a.Name -eq 'DODownloadMode'){$same=$before.Type -eq 'Absent'}
 if($a.Kind -eq 'PBO' -and $a.OriginalXml){$same=$false}
 if($same){$a.Live=$false;Persist;Note 'Pulado' "$label ~u2022 j~u00e1 restaurado";return}
 if($a.Kind -eq 'Reg' -and $a.Name -ne 'DODownloadMode'){
 if($a.File -notmatch '^[0-9a-f-]{36}\.reg$' -or (Get-FileHash -LiteralPath (Join-Path $dir $a.File) -Algorithm SHA256).Hash -ne $a.Hash){throw 'Integridade do backup inv~u00e1lida.'}
 }
 $null=WriteAction $a $a.Old $true
 if($a.Kind -eq 'Reg'){
 $restored=Current $a
 if($a.Name -eq 'DODownloadMode'){
 if($restored.Type -ne 'Absent'){throw 'Pol~u00edtica ainda presente.'}
 }elseif($restored.Type -ne $a.Old.Type -or [string]$restored.Value -cne [string]$a.Old.Value){throw 'Valor original n~u00e3o confirmado.'}
 }
 if($a.Kind -in 'Task','AC','Plan','USB','Trim','QoS','PBO','NIC','PM' -and [string](Current $a) -ne [string]$a.Old){throw 'Revers~u00e3o n~u00e3o confirmada. Entrada mantida para nova tentativa.'}
 if($a.Kind -eq 'Service' -and (Current $a).StartupType -ne $a.Old.StartupType){throw 'Inicializa~u00e7~u00e3o do servi~u00e7o n~u00e3o restaurada.'}
 if($a.Kind -eq 'DNS'){
 $dnsCheck=Current $a
 if($dnsCheck.Auto -ne $a.Old.Auto -or (!$a.Old.Auto -and ($dnsCheck.Servers -join ',') -ne ($a.Old.Servers -join ','))){throw 'DNS anterior n~u00e3o confirmado.'}
 }
 $a.Live=$false
 Persist
 }else{
 $old=Current $a
 if($a.Kind -ne 'PBO' -and (Equal $a $old)){Note 'Pulado' "$label ~u2022 j~u00e1 configurado";return}
 if($a.Kind -eq 'PM' -and $old -match 'Unsupported|NotSupported'){Note 'Pulado' "$label ~u2022 incompat~u00edvel";return}
 $saved=$db.Entries|Where-Object Key -eq $a.Key|Select-Object -First 1
 if($a.Kind -eq 'PBO'){
 $saved=$db.Entries|Where-Object {$_.Kind -eq 'PBO' -and $_.Live}|Select-Object -First 1
 if(!$saved -and $old){
 $original=Export-ScheduledTask -TaskPath '\' -TaskName $pbo -ErrorAction Stop
 if(!$original){throw 'N~u00e3o foi poss~u00edvel preservar a tarefa anterior.'}
 $a|Add-Member -NotePropertyName OriginalXml -NotePropertyValue $original
 }
 }
 if(!$saved){
 $file=''
 $hash=''
 if($a.Kind -eq 'Reg'){
 $file="$([guid]::NewGuid()).reg"
 RegBackup $a $old $file
 $hash=(Get-FileHash -LiteralPath (Join-Path $dir $file) -Algorithm SHA256).Hash
 }
 $a|Add-Member -NotePropertyMembers @{Old=$old;File=$file;Hash=$hash;Live=$true}
 $db.Entries=@($db.Entries)+@($a)
 $pending=$a
 }else{$priorLive=$saved.Live;$saved.Live=$true;$pending=$saved}
 Persist
 $null=WriteAction $a $a.Desired $false
 if(!(Equal $a (Current $a))){throw 'A altera~u00e7~u00e3o n~u00e3o foi confirmada pelo Windows.'}
 }
 if($a.Id -in '1.11','2.1','2.7','8.1'){$shared.Restart=$true}
 Note 'OK' $label
 }catch{
 $reason=$_.Exception.Message
 $denied=TestDenied $_
 if($pending -and !$priorLive){
 try{
 $now=Current $a
 if(($now|ConvertTo-Json -Depth 6 -Compress) -ceq ($old|ConvertTo-Json -Depth 6 -Compress)){$pending.Live=$false;Persist}
 }catch{Note 'Pulado' "$label ~u2022 verificar estado antes de repetir"}
 }
 if($a.Id -eq '3.1' -and $a.Kind -eq 'Service' -and $denied){Note 'Pulado' "$label ~u2022 servi~u00e7o protegido, acesso negado. $reason"}
 else{Note 'Falha' "$label ~u2022 $reason"}
 }
}
function Invoke-Synthetic {
 if(!$model){throw 'Modelo de simula~u00e7~u00e3o ausente.'}
 $shared.Stage='Simula~u00e7~u00e3o'
 $shared.HW=@{CPU='AMD Ryzen 7 5800X3D (teste)';Socket='AM4';GPU='AMD Radeon RX 7800 XT (teste)';OS='Windows 11 Pro (teste)';Form='Desktop';Disk='SSD';Network='Ethernet + Wi-Fi (teste)';Ram=32;Free=20;Total=1000;Available=640}
 $os=@{Caption='Windows 11 Pro';OperatingSystemSKU=48;BuildNumber=22631}
 $gpus=@(@{PNPDeviceID='PCI\VEN_1002&DEV_747E\SIMULADO';Name='Radeon RX 7800 XT'})
 $nets=@(@{Name='Ethernet';InterfaceGuid='11111111-1111-1111-1111-111111111111';PhysicalMediaType='802.3';ifType=6},@{Name='Wi-Fi';InterfaceGuid='22222222-2222-2222-2222-222222222222';PhysicalMediaType='802.11';ifType=71})
 $services=@{};foreach($n in $ManualServices){$services[$n]=$true}
 $active=$balanced;$diskType='SSD'
 $targets=@(@{Id='7.1';Path='\';Name='OneDriveFixture'},@{Id='7.2';Path='\Microsoft\Windows\Application Experience\';Name='Microsoft Compatibility Appraiser'})
 function ReadReg($path,$name){
 $key="Reg|$path|$name"
 if($model.Values.ContainsKey($key)){return [pscustomobject]@{Type=$model.Values[$key].Type;Value=$model.Values[$key].Desired}}
 [pscustomobject]@{Type='Absent';Value=$null}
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
 $shared.Plan=@()
 switch($job.Mode){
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
 if($job.Point){$model.Point=$true;Note 'OK' 'Ponto de restaura~u00e7~u00e3o simulado.'}
 foreach($a in $actions){$model.Values[$a.Key]=$a;Note 'OK' "Simulado: $($a.Id) | $($a.Name) | $($a.Path) = $($a.Desired)"}
 if($job.Items -contains '3.1'){Note 'Pulado' 'Limpeza apenas prevista: nenhum arquivo foi exclu~u00eddo.'}
 }else{Note 'Pulado' 'Nenhuma a~u00e7~u00e3o selecionada.'}
 $shared.Plan=$actions.ToArray()
 }
 'Undo' {
 $removed=@($model.Values.Values|Where-Object {!$job.Target -or $_.Id -eq $job.Target})
 foreach($a in $removed){$model.Values.Remove($a.Key);Note 'OK' "Revers~u00e3o simulada: $($a.Id) | $($a.Name)"}
 $shared.Plan=$removed
 }
 'Point' {$model.Point=$true;Note 'OK' 'Ponto de restaura~u00e7~u00e3o simulado.'}
 'Download' {Note 'OK' 'Download simulado; nenhum arquivo foi criado.'}
 'PboRemove' {foreach($a in @($model.Values.Values|Where-Object Kind -eq 'PBO')){$model.Values.Remove($a.Key)};Note 'OK' 'Tarefa removida somente da mem~u00f3ria.'}
 'PboReset' {foreach($a in @($model.Values.Values|Where-Object Id -eq 'PBO')){$model.Values.Remove($a.Key)};Note 'OK' 'Offset zero e remo~u00e7~u00e3o de tarefa simulados.'}
 default {throw 'Modo de teste desconhecido.'}
 }
 $status=@{}
 foreach($id in $ids){
 $group=@($catalog|Where-Object Id -eq $id)
 $missing=@($group|Where-Object {!$model.Values.ContainsKey($_.Key)})
 $status[$id]=if(!$group.Count){'Indispon~u00edvel'}elseif(!$missing.Count){'Aplicado'}else{'Padr~u00e3o'}
 }
 $shared.Status=$status
 $shared.Starts=@(foreach($n in 'ProgramaTeste','ProgramaInativo'){
 $path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run'
 [pscustomobject]@{Path=$path;Name=$n;Label=$n;Off=($n -eq 'ProgramaInativo' -or $model.Values.ContainsKey("Reg|$path|$n"))}
 })
 $shared.Games=@(foreach($group in @($model.Values.Values|Where-Object Id -like 'Jogo *'|Group-Object Id)){
 [pscustomobject]@{Label=$group.Name.Substring(5);Target=$group.Name;Layer=($group.Group.Kind -contains 'Reg');Qos=($group.Group.Kind -contains 'QoS')}
 })
}
if($simulation){
 try{Invoke-Synthetic}catch{Note 'Falha' $_.Exception.Message}finally{$shared.Report=$report.ToArray()}
 return
}
try{
 $shared.Stage='Lendo o sistema'
 # Read-only legacy scan: reject redirected data without changing ACL or creating files.
 if(Test-Path -LiteralPath $dir){
 if((Get-Item -LiteralPath $dir).Attributes -band [IO.FileAttributes]::ReparsePoint){throw 'Pasta de backup redirecionada.'}
 if(Get-ChildItem -LiteralPath $dir -Force|Where-Object {$_.Attributes -band [IO.FileAttributes]::ReparsePoint}){throw 'H~u00e1 um redirecionamento na pasta de backup.'}
 }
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
 if(Test-Path -LiteralPath $snapshot){
 $db=ReadOriginal
 if($job.Mode -ne 'Scan' -and !(Test-Path -LiteralPath $state)){Persist}
 }else{
 if((Test-Path -LiteralPath $state) -or (Test-Path -LiteralPath "$state.previous") -or ((Test-Path -LiteralPath $dir) -and (Get-ChildItem -LiteralPath $dir -Filter '*.reg' -File))){throw 'Backup original ausente. Opera~u00e7~u00e3o interrompida.'}
 $db=[pscustomobject]@{Owner=$sid;Version=1;JournalRequired=$true;Tasks=$targets;Plan=$active;Services=@{};DNS=@();Entries=@()}

 if($job.Mode -eq 'Apply'){
 $shared.Stage='Salvando o estado original'
 foreach($n in ($ManualServices+@('lfsvc','WSearch','DiagTrack'))){if($services[$n]){try{$db.Services[$n]=ServiceState $n}catch{Note 'Pulado' "$n ~u2022 $_"}}}
 foreach($net in $nets){foreach($family in 'IPv4','IPv6'){try{$db.DNS+=DnsState $net $family}catch{Note 'Pulado' "$family ~u2022 $_"}}}
 WriteOriginal $snapshot $db
 $db=ReadOriginal
 Persist
 }
 }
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
 $shared.Games=@(GetGameInventory)
 try{$shared.Starts=@(Startup)}catch{Note 'Pulado' "Inicializa~u00e7~u00e3o ~u2022 $_";$shared.Starts=@()}
 $actions.Clear()
 $job.Mode='Scan'
 $job.Items=@()
 try{$active=Plan}catch{}
 Build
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

Por que acontece: O Sensor de Armazenamento roda tarefas peri~u00f3dicas de disco e a Otimiza~u00e7~u00e3o de Entrega transforma seu PC em servidor Peer-to-Peer de updates.|Reverter restaura o sensor e remove a pol~u00edtica de entrega.'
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
 'Reverter Tudo'='Desfaz altera~u00e7~u00f5es registradas em todos os grupos. N~u00e3o recupera tempor~u00e1rios apagados ou ajustes manuais.'
 'Abrir Pasta de Backup'='Consulte hist~u00f3rico e arquivos originais. Edit~u00e1-los pode impedir a revers~u00e3o.'
 'Criar Ponto de Restaura~u00e7~u00e3o Manual'='Cria um ponto antes de mudan~u00e7as. Usa espa~u00e7o em C: e pode levar alguns minutos.'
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
function Popup($title,$msg,$ok='Continuar',$point=$false,$individual='',$cancel='Cancelar',$history=$null){
 $d=[Windows.Window]::new()
 $d.Title='OPTManager';$d.Background='#05070D';$d.Foreground=$white;$d.Width=500;$d.SizeToContent='Height';$d.ResizeMode='NoResize';$d.WindowStartupLocation='CenterScreen'
 if($Window.IsVisible){$d.Owner=$Window;$d.WindowStartupLocation='CenterOwner'}
 $d.Resources=$Window.Resources
 $wrap=[Windows.Controls.StackPanel]::new();$wrap.Margin=22;$d.Content=$wrap
 $null=Txt $wrap $title 22 $cyan
 if($simulation){$msg='SIMULA~u00c7~u00c3O - Nenhuma altera~u00e7~u00e3o real.'+[Environment]::NewLine+[Environment]::NewLine+$msg.Replace('C:\OPTManager-backup','mem~u00f3ria da sess~u00e3o')}
 $null=Txt $wrap $msg 15
 if($point -and $history -and $history.HasApp){
 $link=Txt $wrap "For~u00e7ar cria~u00e7~u00e3o de novo ponto de restaura~u00e7~u00e3o (~u00faltimo ponto: $($history.Name) ~u2014 $($history.Age))" 13 '#00BFFF'
 $link.Cursor=[Windows.Input.Cursors]::Hand
 $option=Check $wrap 'Criar um novo Ponto de Restaura~u00e7~u00e3o do Windows' $false
 $option.Visibility='Collapsed'
 $link.Tag=$option
 $link.Add_MouseLeftButtonUp({$this.Tag.Visibility='Visible'})
 }elseif($point){
 if($history -and $history.Failed){
 $null=Txt $wrap 'N~u00e3o foi poss~u00edvel consultar os pontos de restaura~u00e7~u00e3o do Windows.' 13 $gray
 }elseif($history -and $history.Name){
 $null=Txt $wrap "~u00daltimo ponto existente no Windows: $($history.Name) ($($history.Age))." 13 $gray
 }
 $option=Check $wrap 'Criar Ponto de Restaura~u00e7~u00e3o do Windows' $true
 }
 $row=Panel $wrap WrapPanel
 $d.Tag='Cancel'
 $confirmButton=Btn $row $ok {$d.Tag='OK';$d.Close()} $true
 if($ok -eq 'Aplicar'){$confirmButton.DataContext="Confirma os ajustes desta opera~u00e7~u00e3o. A caixa de restaura~u00e7~u00e3o cria um ponto antes da aplica~u00e7~u00e3o. $msg"}
 if($ok -eq 'Reverter'){$confirmButton.DataContext=$msg}
 if($individual){$null=Btn $row $individual {$d.Tag='Undo';$d.Close()}}
 if($cancel){$null=Btn $row $cancel {$d.Close()}}
 if($CheckOnly){
 $d.Tag=if($ui.TestAnswer){$ui.TestAnswer}else{'Cancel'}
 }else{$null=$d.ShowDialog()}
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
try{
 if(!(Test-Path -LiteralPath $dir)){
 $null=New-Item -Path $dir -ItemType Directory
 $acl=Get-Acl -LiteralPath $dir
 $acl.SetAccessRuleProtection($true,$false)
 foreach($identity in 'S-1-5-18','S-1-5-32-544'){
 $rule=[Security.AccessControl.FileSystemAccessRule]::new([Security.Principal.SecurityIdentifier]::new($identity),'FullControl','ContainerInherit,ObjectInherit','None','Allow')
 $acl.AddAccessRule($rule)
 }
 $reader=[Security.AccessControl.FileSystemAccessRule]::new([Security.Principal.WindowsIdentity]::GetCurrent().User,'ReadAndExecute','ContainerInherit,ObjectInherit','None','Allow')
 $acl.AddAccessRule($reader)
 Set-Acl -LiteralPath $dir -AclObject $acl
 }
 if((Get-Item -LiteralPath $dir).Attributes -band [IO.FileAttributes]::ReparsePoint){throw 'Pasta de backup redirecionada.'}
 $acl=Get-Acl -LiteralPath $dir
 if($acl.GetOwner([Security.Principal.SecurityIdentifier]).Value -notin 'S-1-5-18','S-1-5-32-544',[Security.Principal.WindowsIdentity]::GetCurrent().User.Value){throw 'Propriet~u00e1rio da pasta de backup desconhecido.'}
 foreach($rule in $acl.GetAccessRules($true,$true,[Security.Principal.SecurityIdentifier])){
 if($rule.AccessControlType -eq 'Allow' -and $rule.IdentityReference.Value -notin 'S-1-5-18','S-1-5-32-544' -and ($rule.FileSystemRights -band 0xD0156)){throw 'A pasta de backup permite grava~u00e7~u00e3o fora do grupo Administradores. Confira as permiss~u00f5es.'}
 }
 if(Get-ChildItem -LiteralPath $dir -Force|Where-Object {$_.Attributes -band [IO.FileAttributes]::ReparsePoint}){throw 'H~u00e1 um redirecionamento na pasta de backup.'}
 $lock=[IO.File]::Open("$dir\session.lock",'OpenOrCreate','ReadWrite','None')
}catch{Info 'N~u00e3o foi poss~u00edvel proteger o backup' "Feche outras inst~u00e2ncias do aplicativo. $($_.Exception.Message)";return}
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
function StartWork($request){
 $Window.Dispatcher.VerifyAccess()
 if($ui.Busy){return}
 if(!$simulation -and $request.Mode -ne 'Scan'){Info 'Modo de desenvolvimento' 'Opera~u00e7~u00e3o real bloqueada at~u00e9 a etapa 18.';return}
 if($request.Mode -eq 'Apply' -and !($request.Items -or $request.Game -or $request.Pbo -or $request.Startup)){return}
 if($CheckOnly){
 $ui.TestRuns++;$ui.TestState=[hashtable]::Synchronized(@{})
 & $worker $request $ui.TestState $null @($names.Keys) $true $model
 return
 }
 $ui.Busy=$true;foreach($i in 0..2){$pages[$i].IsEnabled=$false};$Result.Visibility='Collapsed'
 $Window.Dispatcher.VerifyAccess()
 $Progress.Value=0;$Progress.IsIndeterminate=$true;$Stage.Text='Preparando'
 # Only plain data crosses threads. The DispatcherTimer reads results after EndInvoke.
 $ui.State=[hashtable]::Synchronized(@{});$ui.State.Stage='Preparando'
 try{
 $ui.PS=[PowerShell]::Create()
 $request.SourceFile=$LocalFile
 $null=$ui.PS.AddScript($worker.ToString()).AddArgument($request).AddArgument($ui.State).AddArgument($dir).AddArgument(@($names.Keys)).AddArgument($simulation).AddArgument($model)
 $ui.Handle=$ui.PS.BeginInvoke();$timer.Start()}catch{$ui.Busy=$false;foreach($i in 0..2){$pages[$i].IsEnabled=$true};$Progress.IsIndeterminate=$false;$Stage.Text='Falha ao iniciar';if($ui.PS){$ui.PS.Dispose();$ui.PS=$null;$ui.Handle=$null};Info 'Falha ao iniciar' $_.Exception.Message}
}
function Undo($target=''){
 if((Popup 'Restaurar configura~u00e7~u00f5es' "Reverter altera~u00e7~u00f5es registradas pelo OPTManager? $target`nArquivos tempor~u00e1rios exclu~u00eddos n~u00e3o s~u00e3o recuperados. Para zerar o ajuste do PBO2 ap~u00f3s remover a tarefa, reinicie o computador." 'Reverter') -eq 'OK'){StartWork @{Mode='Undo';Target=$target}}
}
# Run the restore-point cmdlet in Windows PowerShell 5.1, including when launched from PS 7.
$restoreQuery={
 $ErrorActionPreference='Stop'
 $ProgressPreference='SilentlyContinue'
 $WarningPreference='SilentlyContinue'
 try{
 $points=@(Get-ComputerRestorePoint -ErrorAction Stop)
 $hasApp=$false
 $records=foreach($point in $points){
 $ours=$point.Description -like '*OPTManager*'
 if($ours){$hasApp=$true}
 $when=$null
 try{
 if($point.CreationTime -is [datetime]){$when=$point.CreationTime}
 elseif($point.CreationTime){$when=$point.ConvertToDateTime($point.CreationTime)}
 }catch{
 try{$when=[System.Management.ManagementDateTimeConverter]::ToDateTime($point.CreationTime)}catch{$when=$null}
 }
 [pscustomobject]@{Ours=$ours;Title=[string]$point.Description;Date=$when;Seq=[long]$point.SequenceNumber}
 }
 $name='';$age='data indispon~u00edvel'
 if($points.Count){
 $latest=$records|Sort-Object -Property Date,Seq -Descending|Select-Object -First 1
 if($records|Where-Object {$null -eq $_.Date}){
 $bySequence=$records|Sort-Object -Property Seq -Descending|Select-Object -First 1
 if($bySequence.Seq -gt $latest.Seq){$latest=$bySequence}
 }
 if($latest.Ours){$name='OPTManager'}else{
 $name=(($latest.Title -replace '\s+',' ') -split '\s+-\s+|:',2)[0].Trim()
 if(!$name){$name='Windows'}
 $chars=[Globalization.StringInfo]::new($name)
 if($chars.LengthInTextElements -gt 35){$name=$chars.SubstringByTextElements(0,32)+'...'}
 }
 if($latest.Date){
 try{
 $span=(Get-Date) - $latest.Date
 if($span.TotalMinutes -lt 1){$age='h~u00e1 menos de 1 minuto'}
 elseif($span.TotalHours -lt 1){$age=if($span.Minutes -eq 1){'h~u00e1 1 minuto'}else{"h~u00e1 $($span.Minutes) minutos"}}
 elseif($span.TotalDays -lt 1){$age=if($span.Hours -eq 1){'h~u00e1 1 hora'}else{"h~u00e1 $($span.Hours) horas"}}
 else{$age=if($span.Days -eq 1){'h~u00e1 1 dia'}else{"h~u00e1 $($span.Days) dias"}}
 }catch{$age='data indispon~u00edvel'}
 }
 }
 $result=@{HasApp=$hasApp;Name=$name;Age=$age;Failed=$false}
 }catch{$result=@{HasApp=$false;Failed=$true}}
 $json=ConvertTo-Json -InputObject $result -Compress
 [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($json))
}
function Start-OPTRestoreQuery($request){
 $Window.Dispatcher.VerifyAccess()
 if($ui.Busy){return}
 if($simulation){
 $history=@{Failed=$false;HasApp=[bool]$model.Point;Name=$(if($model.Point){'OPTManager'}else{'Windows (teste)'});Age='h~u00e1 menos de 1 minuto'}
 ApplyChanges $request $history
 return
 }
 if(!$releaseReal){return}
 $ui.Busy=$true
 $ui.PendingApply=$request
 $ui.QueryStage=$Stage.Text
 $ui.QueryEnabled=$Page.IsEnabled
 $Page.IsEnabled=$false
 $Stage.Text='Consultando pontos de restaura~u00e7~u00e3o'
 try{
 $proc=[Diagnostics.Process]::new()
 $ui.RestoreReader=$proc
 $proc.StartInfo.FileName="$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe"
 $payload=[Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($restoreQuery.ToString()))
 $proc.StartInfo.Arguments="-NoLogo -NoProfile -NonInteractive -EncodedCommand $payload"
 $proc.StartInfo.UseShellExecute=$false
 $proc.StartInfo.CreateNoWindow=$true
 $proc.StartInfo.RedirectStandardOutput=$true
 $proc.StartInfo.RedirectStandardError=$true
 if(!$proc.Start()){throw 'Consulta indispon~u00edvel'}
 $ui.RestoreOutput=$proc.StandardOutput.ReadToEndAsync()
 $ui.RestoreError=$proc.StandardError.ReadToEndAsync()
 $ui.RestoreClock=[Diagnostics.Stopwatch]::StartNew()
 $ui.RestoreTimer=[Windows.Threading.DispatcherTimer]::new()
 $ui.RestoreTimer.Interval=[TimeSpan]::FromMilliseconds(100)
 $ui.RestoreTimer.Add_Tick({
 $null=$Window.Dispatcher.Invoke([Action]{
 $history=@{Failed=$true;HasApp=$false}
 try{
 $reader=$ui.RestoreReader
 if($ui.RestoreClock.Elapsed.TotalSeconds -lt 8){
 if(!$reader.HasExited -or !$ui.RestoreOutput.IsCompleted){return}
 if($reader.ExitCode -eq 0){
 $bytes=[Convert]::FromBase64String($ui.RestoreOutput.Result.Trim())
 $parsed=ConvertFrom-Json -InputObject ([Text.Encoding]::UTF8.GetString($bytes))
 if($parsed.HasApp -is [bool] -and $parsed.Failed -is [bool]){$history=$parsed}
 }
 }
 }catch{$history=@{Failed=$true;HasApp=$false}}
 Complete-OPTRestoreQuery $history
 })
 })
 $ui.RestoreTimer.Start()
 }catch{Complete-OPTRestoreQuery @{Failed=$true;HasApp=$false}}
}
function Complete-OPTRestoreQuery($history){
 $Window.Dispatcher.VerifyAccess()
 if($ui.RestoreTimer){$ui.RestoreTimer.Stop();$ui.RestoreTimer=$null}
 if($ui.RestoreReader){
 try{if(!$ui.RestoreReader.HasExited){$ui.RestoreReader.Kill()}}catch{}
 $ui.RestoreReader.Dispose();$ui.RestoreReader=$null
 }
 $ui.RestoreOutput=$null;$ui.RestoreError=$null;$ui.RestoreClock=$null
 $Stage.Text=$ui.QueryStage
 $Page.IsEnabled=$ui.QueryEnabled
 $ui.Busy=$false
 $pending=$ui.PendingApply;$ui.PendingApply=$null
 ApplyChanges $pending $history
}
function ApplyChanges($request,$history=$null){
 $items=$request.Items
 if(!$simulation -and !$releaseReal){Info 'Modo de desenvolvimento' 'Aplica~u00e7~u00e3o real bloqueada at~u00e9 a etapa 18. Use -Simular.';return}
 if(!($items -or $request.Game -or $request.Pbo -or $request.Startup)){return}
 if(!$history -and $items -contains '8.1'){
 $choice=Popup 'Integridade da Mem~u00f3ria' 'Desativar HVCI reduz a prote~u00e7~u00e3o do kernel oferecida pela seguran~u00e7a baseada em virtualiza~u00e7~u00e3o (VBS). Drivers vulner~u00e1veis podem causar danos. O ajuste s~u00f3 entra em vigor ap~u00f3s reiniciar.' 'Desativar' $false 'Reverter HVCI'
 if($choice -eq 'Undo'){Undo '8.1';return}
 if($choice -ne 'OK'){return}
 }
 if($items -and !$history){Start-OPTRestoreQuery $request;return}
 $heading='Aplicar altera~u00e7~u00f5es?'
 if($history -and $history.HasApp){
 $heading='Confirmar Altera~u00e7~u00f5es'
 $count=@($items).Count
 $selection=if($count -eq 1){'a 1 otimiza~u00e7~u00e3o selecionada'}else{"as $count otimiza~u00e7~u00f5es selecionadas"}
 $msg="Voc~u00ea j~u00e1 tem um Ponto de Restaura~u00e7~u00e3o do OPTManager salvo, e seu backup original em C:\OPTManager-backup permanece protegido. Deseja aplicar ${selection}?"
 }elseif($history){
 $heading='Ponto de Restaura~u00e7~u00e3o'
 if($history.Failed){
 $msg='O OPTManager recomenda criar um Ponto de Restaura~u00e7~u00e3o do Windows antes de aplicar as altera~u00e7~u00f5es. Um backup local tamb~u00e9m ser~u00e1 salvo em C:\OPTManager-backup.'
 }else{
 $msg='O OPTManager recomenda criar um Ponto de Restaura~u00e7~u00e3o do Windows antes de aplicar as altera~u00e7~u00f5es, pois ainda n~u00e3o h~u00e1 um ponto criado pelo OPTManager. Um backup local tamb~u00e9m ser~u00e1 salvo em C:\OPTManager-backup.'
 }
 }else{
 $msg='O estado original ser~u00e1 salvo antes das altera~u00e7~u00f5es. A cria~u00e7~u00e3o de pontos sucessivos usa espa~u00e7o em C:. Se a cria~u00e7~u00e3o falhar, a aplica~u00e7~u00e3o ser~u00e1 interrompida.'
 }
 if($items -contains '3.1'){$msg+="`n`nTempor~u00e1rios com mais de 24 h ser~u00e3o exclu~u00eddos permanentemente. Servi~u00e7os e localiza~u00e7~u00e3o ser~u00e3o alterados."}
 if($items -contains '7.1' -or $items -contains '4.2'){$msg+="`n`nAtualiza~u00e7~u00f5es autom~u00e1ticas podem ser adiadas. Verifique manualmente o Windows e os aplicativos."}
 if($items -contains '5.2'){$msg+="`n`nA Ethernet pode precisar ser reconectada para ativar as propriedades do driver."}
 if($request.Pbo){
 $msg+="`n`nUse somente um execut~u00e1vel verificado e protegido. O undervolt pode causar travamentos e perda de dados. WinRing0 pode ser bloqueado pelo Defender ou FACEIT."
 if($request.PboAction -eq 'Schedule'){$msg+="`nO ajuste ser~u00e1 aplicado agora e a tarefa elevada ser~u00e1 criada ou substitu~u00edda para logon e retorno da suspens~u00e3o."}
 else{$msg+="`nO ajuste ser~u00e1 aplicado agora. Uma tarefa j~u00e1 existente poder~u00e1 reaplicar seu valor no pr~u00f3ximo logon ou retorno."}
 }
 if((Popup $heading $msg 'Aplicar' $true '' 'Cancelar' $history) -ne 'OK'){return}
 $request.Point=$ui.Point;$request.Mode='Apply';StartWork $request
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
 $description=if($simulation){'Sess~u00e3o de simula~u00e7~u00e3o. Hardware, ajustes e hist~u00f3rico s~u00e3o fict~u00edcios e mantidos apenas em mem~u00f3ria.'}elseif(!$releaseReal){'Revis~u00e3o de desenvolvimento: leitura do sistema sem altera~u00e7~u00f5es. Use -Simular para testar os bot~u00f5es.'}else{'Ferramenta gratuita e de c~u00f3digo aberto. Um ponto de restaura~u00e7~u00e3o e um backup local s~u00e3o criados antes das altera~u00e7~u00f5es. Voc~u00ea pode desmarcar o ponto de restaura~u00e7~u00e3o.'}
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
 $null=Btn $row 'Reverter Tudo' {Undo}
 $null=Btn $row 'Abrir Pasta de Backup' {if(Test-OPTExternal 'Pasta de backup'){Start-Process explorer.exe $dir}}
 $null=Btn $row 'Criar Ponto de Restaura~u00e7~u00e3o Manual' {StartWork @{Mode='Point';Point=$true}}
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
 $null=Btn $row $action {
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
 [Windows.Controls.DockPanel]::SetDock($b.Parent,'Right')}else{$null=Txt $line 'Sem backup local ~u2022 somente leitura' 12 $gray}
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
function Finish {
 $Window.Dispatcher.VerifyAccess()
 $s=$ui.State
 $Stage.Text=$s.Stage
 if(!$ui.Handle.IsCompleted){return}
 $timer.Stop()
 try{
 $null=$ui.PS.EndInvoke($ui.Handle)
 if($ui.PS.HadErrors -and $ui.PS.Streams.Error.Count){throw ($ui.PS.Streams.Error -join "`n")}
 }catch{Info 'Erro na opera~u00e7~u00e3o' $_.Exception.Message}
 finally{$ui.PS.Dispose();$ui.PS=$null;$ui.Handle=$null;$ui.Busy=$false;foreach($i in 0..2){$pages[$i].IsEnabled=$true};$Progress.IsIndeterminate=$false;$Progress.Value=100;$Stage.Text='Pronto'}
 if($s.HW){$ui.HW=$s.HW;Overview $s.HW;FilterManual}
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
 foreach($level in 'Falha','Pulado','OK'){
 $lines=@($s.Report|Where-Object Level -eq $level|ForEach-Object Text)
 if(!$lines.Count){continue}
 $color=if($level -eq 'Falha'){'#FB7185'}elseif($level -eq 'OK'){$green}else{$gray}
 $details=[Windows.Controls.TextBlock]::new();$details.TextWrapping='Wrap';$details.Text=$lines -join "`n";$details.Foreground=$color;$details.FontSize=12;$details.Visibility='Collapsed'
 $null=Btn $card "$level   ~u2022   $($lines.Count)     Ver detalhes" {$this.Tag.Visibility=if($this.Tag.Visibility -eq 'Visible'){'Collapsed'}else{'Visible'}} $false $details
 AddChild $card $details
 }
 $null=Btn $card 'Fechar diagn~u00f3stico' {$Result.Visibility='Collapsed'}
 $Scroll.ScrollToTop()
 }
 if($s.LogError){Info 'N~u00e3o foi poss~u00edvel gravar o log' $s.LogError}
 if($s.Download){Info 'Extra~u00e7~u00e3o do PBO2 Tuner' 'Depois de baixar, clique com o bot~u00e3o direito no arquivo .zip e selecione Extrair tudo...'}
 if($s.Restart -and (Test-OPTExternal 'Reiniciar') -and (Popup 'Reiniciar agora ou depois?' 'Salve seu trabalho antes de reiniciar.' 'Reiniciar agora' $false '' 'Depois') -eq 'OK'){Start-Process "$env:SystemRoot\System32\shutdown.exe" '/r /t 0'}
}
if($CheckOnly){
 StartWork @{Mode='Scan'}
 if($ui.TestState.Report.Level -contains 'Falha'){throw ($ui.TestState.Report.Text -join '; ')}
 Overview $ui.TestState.HW
 Assisted $ui.TestState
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
 ClickTest 'Marcar Recomendadas';ClickTest 'Aplicar Selecionadas'
 if($ui.TestState.Report.Level -contains 'Falha' -or @($ui.TestState.Plan.Id|Select-Object -Unique).Count -ne 21){throw 'Lote simulado incorreto.'}
 StartWork @{Mode='Undo';Target='8.5'}
 if($ui.TestState.Status['8.5'] -ne 'Padr~u00e3o'){throw 'Revers~u00e3o simulada incorreta.'}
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
$Window.Add_Closing({param($sender,$e) if($ui.Busy){$e.Cancel=$true;return};$liveTimer.Stop()})
$Window.Add_ContentRendered({if(!$ui.Opened){$ui.Opened=$true;StartWork @{Mode='Scan'}}})
Navigate 0
try{$null=$Window.ShowDialog()}finally{
 $liveTimer.Stop();$timer.Stop()
 try{
 if($ui.PS){try{$ui.PS.Stop()}finally{$ui.PS.Dispose()}}
 }finally{
 try{if($ui.Reader){try{$ui.Reader.Stop()}finally{$ui.Reader.Dispose()}}}finally{if($lock){$lock.Dispose()}}
 }
}
}
$source=[regex]::Replace($program.ToString(),'~u([0-9a-f]{4})',{param($m) [char][Convert]::ToInt32($m.Groups[1].Value,16)})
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
} $PSCommandPath $Verificar.IsPresent $Simular.IsPresent

# OPTManager | Windows PowerShell 5.1 e PowerShell 7 x64
# ASCII (subconjunto UTF-8 sem BOM). Entidades XML preservam os acentos em hosts ANSI.
param([switch]$Verificar)

$optEntry = {
    param([string]$LocalFile, [bool]$Check)
    $ErrorActionPreference = 'Stop'
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    if ([Environment]::OSVersion.Platform -ne 'Win32NT' -or ![Environment]::Is64BitProcess -or
        $PSVersionTable.PSVersion -lt [version]'5.1') {
        throw 'Use o Windows 10 ou 11 com PowerShell 5.1 ou 7 de 64 bits.'
    }
    Add-Type -AssemblyName PresentationFramework,PresentationCore,WindowsBase
    $BackupDir = 'C:\OPTManager-New-backup'
    $Window = $null
    function U([string]$Value) { [Net.WebUtility]::HtmlDecode($Value) }

    $xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
 xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml" Title="OPTManager"
 Width="960" Height="720" MinWidth="760" MinHeight="510" WindowStartupLocation="CenterScreen"
 FontFamily="Segoe UI" FontSize="13" Foreground="#F8FAFC" Background="#05070D">
 <Window.Resources>
  <LinearGradientBrush x:Key="Spectrum" StartPoint="0,0" EndPoint="1,0.3">
   <GradientStop Color="#00BFFF" Offset="0"/><GradientStop Color="#2463FF" Offset=".51"/>
   <GradientStop Color="#9333EA" Offset="1"/>
  </LinearGradientBrush>
  <DropShadowEffect x:Key="Glow" BlurRadius="13" ShadowDepth="0" Color="#00BFFF" Opacity=".38"/>
  <Style TargetType="Button">
   <Setter Property="Foreground" Value="#F8FAFC"/><Setter Property="Background" Value="#101A2A"/>
   <Setter Property="BorderBrush" Value="#253851"/><Setter Property="Padding" Value="12,9"/>
   <Setter Property="FontWeight" Value="SemiBold"/><Setter Property="Cursor" Value="Hand"/>
   <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button">
    <Border x:Name="Face" CornerRadius="7" Background="{TemplateBinding Background}"
      BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="1" Padding="{TemplateBinding Padding}">
     <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
    </Border>
    <ControlTemplate.Triggers>
     <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Face" Property="BorderBrush" Value="#00BFFF"/></Trigger>
     <Trigger Property="IsPressed" Value="True"><Setter TargetName="Face" Property="Opacity" Value=".7"/></Trigger>
     <Trigger Property="IsEnabled" Value="False"><Setter TargetName="Face" Property="Opacity" Value=".55"/></Trigger>
    </ControlTemplate.Triggers>
   </ControlTemplate></Setter.Value></Setter>
  </Style>
  <Style x:Key="Label" TargetType="TextBlock">
   <Setter Property="Foreground" Value="#94A3B8"/><Setter Property="FontSize" Value="12"/>
   <Setter Property="FontWeight" Value="SemiBold"/>
  </Style>
  <Style x:Key="Card" TargetType="Border">
   <Setter Property="Margin" Value="4"/><Setter Property="CornerRadius" Value="10"/>
   <Setter Property="Padding" Value="14,10"/><Setter Property="Background" Value="#0C111B"/>
   <Setter Property="BorderBrush" Value="#1B2B42"/><Setter Property="BorderThickness" Value="1"/>
  </Style>
  <Style TargetType="ProgressBar">
   <Setter Property="Height" Value="5"/><Setter Property="Maximum" Value="100"/>
   <Setter Property="Foreground" Value="{StaticResource Spectrum}"/>
   <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="ProgressBar">
    <Grid x:Name="PART_Track" Background="#1C283C">
     <Border x:Name="PART_Indicator" HorizontalAlignment="Left" CornerRadius="2"
       Background="{TemplateBinding Foreground}" Effect="{StaticResource Glow}"/>
    </Grid>
   </ControlTemplate></Setter.Value></Setter>
  </Style>
  <Style TargetType="TabItem">
   <Setter Property="Foreground" Value="#94A3B8"/><Setter Property="Cursor" Value="Hand"/>
   <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="TabItem">
    <Border x:Name="Nav" Margin="0,3" CornerRadius="6" Background="Transparent" BorderThickness="3,0,0,0" Padding="12,12">
     <DockPanel>
      <TextBlock FontFamily="Segoe MDL2 Assets" FontSize="17" VerticalAlignment="Center" Margin="0,0,12,0" Text="{Binding Tag, RelativeSource={RelativeSource TemplatedParent}}"/>
      <TextBlock Text="{Binding Header, RelativeSource={RelativeSource TemplatedParent}}" TextWrapping="Wrap" FontWeight="SemiBold"/>
     </DockPanel>
    </Border>
    <ControlTemplate.Triggers>
     <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Nav" Property="Background" Value="#111C2E"/></Trigger>
     <Trigger Property="IsSelected" Value="True">
      <Setter TargetName="Nav" Property="Background" Value="#142438"/>
      <Setter TargetName="Nav" Property="BorderBrush" Value="#00BFFF"/><Setter Property="Foreground" Value="#00BFFF"/>
     </Trigger>
    </ControlTemplate.Triggers>
   </ControlTemplate></Setter.Value></Setter>
  </Style>
 </Window.Resources>
 <DockPanel>
  <Rectangle DockPanel.Dock="Top" Height="3" Fill="{StaticResource Spectrum}"/>
  <Border DockPanel.Dock="Bottom" Background="#090E18" Padding="22,10,22,14">
   <StackPanel>
    <Expander Name="Report" Visibility="Collapsed" Foreground="#F8FAFC" FontWeight="SemiBold">
     <Expander.Header><TextBlock Text="Diagn&#243;stico Final" Foreground="#00BFFF"/></Expander.Header>
     <ScrollViewer MaxHeight="138" VerticalScrollBarVisibility="Auto"><StackPanel Name="Details" Margin="8"/></ScrollViewer>
    </Expander>
    <DockPanel Margin="0,3,0,8"><TextBlock Name="Pct" DockPanel.Dock="Right" Foreground="#00BFFF"/>
     <TextBlock Name="Status" Foreground="#94A3B8" TextTrimming="CharacterEllipsis"/></DockPanel>
    <ProgressBar Name="Progress"/>
   </StackPanel>
  </Border>
  <TabControl Name="Tabs" TabStripPlacement="Left" SelectedIndex="0" Foreground="#F8FAFC">
   <TabControl.Template><ControlTemplate TargetType="TabControl">
    <DockPanel>
     <Border DockPanel.Dock="Left" Background="#090D16" Width="222" BorderBrush="#182338" BorderThickness="0,0,1,0" Padding="12,0">
      <DockPanel>
       <StackPanel DockPanel.Dock="Top" Margin="10,28,0,24" Orientation="Horizontal">
        <Path Data="M 13,0 L 27,0 16,12 24,12 4,32 10,17 0,17 Z" Fill="{StaticResource Spectrum}" Effect="{StaticResource Glow}"/>
        <TextBlock Margin="9,0,0,0" FontSize="21" FontWeight="Bold" Foreground="#F8FAFC"><Run Foreground="#00BFFF">OPT</Run>Manager</TextBlock>
       </StackPanel>
       <ScrollViewer VerticalScrollBarVisibility="Auto"><StackPanel IsItemsHost="True"/></ScrollViewer>
      </DockPanel>
     </Border>
     <ContentPresenter x:Name="PART_SelectedContentHost" ContentSource="SelectedContent" Margin="20,16,20,10"/>
    </DockPanel>
   </ControlTemplate></TabControl.Template>
   <TabItem Name="TabInicio" Header="In&#237;cio" Tag="&#xE80F;">
    <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
     <StackPanel>
      <DockPanel Margin="4,0,4,10">
       <Button DockPanel.Dock="Right" Name="Refresh" Content="Atualizar" Padding="14,5" VerticalAlignment="Center"/>
       <TextBlock Text="In&#237;cio" FontSize="26" FontWeight="SemiBold" Foreground="#F8FAFC"/>
      </DockPanel>
      <Border Background="#101A2D" BorderBrush="#00BFFF" BorderThickness="2,0,0,0" Padding="13,9" Margin="4,0,4,10">
       <TextBlock TextWrapping="Wrap" Foreground="#C3D0E2" Text="Ferramenta gratuita e de c&#243;digo aberto. Um ponto de restaura&#231;&#227;o e um backup local s&#227;o criados antes das altera&#231;&#245;es."/>
      </Border>
      <UniformGrid Columns="2">
       <Border Style="{StaticResource Card}"><StackPanel>
        <TextBlock Style="{StaticResource Label}"><Run FontFamily="Segoe MDL2 Assets" Foreground="#00BFFF">&#xE7F4;</Run>  Computador</TextBlock>
        <TextBlock Name="Machine" Foreground="#F8FAFC" FontWeight="SemiBold" FontSize="14" TextWrapping="Wrap" Margin="0,5,0,0" Text="Aguardando leitura"/>
       </StackPanel></Border>
       <Border Style="{StaticResource Card}"><StackPanel>
        <TextBlock Style="{StaticResource Label}"><Run FontFamily="Segoe MDL2 Assets" Foreground="#00BFFF">&#xE782;</Run>  Windows</TextBlock>
        <TextBlock Name="OS" Foreground="#F8FAFC" FontWeight="SemiBold" FontSize="14" TextWrapping="Wrap" Margin="0,5,0,0" Text="Aguardando leitura"/>
       </StackPanel></Border>
       <Border Style="{StaticResource Card}"><StackPanel>
        <TextBlock Style="{StaticResource Label}"><Run FontFamily="Segoe MDL2 Assets" Foreground="#00BFFF">&#xE950;</Run>  Processador</TextBlock>
        <TextBlock Name="CPU" Foreground="#F8FAFC" FontWeight="SemiBold" FontSize="14" TextWrapping="Wrap" Margin="0,5,0,0" Text="Aguardando leitura"/>
       </StackPanel></Border>
       <Border Style="{StaticResource Card}"><StackPanel>
        <TextBlock Style="{StaticResource Label}"><Run FontFamily="Segoe MDL2 Assets" Foreground="#00BFFF">&#xE7F8;</Run>  Placa de v&#237;deo dedicada</TextBlock>
        <TextBlock Name="GPU" Foreground="#F8FAFC" FontWeight="SemiBold" FontSize="14" TextWrapping="Wrap" Margin="0,5,0,0" Text="Aguardando leitura"/>
       </StackPanel></Border>
       <Border Style="{StaticResource Card}"><StackPanel>
        <TextBlock Style="{StaticResource Label}"><Run FontFamily="Segoe MDL2 Assets" Foreground="#00BFFF">&#xE964;</Run>  Mem&#243;ria RAM</TextBlock>
        <TextBlock Name="RAM" Foreground="#F8FAFC" FontWeight="SemiBold" FontSize="14" TextWrapping="Wrap" Margin="0,5,0,0" Text="Aguardando leitura"/>
        <ProgressBar Name="RAMBar" Margin="0,10,0,3"/>
       </StackPanel></Border>
       <Border Style="{StaticResource Card}"><StackPanel>
        <TextBlock Style="{StaticResource Label}"><Run FontFamily="Segoe MDL2 Assets" Foreground="#00BFFF">&#xEDA2;</Run>  Disco C:</TextBlock>
        <TextBlock Name="Disk" Foreground="#F8FAFC" FontWeight="SemiBold" FontSize="14" TextWrapping="Wrap" Margin="0,5,0,0" Text="Aguardando leitura"/>
        <ProgressBar Name="DiskBar" Margin="0,10,0,3"/>
       </StackPanel></Border>
       <Border Style="{StaticResource Card}"><StackPanel>
        <TextBlock Style="{StaticResource Label}"><Run FontFamily="Segoe MDL2 Assets" Foreground="#00BFFF">&#xE968;</Run>  Rede ativa</TextBlock>
        <TextBlock Name="Network" Foreground="#F8FAFC" FontWeight="SemiBold" FontSize="14" TextWrapping="Wrap" Margin="0,5,0,0" Text="Aguardando leitura"/>
       </StackPanel></Border>
       <Border Style="{StaticResource Card}"><StackPanel>
        <TextBlock Style="{StaticResource Label}"><Run FontFamily="Segoe MDL2 Assets" Foreground="#00BFFF">&#xE977;</Run>  Armazenamento de C:</TextBlock>
        <TextBlock Name="Storage" Foreground="#F8FAFC" FontWeight="SemiBold" FontSize="14" TextWrapping="Wrap" Margin="0,5,0,0" Text="Aguardando leitura"/>
       </StackPanel></Border>
      </UniformGrid>
      <TextBlock Text="A&#231;&#245;es r&#225;pidas" Margin="4,12,0,5" FontSize="16" Foreground="#F8FAFC" FontWeight="SemiBold"/>
      <UniformGrid Columns="2">
       <Button Name="Apply" Margin="4" Background="{StaticResource Spectrum}" IsEnabled="False" Content="Aplicar Recomendadas"/>
       <Button Name="Undo" Margin="4" IsEnabled="False" Content="Reverter Tudo"/>
       <Button Name="Folder" Margin="4" Content="Abrir Pasta de Backup"/>
       <Button Name="Restore" Margin="4"><TextBlock Text="Criar Ponto de Restaura&#231;&#227;o Manual" TextWrapping="Wrap" TextAlignment="Center"/></Button>
      </UniformGrid>
     </StackPanel>
    </ScrollViewer>
   </TabItem>
   <TabItem Name="TabAuto" Header="Otimiza&#231;&#245;es Autom&#225;ticas" Tag="&#xE713;"><Grid Name="AutoHost"/></TabItem>
   <TabItem Name="TabSemi" Header="Otimiza&#231;&#245;es Semi-Autom&#225;ticas" Tag="&#xE9E9;"><Grid Name="SemiHost"/></TabItem>
   <TabItem Name="TabManuais" Header="Otimiza&#231;&#245;es Manuais" Tag="&#xE90F;"><Grid Name="ManualHost"/></TabItem>
  </TabControl>
 </DockPanel>
</Window>
'@
    $dialogXml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
 Width="466" SizeToContent="Height" WindowStartupLocation="CenterScreen" ResizeMode="NoResize"
 Background="#05070D" Foreground="#F8FAFC" FontFamily="Segoe UI" FontSize="14" ShowInTaskbar="True">
 <Border Name="Panel" Background="#0C111B" BorderThickness="0,3,0,0" Padding="23">
  <StackPanel>
   <DockPanel><TextBlock Name="Icon" FontFamily="Segoe MDL2 Assets" FontSize="22" Margin="0,4,12,0"/>
    <TextBlock Name="Heading" FontSize="19" FontWeight="SemiBold" TextWrapping="Wrap"/></DockPanel>
   <ScrollViewer MaxHeight="280" VerticalScrollBarVisibility="Auto" Margin="0,16">
    <TextBlock Name="Body" TextWrapping="Wrap" Foreground="#CBD5E1"/>
   </ScrollViewer>
   <TextBlock Name="RestoreNote" Foreground="#94A3B8" FontSize="12" TextWrapping="Wrap" Margin="0,0,0,12" Visibility="Collapsed"/>
   <TextBlock Name="RestoreLink" Foreground="#00BFFF" FontSize="13" TextWrapping="Wrap" Cursor="Hand" Focusable="True" Margin="0,0,0,12" Visibility="Collapsed"/>
   <CheckBox Name="Option" Foreground="#F8FAFC" Margin="0,0,0,18" Visibility="Collapsed"/>
   <WrapPanel Name="Actions" HorizontalAlignment="Right"/>
  </StackPanel>
 </Border>
</Window>
'@
    function Read-OPTWindow([xml]$Markup) {
        $reader = [Xml.XmlNodeReader]::new($Markup)
        try { [Windows.Markup.XamlReader]::Load($reader) } finally { $reader.Close() }
    }
    $Window = Read-OPTWindow $xaml
    $ui = @{}
    foreach ($node in ([xml]$xaml).SelectNodes('//*[@Name]')) {
        $controlName=$node.GetAttribute('Name')
        $ui[$controlName]=$Window.FindName($controlName)
        if (!$ui[$controlName]) { throw "Controle ausente: $controlName" }
    }
    # Ajuda contextual. O controle de ajuda e irmao do comando, sem propagar cliques a ele.
    $helpText=@{
        Refresh='Refaz a leitura completa de hardware, rede e ajustes. Use ap&#243;s trocar de conex&#227;o. A sele&#231;&#227;o de inicializa&#231;&#227;o ainda n&#227;o salva ser&#225; recarregada.'
        Apply='Aplica os 21 ajustes recomendados independentemente das caixas. Exclui MSI, HVCI e Windows Search. Pode limpar tempor&#225;rios, reconectar a rede e pedir rein&#237;cio.'
        Undo='Restaura os ajustes registrados, inclusive inicializa&#231;&#227;o e regras de jogos. N&#227;o recupera tempor&#225;rios nem desfaz BIOS ou PBO2. Pode interromper a rede.'
        Folder='Abre ou cria C:\OPTManager-New-backup para consultar arquivos e log. N&#227;o edite os originais.'
        Restore='Ativa a prote&#231;&#227;o do sistema em C: e cria um ponto manual. Use antes de mudan&#231;as. Ocupa espa&#231;o em disco.'
        All='Marca inclusive MSI, HVCI e Windows Search. Revise os riscos antes de aplicar. N&#227;o altera o Windows agora.'
        None='Limpa a sele&#231;&#227;o atual. N&#227;o reverte altera&#231;&#245;es j&#225; aplicadas.'
        Recommended='Seleciona os 21 ajustes recomendados. N&#227;o aplica nada e deixa MSI, HVCI e Windows Search desmarcados.'
        Selected='Aplica apenas as caixas marcadas ap&#243;s confirma&#231;&#227;o. Confira as explica&#231;&#245;es de cada item antes de aceitar.'
        Download='Baixa o ZIP em Downloads sem executar o programa. Use se precisar do Tuner. O WinRing0 pode ser bloqueado.'
        Browse='Escolhe o PBO2 tuner.exe extra&#237;do. Use uma pasta fixa e protegida. Selecionar n&#227;o executa o arquivo.'
        Once='Testa o offset agora. Pode causar instabilidade. Uma tarefa antiga continua v&#225;lida e pode reaplicar outro valor.'
        Install='Aplica agora e atualiza uma &#250;nica tarefa elevada ao entrar e voltar da suspens&#227;o. Use ap&#243;s testar estabilidade.'
        Uninstall='Remove somente o agendamento do OPTManager. O offset atual permanece at&#233; ser alterado ou reiniciar.'
        Reset='Executa o Tuner com zero em todos os n&#250;cleos e remove a tarefa do app. Requer o execut&#225;vel. N&#227;o altera a BIOS.'
        Pick='Escolhe o execut&#225;vel do jogo sem inici&#225;-lo. Selecione o jogo em vez do inicializador.'
        Game='Aplica as op&#231;&#245;es marcadas. Tela inteira usa o caminho, QoS usa o nome do arquivo e pode atingir jogos hom&#244;nimos.'
        Remove='Remove os ajustes exibidos nesta linha. QoS afeta execut&#225;veis de mesmo nome. O jogo continua instalado.'
        Save='Grava as mudan&#231;as de inicializa&#231;&#227;o. Desmarcados deixam de iniciar automaticamente na pr&#243;xima entrada.'
        Reload='Rel&#234; o estado do Windows. Descarta altera&#231;&#245;es nas caixas ainda n&#227;o aplicadas.'
        Filter='Alterna todos os guias e os recomendados para o hardware detectado. Fecha o guia aberto sem modificar o PC.'
        Steps='Mostra ou recolhe as instru&#231;&#245;es. Leia antes de alterar algo manualmente. N&#227;o executa comandos.'
        Impact='Mostra ou recolhe efeitos e limita&#231;&#245;es. Use para avaliar se vale a pena fazer a mudan&#231;a.'
        UndoGuide='Mostra instru&#231;&#245;es para desfazer a mudan&#231;a manualmente. N&#227;o modifica o sistema.'
        Myths='Mostra ou recolhe as sete pr&#225;ticas a evitar. Nenhum comando &#233; executado.'
        Display='Abre Tela para consultar escala, resolu&#231;&#227;o e HDR. A abertura n&#227;o altera valores.'
        Hz='Abre a exibi&#231;&#227;o avan&#231;ada para conferir monitor e frequ&#234;ncia. Voc&#234; escolhe se quer alterar os Hz.'
        Type='Abre o assistente ClearType para ajustar a leitura das fontes. A calibra&#231;&#227;o pode mudar o texto exibido.'
        Audio='Abre Som para escolher o formato de &#225;udio e revisar efeitos. Altera&#231;&#245;es manuais podem interromper a reprodu&#231;&#227;o.'
        UEFI='Ap&#243;s confirma&#231;&#227;o, reinicia imediatamente no firmware. Salve seus arquivos. N&#227;o modifica a BIOS por conta pr&#243;pria.'
    }
    function Add-OPTButtonHelp($button,[string]$message) {
        $parent=$button.Parent
        $position=$parent.Children.IndexOf($button)
        $pair=[Windows.Controls.DockPanel]::new()
        [Windows.Controls.DockPanel]::SetDock($pair,[Windows.Controls.DockPanel]::GetDock($button))
        $parent.Children.RemoveAt($position)
        $ask=[Windows.Controls.Button]::new()
        $ask.Style=$Window.FindResource([Windows.Controls.Button])
        $ask.Content='?'
        $ask.Padding='0'
        $ask.Width=20
        $ask.Height=20
        $ask.Margin='2,0,4,0'
        $ask.VerticalAlignment='Center'
        $ask.Foreground='#00BFFF'
        $ask.Background='#0C111B'
        $ask.Tag=U $message
        [Windows.Automation.AutomationProperties]::SetName($ask,('Ajuda - '+$ask.Tag))
        $ask.Add_Click({
            $tip=[Windows.Controls.Primitives.Popup]::new()
            $tip.PlacementTarget=$this
            $tip.Placement='Bottom'
            $tip.StaysOpen=$false
            $frame=[Windows.Controls.Border]::new()
            $frame.Background='#0C111B'
            $frame.BorderBrush='#00BFFF'
            $frame.BorderThickness='1'
            $frame.Padding='12'
            $frame.MaxWidth=320
            $note=[Windows.Controls.TextBlock]::new()
            $note.Foreground='#F8FAFC'
            $note.FontFamily='Segoe UI'
            $note.FontSize=13
            $note.TextWrapping='Wrap'
            $note.Text=$this.Tag
            $frame.Child=$note
            $tip.Child=$frame
            $tip.IsOpen=$true
        })
        [Windows.Controls.DockPanel]::SetDock($ask,'Right')
        [void]$pair.Children.Add($ask)
        [void]$pair.Children.Add($button)
        $parent.Children.Insert($position,$pair)
    }
    $descriptions=@{}
    $detailsData=@'
1.11|Sem baixar MSI_util_v3.exe, o OPTManager localiza a GPU dedicada no barramento PCI (filtrando iGPUs e Microsoft Basic Display Adapter) e, somente se o usu&#225;rio marcar manualmente, grava os dois valores:&#10;&#10;1. MSI: MSISupported = 1.&#10;&#10;2. Interrupt Priority = High: DevicePriority = 3. Requer reinicializa&#231;&#227;o do PC. Este item inteiro fica fora do bot&#227;o "Marcar Recomendadas".|Qual &#233; o impacto: Reduz a lat&#234;ncia de interrup&#231;&#227;o (DPC/ISR) entre placas de v&#237;deo modernas e CPUs modernas, eliminando gargalos de comunica&#231;&#227;o e contribuindo para menor input lag.&#10;&#10;Por que acontece: No modelo antigo (Line-Based IRQ), dispositivos compartilham linhas f&#237;sicas de interrup&#231;&#227;o e a CPU precisa consultar o dispositivo para saber o motivo do sinal. No modo MSI/MSI-X (identificado por n&#250;meros negativos de IRQ no Gerenciador de Dispositivos), a placa de v&#237;deo escreve a mensagem diretamente em um endere&#231;o espec&#237;fico da mem&#243;ria do processador alvo, sem filas compartilhadas.&#10;&#10;Aviso: Em alguns PCs, prioridade High pode gerar chiado em &#225;udio USB ou atraso de perif&#233;ricos sob carga m&#225;xima da GPU.|Reverta o item e reinicie para restaurar os valores da GPU.
2.1|1. Pressione Win + I &gt; Sistema &gt; Tela &gt; Elementos gr&#225;ficos &gt; Alterar configura&#231;&#245;es gr&#225;ficas padr&#227;o.&#10;&#10;2. Ative Agendamento de GPU acelerado por hardware (HAGS) e Otimiza&#231;&#245;es para jogos em janela.&#10;&#10;3. Reinicie o computador para aplicar.&#10;&#10;O ajuste de jogos em janela preserva as outras op&#231;&#245;es j&#225; existentes, como VRROptimizeEnable=1.|Qual &#233; o impacto: Reduz o input lag em jogos rodando em Tela Cheia sem Bordas (Borderless Windowed), alivia a sobrecarga da CPU no envio de quadros e habilita suporte completo a tecnologias modernas de Frame Generation.&#10;&#10;Por que acontece: O HAGS transfere o gerenciamento da fila de mem&#243;ria de v&#237;deo (VRAM) da CPU diretamente para o processador dedicado dentro das GPUs modernas. J&#225; as Otimiza&#231;&#245;es para jogos em janela ativam o modelo moderno Flip Model no DirectX 10/11, permitindo que o jogo contorne o compositor de janelas (DWM) do Windows mesmo sem estar em tela cheia exclusiva.|Reverta e reinicie para recuperar o agendamento anterior e as flags originais.
2.4|1. Pressione Win + I &gt; Jogos.&#10;&#10;2. Desative a abertura do Game Bar pelo controle e desative Gravar o que aconteceu (capturas cont&#237;nuas em 2&#186; plano).&#10;&#10;3. Mantenha o Modo de Jogo em Ativado.&#10;&#10;O per&#237;odo de captura de Gravar o que aconteceu &#233; de 30 segundos.|Qual &#233; o impacto: Elimina engasgos de disco/VRAM causados pela grava&#231;&#227;o oculta de clipes e impede que o Windows Update instale drivers ou reinicie o sistema durante partidas.&#10;&#10;Por que acontece: O recurso de capturas mant&#233;m o servi&#231;o BroadcastDVR codificando v&#237;deo continuamente em segundo plano. J&#225; o Modo de Jogo suspende tarefas de manuten&#231;&#227;o do Windows Update e estabiliza a taxa de quadros.&#10;&#10;Se voc&#234; quiser usar o atalho Win + Alt + G para salvar retroativamente os &#250;ltimos 30 segundos de uma jogada sem instalar nenhum programa externo.|Reverta e reabra o jogo para recuperar as prefer&#234;ncias.
2.5|1. Autom&#225;tico (1-Clique): O script garante Ajustar para obter uma melhor apar&#234;ncia (VisualFXSetting = 1), ativa Efeitos de transpar&#234;ncia (EnableTransparency = 1) e ativa o suavizador de fontes (FontSmoothing = 2).&#10;&#10;sysdm.cpl &gt; Avan&#231;ado &gt; Desempenho &gt; Melhor apar&#234;ncia + Efeitos de transpar&#234;ncia + FontSmoothing = 2.|Qual &#233; o impacto: Devolve toda a fluidez, sombras, efeito Mica/vidro e nitidez tipogr&#225;fica do Windows 11 com 0% de perda de FPS nos jogos.&#10;&#10;Por que acontece: Esses efeitos controlam apenas a interface do desktop (DWM). Quando voc&#234; entra em um jogo, o Windows suspende a composi&#231;&#227;o visual da &#225;rea de trabalho; al&#233;m disso, esses efeitos consomem menos de 150 MB de VRAM &#8212; algo irrelevante frente &#224; capacidade das GPUs modernas.|Reverta e entre novamente na sess&#227;o se necess&#225;rio.
2.6|1. Ocultar Widgets e bot&#227;o do Copilot da Barra de Tarefas.&#10;&#10;2. Desativar notifica&#231;&#245;es pop-up globais e as 3 caixas de dicas/sugest&#245;es do Windows.&#10;&#10;Os Widgets s&#227;o desativados via pol&#237;tica de m&#225;quina. O bot&#227;o fica cinza em Configura&#231;&#245;es at&#233; reverter.|Qual &#233; o impacto: Encerra processos ocultos do WebView2 que atualizam not&#237;cias e clima na internet em segundo plano e impede que pop-ups roubem o foco da janela do jogo.&#10;&#10;Por que acontece: O painel de Widgets mant&#233;m inst&#226;ncias permanentes do Microsoft Edge WebView2 na RAM fazendo requisi&#231;&#245;es HTTP peri&#243;dicas para feeds da MSN, gerando uso intermitente de CPU e rede.|Reverta para recuperar as prefer&#234;ncias anteriores.
2.7|1. Ativar o plano de energia nativo Equilibrado (SCHEME_BALANCED).&#10;&#10;2. Desmarcar Ligar inicializa&#231;&#227;o r&#225;pida (HiberbootEnabled = 0).&#10;&#10;A op&#231;&#227;o Ligar inicializa&#231;&#227;o r&#225;pida fica em powercfg.cpl.|Qual &#233; o impacto: Permite que CPUs modernas atinjam o boost m&#225;ximo nos jogos sem gerar calor ocioso desnecess&#225;rio na &#225;rea de trabalho, al&#233;m de impedir que o painel do driver de v&#237;deo resete perfis personalizados de Undervolt ao desligar e ligar o PC.&#10;&#10;Por que acontece: O plano Equilibrado permite que n&#250;cleos ociosos entrem em estados profundos de repouso (C-States), reduzindo temperatura e consumo parado e liberando margem t&#233;rmica/el&#233;trica para os n&#250;cleos ativos subirem ao clock m&#225;ximo em milissegundos. J&#225; desativar a Inicializa&#231;&#227;o R&#225;pida impede que o Windows carregue sess&#245;es hibernadas do kernel e drivers, evitando o bug cl&#225;ssico de reset de ajustes da GPU.|Reverta para recuperar o plano anterior e reinicie.
2.8|Desativar Enviar dados de diagn&#243;stico opcionais, Experi&#234;ncias personalizadas, ID de publicidade, sugest&#245;es em Privacidade &gt; Geral e definir Frequ&#234;ncia de coment&#225;rios para Nunca.&#10;&#10;AllowTelemetry fica em 0 ou em 1 no Windows Home.|Qual &#233; o impacto: Reduz o envio cont&#237;nuo de dados de uso em segundo plano e corta recomenda&#231;&#245;es autom&#225;ticas do sistema sem afetar o Windows Update, o Microsoft Defender, a Microsoft Store/Xbox, os drivers ou o Ambiente de Recupera&#231;&#227;o do Windows (WinRE).&#10;&#10;Por que acontece: Mant&#233;m a telemetria b&#225;sica obrigat&#243;ria intacta enquanto interrompe os coletores opcionais de hist&#243;rico, sugest&#245;es personalizadas e relat&#243;rios extras.|Reverta para recuperar as pol&#237;ticas e prefer&#234;ncias salvas.
2.9|No plano ativo (Equilibrado), ajustar (em notebooks, o script aplica automaticamente apenas em Na tomada / AC, preservando a bateria):&#10;&#10;&#8226; Disco r&#237;gido &gt; Desligar o disco r&#237;gido ap&#243;s: 0 (Nunca).&#10;&#10;&#8226; Configura&#231;&#245;es USB &gt; Configura&#231;&#227;o de suspens&#227;o seletiva USB: Desabilitado (0).&#10;&#10;&#8226; PCI Express &gt; Gerenciamento de energia do estado da conex&#227;o: Desligado (0).&#10;&#10;Os tr&#234;s valores s&#227;o aplicados no &#237;ndice AC. No notebook, os &#237;ndices DC da bateria mant&#234;m os padr&#245;es anteriores.|Qual &#233; o impacto: N&#227;o aumenta o FPS m&#225;ximo, mas elimina engasgos repentinos (stuttering), atrasos de 1 a 2 segundos ao carregar arquivos/mapas e micro-desconex&#245;es ou atrasos de resposta em perif&#233;ricos USB durante as partidas.&#10;&#10;Por que acontece: Impede que unidades secund&#225;rias adorme&#231;am, evita cortes breves de energia nas portas USB e mant&#233;m o link PCIe da GPU moderna e do SSD NVMe sempre em velocidade m&#225;xima sem transi&#231;&#245;es de economia de energia (ASPM).|Reverta para restaurar os &#237;ndices de alimenta&#231;&#227;o do plano.
3.1|O script executa diretamente os seguintes ajustes do preset Standard (mantendo intactos Apar&#234;ncia Visual, IPv6, Teredo e Plano Equilibrado):&#10;&#10;Desativar Hist&#243;rico de Atividades (Activity History): Impede o Windows de registrar e sincronizar o hist&#243;rico de aplicativos e arquivos abertos.&#10;&#10;Desativar Rastreamento de Localiza&#231;&#227;o: Desabilita o servi&#231;o de geolocaliza&#231;&#227;o (lfsvc).&#10;&#10;Desativar Consumer Features: Bloqueia a instala&#231;&#227;o silenciosa de aplicativos patrocinados/jogos da Microsoft Store em contas novas ou atualiza&#231;&#245;es.&#10;&#10;Desativar WPBT (Windows Platform Binary Table): Impede que o firmware da placa-m&#227;e injete execut&#225;veis/softwares propriet&#225;rios automaticamente durante o boot do Windows.&#10;&#10;Desativar Explorer Auto Discovery: Impede o Explorador de Arquivos de escanear o conte&#250;do de pastas para tentar adivinhar o tipo de m&#237;dia, tornando a abertura de diret&#243;rios instant&#226;nea.&#10;&#10;Alterar Servi&#231;os Secund&#225;rios para Manual: Muda dezenas de servi&#231;os n&#227;o essenciais do Windows de Autom&#225;tico para Manual (com verifica&#231;&#227;o pr&#233;via para pular servi&#231;os inexistentes no Windows Home, como CscService).&#10;&#10;Limpeza de Arquivos Tempor&#225;rios: Remove arquivos tempor&#225;rios ociosos em $env:TEMP e C:\Windows\Temp (sem tocar no Cache de Shaders DirectX).&#10;&#10;Ativar "Finalizar Tarefa" na Barra de Tarefas (Windows 11): Adiciona a op&#231;&#227;o nativa de encerrar processos travados diretamente ao clicar com o bot&#227;o direito no &#237;cone do app na barra de tarefas.&#10;&#10;DisableWindowsConsumerFeatures = 1 (efeito pleno no Pro/Enterprise; inofensivo no Home, complementado pelas dicas em 2.6).|Qual &#233; o impacto: Reduz significativamente o n&#250;mero de processos ativos em segundo plano (de ~180 para ~90&#8211;110), evita instala&#231;&#227;o autom&#225;tica de bloatware e agiliza a resposta do Explorador de Arquivos e da Barra de Tarefas.&#10;&#10;Por que acontece: Alterar servi&#231;os secund&#225;rios para Manual faz com que eles carreguem apenas sob demanda real de algum programa, liberando mem&#243;ria RAM e ciclos de CPU na inicializa&#231;&#227;o sem quebrar nenhuma fun&#231;&#227;o nativa do sistema.|Reverter restaura servi&#231;os e configura&#231;&#245;es. Arquivos tempor&#225;rios apagados n&#227;o s&#227;o recuperados.
4.1|Aplica a pol&#237;tica global For&#231;ar Negar (Force Deny) para execu&#231;&#227;o de aplicativos UWP em segundo plano diretamente via Registro (equivalente &#224; diretiva de grupo em Privacidade do Aplicativo).&#10;&#10;LetAppsRunInBackground = 2 (Force Deny) e GlobalUserDisabled = 1.|Qual &#233; o impacto: Impede que aplicativos UWP (Calculadora, Fotos, Loja, Clima, Xbox, Cortana) fiquem abertos em suspens&#227;o consumindo RAM e ciclos de CPU enquanto voc&#234; joga.&#10;&#10;Por que acontece: A diretiva GlobalUserDisabled = 1 instrui o gerenciador de ciclo de vida do Windows a encerrar esses processos assim que suas janelas s&#227;o fechadas.|Reverta se precisar de atualiza&#231;&#227;o em segundo plano.
4.2|Configura a pol&#237;tica do Windows Update para o modo 2 - Notificar para baixar e instalar (AUOptions = 2) e bloqueia reinicializa&#231;&#245;es autom&#225;ticas com usu&#225;rios conectados (NoAutoRebootWithLoggedOnUsers = 1).&#10;&#10;NoAutoUpdate = 0, AUOptions = 2 e NoAutoRebootWithLoggedOnUsers = 1.|Qual &#233; o impacto: Evita picos repentinos de ping (downloads de gigabytes em segundo plano no meio de uma partida) e impede reinicializa&#231;&#245;es for&#231;adas.&#10;&#10;Por que acontece: O Windows Update deixa de iniciar downloads silenciosos automaticamente e passa a apenas avisar que h&#225; atualiza&#231;&#245;es dispon&#237;veis, aguardando sua autoriza&#231;&#227;o manual.|Reverta para restaurar a pol&#237;tica de atualiza&#231;&#227;o anterior.
5.1|O script detecta todos os adaptadores Ethernet e Wi-Fi ativos e aplica os servidores DNS da Cloudflare:&#10;&#10;&#8226; IPv4: Preferencial 1.1.1.1 &#124; Alternativo 1.0.0.1.&#10;&#10;&#8226; IPv6: Preferencial 2606:4700:4700::1111 &#124; Alternativo 2606:4700:4700::1001.|Qual &#233; o impacto: Acelera a abertura de sites, lojas de jogos, login e busca de partidas (matchmaking), al&#233;m de evitar falhas de resolu&#231;&#227;o de nomes comuns nos servidores das operadoras.&#10;&#10;Por que acontece: A rede Anycast da Cloudflare possui servidores locais com tempo de resposta de ~1&#8211;4 ms, muito superior aos servidores DNS sobrecarregados de provedores residenciais. (Se sua operadora n&#227;o usar IPv6, o Windows ignora o DNS IPv6 sem conflito).|Reverta com as interfaces dispon&#237;veis para recuperar DNS autom&#225;tico ou servidores originais.
5.2|O script aplica as propriedades avan&#231;adas usando o RegistryKeyword universal do driver (funcionando em Realtek, Intel e Killer independentemente do idioma do Windows) e desliga o gerenciamento de energia do adaptador:&#10;&#10;&#8226; Desabilitar (0): Energy-Efficient Ethernet (*EEE), Green Ethernet (GreenEthernet), Power Saving Mode (PowerSavingMode), Gigabit Lite (GigaLite), Interrupt Moderation (*InterruptModeration), Flow Control (*FlowControl), Wake on Magic Packet (*WakeOnMagicPacket), Wake on Pattern Match (*WakeOnPattern) e Shutdown Wake-On-Lan (S5WakeOnLan).&#10;&#10;&#8226; WOL &amp; Shutdown Link Speed (WolShutdownLinkSpeed): 2 = Not Speed Down (varia por driver).&#10;&#10;&#8226; Buffers: Receive Buffers (*ReceiveBuffers = 512) e Transmit Buffers (*TransmitBuffers = 512).&#10;&#10;&#8226; Habilitar (1 / 3): Receive Side Scaling (*RSS = 1), Checksum Offloads IPv4/TCP/UDP (*IPChecksumOffloadIPv4, *TCPChecksumOffloadIPv4, *UDPChecksumOffloadIPv4 = 3) e Large Send Offload v2 (*LsoV2IPv4 = 1, *LsoV2IPv6 = 1).&#10;&#10;&#8226; Gerenciamento de Energia: Desabilitar AllowComputerToTurnOffDevice.|Qual &#233; o impacto: Elimina micro-travamentos de rede (jitter), impede perda de pacotes (packet loss) em lutas intensas e garante entrega imediata dos comandos de tiro/constru&#231;&#227;o.&#10;&#10;Por que acontece: Desativar EEE/Green Ethernet impede o chip f&#237;sico (PHY) de entrar em baixo consumo entre pacotes. Desativar Interrupt Moderation for&#231;a o envio imediato de cada pacote &#224; CPU sem acumular fila (reduzindo 1&#8211;2 ms de lat&#234;ncia local). Desativar Flow Control evita pausas na transmiss&#227;o, enquanto Buffers em 512 absorvem rajadas de dados e o RSS/Offloads distribuem o c&#225;lculo entre os m&#250;ltiplos n&#250;cleos das CPUs modernas.|Reverta para restaurar propriedades salvas. A placa pode reconectar.
6.1|Definir NetworkThrottlingIndex como 0xffffffff (DWORD) no perfil multim&#237;dia do Windows.&#10;&#10;Por padr&#227;o, o Windows limita o processamento de rede n&#227;o multim&#237;dia a 10 pacotes por milissegundo (valor 10 / 0x0a) sempre que detecta reprodu&#231;&#227;o de &#225;udio/v&#237;deo ativa.|Qual &#233; o impacto: Impede saltos repentinos de ping (jitter) quando voc&#234; joga enquanto est&#225; em chamada de voz, ouvindo m&#250;sica ou com abas do navegador abertas.&#10;&#10;Por que acontece: Por padr&#227;o, o Windows limita o processamento de rede n&#227;o multim&#237;dia a 10 pacotes por milissegundo (valor 10 / 0x0a) sempre que detecta reprodu&#231;&#227;o de &#225;udio/v&#237;deo ativa. O valor 0xffffffff desativa essa limita&#231;&#227;o.&#10;&#10;Em CPUs modernas multi-core n&#227;o h&#225; nenhum problema; apenas se voc&#234; notar chiados ou falhas no &#225;udio de chamadas durante downloads pesados simult&#226;neos, o padr&#227;o 10 volta a proteger a prioridade do &#225;udio.|Reverta para recuperar o limite anterior.
6.2|Definir SystemResponsiveness como 10 (DWORD) no perfil multim&#237;dia do Windows.&#10;&#10;O servi&#231;o MMCSS reserva por padr&#227;o 20% do tempo de processamento (valor 20 decimal) para tarefas de baixa prioridade em segundo plano.|Qual &#233; o impacto: Aumenta de 80% para 90% a fatia de recursos de CPU garantida pelo agendador multim&#237;dia aos jogos em primeiro plano.&#10;&#10;Por que acontece: O servi&#231;o MMCSS reserva por padr&#227;o 20% do tempo de processamento (valor 20 decimal) para tarefas de baixa prioridade em segundo plano. O valor 10 &#233; o menor limite oficial aceito pelo kernel do Windows.&#10;&#10;N&#227;o causa problemas em jogos; voc&#234; s&#243; reverteria se precisasse renderizar v&#237;deos ou compilar arquivos pesados em segundo plano enquanto navega.|Reverta se tarefas em segundo plano perderem fluidez.
7.1|O script busca e desabilita tarefas agendadas de atualiza&#231;&#227;o e telemetria na raiz \, preservando explicitamente os servi&#231;os essenciais: &#10;&#10;Desabilitar: OneDrive*, AMDInstallUEP, AMD Install Manager*, ModifyLinkUpdate, PlatformExperiencesHelper*, StartDVR, WindhawkU* e MicrosoftEdgeUpdate*. &#10;&#10;Preservar ativadas (Lista de Exclus&#227;o): PBO2 Tuner Undervolt, AMDRyzen*, StartCN*, WindhawkR* e NahimicSvc*.|Qual &#233; o impacto: Elimina micro-travamentos repentinos (stuttering) que acontecem a cada hora exata durante as partidas.&#10;&#10;Por que acontece: Atualizadores silenciosos do Edge, OneDrive e m&#243;dulos de telemetria possuem gatilhos agendados de hora em hora que abrem processos execut&#225;veis, leem o disco e acessam a rede no meio do jogo.&#10;&#10;Com MicrosoftEdgeUpdate* desabilitado, o Edge e o WebView2 Runtime deixam de atualizar sozinhos &#8212; abra o Edge manualmente uma vez por m&#234;s em Configura&#231;&#245;es &gt; Sobre o Microsoft Edge para atualizar.|Reverta para recuperar o estado salvo das tarefas alteradas.
7.2|Desabilitar as tarefas nativas:&#10;&#10;&#8226; Em \Microsoft\Windows\Application Experience\: Microsoft Compatibility Appraiser, PcaPatchDbTask e StartupAppTask.&#10;&#10;&#8226; Em \Microsoft\Windows\Customer Experience Improvement Program\: Consolidator e UsbCeip.|Qual &#233; o impacto: Elimina varreduras silenciosas de disco e picos inesperados de uso de CPU causados pelo processo CompatTelRunner.exe durante o uso do computador, sem comprometer a seguran&#231;a de futuras atualiza&#231;&#245;es do Windows.&#10;&#10;Por que acontece: O instalador do Windows Update realiza obrigatoriamente a verifica&#231;&#227;o de compatibilidade no momento em que voc&#234; baixa uma grande atualiza&#231;&#227;o anual, dispensando as varreduras cont&#237;nuas durante o ano.&#10;&#10;Sem essa checagem pr&#233;via, uma futura atualiza&#231;&#227;o grande anual pode exigir clicar manualmente em Verificar se h&#225; atualiza&#231;&#245;es.|Reverta para recuperar o estado original das tarefas alteradas.
8.1|Desativar a Integridade da Mem&#243;ria (HVCI) definindo Enabled = 0 em HypervisorEnforcedCodeIntegrity e reiniciar o PC.&#10;&#10;Fora de Recomendadas. A confirma&#231;&#227;o informa a perda da prote&#231;&#227;o VBS e a necessidade de reiniciar.|A desativa&#231;&#227;o reduz a prote&#231;&#227;o baseada em virtualiza&#231;&#227;o (VBS).&#10;&#10;Qual &#233; o impacto: Recupera de 5% a 10% de desempenho puro de processador (FPS) em CPUs modernas em jogos competitivos, mantendo o antiv&#237;rus Microsoft Defender ativo.&#10;&#10;Por que acontece: A Integridade da Mem&#243;ria utiliza Seguran&#231;a Baseada em Virtualiza&#231;&#227;o (VBS/Hyper-V) para rodar o n&#250;cleo do Windows dentro de uma m&#225;quina virtual isolada, penalizando a lat&#234;ncia de acesso ao cache dos processadores.|Reverta e reinicie para restaurar a configura&#231;&#227;o salva.
8.2|1. Autom&#225;tico (1-Clique): Desativar o Sensor de Armazenamento e a Otimiza&#231;&#227;o de Entrega (P2P) (DODownloadMode = 0), mantendo intacto o Cache de Sombreador DirectX.&#10;&#10;O Windows Search tem uma caixa separada, desmarcada por padr&#227;o e fora de Recomendadas.|Qual &#233; o impacto: Poupa ciclos de escrita no SSD NVMe, evita exclus&#245;es em hor&#225;rios imprevis&#237;veis e impede o upload oculto de atualiza&#231;&#245;es do Windows pela sua internet.&#10;&#10;Por que acontece: O Sensor de Armazenamento roda tarefas peri&#243;dicas de disco e a Otimiza&#231;&#227;o de Entrega transforma seu PC em servidor Peer-to-Peer de updates.|Reverta para restaurar o Sensor e remover a pol&#237;tica DODownloadMode aplicada.
8.2W|Op&#231;&#227;o desmarcada por padr&#227;o no app. Caixa opcional para desativar o servi&#231;o Windows Search (WSearch) &#8212; aplicada apenas se o usu&#225;rio marcar explicitamente (em SSDs NVMe modernos o impacto em jogos &#233; desprez&#237;vel, enquanto desligar o servi&#231;o deixa a busca dentro de arquivos e Outlook mais lenta).|Qual &#233; o impacto: Em SSDs NVMe modernos, o impacto em jogos &#233; desprez&#237;vel. Desligar o servi&#231;o deixa a busca dentro de arquivos e no Outlook mais lenta.&#10;&#10;O Windows Search &#233; opcional e fica fora de Marcar Recomendadas.|Reverta para recuperar a inicializa&#231;&#227;o e o funcionamento anterior do servi&#231;o.
8.4|1. Autom&#225;tico (1-Clique):&#10;&#10;&#8226; Mouse Windows: Velocidade exata em 6/11 (MouseSensitivity = "10") e acelera&#231;&#227;o desativada (MouseSpeed = "0", MouseThreshold1 = "0", MouseThreshold2 = "0").&#10;&#10;&#8226; Teclado: Intervalo de repeti&#231;&#227;o curto (KeyboardDelay = "0"), Taxa de repeti&#231;&#227;o r&#225;pida (KeyboardSpeed = "31") e desativa&#231;&#227;o de Teclas de Ader&#234;ncia, Altern&#226;ncia e Filtro (incluindo atalho de 5x Shift).&#10;&#10;&#8226; Portas USB: Desativa a economia de energia nos dispositivos USB Root Hub / controladores.|Qual &#233; o impacto: Garante mira 1:1 consistente para mem&#243;ria muscular, elimina atraso de resposta de teclas, evita minimiza&#231;&#245;es acidentais ao apertar Shift 5 vezes e impede micro-travadas no sensor do mouse sem fio ou chiados no headset USB.&#10;&#10;O intervalo de repeti&#231;&#227;o curto, a taxa de repeti&#231;&#227;o r&#225;pida e a desativa&#231;&#227;o do atalho de cinco toques em Shift complementam o ajuste de velocidade do mouse em 6/11 sem acelera&#231;&#227;o.|Reverta para restaurar os ajustes e reconecte perif&#233;ricos se necess&#225;rio.
8.5|1. Autom&#225;tico (1-Clique &#8212; Chrome e Edge): Desativa o modo residente em segundo plano do Google Chrome e Microsoft Edge quando todas as janelas s&#227;o fechadas (BackgroundModeEnabled = 0).&#10;&#10;O ajuste &#233; aplicado pelas pol&#237;ticas de m&#225;quina do Chrome e do Edge.|Qual &#233; o impacto: Economiza mem&#243;ria RAM e evita processos ociosos dos navegadores depois de fechar todas as janelas enquanto voc&#234; joga. A sele&#231;&#227;o dos programas que iniciam com o Windows fica separada na aba semi-autom&#225;tica.|Reverta e reabra o navegador.
8.6|Parar e desabilitar o servi&#231;o DiagTrack (Experi&#234;ncias de Usu&#225;rio Conectado e Telemetria).&#10;&#10;O DiagTrack &#233; o servi&#231;o nativo de coleta e envio de telemetria em segundo plano.|Qual &#233; o impacto: Encerra o motor nativo de coleta/envio de pacotes de telemetria em segundo plano, evitando picos peri&#243;dicos de CPU e disco sem bloquear Windows Update, Microsoft Defender ou Microsoft Store.&#10;&#10;O relat&#243;rio indica o Windows Insider como motivo para manter o servi&#231;o ativo.|Reverta para restaurar o modo de inicializa&#231;&#227;o e o estado anterior.
8.7|O script verifica via fsutil se o comando TRIM est&#225; ativo (DisableDeleteNotify = 0) e garante que a tarefa \Microsoft\Windows\Defrag\ScheduledDefrag esteja habilitada para executar o TRIM semanalmente em ociosidade nos SSDs (sem desfragmenta&#231;&#227;o f&#237;sica).|Qual &#233; o impacto: Mant&#233;m a velocidade m&#225;xima de leitura/grava&#231;&#227;o do SSD ao longo dos anos (evitando lentid&#227;o ao instalar jogos, baixar atualiza&#231;&#245;es ou carregar mapas) e prolonga a vida &#250;til das c&#233;lulas NAND sem consumir recursos durante os jogos.&#10;&#10;Desligar o TRIM agendado n&#227;o libera FPS nem CPU durante jogos e provoca queda progressiva de velocidade de escrita e desgaste prematuro do SSD conforme o disco enche.|Reverta para recuperar o estado de TRIM e da tarefa.
PBO|A. Modo Semi-Autom&#225;tico no OPTManager &#8212; AMD Ryzen AM4 (S&#233;ries 5000 / 5800X3D):&#10;&#10;1. Clique no bot&#227;o Baixar PBO2 Tuner (.zip) na aba Otimiza&#231;&#245;es Semi-Autom&#225;ticas. Antes de iniciar o download, o app exibe um pop-up personalizado no tema do OPTManager alertando que o driver WinRing0 pode gerar um alerta no Microsoft Defender (VulnerableDriver:WinNT/Winring0) e ser bloqueado/sinalizado por anti-cheats de kernel (como FACEIT Anti-Cheat).&#10;&#10;2. O script baixa o arquivo direto do reposit&#243;rio oficial (https://github.com/GuizinWall/OPTManager/releases/download/assets/PBO2-Tuner.zip) para a pasta Downloads, abre o Explorador de Arquivos com o.zip selecionado e exibe a mensagem no estilo do app: "Depois de baixar, clique com o bot&#227;o direito no arquivo.zip e selecione Extrair tudo... " (compat&#237;vel nativamente com Windows 10 e 11 sem 7-Zip/WinRAR).&#10;&#10;3. Ap&#243;s extrair para uma pasta fixa (ex.: C:\PBO2 Tuner), o usu&#225;rio informa o valor negativo desejado (ex.: -20 ou -25) e clica em Aplicar e Criar Tarefa. O OPTManager detecta o n&#250;mero exato de n&#250;cleos f&#237;sicos (NumberOfCores), aplica o offset e cria a tarefa agendada PBO2 Tuner Undervolt com privil&#233;gios elevados, disparador Ao fazer logon e disparador XML para retorno da suspens&#227;o (Power-Troubleshooter EventID=1).|Qual &#233; o impacto: Reduz a temperatura do processador entre 10&#176;C e 15&#176;C sob carga, diminui o consumo el&#233;trico e trava o clock boost m&#225;ximo constante em todos os n&#250;cleos durante jogos pesados, sem alterar 0% da qualidade gr&#225;fica.&#10;&#10;Por que acontece: De f&#225;brica, as fabricantes enviam voltagem excessiva para garantir estabilidade em qualquer lote de sil&#237;cio. Reduzir a curva tens&#227;o/frequ&#234;ncia diminui a dissipa&#231;&#227;o t&#233;rmica, impedindo que o algoritmo de boost atinja o limite de temperatura que reduziria os GHz.&#10;&#10;Cada unidade negativa no Curve Optimizer reduz cerca de 3 a 5 mV da curva tens&#227;o/frequ&#234;ncia, aumentando a margem t&#233;rmica para os GHz m&#225;ximos.&#10;&#10;Embora o undervolt n&#227;o cause danos f&#237;sicos ao processador, se a sua amostra de sil&#237;cio n&#227;o suportar o valor escolhido (gerando telas azuis ou reinicializa&#231;&#245;es bruscas), essas reinicializa&#231;&#245;es inesperadas podem corromper arquivos do Windows. Caso ocorra qualquer reinicializa&#231;&#227;o, suavize o valor imediatamente.|Reverter envia zero e remove a tarefa do OPTManager. Remover Tarefa mant&#233;m o valor atual.
Layer|1. Na aba de jogos competitivos do aplicativo, clique no bot&#227;o "Selecionar .exe do jogo" (abre o seletor nativo OpenFileDialog do Windows, sem precisar digitar ou colar caminhos).&#10;&#10;2. Ao aplicar a op&#231;&#227;o de tela inteira, o script grava a chave de compatibilidade ~ DISABLEDXMAXIMIZEDWINDOWEDMODE (equivalente a marcar Propriedades &gt; Compatibilidade &gt; Desabilitar otimiza&#231;&#245;es de tela inteira) e opcionalmente aplica a pol&#237;tica de QoS DSCP 46 (Item 4.3) para o mesmo.exe.&#10;&#10;3. O jogo aparece listado na tela do app com um bot&#227;o individual "Remover".|Qual &#233; o impacto: Reduz o input lag (atraso entre o movimento do mouse/teclado e o quadro exibido na tela) e melhora a estabilidade do frametime em jogos competitivos baseados em APIs legadas.&#10;&#10;Por que acontece: As "Otimiza&#231;&#245;es de Tela Inteira" do Windows convertem o modo Tela Cheia Exclusiva em um modo h&#237;brido gerenciado pelo compositor DWM para acelerar o Alt+Tab e mostrar barras de volume. Desmarcar essa caixa for&#231;a o jogo a assumir controle direto exclusivo da sa&#237;da do monitor.|Use Remover na linha do jogo. Veja tamb&#233;m se h&#225; QoS associada.
Qos|Integrado ao mesmo seletor de execut&#225;veis do Item 2.3: ao escolher o.exe do jogo competitivo e marcar a op&#231;&#227;o Prioridade de Rede DSCP 46, o script cria uma pol&#237;tica QoS via PowerShell marcando pacotes TCP e UDP daquele execut&#225;vel com DSCP = 46 (Expedited Forwarding).&#10;&#10;A pol&#237;tica OPTManager_QoS &#233; definida pelo nome do execut&#225;vel e vale para todos os perfis de rede.|Qual &#233; o impacto: Prioriza os pacotes do jogo dentro da sua rede local (entre seu PC e o roteador) caso o seu roteador suporte WMM/DSCP.&#10;&#10;Por que acontece: O Windows carimba o cabe&#231;alho IP dos pacotes do execut&#225;vel com a tag DSCP 46 (prioridade m&#225;xima de tempo real), fazendo com que switches e roteadores compat&#237;veis encaminhem esses pacotes antes de downloads ou v&#237;deos na mesma rede.|Use Remover na linha correspondente. A pol&#237;tica vale para todos os execut&#225;veis de mesmo nome.
Startup|(Leitura Autom&#225;tica do Boot): O PowerShell l&#234; automaticamente as entradas ativas de inicializa&#231;&#227;o do Windows (Run e StartupApproved) e exibe na tela uma lista pronta com caixinhas de sele&#231;&#227;o (ex.: OneDrive, Epic Games, Riot, Spotify, Discord) para o usu&#225;rio desmarcar quais deseja desativar no boot.&#10;&#10;A leitura inclui Run no usu&#225;rio e na m&#225;quina, WOW6432Node e as pastas shell:startup e common startup. Os estados ficam em StartupApproved, nas entradas Run para o Registro e StartupFolder para atalhos.|Qual &#233; o impacto: O objetivo &#233; acelerar o boot e economizar mem&#243;ria RAM sem desligar os programas que voc&#234; realmente utiliza ao ligar o PC.&#10;&#10;A lista permite escolher individualmente quais programas, como OneDrive, Epic Games, Riot, Spotify e Discord, permanecem ativos na inicializa&#231;&#227;o.|Restaure a sele&#231;&#227;o anterior e clique em Aplicar. Isso n&#227;o encerra programas j&#225; abertos.
'@
    foreach ($line in ($detailsData -split '\r?\n')) {
        if (!$line.Trim()) { continue }
        $id,$what,$impact,$undo=$line.Split('|')
        $descriptions[$id]=@($what,$impact,$undo)
    }
    function New-OPTExplanation($id) {
        $exp=[Windows.Controls.Expander]::new()
        $exp.Header='Entenda o ajuste'
        $exp.Foreground='#94A3B8'
        $exp.Margin='0,3,0,0'
        $content=[Windows.Controls.StackPanel]::new()
        $titles='O que faz','Impacto Real','Como reverter?'
        for ($i=0;$i -lt 3;$i++) {
            $heading=[Windows.Controls.TextBlock]::new()
            $heading.Text=$titles[$i]
            $heading.Foreground='#00BFFF'
            $heading.Margin='4,6,4,2'
            $text=[Windows.Controls.TextBlock]::new()
            $text.Text=U $descriptions[$id][$i]
            $text.Foreground='#F8FAFC'
            $text.TextWrapping='Wrap'
            $text.Margin='4,0,4,4'
            [void]$content.Children.Add($heading)
            [void]$content.Children.Add($text)
        }
        $exp.Content=$content
        $exp
    }

    function Show-OPTDialog {
        param([string]$Title, [string]$Message, [string[]]$Buttons = @('OK'),
              [string]$Icon = [char]0xE946, [string]$Accent = '#00BFFF',
              [string]$Checkbox, [switch]$Checked, [string]$RestoreNote, [string]$RestoreLink)
        $popup = Read-OPTWindow $dialogXml
        if ($Window.IsVisible) {
            $popup.Owner = $Window
            $popup.WindowStartupLocation = 'CenterOwner'
            $popup.ShowInTaskbar = $false
        }
        $popup.Title = $Title
        $popup.FindName('Heading').Text = $Title
        $popup.FindName('Body').Text = $Message
        $popup.FindName('Icon').Text = $Icon
        $popup.FindName('Icon').Foreground = $Accent
        $popup.FindName('Panel').BorderBrush = $Accent
        $box = $popup.FindName('Option')
        if ($Checkbox) {
            $box.Content = $Checkbox
            $box.Visibility = 'Visible'
            $box.IsChecked = $Checked.IsPresent
        }
        if ($RestoreNote) {
            $noteControl=$popup.FindName('RestoreNote')
            $noteControl.Text=$RestoreNote
            $noteControl.Visibility='Visible'
        }
        if ($RestoreLink -and $Checkbox) {
            $box.Visibility='Collapsed'
            $linkControl=$popup.FindName('RestoreLink')
            $linkControl.Text=$RestoreLink
            $linkControl.Visibility='Visible'
            $linkControl.Add_MouseLeftButtonUp({
                [Windows.Window]::GetWindow($this).FindName('Option').Visibility='Visible'
            })
            $linkControl.Add_KeyDown({
                if ($_.Key -in 'Return','Space') {
                    [Windows.Window]::GetWindow($this).FindName('Option').Visibility='Visible'
                    $_.Handled=$true
                }
            })
        }
        $popup.Tag = 'Cancelar'
        foreach ($caption in $Buttons) {
            $button = [Windows.Controls.Button]::new()
            $button.Style = $Window.FindResource([Windows.Controls.Button])
            $button.Content = $caption
            $button.Margin = '6,3,0,0'
            $button.MinWidth = 85
            if ($caption -eq $Buttons[0]) { $button.BorderBrush = $Accent }
            $button.Add_Click({
                param($sender,$eventArgs)
                $ownerWindow = [Windows.Window]::GetWindow($sender)
                $ownerWindow.Tag = $sender.Content
                $ownerWindow.Close()
            })
            [void]$popup.FindName('Actions').Children.Add($button)
            $hint=switch ($caption) {
                'Cancelar' { 'Fecha sem confirmar a a&#231;&#227;o proposta.' }
                'Depois' { 'Adia o rein&#237;cio. As altera&#231;&#245;es continuam gravadas.' }
                'Agora' { 'Reinicia o computador. Salve os arquivos antes de confirmar.' }
                'OK' { 'Fecha este aviso. N&#227;o desfaz a&#231;&#245;es conclu&#237;das.' }
                default {
                    if ($caption -eq $Buttons[0]) { "Confirma a a&#231;&#227;o descrita nesta janela. $Message" }
                    else { 'Recusa esta confirma&#231;&#227;o e fecha a janela.' }
                }
            }
            Add-OPTButtonHelp $button $hint
        }
        $popup.Add_PreviewKeyDown({ if ($_.Key -eq 'Escape') { $this.Close() } })
        [void]$popup.ShowDialog()
        [pscustomobject]@{ Button = $popup.Tag; Checked = [bool]$box.IsChecked }
    }

    # Cada tarefa recebe $Shared e $Data. Publique somente objetos prontos.
    $workerBase = {
        param($Shared,$Data)
        $ErrorActionPreference = 'Stop'
        function U([string]$Value) { [Net.WebUtility]::HtmlDecode($Value) }
        function Publish-Progress([int]$Percent,[string]$Text) {
            $Shared.Progress = @{ Value = $Percent; Text = $Text }
        }
        function Add-Result([ValidateSet('OK','Skip','Fail')]$Kind,[string]$Text) {
            [void]$Shared.Results.Add([pscustomobject]@{ Kind=$Kind; Text=$Text })
        }
    }

    $detectHardware = {
        function Read-Part($Name,[scriptblock]$Query) {
            try {
                $value = & $Query
                if ($null -eq $value -or "$value" -eq '') { Add-Result Skip "$Name - sem dados" }
                else { Add-Result OK $Name; return $value }
            } catch { Add-Result Fail "$Name - $($_.Exception.Message)" }
        }
        function Read-Cim($Class) { Get-CimInstance -ClassName $Class -OperationTimeoutSec 15 -ErrorAction Stop }
        $unknown = (U 'Indispon&#237;vel')
        $h = @{
            Machine=$unknown; OS=$unknown; CPU=$unknown; GPU=$unknown; RAM=$unknown
            Disk=$unknown; Network=$unknown; Storage=$unknown; RAMBar=$null; DiskBar=$null
            IsNotebook=$null; Platform=$null; NumberOfCores=$null; Dedicated=@()
            VideoUpscale=$false; Adapters=@(); MediaType=$null; Edition=$null
        }
        Publish-Progress 10 'Computador e Windows'
        $cs = Read-Part 'Computador' { Read-Cim Win32_ComputerSystem }
        if ($cs.PCSystemType -gt 0) {
            $h.IsNotebook = $cs.PCSystemType -eq 2
            $h.Machine = if ($h.IsNotebook) { 'Notebook' } else { 'Desktop' }
        }
        $os = Read-Part 'Windows' { Read-Cim Win32_OperatingSystem }
        if ($os.Caption) {
            $h.OS = $os.Caption -replace '^Microsoft\s+',''
            if ($h.OS -match '\b(Home|Pro)\b') { $h.Edition = $Matches[1] }
        }
        Publish-Progress 25 'Processador'
        $cpu = Read-Part 'CPU' { Read-Cim Win32_Processor | Select-Object -First 1 }
        if ($cpu.Name) {
            $name = ($cpu.Name -replace '\s+',' ').Trim()
            $h.NumberOfCores = $cpu.NumberOfCores
            $socket = ([string]$cpu.SocketDesignation).Trim()
            if ($name -match 'Intel.*Core') { $h.Platform = 'Intel Core' }
            elseif ($name -match 'AMD.*Ryzen') {
                if ($socket -match '\bAM([45])\b') { $h.Platform = "AM$($Matches[1])" }
                elseif ($socket -notmatch 'FP[0-9]|TR[0-9]|BGA' -and $h.Machine -eq 'Desktop' -and $name -match 'Ryzen\s+[3579]\s+(?:PRO\s+)?([3579])\d{3}(?:X3D|XT|X|G|GE|F|GT)?\b') {
                    $h.Platform = if ($Matches[1] -in '3','5') { 'AM4' } else { 'AM5' }
                } else { Add-Result Skip 'Soquete Ryzen indeterminado' }
            }
            $h.CPU = $name -replace '\s+\d+-Core Processor.*$',''
            if ($h.Platform -like 'AM*') { $h.CPU += " / $($h.Platform)" }
            if ($h.NumberOfCores) { $h.CPU += " / $($h.NumberOfCores) " + (U 'n&#250;cleos') }
        }
        Publish-Progress 41 (U 'Placas de v&#237;deo')
        $cards = Read-Part 'GPU' { Read-Cim Win32_VideoController }
        foreach ($card in $cards) {
            $name = $card.Name
            if ($card.PNPDeviceID -notlike 'PCI\*' -or !$name -or $name -match 'Basic Display|Microsoft|Integrated|iGPU|UHD Graphics|Iris|Radeon\(TM\) Graphics') { continue }
            $family = $null
            if ($name -match 'Radeon.*\bRX\s*([679])\d{3}') { $family = "RX $($Matches[1])000" }
            elseif ($name -match 'NVIDIA.*\bRTX\b') { $family = 'RTX' }
            if ($family) {
                $h.Dedicated += [pscustomobject]@{ Name=$name; Family=$family; DeviceID=$card.PNPDeviceID }
                if ($family -in 'RX 7000','RX 9000') { $h.VideoUpscale = $true }
            }
        }
        if ($h.Dedicated.Count) {
            $h.GPU = ($h.Dedicated | ForEach-Object {
                if ($_.Family -eq 'RTX') { $_.Name } else { "$($_.Name) ($($_.Family))" }
            }) -join ' / '
        }
        elseif ($cards) {
            $h.GPU = (U 'Nenhuma RX ou RTX compat&#237;vel')
            Add-Result Skip $h.GPU
        }
        Publish-Progress 58 (U 'Mem&#243;ria e disco C:')
        $culture = [Globalization.CultureInfo]::GetCultureInfo('pt-BR')
        foreach ($key in 'RAM','Disk') {
            if ($key -eq 'RAM') {
                $total = $os.TotalVisibleMemorySize
                $free = $os.FreePhysicalMemory
                $unit = 1MB
            } else {
                $drive = Read-Part 'C:' { Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'" -OperationTimeoutSec 15 }
                $total = $drive.Size
                $free = $drive.FreeSpace
                $unit = 1GB
            }
            if ($key -eq 'RAM' -and !$total -and $cs.TotalPhysicalMemory) {
                $total = $cs.TotalPhysicalMemory / 1KB
            }
            if ($total -gt 0 -and $null -ne $free -and $free -le $total) {
                $used = [double]$total - $free
                $h[$key+'Bar'] = 100.0 * $used / $total
                $h[$key] = [string]::Format($culture,'{0:N1} / {1:N1} GB   ({2:N0}%)',($used/$unit),($total/$unit),$h[$key+'Bar'])
            } else {
                if ($total -gt 0) { $h[$key] = ($total/$unit).ToString('N1',$culture) + ' GB' }
                Add-Result Skip "$key - uso desconhecido"
            }
        }
        Publish-Progress 72 'Armazenamento'
        $media = Read-Part 'Tipo do disco C:' {
            $disk = Get-Partition -DriveLetter C | Get-Disk
            if (!$disk) { return }
            if ($disk.SerialNumber) {
                $physical = @(Get-PhysicalDisk | Where-Object { $_.SerialNumber -and $_.SerialNumber.Trim() -eq $disk.SerialNumber.Trim() })
                if ($physical.Count -eq 1) { return [string]$physical[0].MediaType }
            }
            if ($disk.UniqueId) {
                Get-PhysicalDisk -UniqueId $disk.UniqueId | Select-Object -ExpandProperty MediaType
            }
        }
        if ($media -in 'SSD','HDD') {
            $h.MediaType = $media
            $h.Storage = if ($media -eq 'HDD') { 'HD' } else { 'SSD' }
        } elseif ($media) { Add-Result Skip 'Windows sem tipo de disco definido' }
        Publish-Progress 90 'Rede ativa'
        $net = Read-Part 'Rede' {
            $profiles=@{}
            try {
                foreach ($profile in Get-NetConnectionProfile -ErrorAction Stop) {
                    if ($profile.Name) { $profiles[[int]$profile.InterfaceIndex]=[string]$profile.Name }
                }
            } catch { $profiles=@{} }
            $found=@{}
            $queried=$false
            try {
                $links=@(Get-NetAdapter -ErrorAction Stop)
                $queried=$true
                foreach ($nic in $links) {
                    if ($nic.Status -ne 'Up' -or $nic.Virtual -eq $true) { continue }
                    $index=[int]$nic.ifIndex
                    if (!$index) { $index=[int]$nic.InterfaceIndex }
                    if (!$index) { continue }
                    $medium="$($nic.PhysicalMediaType) $($nic.MediaType) $($nic.InterfaceDescription) $($nic.Name)"
                    if ($medium -match 'Virtual|Hyper-V|Wi-Fi Direct|Loopback|Bluetooth|VPN|TAP-Windows') { continue }
                    if ($nic.ifType -eq 71 -or $nic.InterfaceType -eq 71 -or $medium -match '802\.11|Wi-?Fi|Wireless|WLAN') { $type='Wi-Fi' }
                    elseif ($nic.ifType -eq 6 -or $nic.InterfaceType -eq 6 -or $medium -match '802\.3|Ethernet') { $type='Ethernet' }
                    else { continue }
                    $found[$index]=[pscustomobject]@{Type=$type;Name=$nic.Name;Index=$index}
                }
            } catch { $queried=$false }
            if (!$found.Count) {
                try {
                    $links=[Net.NetworkInformation.NetworkInterface]::GetAllNetworkInterfaces()
                    $queried=$true
                    foreach ($nic in $links) {
                        if ($nic.OperationalStatus -ne 'Up' -or "$($nic.Name) $($nic.Description)" -match 'Virtual|Hyper-V|Wi-Fi Direct|Loopback|Bluetooth|VPN|TAP-Windows') { continue }
                        $kind=[int]$nic.NetworkInterfaceType
                        if ($kind -notin 6,62,69,71,117) { continue }
                        $type=if ($kind -eq 71) { 'Wi-Fi' } else { 'Ethernet' }
                        $index=0
                        try { $index=$nic.GetIPProperties().GetIPv4Properties().Index } catch { $index=0 }
                        if (!$index) {
                            try { $index=$nic.GetIPProperties().GetIPv6Properties().Index } catch { $index=0 }
                        }
                        $key=if ($index) { $index } else { $nic.Id }
                        $found[$key]=[pscustomobject]@{Type=$type;Name=$nic.Name;Index=$index}
                    }
                } catch { if (!$queried) { throw } }
            }
            $labels=foreach ($link in ($found.Values | Sort-Object Type,Index)) {
                $h.Adapters+=$link
                $networkName=$profiles[$link.Index]
                if ($networkName -and $networkName -ne $link.Type) { "$($link.Type) - $networkName" }
                else { $link.Type }
            }
            if ($labels) { $labels -join ' + ' } else { (U 'Sem conex&#227;o ativa') }
        }
        if ($net) { $h.Network=$net }
        $Shared.Hardware = $h
    }

    # Executado no Windows PowerShell nativo inclusive quando a interface usa pwsh.
    $restoreCode = {
        $ErrorActionPreference = 'Stop'
        $ProgressPreference = 'SilentlyContinue'
        try {
            $key = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SystemRestore'
            $prop = 'SystemRestorePointCreationFrequency'
            $label = 'OPTManager_PreTweak'
            Enable-ComputerRestore -Drive 'C:\'
            $last = Get-CimInstance -Namespace root\default -ClassName SystemRestore | Sort-Object SequenceNumber -Descending | Select-Object -First 1
            try {
                New-ItemProperty -LiteralPath $key -Name $prop -PropertyType DWord -Value 0 -Force | Out-Null
                Checkpoint-Computer -Description $label -RestorePointType MODIFY_SETTINGS -WarningAction Stop
            } finally {
                if ($null -ne (Get-ItemProperty -LiteralPath $key).$prop) {
                    Remove-ItemProperty -LiteralPath $key -Name $prop -ErrorAction Stop
                }
            }
            $created = Get-CimInstance -Namespace root\default -ClassName SystemRestore | Where-Object {
                $_.SequenceNumber -gt [int]$last.SequenceNumber -and $_.Description -eq $label
            }
            if (!$created) { throw 'O Windows nao confirmou um novo ponto.' }
            exit 0
        } catch { Write-Output $_.Exception.Message; exit 1 }
    }
    $manualPoint = {
        Publish-Progress 15 (U 'Criando ponto de restaura&#231;&#227;o. Aguarde.')
        try {
            $engine = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
            $message = & $engine -NoProfile -NonInteractive -Command $Data.Code
            if ($LASTEXITCODE -ne 0) { throw ($message -join ' ') }
            Add-Result OK (U 'Ponto de restaura&#231;&#227;o criado e verificado.')
        } catch { Add-Result Fail $_.Exception.Message }
    }

    $state = @{ Job=$null; Hardware=$null; Loaded=$false }
    $timer = [Windows.Threading.DispatcherTimer]::new()
    $timer.Interval = [TimeSpan]::FromMilliseconds(140)

    function Set-OPTProgress([int]$Value,[string]$Text) {
        $Window.Dispatcher.Invoke([Action]{
            $ui.Progress.Value = $Value
            $ui.Pct.Text = "$Value%"
            $ui.Status.Text = $Text
        })
    }
    function Show-OPTReport($Rows,[bool]$Expand) {
        $ui.Details.Children.Clear()
        $titles = @{ OK='Conclu&#237;do'; Skip='Pulado'; Fail='Falhou' }
        $colors = @{ OK='#00E676'; Skip='#94A3B8'; Fail='#FF798D' }
        foreach ($kind in 'OK','Skip','Fail') {
            $items = @($Rows | Where-Object { $_.Kind -eq $kind })
            $line = [Windows.Controls.TextBlock]::new()
            $line.Foreground = $colors[$kind]
            $line.TextWrapping = 'Wrap'
            $line.Margin = '0,2,0,4'
            $line.Text = (U $titles[$kind]) + " ($($items.Count))"
            if ($items.Count) { $line.Text += '   ' + ($items.Text -join '  /  ') }
            [void]$ui.Details.Children.Add($line)
        }
        $ui.Report.Visibility = 'Visible'
        $ui.Report.IsExpanded = $Expand
    }
    function Set-OPTHardware($Hardware) {
        $state.Hardware = $Hardware
        Update-ManualGuides
        foreach ($key in 'Machine','OS','CPU','GPU','RAM','Disk','Network','Storage') {
            $ui[$key].Text = $Hardware[$key]
        }
        foreach ($key in 'RAMBar','DiskBar') {
            $ui[$key].Visibility = if ($null -eq $Hardware[$key]) { 'Hidden' } else { 'Visible' }
            $ui[$key].Value = [double]$Hardware[$key]
        }
    }

    # O timer consome o estado no thread WPF. EndInvoke somente depois de IsCompleted.
    function Start-OPTTask {
        param([string]$Title,[scriptblock]$Work,[hashtable]$Data=@{},[switch]$Quiet)
        $Window.Dispatcher.VerifyAccess()
        if ($state.Job) { return }
        $shared = [hashtable]::Synchronized(@{})
        $shared.Results = [Collections.ArrayList]::Synchronized([Collections.ArrayList]::new())
        $job = @{ Mode=$Data.Mode; Shared=$shared; Quiet=$Quiet.IsPresent; Title=$Title; Disabled=@() }
        $state.Job = $job
        $ui.Report.Visibility = 'Collapsed'
        foreach ($key in 'Apply','Undo','Restore','Refresh','Folder','AutoHost','SemiHost') {
            if ($ui[$key].IsEnabled) {
                $job.Disabled += $key
                $ui[$key].IsEnabled = $false
            }
        }
        Set-OPTProgress 0 $Title
        try {
            $job.Space = [RunspaceFactory]::CreateRunspace()
            $job.Space.ApartmentState = 'MTA'
            $job.Space.ThreadOptions = 'ReuseThread'
            $job.Space.Open()
            $job.Pipe = [PowerShell]::Create()
            $job.Pipe.Runspace = $job.Space
            $source = $workerBase.ToString() + [Environment]::NewLine + $Work.ToString()
            [void]$job.Pipe.AddScript($source).AddArgument($shared).AddArgument($Data)
            $job.Handle = $job.Pipe.BeginInvoke()
            $timer.Start()
        } catch { Complete-OPTTask $_.Exception.Message }
    }
    function Complete-OPTTask([string]$Failure) {
        $Window.Dispatcher.VerifyAccess()
        $timer.Stop()
        $job = $state.Job
        $rows = $job.Shared.Results
        try {
            if ($Failure) { throw $Failure }
            [void]$job.Pipe.EndInvoke($job.Handle)
            foreach ($err in $job.Pipe.Streams.Error) {
                if (@($rows | Where-Object { $_.Kind -eq 'Skip' -and $_.Text -like '3.1 * - protegido' -and
                    $err.TargetObject -and $_.Text.Contains([string]$err.TargetObject) }).Count) { continue }
                [void]$rows.Add(@{ Kind='Fail'; Text=$err.ToString() })
            }
            if ($job.Shared.Hardware) { Set-OPTHardware $job.Shared.Hardware }
        } catch {
            [void]$rows.Add([pscustomobject]@{ Kind='Fail'; Text=$_.Exception.Message })
        } finally {
            if ($job.Pipe) { $job.Pipe.Dispose() }
            if ($job.Space) { $job.Space.Dispose() }
            foreach ($key in $job.Disabled) { $ui[$key].IsEnabled = $true }
            $state.Job = $null
        }
        $failed = @($rows | Where-Object { $_.Kind -eq 'Fail' }).Count
        $suffix = if ($failed) { " - falhas: $failed" } else { (U ' - conclu&#237;do') }
        Set-OPTProgress 100 ($job.Title + $suffix)
        Show-OPTReport $rows (!$job.Quiet -or $failed -gt 0)
        if ($job.Mode -in 'Scan','Apply','Undo' -and !$job.Shared.Auto) {
            foreach ($badge in $badges.Values) {
                $badge.Text=U 'Indispon&#237;vel'
                $badge.Foreground='#94A3B8'
            }
        }
        Finish-Semi $job.Shared
        Finish-Auto $job.Shared
    }
    # Apenas o dispatcher da janela consome os resultados publicados pelo worker.
    $timer.Add_Tick({
        $job = $state.Job
        if (!$job) { return }
        if ($job.Handle.IsCompleted) {
            $Window.Dispatcher.Invoke([Action]{ Complete-OPTTask })
            return
        }
        $update = $job.Shared.Progress
        if ($update) { Set-OPTProgress $update.Value $update.Text }
    })
    # Telemetria independente. O worker recebe apenas o estado sincronizado.
    $meterTimer=[System.Windows.Threading.DispatcherTimer]::new()
    $meterTimer.Interval=[TimeSpan]::FromMilliseconds(1500)
    $meter=@{Pipe=$null;Handle=$null;Shared=[hashtable]::Synchronized(@{})}
    $sampleCode={
        param($channel)
        $ErrorActionPreference='Stop'
        $sample=@{}
        try {
            $os=Get-CimInstance -ClassName Win32_OperatingSystem -Property FreePhysicalMemory,TotalVisibleMemorySize -OperationTimeoutSec 2
            if ($null -ne $os.FreePhysicalMemory) {
                $sample.RAM=@(([double]$os.TotalVisibleMemorySize * 1KB),([double]$os.FreePhysicalMemory * 1KB))
            }
        } catch { $sample.RAM=$null }
        try {
            $volume=[IO.DriveInfo]::new('C:\')
            $sample.Disk=@($volume.TotalSize,$volume.TotalFreeSpace)
        } catch { $sample.Disk=$null }
        $channel.Sample=$sample
    }
    function Update-OPTMeters {
        if ($Window.WindowState -eq 'Minimized' -or !$Window.IsVisible) { return }
        try {
            if (!$meter.Pipe) {
                $meter.Pipe=[PowerShell]::Create()
                [void]$meter.Pipe.AddScript($sampleCode.ToString()).AddArgument($meter.Shared)
            }
            if ($meter.Handle) {
                if (!$meter.Handle.IsCompleted) { return }
                try { [void]$meter.Pipe.EndInvoke($meter.Handle) } finally { $meter.Handle=$null }
                $sample=$meter.Shared.Sample
                $Window.Dispatcher.Invoke([Action]{
                    foreach ($key in 'RAM','Disk') {
                        $pair=$sample[$key]
                        if (!$pair -or $pair[0] -le 0 -or $pair[1] -lt 0 -or $pair[1] -gt $pair[0]) { continue }
                        $used=[double]$pair[0]-$pair[1]
                        $pct=100*$used/$pair[0]
                        $ui[$key].Text=[string]::Format([Globalization.CultureInfo]::GetCultureInfo('pt-BR'),'{0:N1} / {1:N1} GB   ({2:N0}%)',($used/1GB),($pair[0]/1GB),$pct)
                        $ui[$key+'Bar'].Value=$pct
                        $ui[$key+'Bar'].Visibility='Visible'
                    }
                })
            }
            $meter.Pipe.Streams.ClearStreams()
            $meter.Handle=$meter.Pipe.BeginInvoke()
        } catch {
            if ($meter.Pipe) { $meter.Pipe.Dispose() }
            $meter.Handle=$null
            $meter.Pipe=$null
        }
    }
    $meterTimer.Add_Tick({ Update-OPTMeters })
    $Window.Add_StateChanged({
        if ($Window.WindowState -eq 'Minimized') { $meterTimer.Stop() }
        elseif ($state.Loaded -and $Window.IsVisible) { $meterTimer.Start() }
    })
    $Window.Add_Closed({
        $meterTimer.Stop()
        if ($meter.Pipe) { $meter.Pipe.Dispose(); $meter.Pipe=$null }
    })

    $Window.Add_Closing({
        param($sender,$closing)
        if ($state.Job) {
            $closing.Cancel = $true
            [void](Show-OPTDialog 'OPTManager' (U 'Aguarde a conclus&#227;o da tarefa antes de fechar.'))
        }
    })
    $Window.Add_Closing({ param($sender,$closing)
        if (!$closing.Cancel) { $meterTimer.Stop() }
    })
    $Window.Add_ContentRendered({
        if (!$state.Loaded) {
            $state.Loaded = $true
            if ($Window.WindowState -ne 'Minimized') { $meterTimer.Start() }
            Start-OPTTask 'Leitura do sistema' $detectHardware -Quiet
        }
    })
    $ui.Refresh.Add_Click({ Start-OPTTask 'Leitura do sistema' $detectHardware })
    $ui.Folder.Add_Click({
        try {
            if (!(Test-Path -LiteralPath $BackupDir -PathType Container)) {
                [void](New-Item -Path $BackupDir -ItemType Directory -Force)
            }
            Start-Process -FilePath (Join-Path $env:WINDIR 'explorer.exe') -ArgumentList $BackupDir
        } catch { [void](Show-OPTDialog 'Erro ao abrir a pasta' $_.Exception.Message) }
    })
    $ui.Restore.Add_Click({
        $answer = Show-OPTDialog (U 'Ponto de restaura&#231;&#227;o') (U 'Isso ativa a Prote&#231;&#227;o do Sistema em C: e cria um ponto de restaura&#231;&#227;o. V&#225;rios pontos em sequ&#234;ncia ocupam espa&#231;o em disco. Continuar?') @('Sim',(U 'N&#227;o'))
        if ($answer.Button -eq 'Sim') {
            Start-OPTTask (U 'Ponto de restaura&#231;&#227;o') $manualPoint @{ Code=$restoreCode.ToString() }
        }
    })
    function Get-OPTRestoreSummary {
        $points=@(Get-ComputerRestorePoint -ErrorAction Stop)
        $hasApp=$false
        $latest=$null
        foreach ($ponto in $points) {
            $own=$ponto.Description -like '*OPTManager*'
            if ($own) { $hasApp=$true }
            $date=$null
            try {
                if ($ponto.CreationTime -is [datetime]) { $date=$ponto.CreationTime }
                elseif ($ponto.CreationTime) { $date=$ponto.ConvertToDateTime($ponto.CreationTime) }
            } catch {
                try { $date=[System.Management.ManagementDateTimeConverter]::ToDateTime($ponto.CreationTime) } catch { $date=$null }
            }
            $seq=[long]$ponto.SequenceNumber
            if ($latest) {
                if ($date -and $latest.Date) {
                    if ($date -lt $latest.Date -or ($date -eq $latest.Date -and $seq -le $latest.Seq)) { continue }
                } elseif ($seq -le $latest.Seq) { continue }
            }
            $name='OPTManager'
            if (!$own) {
                $name=(([string]$ponto.Description -replace '\s+',' ') -split '\s+-\s+|:',2)[0].Trim()
                if (!$name) { $name='Windows' }
                if ($name.Length -gt 35) { $name=$name.Substring(0,32).TrimEnd()+'...' }
            }
            $latest=@{Name=$name;Date=$date;Seq=$seq}
        }
        $age='data indispon&#237;vel'
        if ($latest.Date) {
            try {
                $elapsed=(Get-Date) - $latest.Date
                if ($elapsed.TotalDays -ge 1) { $age="h&#225; $($elapsed.Days) dia" + $(if ($elapsed.Days -gt 1) {'s'}) }
                elseif ($elapsed.TotalHours -ge 1) { $age="h&#225; $($elapsed.Hours) hora" + $(if ($elapsed.Hours -gt 1) {'s'}) }
                elseif ($elapsed.TotalMinutes -ge 1) { $age="h&#225; $($elapsed.Minutes) minuto" + $(if ($elapsed.Minutes -gt 1) {'s'}) }
                else { $age='h&#225; menos de 1 minuto' }
            } catch { $age='data indispon&#237;vel' }
        }
        [pscustomobject]@{ HasApp=$hasApp; Name=$latest.Name; Age=$age }
    }

    function Read-OPTRestoreSummary {
        # Consulta isolada no Windows PowerShell nativo para ambas as edicoes.
        $proc=$null
        $poll=$null
        $started=$false
        $enabled=$Window.IsEnabled
        try {
            $source='$ErrorActionPreference="Stop"; [Console]::OutputEncoding=[Text.UTF8Encoding]::new($false); & {' +
                ${function:Get-OPTRestoreSummary}.ToString() + '} | ConvertTo-Json -Compress'
            $proc=[Diagnostics.Process]::new()
            $proc.StartInfo.FileName=Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
            $proc.StartInfo.Arguments='-NoProfile -NonInteractive -EncodedCommand '+[Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($source))
            $proc.StartInfo.UseShellExecute=$false
            $proc.StartInfo.CreateNoWindow=$true
            $proc.StartInfo.RedirectStandardOutput=$true
            $proc.StartInfo.StandardOutputEncoding=[Text.Encoding]::UTF8
            $proc.StartInfo.RedirectStandardError=$true
            $started=$proc.Start()
            if (!$started) { return }
            $output=$proc.StandardOutput.ReadToEndAsync()
            $null=$proc.StandardError.ReadToEndAsync()
            $frame=[Windows.Threading.DispatcherFrame]::new()
            $clock=[Diagnostics.Stopwatch]::StartNew()
            $poll=[Windows.Threading.DispatcherTimer]::new()
            $poll.Interval=[TimeSpan]::FromMilliseconds(50)
            $dialogOwner=$Window
            $tick={
                try {
                    if (($proc.HasExited -and $output.IsCompleted) -or $clock.ElapsedMilliseconds -ge 6000 -or !$dialogOwner.IsVisible) {
                        $frame.Continue=$false
                    }
                } catch { $frame.Continue=$false }
            }.GetNewClosure()
            $poll.Add_Tick($tick)
            $Window.IsEnabled=$false
            $poll.Start()
            [Windows.Threading.Dispatcher]::PushFrame($frame)
            if ($proc.HasExited -and $proc.ExitCode -eq 0 -and $output.IsCompleted) {
                $output.Result | ConvertFrom-Json -ErrorAction Stop
            }
        } catch { return }
        finally {
            if ($poll) { $poll.Stop(); if ($tick) { $poll.Remove_Tick($tick) } }
            $Window.IsEnabled=$enabled
            if ($proc) {
                try { if ($started -and !$proc.HasExited) { $proc.Kill() } } catch {}
                $proc.Dispose()
            }
        }
    }

    function Confirm-OPTApply([int]$Count,[string]$Warnings) {
        $info=Read-OPTRestoreSummary
        if (!$Window.IsVisible) { return }
        $dialog=@{ Buttons=@('Aplicar','Cancelar') }
        if ($info.HasApp) {
            $dialog.Title=U 'Confirmar Altera&#231;&#245;es'
            $message=U "Voc&#234; j&#225; tem um Ponto de Restaura&#231;&#227;o do OPTManager salvo, e seu backup original em C:\OPTManager-New-backup permanece protegido. Deseja aplicar as $Count otimiza&#231;&#227;o(&#245;es) selecionada(s)?"
            $dialog.RestoreLink=(U 'For&#231;ar cria&#231;&#227;o de novo ponto de restaura&#231;&#227;o (&#250;ltimo ponto: {0} &#8212; {1})') -f $info.Name,(U $info.Age)
            $dialog.Checkbox=U 'Criar um novo Ponto de Restaura&#231;&#227;o do Windows'
        } else {
            $dialog.Title=U 'Ponto de Restaura&#231;&#227;o'
            $message=U 'O OPTManager recomenda criar um Ponto de Restaura&#231;&#227;o do Windows antes de aplicar as altera&#231;&#245;es, pois ainda n&#227;o h&#225; um ponto criado pelo OPTManager. Um backup local tamb&#233;m ser&#225; salvo em C:\OPTManager-New-backup.'
            if (!$info) {
                $message=U 'N&#227;o foi poss&#237;vel consultar os pontos existentes. O OPTManager recomenda criar um Ponto de Restaura&#231;&#227;o do Windows antes de aplicar as altera&#231;&#245;es. Um backup local tamb&#233;m ser&#225; salvo em C:\OPTManager-New-backup.'
            } elseif ($info.Name) {
                $dialog.RestoreNote=(U '&#218;ltimo ponto existente no Windows: {0} ({1}).') -f $info.Name,(U $info.Age)
            }
            $dialog.Checkbox=U 'Criar Ponto de Restaura&#231;&#227;o do Windows'
            $dialog.Checked=$true
        }
        if ($Warnings) { $message+="`n`n"+$Warnings.Trim() }
        Show-OPTDialog @dialog -Message $message
    }

    $catalog = [ordered]@{
        '1.11'='GPU dedicada | MSI e prioridade alta'
        '2.1'='HAGS e jogos em janela'
        '2.4'='Modo de Jogo e captura em segundo plano'
        '2.5'='Efeitos visuais e suaviza&#231;&#227;o de fontes'
        '2.6'='Widgets, Copilot, notifica&#231;&#245;es e sugest&#245;es'
        '2.7'='Plano Equilibrado e inicializa&#231;&#227;o r&#225;pida'
        '2.8'='Privacidade e dados de diagn&#243;stico'
        '2.9'='Disco, USB e PCIe na tomada'
        '3.1'='Privacidade, servi&#231;os e limpeza de tempor&#225;rios'
        '4.1'='Restringir aplicativos em segundo plano'
        '4.2'='Windows Update | avisar antes de baixar'
        '5.1'='Cloudflare DNS | Ethernet e Wi-Fi'
        '5.2'='Ethernet | propriedades e energia'
        '6.1'='Remover limite de tr&#225;fego multim&#237;dia'
        '6.2'='Responsividade do sistema'
        '7.1'='Tarefas de terceiros'
        '7.2'='Tarefas de telemetria do Windows'
        '8.1'='Desativar Integridade da Mem&#243;ria (HVCI)'
        '8.2'='Sensor de Armazenamento e entrega de atualiza&#231;&#245;es'
        '8.2W'='Windows Search | desativar indexa&#231;&#227;o'
        '8.4'='Mouse, teclado, acessibilidade e hubs USB'
        '8.5'='Chrome e Edge em segundo plano'
        '8.6'='Desativar DiagTrack'
        '8.7'='SSD | TRIM e otimiza&#231;&#227;o agendada'
    }
    $recommended = @($catalog.Keys | Where-Object { $_ -notin '1.11','8.1','8.2W' })
    $automatic = {
        $dir = $Data.Dir
        # O primeiro snapshot fica intocado. Somente o diario operacional e atualizado.
        $snapshotFile = Join-Path $dir 'backup_state.json'
        $file = Join-Path $dir 'operation_state.json'
        $log = Join-Path $dir 'log.txt'
        $balanced = '381b4222-f694-41f0-9685-ff5bb260df2e'
        $guidPattern = '[0-9a-fA-F]{8}-(?:[0-9a-fA-F]{4}-){3}[0-9a-fA-F]{12}'
        $inventory = [Collections.ArrayList]::new()
        $bad = @{}
        $utf = [Text.UTF8Encoding]::new($false)
        function Record($kind,$text) {
            Add-Result $kind $text
            if ($Data.Mode -ne 'Scan') {
                [IO.File]::AppendAllText($log,("$(Get-Date -Format o) [$kind] $text" + [Environment]::NewLine),$utf)
            }
        }
        function Native($exe,[string[]]$arguments) {
            $lines = & $exe @arguments 2>&1
            if ($LASTEXITCODE -ne 0) { throw "$exe ($LASTEXITCODE) $lines" }
            $lines -join [Environment]::NewLine
        }
        function CurrentPlan {
            $id = [regex]::Match((Native powercfg.exe @('/getactivescheme')),$guidPattern).Value
            if (!$id) { throw 'GUID do plano ausente' }
            $id
        }
        function Read-AC($plan,$group,$option) {
            $raw = Native powercfg.exe @('/qh',$plan,$group,$option)
            $block = ($raw -split $option,2)[1]
            $hex = [regex]::Matches([string]$block,'(?i)0x([a-f0-9]+)')
            if ($hex.Count -lt 2) { throw "AC/DC ausentes: $option" }
            [Convert]::ToUInt32($hex[$hex.Count-2].Groups[1].Value,16)
        }
        function Rule($id,$type,$path,$name,$old,$want,$extra=$null) {
            $same = ($old -join '|') -ceq ($want -join '|')
            if ($null -eq $old) { $same = $false }
            [void]$inventory.Add([pscustomobject]@{
                Id=$id; Type=$type; Path=$path; Name=$name; Old=$old; Want=$want
                Extra=$extra; Same=$same; Key="$type|$path|$name"; Pending=$false
            })
        }
        function Probe($id,[scriptblock]$query) {
            try { & $query } catch {
                $bad[$id]=$true
                if ($Data.Mode -eq 'Scan' -or $id -in $Data.Ids) { Record Skip "$id - $($_.Exception.Message)" }
            }
        }
        function Reg($id,$path,$name,$want,$kind='DWord') {
            Probe $id {
                $old=$null
                $originalKind=$null
                if (Test-Path -LiteralPath $path) {
                    $key = Get-Item -LiteralPath $path
                    try {
                        if ($name -in $key.GetValueNames()) {
                            $originalKind = $key.GetValueKind($name).ToString()
                            $old = $key.GetValue($name,$null,'DoNotExpandEnvironmentNames')
                        }
                    } finally { $key.Close() }
                }
                if ($name -eq 'DirectXUserGlobalSettings') {
                    $want = Update-DX $old
                }
                Rule $id Reg $path $name $old $want @{ Kind=$kind; Original=$originalKind }
                if ($originalKind -ne $kind) { $inventory[-1].Same=$false }
            }
        }
        function Update-DX([string]$value) {
            if ($value -match '(^|;)SwapEffectUpgradeEnable=\d+') {
                return ($value -replace '(^|;)SwapEffectUpgradeEnable=\d+','$1SwapEffectUpgradeEnable=1')
            }
            if ($value) { return $value.TrimEnd(';') + ';SwapEffectUpgradeEnable=1;' }
            'SwapEffectUpgradeEnable=1;'
        }
        function Read-RegistryRules {
            $cu='HKCU:\Software\Microsoft'
            $cv="$cu\Windows\CurrentVersion"
            $pol='HKLM:\SOFTWARE\Policies\Microsoft'
            $win="$pol\Windows"
            $sys='HKLM:\SYSTEM\CurrentControlSet\Control'
            $panel='HKCU:\Control Panel'
            foreach ($gpu in $Data.Hardware.Dedicated) {
                if ($gpu.DeviceID -notlike 'PCI\*' -or $gpu.Family -notin 'RX 6000','RX 7000','RX 9000','RTX') { continue }
                $base="HKLM:\SYSTEM\CurrentControlSet\Enum\$($gpu.DeviceID)\Device Parameters\Interrupt Management"
                Reg '1.11' "$base\MessageSignaledInterruptProperties" MSISupported 1
                Reg '1.11' "$base\Affinity Policy" DevicePriority 3
            }
            Reg '2.1' "$sys\GraphicsDrivers" HwSchMode 2
            Reg '2.1' "$cu\DirectX\UserGpuPreferences" DirectXUserGlobalSettings '' String
            Reg '2.4' "$cu\GameBar" AutoGameModeEnabled 1
            Reg '2.4' 'HKCU:\System\GameConfigStore' GameDVR_Enabled 0
            Reg '2.4' "$cv\GameDVR" AppCaptureEnabled 0
            Reg '2.4' "$win\GameDVR" AllowGameDVR 0
            Reg '2.4' "$cu\GameBar" UseNexusForGameBarEnabled 0
            Reg '2.5' "$cv\Explorer\VisualEffects" VisualFXSetting 1
            Reg '2.5' "$panel\Desktop" UserPreferencesMask ([byte[]](158,62,7,128,18,0,0,0)) Binary
            Reg '2.5' "$cv\Themes\Personalize" EnableTransparency 1
            Reg '2.5' "$panel\Desktop" FontSmoothing '2' String
            Reg '2.6' "$pol\Dsh" AllowNewsAndInterests 0
            Reg '2.6' 'HKCU:\Software\Policies\Microsoft\Windows\WindowsCopilot' TurnOffWindowsCopilot 1
            Reg '2.6' "$cv\Explorer\Advanced" ShowCopilotButton 0
            Reg '2.6' "$cv\PushNotifications" ToastEnabled 0
            foreach ($n in 338389,310093,338393) { Reg '2.6' "$cv\ContentDeliveryManager" "SubscribedContent-$($n)Enabled" 0 }
            Reg '2.7' "$sys\Session Manager\Power" HiberbootEnabled 0
            Probe '2.8' {
                $edition = (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion' -Name EditionID).EditionID
                Reg '2.8' "$win\DataCollection" AllowTelemetry ([int]($edition -match '^Core|Home'))
            }
            Reg '2.8' "$cv\Privacy" TailoredExperiencesWithDiagnosticDataEnabled 0
            Reg '2.8' "$cu\Siuf\Rules" NumberOfSIUFInPeriod 0
            Reg '2.8' "$cv\AdvertisingInfo" Enabled 0
            Reg '3.1' "$win\System" PublishUserActivities 0
            Reg '3.1' "$win\CloudContent" DisableWindowsConsumerFeatures 1
            Reg '3.1' "$sys\Session Manager" DisableWpbtExecution 1
            Reg '3.1' "$cu\Windows\Shell\Bags\AllFolders\Shell" FolderType NotSpecified String
            Probe '3.1' {
                if ([int](Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion').CurrentBuild -ge 22000) {
                    Reg '3.1' "$cv\Explorer\Advanced\TaskbarDeveloperSettings" TaskbarEndTask 1
                }
            }
            Reg '4.1' "$win\AppPrivacy" LetAppsRunInBackground 2
            Reg '4.1' "$cv\BackgroundAccessApplications" GlobalUserDisabled 1
            $au="$win\WindowsUpdate\AU"
            Reg '4.2' $au NoAutoUpdate 0
            Reg '4.2' $au AUOptions 2
            Reg '4.2' $au NoAutoRebootWithLoggedOnUsers 1
            $mm='HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile'
            Reg '6.1' $mm NetworkThrottlingIndex (-1)
            Reg '6.2' $mm SystemResponsiveness 10
            Reg '8.1' "$sys\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity" Enabled 0
            Reg '8.2' "$cv\StorageSense\Parameters\StoragePolicy" '01' 0
            Reg '8.2' "$win\DeliveryOptimization" DODownloadMode 0
            Reg '8.4' "$panel\Mouse" MouseSensitivity '10' String
            foreach ($n in 'MouseSpeed','MouseThreshold1','MouseThreshold2') { Reg '8.4' "$panel\Mouse" $n '0' String }
            Reg '8.4' "$panel\Keyboard" KeyboardDelay '0' String
            Reg '8.4' "$panel\Keyboard" KeyboardSpeed '31' String
            Reg '8.4' "$panel\Accessibility\StickyKeys" Flags '506' String
            Reg '8.4' "$panel\Accessibility\ToggleKeys" Flags '58' String
            Reg '8.4' "$panel\Accessibility\Keyboard Response" Flags '122' String
            Reg '8.5' 'HKLM:\SOFTWARE\Policies\Google\Chrome' BackgroundModeEnabled 0
            Reg '8.5' "$pol\Edge" BackgroundModeEnabled 0
        }
        function Read-Services {
            $manual = @(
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
            $services=@{}
            foreach ($svc in Get-CimInstance Win32_Service) { $services[$svc.Name]=$svc }
            foreach ($name in ($manual + @('lfsvc','WSearch','DiagTrack'))) {
                $svc=$services[$name]
                $id = switch ($name) { 'WSearch' {'8.2W'} 'DiagTrack' {'8.6'} default {'3.1'} }
                if (!$svc) { continue }
                $target=if ($name -in $manual) { 'Manual' } else { 'Disabled' }
                $mode=if ($svc.StartMode -eq 'Auto') { 'Automatic' } else { $svc.StartMode }
                Rule $id Service $name StartupType $mode $target @{ Running=($svc.State -eq 'Running'); Delayed=[bool]$svc.DelayedAutoStart }
                if ($target -eq 'Disabled' -and $svc.State -ne 'Stopped') { $inventory[-1].Same=$false }
            }
        }
        function Read-Tasks {
            $third='^(OneDrive.*|AMDInstallUEP|AMD Install Manager.*|ModifyLinkUpdate|PlatformExperiencesHelper.*|StartDVR|WindhawkU.*|MicrosoftEdgeUpdate.*)$'
            $native='Microsoft Compatibility Appraiser','PcaPatchDbTask','StartupAppTask','Consolidator','UsbCeip'
            foreach ($task in Get-ScheduledTask) {
                $n=$task.TaskName
                if ($n -match '^(PBO2 Tuner Undervolt$|AMDRyzen|StartCN|WindhawkR|NahimicSvc)') { continue }
                if ($n -match $third) { $id='7.1' }
                elseif ($n -in $native) { $id='7.2' }
                elseif ($n -eq 'ScheduledDefrag' -and $task.TaskPath -eq '\Microsoft\Windows\Defrag\' -and $Data.Hardware.MediaType -eq 'SSD') { $id='8.7' }
                else { continue }
                if ($null -eq $task.Settings.Enabled) {
                    $bad[$id]=$true
                    Record Skip "$id - estado desconhecido de $n"
                    continue
                }
                Rule $id Task $task.TaskPath $n ([bool]$task.Settings.Enabled) ($id -eq '8.7')
            }
        }
        function Read-Network {
            $props=@{
"*EEE"=0; "GreenEthernet"=0; "PowerSavingMode"=0; "GigaLite"=0;
"*InterruptModeration"=0; "*FlowControl"=0; "*WakeOnMagicPacket"=0;
"*WakeOnPattern"=0; "S5WakeOnLan"=0; "WolShutdownLinkSpeed"=2; # 2 = Not Speed Down (varia por driver)
"*ReceiveBuffers"=512; "*TransmitBuffers"=512; "*RSS"=1;
"*IPChecksumOffloadIPv4"=3; "*TCPChecksumOffloadIPv4"=3;
"*UDPChecksumOffloadIPv4"=3; "*LsoV2IPv4"=1; "*LsoV2IPv6"=1
            }
            $cloud='1.1.1.1','1.0.0.1','2606:4700:4700::1111','2606:4700:4700::1001'
            foreach ($a in Get-NetAdapter -Physical) {
                if ($a.Status -ne 'Up' -or $a.ifType -notin 6,71) { continue }
                $guid=([guid]$a.InterfaceGuid).ToString('B')
                Probe '5.1' {
                    $servers=@()
                    $static=@()
                    foreach ($family in 'IPv4','IPv6') {
                        $service=if ($family -eq 'IPv4') { 'Tcpip' } else { 'Tcpip6' }
                        $path="HKLM:\SYSTEM\CurrentControlSet\Services\$service\Parameters\Interfaces\$guid"
                        $manual=$null
                        if (Test-Path -LiteralPath $path) { $manual = (Get-ItemProperty -LiteralPath $path).NameServer }
                        $addresses=@((Get-DnsClientServerAddress -InterfaceIndex $a.ifIndex -AddressFamily $family).ServerAddresses | Where-Object { $_ })
                        $servers+=$addresses
                        if ($manual) { $static+=$addresses }
                    }
                    Rule '5.1' DNS $guid $a.Name $servers $cloud @{ Static=$static }
                    $inventory[-1].Key="DNS|$guid"
                }
                if ($a.ifType -ne 6) { continue }
                Probe '5.2' {
                    foreach ($p in Get-NetAdapterAdvancedProperty -Name $a.Name -AllProperties) {
                        $k=$p.RegistryKeyword
                        if ($k -and $props.ContainsKey($k) -and $null -ne $p.RegistryValue) {
                            Rule '5.2' NIC $guid $k @($p.RegistryValue) ([string]$props[$k])
                        }
                    }
                }
                Probe '5.2' {
                    $pm=Get-NetAdapterPowerManagement -Name $a.Name
                    if (([string]$pm.AllowComputerToTurnOffDevice) -in 'Enabled','Disabled') {
                        Rule '5.2' PM $guid Power ([string]$pm.AllowComputerToTurnOffDevice) Disabled
                    }
                }
            }
        }
        function Read-Power {
            $active=CurrentPlan
            Rule '2.7' Plan System Active $active $balanced
            $plan=$active
            if ($Data.Mode -eq 'Apply' -and '2.7' -in $Data.Ids) { $plan=$balanced }
            $options=@{
                '0012ee47-9041-4b5d-9b77-535fba8b1442'='6738e2c4-e8a5-4a42-b16a-e040e769756e'
                '2a737441-1930-4402-8d77-b2bebba308a3'='48e6b7a6-50f5-4782-a5d4-53bb8f07e226'
                '501a4d13-42af-4429-9fd1-a8218c268e20'='ee12f906-d277-404b-b6da-e5fa1a576df5'
            }
            foreach ($g in $options.Keys) {
                Probe '2.9' {
                    $opt=$options[$g]
                    Rule '2.9' AC $plan $opt (Read-AC $plan $g $opt) 0 $g
                }
            }
        }
        function Read-Inventory {
            $inventory.Clear()
            $bad.Clear()
            Read-RegistryRules
            Probe '2.7' { Read-Power }
            Probe '3.1' { Read-Services }
            Probe '7.1' { Read-Tasks }
            if ($bad['7.1']) { $bad['7.2']=$true; $bad['8.7']=$true }
            Probe '5.1' { Read-Network }
            if ($bad['2.7'] -and '2.9' -notin $inventory.Id) { $bad['2.9']=$true }
            Probe '8.4' {
                $hubs=@((Get-CimInstance Win32_USBHub).PNPDeviceID)
                foreach ($dev in Get-CimInstance -Namespace root\wmi -ClassName MSPower_DeviceEnable) {
                    if (($dev.InstanceName -replace '_\d+$','') -in $hubs) {
                        Rule '8.4' USB $dev.InstanceName Enable ([bool]$dev.Enable) $false
                    }
                }
            }
            if ($Data.Hardware.MediaType -eq 'SSD') {
                Probe '8.7' {
                    $raw=Native fsutil.exe @('behavior','query','DisableDeleteNotify')
                    if ($raw -notmatch '(?im)NTFS[^\r\n]*?=\s*([01])') { throw 'TRIM NTFS desconhecido' }
                    Rule '8.7' Trim NTFS DisableDeleteNotify ([int]$Matches[1]) 0
                }
            }
        }
        function Publish-State {
            if ($Data.Hardware.MediaType -eq 'SSD' -and @($inventory | Where-Object Id -eq '8.7').Count -lt 2) { $bad['8.7']=$true }
            $status=@{}
            foreach ($id in $Data.All) {
                $rows=@($inventory | Where-Object { $_.Id -eq $id })
                $status[$id]=if ($bad[$id] -or !$rows.Count) { 'Indispon&#237;vel' }
                elseif ($false -in $rows.Same) { 'Padr&#227;o' } else { 'Aplicado' }
            }
            $Shared.Auto=$status
        }
        function Protect-Backup {
            # Restringir o diretorio de dados usado pelo processo elevado.
            $acl=Get-Acl -LiteralPath $dir
            $owner=$acl.GetOwner([Security.Principal.SecurityIdentifier]).Value
            $trusted=@($sid,'S-1-5-18','S-1-5-32-544')
            if ($owner -notin $trusted) { throw 'Proprietario da pasta de backup nao confiavel' }
            $acl.SetAccessRuleProtection($true,$false)
            foreach ($entry in @($acl.Access)) { [void]$acl.RemoveAccessRuleSpecific($entry) }
            foreach ($who in $trusted) {
                $identity=[Security.Principal.SecurityIdentifier]::new($who)
                $acl.AddAccessRule([Security.AccessControl.FileSystemAccessRule]::new($identity,'FullControl','ContainerInherit, ObjectInherit','None','Allow'))
            }
            Set-Acl -LiteralPath $dir -AclObject $acl
            foreach ($child in Get-ChildItem -LiteralPath $dir -Force) {
                if ($child.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw 'Link inesperado na pasta de backup' }
                if ($child.Extension -in '.json','.reg','.txt','.previous','.lock') {
                    $security=Get-Acl -LiteralPath $child.FullName
                    if ($security.GetOwner([Security.Principal.SecurityIdentifier]).Value -notin $trusted) { throw 'Arquivo de origem desconhecida no backup' }
                }
            }
        }
        function Save-State {
            if ($db.Entries.Count -and ![IO.File]::Exists($snapshotFile)) {
                $first="$snapshotFile.$([guid]::NewGuid()).tmp"
                [IO.File]::WriteAllText($first,($db | ConvertTo-Json -Depth 14),$utf)
                [IO.File]::Move($first,$snapshotFile)
            }
            $tmp="$file.$([guid]::NewGuid()).tmp"
            [IO.File]::WriteAllText($tmp,($db | ConvertTo-Json -Depth 14),$utf)
            if ([IO.File]::Exists($file)) { [IO.File]::Replace($tmp,$file,"$file.previous") }
            else { [IO.File]::Move($tmp,$file) }
        }
        function Snapshot($r) {
            if ($index.ContainsKey($r.Key)) { return }
            if ($r.Type -eq 'Reg') {
                $previous=@($db.Entries | Where-Object { $_.Type -eq 'Reg' -and $_.Path -eq $r.Path -and $_.Extra.Batch -eq $batch })
                if ($previous.Count) {
                    $r.Extra.File=$previous[0].Extra.File
                    $r.Extra.Hash=$previous[0].Extra.Hash
                } else {
                $r.Extra.Batch=$batch
                $nativePath=$r.Path.Replace(':\','\')
                $leaf=[guid]::NewGuid().ToString()+'.reg'
                $dest=Join-Path $dir $leaf
                if (Test-Path -LiteralPath $r.Path) {
                    [void](Native reg.exe @('export',$nativePath,$dest))
                } else {
                    [IO.File]::WriteAllText($dest,"Windows Registry Editor Version 5.00" + [Environment]::NewLine + "; Ausente: $nativePath",[Text.Encoding]::Unicode)
                }
                $r.Extra.File=$leaf
                $r.Extra.Hash=(Get-FileHash -LiteralPath $dest -Algorithm SHA256).Hash
                }
            }
            $db.Entries+=@($r)
            $index[$r.Key]=$r
        }
        function Restore-Value($r) {
            # Importar somente o valor salvo, nunca uma subarvore inteira.
            if ($r.Extra.File -notmatch ('^'+$guidPattern+'\.reg$')) { throw 'Nome de backup invalido' }
            $source=Join-Path $dir $r.Extra.File
            if ((Get-FileHash -LiteralPath $source).Hash -ne $r.Extra.Hash) { throw 'Arquivo .reg alterado' }
            if (!$r.Extra.Original -or $r.Name -eq 'DODownloadMode') {
                if (Test-Path -LiteralPath $r.Path) {
                    $k=Get-Item -LiteralPath $r.Path
                    try { $exists=$r.Name -in $k.GetValueNames() } finally { $k.Close() }
                    if ($exists) { Remove-ItemProperty -LiteralPath $r.Path -Name $r.Name }
                }
                return
            }
            $lines=[IO.File]::ReadAllLines($source)
            $header=$null
            for ($i=0;$i -lt $lines.Length;$i++) {
                if ($lines[$i].StartsWith('[')) {
                    if ($header) { break }
                    $header=$lines[$i]
                }
                if ($header -and $lines[$i].StartsWith(('"'+$r.Name+'"='),[StringComparison]::OrdinalIgnoreCase)) {
                    $slice=@($lines[0],'',$header,$lines[$i])
                    while ($lines[$i].EndsWith('\')) { $i++; $slice+=$lines[$i] }
                    $tmp=Join-Path $dir "$([guid]::NewGuid()).reg"
                    try {
                        [IO.File]::WriteAllLines($tmp,[string[]]$slice,[Text.Encoding]::Unicode)
                        [void](Native reg.exe @('import',$tmp))
                    } finally { if (Test-Path $tmp) { Remove-Item -LiteralPath $tmp } }
                    return
                }
            }
            throw "Valor ausente no .reg: $($r.Name)"
        }
        $restartNic=@{}
        function Change($r,[bool]$undo) {
            $value=$r.Want
            if ($undo) { $value=$r.Old }
            $path=$r.Path
            $name=$r.Name
            if ($r.Type -in 'NIC','PM','DNS') {
                $a=Get-NetAdapter -Physical | Where-Object { ([guid]$_.InterfaceGuid) -eq ([guid]$path) }
                if (!$a) { throw "Adaptador ausente: $path" }
            }
            switch ($r.Type) {
                Reg {
                    if ($undo) { Restore-Value $r; break }
                    if (!(Test-Path -LiteralPath $path)) { [void](New-Item -Path $path -Force) }
                    if ($r.Extra.Kind -eq 'Binary') { $value=[byte[]]$value }
                    Set-ItemProperty -LiteralPath $path -Name $name -Value $value -Type $r.Extra.Kind
                }
                Service {
                    Set-Service -Name $path -StartupType $value -ErrorAction Stop
                    $serviceEdit.Applied=$true
                    if ($undo -and $r.Extra.Delayed -and $value -eq 'Automatic') {
                        [void](Native sc.exe @('config',$path,'start=','delayed-auto'))
                    }
                    if ($value -eq 'Disabled') { Stop-Service -Name $path }
                    elseif ($undo -and $r.Extra.Running) { Start-Service -Name $path }
                }
                Task {
                    if ($value) { Enable-ScheduledTask -TaskPath $path -TaskName $name | Out-Null }
                    else { Disable-ScheduledTask -TaskPath $path -TaskName $name | Out-Null }
                }
                Plan { [void](Native powercfg.exe @('/setactive',$value)) }
                AC {
                    [void](Native powercfg.exe @('/setacvalueindex',$path,$r.Extra,$name,$value))
                    if ((CurrentPlan) -eq $path) { [void](Native powercfg.exe @('/setactive',$path)) }
                }
                DNS {
                    if ($undo) {
                        Set-DnsClientServerAddress -InterfaceIndex $a.ifIndex -ResetServerAddresses
                        $value=$r.Extra.Static
                    }
                    if ($value) { Set-DnsClientServerAddress -InterfaceIndex $a.ifIndex -ServerAddresses $value }
                }
                NIC {
                    Set-NetAdapterAdvancedProperty -Name $a.Name -RegistryKeyword $name -RegistryValue $value -NoRestart
                    $restartNic[$path]=$a.Name
                }
                PM {
                    $pm=Get-NetAdapterPowerManagement -Name $a.Name
                    $pm.AllowComputerToTurnOffDevice=if ($undo) { $value } else { 'Disabled' }
                    $pm | Set-NetAdapterPowerManagement -NoRestart
                    $restartNic[$path]=$a.Name
                }
                USB {
                    $hub=Get-CimInstance -Namespace root\wmi -ClassName MSPower_DeviceEnable | Where-Object InstanceName -eq $path
                    if (!$hub) { throw 'Hub USB ausente' }
                    $hub | Set-CimInstance -Property @{Enable=[bool]$value}
                }
                Trim { [void](Native fsutil.exe @('behavior','set','DisableDeleteNotify',$value)) }
                default { throw 'Tipo de ajuste desconhecido' }
            }
        }
        function Clear-Temporary {
            $counts=@{ Removed=0; Locked=0 }
            function Clean-Children($folder) {
                foreach ($item in Get-ChildItem -LiteralPath $folder -Force) {
                    if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint -or $item.Name -match 'D3DSCache|ShaderCache|DXCache|GLCache') { continue }
                    try {
                        if ($item.PSIsContainer) {
                            Clean-Children $item.FullName
                            [IO.Directory]::Delete($item.FullName,$false)
                        } else {
                            if ($item.FullName -eq $Data.ScriptPath) { continue }
                            [IO.File]::Delete($item.FullName)
                            $counts.Removed++
                        }
                    } catch { $counts.Locked++ }
                }
            }
            foreach ($folder in @($env:TEMP,'C:\Windows\Temp') | Sort-Object -Unique) {
                try {
                    $root=Get-Item -LiteralPath $folder
                    if (!$root.PSIsContainer -or $root.FullName -notmatch '\\(Temp|Tmp)(\\\d+)?$' -or
                        ($root.Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw 'Pasta temporaria insegura' }
                    Clean-Children $root.FullName
                } catch { Record Skip "$folder - $($_.Exception.Message)" }
            }
            Record OK "Temporarios removidos: $($counts.Removed)"
            if ($counts.Locked) { Record Skip "Em uso ou protegidos: $($counts.Locked)" }
        }
        function Undo-Games {
            try {
                foreach ($policy in @(Get-NetQosPolicy | Where-Object Name -like 'OPTManager_QoS_*')) {
                    Remove-NetQosPolicy -InputObject $policy -Confirm:$false
                    Record OK $policy.Name
                }
            } catch { Record Fail "QoS - $($_.Exception.Message)" }
            foreach ($game in @($db.CreatedLayers)) {
                try { Remove-Layer $game.Path } catch { Record Fail $_.Exception.Message }
            }
        }
        function Run-Changes {
            $current=@{}
            foreach ($item in $inventory) { $current[$item.Key]=$item }
            $undo=$Data.Mode -eq 'Undo'
            if ($undo) {
                $jobs=@($db.Entries | Where-Object { $_.Pending -and $_.Id -in $Data.Ids })
                [array]::Reverse($jobs)
            } else {
                foreach ($id in $Data.Ids) {
                    if ($id -notin $inventory.Id) { Record Skip "$id - sem alvo disponivel" }
                }
                $batch=[guid]::NewGuid().ToString()
                foreach ($row in $inventory) { Snapshot $row }
                foreach ($entry in $db.Entries) {
                    if ($entry.Type -eq 'Reg' -and $entry.Id -in $Data.Ids) {
                        $leaf=$entry.Extra.File
                        if ($leaf -notmatch ('^'+$guidPattern+'\.reg$') -or
                            (Get-FileHash -LiteralPath (Join-Path $dir $leaf)).Hash -ne $entry.Extra.Hash) {
                            throw "Backup original ausente ou alterado: $leaf"
                        }
                    }
                }
                Save-State
                Record OK 'Backup inicial preservado'
                if ($Data.Point) {
                    Publish-Progress 24 'Criando ponto de restauracao'
                    $engine=Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
                    $msg=& $engine -NoProfile -NonInteractive -Command $Data.Code
                    if ($LASTEXITCODE -ne 0) { throw "Ponto nao confirmado. Aplicacao cancelada. $msg" }
                    Record OK 'Ponto criado e verificado'
                }
                $jobs=@($inventory | Where-Object { $_.Id -in $Data.Ids })
            }
            $i=0
            foreach ($r in $jobs) {
                $i++
                $label="$($r.Id) $($r.Path) / $($r.Name)"
                Publish-Progress (30+55*$i/$jobs.Count) "$($r.Id)  $i / $($jobs.Count)"
                if (!$undo -and $r.Same) { Record Skip "$label - ja aplicado"; continue }
                $original=$index[$r.Key]

                if ($undo -and $r.Type -in 'Reg','Plan','Task') {
                    $now=$current[$r.Key]
                    if ($now -and $r.Name -ne 'DODownloadMode' -and
                        ($now.Old -join '|') -ceq ($r.Old -join '|') -and $now.Extra.Original -eq $r.Extra.Original) {
                        $original.Pending=$false
                        Save-State
                        Record Skip "$label - ja restaurado"
                        continue
                    }
                }
                $wasPending=$original.Pending
                $serviceEdit=@{Applied=$false}
                if (!$undo -and !$wasPending) { $original.Pending=$true; Save-State }
                try {
                    Change $r $undo
                    if ($r.Id -in '1.11','2.1','2.7','8.1') { $Shared.Reboot=$true }
                    if ($undo) { $original.Pending=$false; Save-State }
                    Record OK $label
                } catch {
                    $why=$_.Exception.Message
                    if ($r.Type -in 'Reg','Plan','Task' -and !$undo -and !$wasPending) { $original.Pending=$false; Save-State }
                    if ($r.Type -eq 'Service' -and !$undo -and !$wasPending -and !$serviceEdit.Applied) {
                        $original.Pending=$false
                        Save-State
                    }
                    $denied=$_.CategoryInfo.Category -eq 'PermissionDenied' -or $why -match 'denied|negad[oa]|0x80070005'
                    for ($cause=$_.Exception; $cause; $cause=$cause.InnerException) {
                        if ($cause -is [UnauthorizedAccessException] -or $cause.NativeErrorCode -eq 5 -or $cause.HResult -eq -2147024891) { $denied=$true }
                    }
                    if ($r.Id -eq '3.1' -and $r.Type -eq 'Service' -and $denied) {
                        Record Skip "$label - protegido"
                    } else { Record Fail "$label - $why" }
                }
            }
            foreach ($nic in $restartNic.Values) {
                try { Restart-NetAdapter -Name $nic -Confirm:$false } catch { Record Fail "$nic - $($_.Exception.Message)" }
            }
            if (!$undo -and '3.1' -in $Data.Ids) { Clear-Temporary }
            if ($undo -and $Data.GlobalUndo) {
                Undo-Startup
                try { Undo-Games } catch { Record Fail $_.Exception.Message }
            }
            if (!$jobs.Count) { Record Skip 'Nenhum ajuste automatico pendente' }
        }
        $lock=$null
        try {
            Publish-Progress 4 'Verificando configuracoes'
            if ($Data.Mode -eq 'Scan') {
                # Nao bloquear o diagnostico se o diretorio nao aceitar gravacao.
                Read-Games
                Read-Startup
                Read-Inventory
                Publish-State
            }
            if (!(Test-Path -LiteralPath $dir)) { [void](New-Item -ItemType Directory -Path $dir) }
            if ((Get-Item -LiteralPath $dir).Attributes -band [IO.FileAttributes]::ReparsePoint) { throw 'Backup em link recusado' }
            $sid=[Security.Principal.WindowsIdentity]::GetCurrent().User.Value
            Protect-Backup
            $lock=[IO.File]::Open((Join-Path $dir 'session.lock'),'OpenOrCreate','ReadWrite','None')
            if ($Data.Mode -eq 'Scan') {
                Semi-Result OK "Jogos: $($Shared.Games.Count) / Inicializacao: $($Shared.Startup.Count)"
                return
            }
            $index=@{}
            $db=[pscustomobject]@{Version=2; Owner=$sid; Computer=$env:COMPUTERNAME; Entries=@(); CreatedLayers=@()}
            $hasJournal=[IO.File]::Exists($file)
            if (!$hasJournal -and [IO.File]::Exists("$file.previous")) { throw 'Diario ausente. Preserve a pasta para recuperar o estado anterior.' }
            $loadFrom=if ($hasJournal) { $file } else { $snapshotFile }
            if ([IO.File]::Exists($loadFrom)) {
                $db=[IO.File]::ReadAllText($loadFrom) | ConvertFrom-Json
                if ($hasJournal -and $db.Entries.Count -and ![IO.File]::Exists($snapshotFile)) { throw 'Backup inicial ausente. Nenhum ajuste aplicado.' }
                if ($null -eq $db.Entries) { throw 'Backup sem inventario valido' }
                if ($db.Version -ne 2 -or $db.Owner -ne $sid -or $db.Computer -ne $env:COMPUTERNAME) { throw 'Backup de outro usuario, versao ou computador' }
                foreach ($row in $db.Entries) {
                    if (!$row.Key -or $index.ContainsKey($row.Key)) { throw 'Indice de backup invalido' }
                    $index[$row.Key]=$row
                }
                if ($hasJournal -and [IO.File]::Exists($snapshotFile)) {
                    $firstState=[IO.File]::ReadAllText($snapshotFile) | ConvertFrom-Json
                    if ($firstState.Owner -ne $sid -or $firstState.Computer -ne $env:COMPUTERNAME -or $firstState.Version -ne 2) { throw 'Snapshot original incompativel' }
                    foreach ($saved in $firstState.Entries) {
                        if (!$index.ContainsKey($saved.Key)) { throw "Item ausente no diario: $($saved.Key)" }
                        $saved.Pending=$index[$saved.Key].Pending
                        $index[$saved.Key]=$saved
                    }
                    $db.Entries=@(foreach ($row in $db.Entries) { $index[$row.Key] })
                }
            } elseif ($Data.Mode -eq 'Undo' -or [IO.File]::Exists("$snapshotFile.previous")) { throw 'Backup original ausente' }
            if ($Data.Mode -eq 'Semi') { Invoke-Semi; return }
            Read-Inventory
            if ($Data.Mode -ne 'Scan') {
                Record OK "$($Data.Mode) $($Data.Ids -join ', ')"
                Publish-Progress 14 'Preparando backup e reversao'
                Run-Changes
                Publish-Progress 93 'Conferindo resultados'
                Read-Inventory
            }
            Publish-State
            if ($Data.GlobalUndo) {
                Read-Games
                Read-Startup
                Semi-Result OK "Jogos: $($Shared.Games.Count) / Inicializacao: $($Shared.Startup.Count)"
            }
        } catch {
            Add-Result Fail $_.Exception.Message
            if ($lock -and $Data.Mode -ne 'Scan') { [IO.File]::AppendAllText($log,"$(Get-Date -Format o) [Fail] $_" + [Environment]::NewLine,$utf) }
        } finally { if ($lock) { $lock.Dispose() } }
    }

    $checks=@{}
    $badges=@{}
    function Select-OPTItems($ids) {
        foreach ($id in $catalog.Keys) { $checks[$id].IsChecked=($id -in $ids) }
    }
    function Start-Auto($mode,[string[]]$ids,[bool]$globalUndo=$false) {
        if ($state.Job) { return }
        if (!$ids.Count) { [void](Show-OPTDialog 'OPTManager' 'Selecione pelo menos um item.'); return }
        $point=$false
        $title='Verificando ajustes'
        if ($mode -eq 'Apply') {
            $title='Aplicando ajustes'
            $msg=''
            if ('3.1' -in $ids) { $msg+=" A limpeza de tempor&#225;rios &#233; irrevers&#237;vel. Feche os aplicativos antes de continuar." }
            if ('5.2' -in $ids) { $msg+=" A conex&#227;o Ethernet pode cair por alguns segundos." }
            if ('7.1' -in $ids) { $msg+=" Tarefas de atualiza&#231;&#227;o de terceiros poder&#227;o ser desativadas." }
            $result=Confirm-OPTApply -Count $ids.Count -Warnings (U $msg)
            if ($result.Button -ne 'Aplicar') { return }
            $point=$result.Checked
            if ('8.1' -in $ids) {
                $risk=Show-OPTDialog (U 'Integridade da Mem&#243;ria') (U 'Desativar a integridade da mem&#243;ria reduz a prote&#231;&#227;o baseada em virtualiza&#231;&#227;o (VBS) contra drivers maliciosos. Voc&#234; pode usar Reverter neste card. Continuar?') @('Sim','Cancelar') -Accent '#FF798D'
                if ($risk.Button -ne 'Sim') { return }
            }
        } elseif ($mode -eq 'Undo') {
            $title='Revertendo ajustes'
            $what=if ($globalUndo) { 'todos os ajustes registrados' } else { "o item $ids" }
            if ((Show-OPTDialog 'Reverter' "Restaurar $what para o estado original?" @('Reverter','Cancelar')).Button -ne 'Reverter') { return }
        }
        $argsAuto=@{ Mode=$mode; Ids=$ids; All=@($catalog.Keys); Point=$point; Code=$restoreCode.ToString()
            Dir=$BackupDir; Hardware=$state.Hardware; GlobalUndo=$globalUndo; ScriptPath=$LocalFile }
        Start-OPTTask $title $automatic $argsAuto -Quiet:($mode -eq 'Scan')
    }
    function New-AutoButton($label,$action) {
        $button=[Windows.Controls.Button]::new()
        $button.Content=U $label
        $button.Padding='9,8'
        $button.Margin='3'
        $button.Add_Click($action)
        $button
    }
    $autoPanel=[Windows.Controls.DockPanel]::new()
    $tools=[Windows.Controls.WrapPanel]::new()
    [Windows.Controls.DockPanel]::SetDock($tools,'Top')
    [void]$autoPanel.Children.Add($tools)
    [void]$tools.Children.Add((New-AutoButton 'Marcar Todas' { Select-OPTItems @($catalog.Keys) }))
    [void]$tools.Children.Add((New-AutoButton 'Desmarcar Todas' { Select-OPTItems @() }))
    [void]$tools.Children.Add((New-AutoButton 'Marcar Recomendadas' { Select-OPTItems $recommended }))
    $runButton=New-AutoButton 'Aplicar Selecionadas' {
        Start-Auto Apply @($catalog.Keys | Where-Object { $checks[$_].IsChecked })
    }
    $runButton.Background=$Window.FindResource('Spectrum')
    [void]$tools.Children.Add($runButton)
    $actions=@($tools.Children)
    $toolKeys='All','None','Recommended','Selected'
    for ($i=0;$i -lt $actions.Count;$i++) { Add-OPTButtonHelp $actions[$i] $helpText[$toolKeys[$i]] }
    $scroll=[Windows.Controls.ScrollViewer]::new()
    $scroll.VerticalScrollBarVisibility='Auto'
    $stack=[Windows.Controls.StackPanel]::new()
    $scroll.Content=$stack
    [void]$autoPanel.Children.Add($scroll)
    [void]$ui.AutoHost.Children.Add($autoPanel)
    $groups='','GPU','Windows e energia','Servi&#231;os e privacidade','Aplicativos e Windows Update','Rede','Multim&#237;dia','Tarefas agendadas','Sistema e perif&#233;ricos'
    $prev=0
    foreach ($id in $catalog.Keys) {
        $group=[int]$id.Substring(0,1)
        if ($group -ne $prev) {
            $heading=[Windows.Controls.TextBlock]::new()
            $heading.Text=U $groups[$group]
            $heading.Margin='6,14,0,5'
            $heading.Foreground='#00BFFF'
            $heading.FontSize=16
            $heading.FontWeight='SemiBold'
            [void]$stack.Children.Add($heading)
            $prev=$group
        }
        $card=[Windows.Controls.Border]::new()
        $card.Style=$Window.FindResource('Card')
        $row=[Windows.Controls.DockPanel]::new()
        $itemPanel=[Windows.Controls.StackPanel]::new()
        $card.Child=$itemPanel
        [void]$itemPanel.Children.Add($row)
        [void]$itemPanel.Children.Add((New-OPTExplanation $id))
        $badge=[Windows.Controls.TextBlock]::new()
        $badge.Text='Aguardando leitura'
        $badge.Foreground='#94A3B8'
        $badge.VerticalAlignment='Center'
        $badge.Margin='8,0,0,0'
        [Windows.Controls.DockPanel]::SetDock($badge,'Right')
        [void]$row.Children.Add($badge)
        $badges[$id]=$badge
        $back=New-AutoButton 'Reverter' { Start-Auto Undo @($this.Tag) }
        $back.Tag=$id
        [Windows.Controls.DockPanel]::SetDock($back,'Right')
        [void]$row.Children.Add($back)
        Add-OPTButtonHelp $back ("Restaura somente $id. "+$descriptions[$id][2])
        $checkBox=[Windows.Controls.CheckBox]::new()
        $checkBox.VerticalAlignment='Center'
        $checkBox.Foreground='#F8FAFC'
        $caption=[Windows.Controls.TextBlock]::new()
        $caption.Text=U (($id -replace 'W$','')+'   '+$catalog[$id])
        $caption.TextWrapping='Wrap'
        $checkBox.Content=$caption
        $checks[$id]=$checkBox
        [void]$row.Children.Add($checkBox)
        [void]$stack.Children.Add($card)
    }
    Select-OPTItems $recommended
    $ui.Apply.Add_Click({ Start-Auto Apply $recommended })
    $ui.Undo.Add_Click({ Start-Auto Undo @($catalog.Keys) $true })
    $ui.Apply.IsEnabled=$true
    $ui.Undo.IsEnabled=$true
    $ui.Apply.ToolTip=$null
    $ui.Undo.ToolTip=$null
    foreach ($key in 'Refresh','Apply','Undo','Folder','Restore') {
        Add-OPTButtonHelp $ui[$key] $helpText[$key]
    }
    function Finish-Auto($shared) {
        if ($shared.Auto) {
            foreach ($id in $catalog.Keys) {
                $badges[$id].Text=U $shared.Auto[$id]
                $badges[$id].Foreground=if ($shared.Auto[$id] -eq 'Aplicado') { '#00E676' } else { '#94A3B8' }
            }
        }
        if ($shared.Reboot) {
            $answer=Show-OPTDialog 'OPTManager' 'Reiniciar agora ou depois?' @('Agora','Depois')
            if ($answer.Button -eq 'Agora') {
                try { Restart-Computer -ErrorAction Stop } catch { [void](Show-OPTDialog 'OPTManager' $_.Exception.Message) }
            }
        }
        if ($shared.Hardware) { Start-Auto Scan @($catalog.Keys) }
    }


    # Etapa 3. Compartilha lock, diario, snapshot e runspace com a Etapa 2.
    $semiWorker = {
        $layers='HKCU:\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers'
        $flag='DISABLEDXMAXIMIZEDWINDOWEDMODE'
        $flagPattern='(?i)(?<!\S)DISABLEDXMAXIMIZEDWINDOWEDMODE(?!\S)'
        $prefix='OPTManager_QoS_'
        $taskName='PBO2 Tuner Undervolt'
        $missing=U 'O arquivo PBO2 tuner.exe n&#227;o foi encontrado. Verifique a extra&#231;&#227;o e o hist&#243;rico de prote&#231;&#227;o do Microsoft Defender. Se houver bloqueio, n&#227;o prossiga.'
        function Semi-Result($kind,$message) {
            if ($Data.Mode -eq 'Scan' -and $lock) {
                [IO.File]::AppendAllText($log,"$(Get-Date -Format o) [$kind] $message"+[Environment]::NewLine,$utf)
            }
            Record $kind $message
        }
        function Value-At($path,$name) {
            if (!(Test-Path -LiteralPath $path)) { return }
            $key=Get-Item -LiteralPath $path
            try { return ,$key.GetValue($name,$null,'DoNotExpandEnvironmentNames') }
            finally { $key.Close() }
        }
        function Put-Value($path,$name,$value,$type) {
            if ($null -eq $value) {
                if (Test-Path -LiteralPath $path) { Remove-ItemProperty -LiteralPath $path -Name $name }
                return
            }
            if (!(Test-Path -LiteralPath $path)) { [void](New-Item -Path $path -Force) }
            Set-ItemProperty -LiteralPath $path -Name $name -Type $type -Value $value
        }
        function Archive-Key($path) {
            $target=Join-Path $dir ("semi-$([guid]::NewGuid()).reg")
            if (Test-Path -LiteralPath $path) {
                [void](Native reg.exe @('export',$path.Replace(':\','\'),$target))
            } else {
                [IO.File]::WriteAllText($target,"Windows Registry Editor Version 5.00" + [Environment]::NewLine + "; Ausente: $path",[Text.Encoding]::Unicode)
            }
            [IO.Path]::GetFileName($target)
        }
        function Read-Games {
            $games=@()
            try {
                if (Test-Path -LiteralPath $layers) {
                    $key=Get-Item -LiteralPath $layers
                    try {
                        foreach ($path in $key.GetValueNames()) {
                            if ($path -notmatch '\.exe$' -or $key.GetValue($path) -notmatch $flagPattern) { continue }
                            $games+=[pscustomobject]@{Path=$path; Name=[IO.Path]::GetFileName($path); Layer=$true; Policy=$null}
                        }
                    } finally { $key.Close() }
                }
            } catch { Semi-Result Fail "Layers - $($_.Exception.Message)" }
            try {
                foreach ($q in Get-NetQosPolicy) {
                    if (!$q.Name.StartsWith($prefix,[StringComparison]::OrdinalIgnoreCase)) { continue }
                    $leaf=$q.Name.Substring($prefix.Length)
                    $matching=@($games | Where-Object Name -eq $leaf)
                    if ($matching.Count -eq 1) { $matching[0].Policy=$q.Name }
                    else { $games+=[pscustomobject]@{Path=$null;Name=$leaf;Layer=$false;Policy=$q.Name} }
                }
            } catch { Semi-Result Fail "QoS - $($_.Exception.Message)" }
            $Shared.Games=@($games | Sort-Object Name,Path)
        }
        function Apply-Game($p) {
            $path=$p.Path
            if ($path -notmatch '\.exe$' -or ![IO.File]::Exists($path)) { throw 'Selecione um executavel existente.' }
            $leaf=[IO.Path]::GetFileName($path)
            if ($p.Layer) {
                try {
                    $old=Value-At $layers $path
                    if ($old -match $flagPattern) { Semi-Result Skip "$leaf - 2.3 ja aplicado" }
                    else {
                        $value="~ $flag"
                        if ($old) { $value=$old.TrimEnd()+" $flag" }
                        $db.CreatedLayers=@($db.CreatedLayers | Where-Object Path -ne $path)
                        $db.CreatedLayers+=@([pscustomobject]@{Path=$path;Value=$value;Original=$old;Backup=(Archive-Key $layers)})
                        Save-State
                        Put-Value $layers $path $value String
                        Semi-Result OK "$leaf - 2.3"
                    }
                } catch { Semi-Result Fail "2.3 - $($_.Exception.Message)" }
            }
            if ($p.Qos) {
                $policy="$prefix$leaf"
                if (@(Get-NetQosPolicy | Where-Object Name -eq $policy).Count) {
                    Semi-Result Skip "$policy ja existe"
                } else {
                    if (![IO.File]::Exists($file)) { Save-State }
                    New-NetQosPolicy -Name $policy -AppPathNameMatchCondition $leaf -NetworkProfile All -IPProtocolMatchCondition Both -DSCPAction 46 | Out-Null
                    Semi-Result OK "$policy - DSCP 46"
                }
            }
        }
        function Remove-Layer($path) {
            $actual=Value-At $layers $path
            $saved=$db.CreatedLayers | Where-Object Path -eq $path | Select-Object -First 1
            if ($actual -match $flagPattern) {
                if ($saved -and $actual -ceq $saved.Value) { $left=$saved.Original }
                else {
                    $left=($actual -replace $flagPattern,'').Trim()
                    if ($left -in '','~') { $left=$null }
                }
                Put-Value $layers $path $left String
                Semi-Result OK "2.3 - removido de $path"
            }
            $db.CreatedLayers=@($db.CreatedLayers | Where-Object Path -ne $path)
            Save-State
        }
        function Remove-Game($game) {
            if ($game.Layer) {
                try { Remove-Layer $game.Path } catch { Semi-Result Fail $_.Exception.Message }
            }
            if ($game.Policy -and $game.Policy -eq "$prefix$($game.Name)") {
                $target=@(Get-NetQosPolicy | Where-Object Name -eq $game.Policy)
                if ($target.Count -eq 1) {
                    Remove-NetQosPolicy -InputObject $target[0] -Confirm:$false
                    Semi-Result OK "Removida: $($game.Policy)"
                } else { Semi-Result Skip "QoS ausente: $($game.Name)" }
            }
        }
        function Startup-Bytes([bool]$enabled) {
            $bytes=[byte[]]::new(12)
            $bytes[0]=if ($enabled) { 0x02 } else { 0x03 }
            return ,$bytes
        }
        function Read-Startup {
            $result=@()
            foreach ($src in @(
                @('HKCU:','Software','Run','Usuario'),
                @('HKLM:','SOFTWARE','Run','Computador'),
                @('HKLM:','SOFTWARE\WOW6432Node','Run','32 bits'),
                @('HKCU:','Startup','StartupFolder','Pasta pessoal'),
                @('HKLM:','CommonStartup','StartupFolder','Pasta comum')
            )) {
                try {
                    $hive,$source,$kind,$label=$src
                    $approval="$hive\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\$kind"
                    if ($kind -eq 'Run') {
                        $location="$hive\$source\Microsoft\Windows\CurrentVersion\Run"
                        if (!(Test-Path -LiteralPath $location)) { continue }
                        $key=Get-Item -LiteralPath $location
                        try { $names=$key.GetValueNames() } finally { $key.Close() }
                    } else {
                        $location=[Environment]::GetFolderPath([Environment+SpecialFolder]$source)
                        if (!$location -or !(Test-Path -LiteralPath $location)) { continue }
                        $names=@(Get-ChildItem -LiteralPath $location -File -Force | Where-Object Name -ne 'desktop.ini' | Select-Object -ExpandProperty Name)
                    }
                    foreach ($name in $names) {
                        if (!$name) { continue }
                        $bytes=Value-At $approval $name
                        $enabled=(!$bytes -or $bytes[0] -in 0,2,6)
                        $result+=[pscustomobject]@{Name=$name;Source=$label;Location=$location;Approval=$approval;Enabled=$enabled}
                    }
                } catch { Semi-Result Fail "$label - $($_.Exception.Message)" }
            }
            $Shared.Startup=@($result | Sort-Object Name,Source)
        }
        function Change-Startup($changes) {
            Read-Startup
            $done=@{}
            foreach ($item in $changes) {
                $key="$($item.Approval)|$($item.Name)"
                if ($done.ContainsKey($key)) { continue }
                $done[$key]=$true
                try {
                    $live=$Shared.Startup | Where-Object { $_.Name -eq $item.Name -and $_.Approval -eq $item.Approval } | Select-Object -First 1
                    if (!$live -or $live.Enabled -eq $item.Enabled) { Semi-Result Skip "$($item.Name) - sem mudanca"; continue }
                    if (!$db.PSObject.Properties['StartupOriginal']) { $db | Add-Member NoteProperty StartupOriginal @() }
                    if ($key -notin $db.StartupOriginal.Key) {
                        $old=Value-At $item.Approval $item.Name
                        $db.StartupOriginal+=@([pscustomobject]@{Key=$key;Name=$item.Name;Path=$item.Approval;Old=$old;Backup=(Archive-Key $item.Approval)})
                    }
                    $entry=$db.StartupOriginal | Where-Object Key -eq $key
                    $bytes=Startup-Bytes $item.Enabled
                    $entry | Add-Member NoteProperty Last $bytes -Force
                    Save-State
                    Put-Value $item.Approval $item.Name $bytes Binary
                    Semi-Result OK "$($item.Name) - ativo: $($item.Enabled)"
                } catch { Semi-Result Fail "$($item.Name) - $($_.Exception.Message)" }
            }
            if (!$changes.Count) { Semi-Result Skip 'Nenhuma mudanca na inicializacao' }
        }
        function Undo-Startup {
            foreach ($entry in $db.StartupOriginal) {
                try {
                    if (!$entry.Last) { continue }
                    $actual=Value-At $entry.Path $entry.Name
                    if (($actual -join ',') -ne ($entry.Last -join ',')) { Semi-Result Skip "$($entry.Name) - estado mudou"; continue }
                    $old=$null
                    if ($null -ne $entry.Old) { $old=[byte[]]$entry.Old }
                    Put-Value $entry.Path $entry.Name $old Binary
                    $entry.Last=$null
                    Save-State
                    Semi-Result OK "Restaurado: $($entry.Name)"
                } catch { Semi-Result Fail $_.Exception.Message }
            }
        }
        function Download-Tuner {
            [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12
            $shell='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders'
            $downloads=[Environment]::ExpandEnvironmentVariables([string](Value-At $shell '{374DE290-123F-4565-9164-39C4925E467B}'))
            if (!$downloads) { $downloads=Join-Path $env:USERPROFILE Downloads }
            [void][IO.Directory]::CreateDirectory($downloads)
            $zip=Join-Path $downloads 'PBO2-Tuner.zip'
            $i=0
            while (Test-Path -LiteralPath $zip) { $i++; $zip=Join-Path $downloads "PBO2-Tuner ($i).zip" }
            $part="$zip.$([guid]::NewGuid()).part"
            $ProgressPreference='SilentlyContinue'
            try {
                Invoke-WebRequest -UseBasicParsing -Uri 'https://github.com/GuizinWall/OPTManager/releases/download/assets/PBO2-Tuner.zip' -OutFile $part -TimeoutSec 150
                Add-Type -AssemblyName System.IO.Compression.FileSystem
                $archive=[IO.Compression.ZipFile]::OpenRead($part)
                try {
                    if ('PBO2 tuner.exe' -notin $archive.Entries.Name) { throw 'O ZIP recebido nao contem PBO2 tuner.exe.' }
                } finally { $archive.Dispose() }
                [IO.File]::Move($part,$zip)
                Semi-Result OK "Download: $zip"
                $Shared.Note=U 'Depois de baixar, clique com o bot&#227;o direito no arquivo .zip e selecione Extrair tudo...'
                Start-Process -FilePath (Join-Path $env:WINDIR explorer.exe) -ArgumentList ('/select,"{0}"' -f $zip)
            } finally { if (Test-Path -LiteralPath $part) { Remove-Item -LiteralPath $part } }
        }
        function Tuner-Arguments($offset,$cores) {
            if ("$offset" -notmatch '^-(?:[5-9]|[12]\d|30)$' -or [int]$cores -lt 1) { throw 'Confira os nucleos e o valor de -30 a -5.' }
            (@([string]$offset)*[int]$cores) -join ' '
        }
        function Tuner-Xml($path,$arguments,$user) {
            $command=[Security.SecurityElement]::Escape($path)
            $cwd=[Security.SecurityElement]::Escape([IO.Path]::GetDirectoryName($path))
            $query=[Security.SecurityElement]::Escape("<QueryList><Query Id='0' Path='System'><Select Path='System'>*[System[Provider[@Name='Microsoft-Windows-Power-Troubleshooter'] and (EventID=1)]]</Select></Query></QueryList>")
            @"
<Task version="1.4" xmlns="http://schemas.microsoft.com/windows/2004/02/mit/task">
 <RegistrationInfo><Author>OPTManager</Author></RegistrationInfo>
 <Triggers>
  <LogonTrigger><Enabled>true</Enabled><UserId>$user</UserId></LogonTrigger>
  <EventTrigger><Enabled>true</Enabled><Subscription>$query</Subscription></EventTrigger>
 </Triggers>
 <Principals><Principal id="Owner"><UserId>$user</UserId><LogonType>InteractiveToken</LogonType><RunLevel>HighestAvailable</RunLevel></Principal></Principals>
 <Settings><MultipleInstancesPolicy>IgnoreNew</MultipleInstancesPolicy><DisallowStartIfOnBatteries>false</DisallowStartIfOnBatteries><StopIfGoingOnBatteries>false</StopIfGoingOnBatteries><ExecutionTimeLimit>PT2M</ExecutionTimeLimit></Settings>
 <Actions Context="Owner"><Exec><Command>$command</Command><Arguments>$arguments</Arguments><WorkingDirectory>$cwd</WorkingDirectory></Exec></Actions>
</Task>
"@
        }
        function Apply-Tuner($p) {
            $exe=$p.Path
            if (![IO.File]::Exists($exe) -or [IO.Path]::GetFileName($exe) -ine 'PBO2 tuner.exe') { throw $missing }
            $cpu=Get-CimInstance Win32_Processor | Select-Object -First 1
            if ($cpu.Name -notmatch 'AMD.*Ryzen' -or $cpu.NumberOfCores -ne $Data.Hardware.NumberOfCores) { throw 'Atualize o hardware antes de continuar.' }
            if ($Data.Action -eq 'ResetPBO') {
                if ($cpu.NumberOfCores -lt 1) { throw 'Quantidade de nucleos invalida.' }
                $arguments=(@('0') * [int]$cpu.NumberOfCores) -join ' '
            } else { $arguments=Tuner-Arguments $p.Offset $cpu.NumberOfCores }
            if ($Data.Action -eq 'PBO') {
                $xml=Tuner-Xml $exe $arguments $sid
                $existing=Get-ScheduledTask -TaskPath '\' | Where-Object TaskName -eq $taskName
                if ($existing -and $existing.Author -ne 'OPTManager') { throw 'Existe uma tarefa de outra origem com este nome.' }
            }
            $process=Start-Process -FilePath $exe -WorkingDirectory ([IO.Path]::GetDirectoryName($exe)) -ArgumentList $arguments -PassThru
            if (!$process.WaitForExit(45000)) { throw 'O PBO2 Tuner nao confirmou a conclusao em 45 segundos. Confira o aplicativo.' }
            if ($process.ExitCode -ne 0) { throw "PBO2 Tuner: codigo $($process.ExitCode). Verifique possivel bloqueio do driver." }
            Semi-Result OK "PBO2 Tuner executado: $arguments"
            if ($Data.Action -ne 'PBO') { return }
            Register-ScheduledTask -TaskName $taskName -TaskPath '\' -Xml $xml -Force | Out-Null
            Semi-Result OK "Tarefa registrada: $taskName"
        }
        function Invoke-Semi {
            $p=$Data.Payload
            Publish-Progress 20 $Data.Action
            try {
                if ($Data.Action -in 'Download','PBO','OncePBO','ResetPBO','RemovePBO' -and $Data.Hardware.Platform -ne 'AM4') { throw 'Somente Ryzen AM4.' }
                switch ($Data.Action) {
                    Download { Download-Tuner }
                    PBO { Apply-Tuner $p }
                    OncePBO { Apply-Tuner $p }
                    { $_ -in 'RemovePBO','ResetPBO' } {
                        if ($Data.Action -eq 'ResetPBO') { Apply-Tuner $p }
                        $task=Get-ScheduledTask -TaskPath '\' | Where-Object TaskName -eq $taskName
                        if (!$task) { Semi-Result Skip 'Tarefa ausente' }
                        elseif ($task.Author -ne 'OPTManager') { throw 'A tarefa pertence a outro autor e foi preservada.' }
                        else {
                            Unregister-ScheduledTask -TaskName $taskName -TaskPath '\' -Confirm:$false
                            Semi-Result OK "Tarefa removida: $taskName"
                        }
                        if ($Data.Action -eq 'RemovePBO') {
                            $Shared.Note=U 'O valor atual foi mantido. Reinicie para voltar ao offset 0 ou use Reverter.'
                        } else { $Shared.Note=U 'Offset zero enviado. N&#227;o h&#225; tarefa do OPTManager ativa.' }
                    }
                    Game { Apply-Game $p }
                    RemoveGame { Remove-Game $p }
                    Startup { Change-Startup $p.Changes }
                    Refresh { Publish-Progress 55 'Lendo inicializacao' }
                    Notice { Semi-Result $p.Kind $p.Text }
                }
            } catch {
                $Shared.Note=$_.Exception.Message
                if ($Data.Action -in 'PBO','OncePBO','ResetPBO' -and ![IO.File]::Exists($p.Path)) { $Shared.Note=$missing }
                Semi-Result Fail $Shared.Note
            }
            Publish-Progress 85 'Atualizando listas'
            if ($Data.Action -in 'Game','RemoveGame') { Read-Games }
            if ($Data.Action -in 'Startup','Refresh') {
                Read-Startup
                if ($Data.Action -eq 'Refresh') { Semi-Result OK "Programas: $($Shared.Startup.Count)" }
            }
        }
    }
    # Injeta as funcoes locais no mesmo escopo do worker antes de iniciar o inventario.
    $automatic=[scriptblock]::Create($semiWorker.ToString()+[Environment]::NewLine+$automatic.ToString())
    $semiXml=@'
<ScrollViewer xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
 <StackPanel>
  <TextBlock FontSize="22" FontWeight="SemiBold" Margin="4,0,0,12" Foreground="#F8FAFC" Text="Otimiza&#231;&#245;es Semi-Autom&#225;ticas"/>
  <Border Style="{DynamicResource Card}">
   <StackPanel>
    <TextBlock Text="1.4   PBO2 Tuner  /  Ryzen AM4" FontSize="16" FontWeight="SemiBold" Foreground="#00BFFF"/>
    <TextBlock Name="Hint" Text="Detectando plataforma" TextWrapping="Wrap" Foreground="#94A3B8" Margin="0,7"/>
    <StackPanel Name="Tuner" Visibility="Collapsed">
     <WrapPanel>
      <TextBlock Foreground="#F8FAFC" VerticalAlignment="Center" Text="Offset de -30 a -5" Margin="0,0,10,0"/>
      <TextBox Name="Offset" Width="60" MaxLength="3" Background="#05070D" Foreground="#F8FAFC" BorderBrush="#253851" CaretBrush="#00BFFF" Padding="8,5" VerticalAlignment="Center"/>
      <Button Name="Download" Content="Baixar PBO2 Tuner (.zip)" Margin="8,3"/>
      <Button Name="Browse" Content="Selecionar PBO2 tuner.exe" Margin="0,3"/>
     </WrapPanel>
     <TextBlock Name="Exe" Foreground="#94A3B8" TextWrapping="Wrap" Margin="0,5"/>
     <WrapPanel>
      <Button Name="Once" Content="Apenas Aplicar" Margin="0,3,8,3"/>
      <Button Name="Install" Background="{DynamicResource Spectrum}" Content="Aplicar e Criar Tarefa" Margin="0,3,8,3"/>
      <Button Name="Uninstall" Content="Remover Tarefa" Margin="0,3"/>
      <Button Name="Reset" Content="Reverter" Margin="8,3,0,3"/>
     </WrapPanel>
    </StackPanel>
   </StackPanel>
  </Border>
  <Border Style="{DynamicResource Card}">
   <StackPanel>
    <TextBlock Text="2.3  /  4.3   Jogos Competitivos" FontSize="16" FontWeight="SemiBold" Foreground="#00BFFF"/>
    <WrapPanel Margin="0,9,0,4">
     <Button Name="Pick" Content="Selecionar .exe do jogo" Margin="0,0,8,0"/>
     <Button Name="Game" Content="Aplicar ao jogo" Background="{DynamicResource Spectrum}"/>
    </WrapPanel>
    <TextBlock Name="GamePath" TextWrapping="Wrap" Margin="0,3" Foreground="#94A3B8"/>
    <CheckBox Name="Layer" Foreground="#F8FAFC" Content="Desabilitar Otimiza&#231;&#245;es de Tela Inteira" Margin="0,6"/>
    <CheckBox Name="Qos" Foreground="#F8FAFC" Content="Prioridade de Rede QoS DSCP 46" Margin="0,2,0,9"/>
    <StackPanel Name="Games"/>
   </StackPanel>
  </Border>
  <Border Style="{DynamicResource Card}">
   <StackPanel>
    <TextBlock Text="8.5   Programas de Inicializa&#231;&#227;o" FontSize="16" FontWeight="SemiBold" Foreground="#00BFFF"/>
    <TextBlock Foreground="#94A3B8" TextWrapping="Wrap" Margin="0,6" Text="Marcado inicia com o Windows. Desmarque para desabilitar e clique em Aplicar."/>
    <WrapPanel Margin="0,5,0,9">
     <Button Name="Save" Content="Aplicar" Background="{DynamicResource Spectrum}" Margin="0,0,8,0"/>
     <Button Name="Refresh" Content="Atualizar Lista"/>
    </WrapPanel>
    <StackPanel Name="Startup"/>
   </StackPanel>
  </Border>
 </StackPanel>
</ScrollViewer>
'@
    $semiRoot=Read-OPTWindow $semiXml
    $semi=@{}
    foreach ($node in ([xml]$semiXml).SelectNodes('//*[@Name]')) {
        $controlName=$node.GetAttribute('Name')
        $semi[$controlName]=$semiRoot.FindName($controlName)
        if (!$semi[$controlName]) { throw "TabSemi: $controlName" }
    }
    [void]$ui.SemiHost.Children.Add($semiRoot)
    foreach ($key in 'Download','Browse','Once','Install','Uninstall','Reset','Pick','Game','Save','Refresh') {
        $tipKey=if ($key -eq 'Refresh') { 'Reload' } else { $key }
        Add-OPTButtonHelp $semi[$key] $helpText[$tipKey]
    }
    foreach ($key in 'Layer','Qos') {
        $parent=$semi[$key].Parent
        $parent.Children.Insert(($parent.Children.IndexOf($semi[$key])+1),(New-OPTExplanation $key))
    }
    [void]$semi.Tuner.Children.Add((New-OPTExplanation 'PBO'))
    $semi.Startup.Parent.Children.Insert(2,(New-OPTExplanation 'Startup'))
    function Start-Semi($action,$payload=@{}) {
        $options=@{Mode='Semi';Action=$action;Payload=$payload;Dir=$BackupDir;Hardware=$state.Hardware}
        Start-OPTTask (U 'Otimiza&#231;&#245;es Semi-Autom&#225;ticas') $automatic $options
    }
    function Semi-Notice($text,$kind='Skip',[switch]$Popup) {
        if ($Popup) { [void](Show-OPTDialog 'OPTManager' $text) }
        Start-Semi Notice @{Kind=$kind;Text=$text}
    }
    function Select-SemiFile([bool]$tuner) {
        try {
            $picker=[Microsoft.Win32.OpenFileDialog]::new()
            $picker.CheckFileExists=$true
            $picker.Filter=if ($tuner) { 'PBO2 tuner.exe|PBO2 tuner.exe' } else { 'Programas (*.exe)|*.exe' }
            if (!$picker.ShowDialog($Window)) { Semi-Notice 'Selecao cancelada'; return }
            if ($tuner) {
                if ($picker.SafeFileName -ine 'PBO2 tuner.exe') { Semi-Notice 'Selecione PBO2 tuner.exe.' -Popup; return }
                $semi.Exe.Text=$picker.FileName
            } else { $semi.GamePath.Text=$picker.FileName }
            Semi-Notice "Selecionado: $($picker.FileName)" OK
        } catch { Semi-Notice $_.Exception.Message Fail -Popup }
    }
    $semi.Browse.Add_Click({ Select-SemiFile $true })
    $semi.Pick.Add_Click({ Select-SemiFile $false })
    $semi.Download.Add_Click({
        $warning=U 'O Microsoft Defender pode sinalizar o WinRing0 como VulnerableDriver:WinNT/Winring0 mesmo em um programa leg&#237;timo. O driver tem uma vulnerabilidade conhecida. N&#227;o presuma falso positivo. Anti-cheats de kernel, como o FACEIT Anti-Cheat, podem sinalizar ou bloquear o driver. Mantenha as prote&#231;&#245;es ativas. Baixar o ZIP do reposit&#243;rio GuizinWall/OPTManager?'
        if ((Show-OPTDialog 'PBO2 Tuner / WinRing0' $warning @('Baixar','Cancelar') -Accent '#FF798D').Button -eq 'Baixar') { Start-Semi Download }
        else { Semi-Notice 'Download cancelado' }
    })
    function Confirm-TunerAction($action) {
        $path=$semi.Exe.Text
        $offset=if ($action -eq 'ResetPBO') { '0' } else { $semi.Offset.Text.Trim() }
        if (![IO.File]::Exists($path)) {
            Semi-Notice (U 'PBO2 tuner.exe n&#227;o encontrado. Selecione o arquivo extra&#237;do. Se ele desapareceu, consulte o hist&#243;rico de prote&#231;&#227;o do Microsoft Defender. N&#227;o prossiga se houver bloqueio.') -Popup
            return
        }
        if ($action -ne 'ResetPBO' -and $offset -notmatch '^-(?:[5-9]|[12]\d|30)$') { Semi-Notice 'Informe um inteiro de -30 a -5.' -Popup; return }
        $msg=U 'O undervolt pode causar instabilidade e perda de dados. O WinRing0 possui vulnerabilidade conhecida. Use somente um execut&#225;vel confi&#225;vel em uma pasta fixa protegida contra grava&#231;&#227;o por usu&#225;rios comuns.'
        $msg+=' '+(U $(switch ($action) {
            PBO { 'A tarefa ser&#225; executada com privil&#233;gios elevados ao entrar e ao retornar da suspens&#227;o, inclusive na bateria.' }
            OncePBO { $helpText.Once }
            ResetPBO { $helpText.Reset }
        }))
        $msg+="`n$path`nOffset: $offset / $($state.Hardware.NumberOfCores) cores"
        if ((Show-OPTDialog 'PBO2 Tuner' $msg @('Aplicar','Cancelar') -Accent '#FF798D').Button -eq 'Aplicar') {
            Start-Semi $action @{Path=$path;Offset=$offset}
        } else { Semi-Notice 'Undervolt cancelado' }
    }
    $semi.Once.Add_Click({ Confirm-TunerAction OncePBO })
    $semi.Install.Add_Click({ Confirm-TunerAction PBO })
    $semi.Reset.Add_Click({ Confirm-TunerAction ResetPBO })
    $semi.Uninstall.Add_Click({
        if ((Show-OPTDialog 'PBO2 Tuner' 'Remover a tarefa PBO2 Tuner Undervolt?' @('Remover','Cancelar')).Button -eq 'Remover') { Start-Semi RemovePBO }
        else { Semi-Notice 'Remocao cancelada' }
    })
    $semi.Game.Add_Click({
        if (!$semi.GamePath.Text -or !($semi.Layer.IsChecked -or $semi.Qos.IsChecked)) {
            Semi-Notice (U 'Selecione o execut&#225;vel e pelo menos uma op&#231;&#227;o.') -Popup
            return
        }
        Start-Semi Game @{Path=$semi.GamePath.Text;Layer=[bool]$semi.Layer.IsChecked;Qos=[bool]$semi.Qos.IsChecked}
    })
    $semi.Refresh.Add_Click({ Start-Semi Refresh })
    $semi.Save.Add_Click({
        $changes=@()
        foreach ($box in $semi.Startup.Children) {
            if ($box -isnot [Windows.Controls.CheckBox]) { continue }
            if ($box.IsChecked -ne $box.Tag.Enabled) {
                $changes+=@{Name=$box.Tag.Name;Approval=$box.Tag.Approval;Enabled=[bool]$box.IsChecked}
            }
        }
        Start-Semi Startup @{Changes=$changes}
    })
    function Semi-Line($text) {
        $line=[Windows.Controls.TextBlock]::new()
        $line.Text=$text
        $line.TextWrapping='Wrap'
        $line.Foreground='#CBD5E1'
        $line.VerticalAlignment='Center'
        $line.Margin='0,5'
        $line
    }
    function Finish-Semi($shared) {
        if ($shared.Hardware) {
            $semi.Tuner.Visibility='Collapsed'
            $semi.Hint.Text=switch ($shared.Hardware.Platform) {
                'AM4' { $semi.Tuner.Visibility='Visible'; U 'Ryzen AM4 detectado. O mesmo valor ser&#225; usado em todos os n&#250;cleos.' }
                'AM5' { U 'Ryzen AM5 detectado. Consulte o guia 1.5 em Otimiza&#231;&#245;es Manuais.' }
                'Intel Core' { U 'Intel Core detectado. Consulte o guia 1.4 em Otimiza&#231;&#245;es Manuais.' }
                default { U 'O PBO2 Tuner exige Ryzen AM4. Plataforma compat&#237;vel n&#227;o confirmada.' }
            }
        }
        if ($shared.ContainsKey('Games')) {
            $semi.Games.Children.Clear()
            foreach ($game in $shared.Games) {
                $row=[Windows.Controls.DockPanel]::new()
                $remove=New-AutoButton 'Remover' {
                    $g=$this.Tag
                    $msg="Remover os ajustes exibidos para $($g.Name)?"
                    if ($g.Policy) { $msg+=U ' A pol&#237;tica QoS vale para todos os programas com esse nome.' }
                    if ((Show-OPTDialog 'OPTManager' $msg @('Remover','Cancelar')).Button -eq 'Remover') { Start-Semi RemoveGame $g }
                    else { Semi-Notice 'Remocao cancelada' }
                }
                $remove.Tag=$game
                [Windows.Controls.DockPanel]::SetDock($remove,'Right')
                [void]$row.Children.Add($remove)
                Add-OPTButtonHelp $remove $helpText.Remove
                $label=$game.Name
                if ($game.Layer) { $label="$($game.Path)  /  2.3" }
                if ($game.Policy) { $label+='  /  QoS' }
                [void]$row.Children.Add((Semi-Line $label))
                [void]$semi.Games.Children.Add($row)
            }
            if (!$shared.Games.Count) { [void]$semi.Games.Children.Add((Semi-Line 'Nenhum jogo identificado.')) }
        }
        if ($shared.ContainsKey('Startup')) {
            $semi.Startup.Children.Clear()
            foreach ($entry in $shared.Startup) {
                $box=[Windows.Controls.CheckBox]::new()
                $box.Content=Semi-Line "$($entry.Name)  /  $($entry.Source)"
                $box.ToolTip=$entry.Location
                $box.VerticalContentAlignment='Center'
                $box.IsChecked=$entry.Enabled
                $box.Tag=$entry
                $box.Add_Click({
                    foreach ($peer in $semi.Startup.Children) {
                        if ($peer.Tag.Name -eq $this.Tag.Name -and $peer.Tag.Approval -eq $this.Tag.Approval) { $peer.IsChecked=$this.IsChecked }
                    }
                })
                [void]$semi.Startup.Children.Add($box)
            }
            if (!$shared.Startup.Count) { [void]$semi.Startup.Children.Add((Semi-Line 'Nenhum programa identificado.')) }
        }
        if ($shared.Note) { [void](Show-OPTDialog 'OPTManager' $shared.Note) }
    }

    # ETAPA 4 | TabManuais - substituir somente o marcador de insercao.
    $manualCatalog = @'
{
  "Cards": [
    {
      "Id": "1.1",
      "Title": "BIOS \u00b7 XMP, EXPO e DOCP",
      "Steps": [
        {
          "Text": "Reinicie o PC e pressione Delete ou F2 para entrar na BIOS da placa-m\u00e3e. V\u00e1 at\u00e9 a aba de configura\u00e7\u00e3o de mem\u00f3ria (ex: OC Tweaker / Ai Tweaker), localize DRAM Configuration > Load XMP / EXPO Setting e selecione o perfil Profile 1 (na frequ\u00eancia m\u00e1xima anunciada dos seus pentes, ex: 3200MHz, 3600MHz ou 6000MHz). Pressione F10 para salvar e sair.\n\nFrequ\u00eancia da RAM: Por padr\u00e3o de seguran\u00e7a JEDEC, toda mem\u00f3ria DDR4/DDR5 roda capada em frequ\u00eancias b\u00e1sicas (ex: 2133MHz ou 4800MHz) at\u00e9 que o perfil XMP/EXPO seja ativado.",
          "Video": false
        }
      ],
      "Impact": [
        {
          "Text": "Qual \u00e9 o impacto: Aumenta a taxa de FPS m\u00e9dio e principalmente os 1% Lows (estabilidade contra engasgos) em todos os jogos e acelera o carregamento de aplicativos.\n\nPor que acontece: Por padr\u00e3o de seguran\u00e7a JEDEC, toda mem\u00f3ria DDR4/DDR5 roda capada em frequ\u00eancias b\u00e1sicas (ex: 2133MHz ou 4800MHz) at\u00e9 que o perfil XMP/EXPO seja ativado. Em CPUs modernas, o barramento interno de comunica\u00e7\u00e3o entre n\u00facleos e o controlador de mem\u00f3ria sincronizam diretamente com a frequ\u00eancia da RAM; operar na velocidade m\u00e1xima elimina gargalos de largura de banda entre a mem\u00f3ria e o cache do processador.\n\nQuando avaliar o ajuste\nSe voc\u00ea instalar pentes de mem\u00f3ria de marcas/frequ\u00eancias diferentes no futuro ou se o controlador de mem\u00f3ria apresentar instabilidade (telas azuis com erro MEMORY_MANAGEMENT ou falha no boot), voltar para Auto resolve imediatamente.",
          "Video": false
        }
      ],
      "Undo": [
        {
          "Text": "Passo a passo: Entre na BIOS (Del / F2) > aba de mem\u00f3ria > Load XMP / EXPO Setting > mude para Auto e pressione F10.\n\nPor que voc\u00ea poderia querer reverter: Se voc\u00ea instalar pentes de mem\u00f3ria de marcas/frequ\u00eancias diferentes no futuro ou se o controlador de mem\u00f3ria apresentar instabilidade (telas azuis com erro MEMORY_MANAGEMENT ou falha no boot), voltar para Auto resolve imediatamente.",
          "Video": false
        }
      ]
    },
    {
      "Id": "1.2",
      "Title": "BIOS \u00b7 Above 4G Decoding e ReBAR",
      "Steps": [
        {
          "Text": "Na BIOS da placa-m\u00e3e, v\u00e1 na aba Advanced > PCI Configuration (ou PCI Subsystem Settings). Mude Above 4G Decoding para Enabled. Logo abaixo, a op\u00e7\u00e3o Re-Size BAR Support aparecer\u00e1 \u2014 mude-a para Enabled. (Nota: certifique-se de que o CSM (Compatibility Support Module) na aba Boot esteja Disabled). Salve com F10. Antes de desativar o CSM, confirme que o Windows j\u00e1 inicializa em UEFI. Se estiver em modo legado, interrompa esta etapa.\n\nConfirma\u00e7\u00e3o no driver (1.7)\nNo painel de controle da GPU (ex: Software AMD Adrenalin Alt + R > Desempenho > Ajustando, ou Informa\u00e7\u00f5es do Sistema no Painel NVIDIA), confirme que Smart Access Memory / Resizable BAR est\u00e1 ativo. Caso apare\u00e7a desativado/esmaecido, retorne ao passo 1.2 na BIOS.",
          "Video": false
        }
      ],
      "Impact": [
        {
          "Text": "Qual \u00e9 o impacto: Ganho gratuito de 5% a 15% de FPS em jogos modernos (especialmente em motores Vulkan e DirectX 12) e redu\u00e7\u00e3o de engasgos ao carregar texturas pesadas, sem perda alguma de qualidade visual.\n\nPor que acontece: Sem o Resizable BAR (chamado de Smart Access Memory em ecossistemas AMD), o processador s\u00f3 consegue acessar a VRAM da placa de v\u00eddeo em pequenos blocos de 256 MB por vez devido a uma limita\u00e7\u00e3o herdada da arquitetura antiga de 32 bits. Ativ\u00e1-lo abre uma via direta PCIe para CPUs modernas lerem e gravarem dados em toda a VRAM das GPUs modernas simultaneamente.\n\nQuando avaliar o ajuste\nEm rar\u00edssimos jogos antigos mal otimizados (DirectX 9/11 legados), o ReBAR/SAM ativo pode causar aloca\u00e7\u00e3o excessiva de VRAM ou leves engasgos pontuais \u2014 embora nesse caso voc\u00ea possa deslig\u00e1-lo apenas no painel do driver de v\u00eddeo sem precisar voltar na BIOS.",
          "Video": false
        }
      ],
      "Undo": [
        {
          "Text": "Passo a passo: Entre na BIOS > Advanced > PCI Configuration > mude Re-Size BAR Support para Disabled e salve (F10).\n\nPor que voc\u00ea poderia querer reverter: Em rar\u00edssimos jogos antigos mal otimizados (DirectX 9/11 legados), o ReBAR/SAM ativo pode causar aloca\u00e7\u00e3o excessiva de VRAM ou leves engasgos pontuais \u2014 embora nesse caso voc\u00ea possa deslig\u00e1-lo apenas no painel do driver de v\u00eddeo sem precisar voltar na BIOS.",
          "Video": false
        }
      ]
    },
    {
      "Id": "1.3",
      "Title": "BIOS \u00b7 Ventoinhas e bomba",
      "Steps": [
        {
          "Text": "Confira no manual da bomba se o modelo admite rota\u00e7\u00e3o fixa e qual \u00e9 o conector correto. Na BIOS da placa-m\u00e3e, abra a aba H/W Monitor (ou Q-Fan Control) > Fan Configuration:\n\n1. Localize o conector onde a bomba do Water Cooler est\u00e1 ligada (geralmente CPU_FAN2/WP ou AIO_PUMP) e configure como Water Pump ou modo Full Speed (100% constante de rota\u00e7\u00e3o).\n\n2. Nas ventoinhas do radiador/air cooler (CPU_FAN1) e gabinete (CHA_FAN), selecione Customize e ajuste uma curva progressiva vinculada \u00e0 temperatura da CPU (CPU Temperature) que atinja 80%\u2013100% ao chegar em 75\u00b0C\u201380\u00b0C. Salve com F10.\n\nPerfis de ventoinhas em H/W Monitor: CPU_FAN e CHA_FAN. Para a bomba do water cooler, a configura\u00e7\u00e3o indicada no guia \u00e9 Water Pump ou Full Speed.",
          "Video": false
        }
      ],
      "Impact": [
        {
          "Text": "Qual \u00e9 o impacto: Mant\u00e9m CPUs modernas abaixo da barreira t\u00e9rmica de 80\u00b0C\u201385\u00b0C, impedindo quedas de clock (thermal throttling / redu\u00e7\u00e3o de boost) durante sess\u00f5es longas e prolongando a vida \u00fatil da bomba do Water Cooler.\n\nPor que acontece: Processadores modernos de alta densidade t\u00e9rmica escalam suas frequ\u00eancias dinamicamente conforme a margem de temperatura dispon\u00edvel. Bombas de Water Cooler foram projetadas para trabalhar em fluxo cont\u00ednuo de 12V (100%); variar a voltagem da bomba conforme a temperatura gera desgaste prematuro no rotor e cria bolhas de ar que reduzem a troca t\u00e9rmica.\n\nQuando avaliar o ajuste\nN\u00e3o causa problemas t\u00e9cnicos, mas se voc\u00ea achar o ru\u00eddo das ventoinhas ou o zumbido da bomba em 100% inc\u00f4modo durante tarefas silenciosas \u00e0 noite, pode suavizar a curva ou baixar a bomba para ~80%\u201385%.",
          "Video": false
        }
      ],
      "Undo": [
        {
          "Text": "Passo a passo: Entre na BIOS > H/W Monitor > retorne os perfis de CPU_FAN e CHA_FAN para Standard Mode ou Silent Mode e pressione F10.\n\nPor que voc\u00ea poderia querer reverter: N\u00e3o causa problemas t\u00e9cnicos, mas se voc\u00ea achar o ru\u00eddo das ventoinhas ou o zumbido da bomba em 100% inc\u00f4modo durante tarefas silenciosas \u00e0 noite, pode suavizar a curva ou baixar a bomba para ~80%\u201385%.",
          "Video": false
        }
      ]
    },
    {
      "Id": "1.4",
      "Title": "Intel Core \u00b7 BIOS, XTU e ThrottleStop",
      "Steps": [
        {
          "Text": "Guia visual \u2014 Processadores Intel Core (12\u00aa, 13\u00aa, 14\u00aa Gera\u00e7\u00e3o e Core Ultra 200S).\n\nPara CPUs Intel, o ajuste deve ser feito manualmente na BIOS da placa-m\u00e3e (aba OC / Tweaker > CPU Core Voltage Offset > Adaptive / Offset Mode > sinal -) ou via utilit\u00e1rios dedicados como Intel Extreme Tuning Utility (XTU) / ThrottleStop, respeitando os limites de energia PL1/PL2 originais da Intel.\n\nModelos de refer\u00eancia do relat\u00f3rio\n12\u00aa Gera\u00e7\u00e3o (Alder Lake): Core i5-12400/F, 12600K/KF, Core i7-12700/K/KF, Core i9-12900K/KF/KS.\n13\u00aa Gera\u00e7\u00e3o (Raptor Lake): Core i5-13400/F, 13600K/KF, Core i7-13700/K/KF, Core i9-13900K/KF/KS.\n14\u00aa Gera\u00e7\u00e3o (Raptor Lake Refresh): Core i5-14400/F, 14600K/KF, Core i7-14700/K/KF, Core i9-14900K/KF/KS.\nS\u00e9rie Core Ultra 200S (Arrow Lake): Core Ultra 5 245K/KF, Core Ultra 7 265K/KF, Core Ultra 9 285K.",
          "Video": false
        }
      ],
      "Impact": [
        {
          "Text": "Qual \u00e9 o impacto: Reduz a temperatura do processador entre 10\u00b0C e 15\u00b0C sob carga, diminui o consumo el\u00e9trico e trava o clock boost m\u00e1ximo constante em todos os n\u00facleos durante jogos pesados, sem alterar a qualidade gr\u00e1fica.\n\nPor que acontece: De f\u00e1brica, as fabricantes enviam voltagem excessiva para garantir estabilidade em qualquer lote de sil\u00edcio. Reduzir a curva tens\u00e3o/frequ\u00eancia diminui a dissipa\u00e7\u00e3o t\u00e9rmica, impedindo que o algoritmo de boost atinja o limite de temperatura que reduziria os GHz.\n\nAviso de estabilidade\nEmbora o undervolt n\u00e3o cause danos f\u00edsicos ao processador, se a sua amostra de sil\u00edcio n\u00e3o suportar o valor escolhido (gerando telas azuis ou reinicializa\u00e7\u00f5es bruscas), essas reinicializa\u00e7\u00f5es inesperadas podem corromper arquivos do Windows. Caso ocorra qualquer reinicializa\u00e7\u00e3o, suavize o valor imediatamente.",
          "Video": false
        }
      ],
      "Undo": [
        {
          "Text": "Para Intel Core, retorne o offset para Auto / 0 na BIOS ou no XTU/ThrottleStop.\n\nPor que voc\u00ea poderia querer reverter (Aviso de estabilidade): Embora o undervolt n\u00e3o cause danos f\u00edsicos ao processador, se a sua amostra de sil\u00edcio n\u00e3o suportar o valor escolhido (gerando telas azuis ou reinicializa\u00e7\u00f5es bruscas), essas reinicializa\u00e7\u00f5es inesperadas podem corromper arquivos do Windows. Caso ocorra qualquer reinicializa\u00e7\u00e3o, suavize o valor imediatamente.",
          "Video": false
        }
      ]
    },
    {
      "Id": "1.5",
      "Title": "Ryzen AM5 \u00b7 Curve Optimizer",
      "Steps": [
        {
          "Text": "Ryzen AM5 \u2014 Ryzen 7000 (Zen 4 \u2014 AM5): Ryzen 5 7500F, 7600, 7600X, 7600X3D, Ryzen 7 7700, 7700X, 7800X3D, Ryzen 9 7900, 7900X, 7900X3D, 7950X, 7950X3D. Ryzen 9000 (Zen 5 \u2014 AM5): Ryzen 5 9600X, Ryzen 7 9700X, 9800X3D, Ryzen 9 9900X, 9900X3D, 9950X, 9950X3D.\n\nEm plataformas AMD Ryzen AM5 (Ryzen 7000 / 9000), o ajuste \u00e9 feito diretamente no firmware da placa-m\u00e3e sem necessidade de utilit\u00e1rios externos:\n\n1. Reinicie o PC e pressione Delete ou F2 para entrar na BIOS.\n\n2. Acesse a aba avan\u00e7ada de overclock da placa-m\u00e3e (Advanced > AMD Overclocking > aceite o aviso > Precision Boost Overdrive).\n\n3. Mude Precision Boost Overdrive de Auto para Advanced (mantenha PBO Limits em Auto para respeitar os limites t\u00e9rmicos e el\u00e9tricos originais de f\u00e1brica).\n\n4. Entre em Curve Optimizer:\n\n\u2022 Em Curve Optimizer, selecione All Cores.\n\n\u2022 Em All Core Curve Optimizer Sign, selecione Negative.\n\n\u2022 Em All Core Curve Optimizer Magnitude, digite a magnitude desejada (recomenda-se iniciar de forma conservadora, como 15 ou 20, e testar a estabilidade antes de tentar valores maiores).\n\n5. Pressione F10 para salvar e sair.\n\nQual \u00e9 o impacto: Reduz temperatura sob carga e permite que Ryzen 7000/9000 sustentem boosts mais altos sem depender de utilit\u00e1rios residentes no Windows.",
          "Video": false
        }
      ],
      "Impact": [
        {
          "Text": "Qual \u00e9 o impacto: Reduz significativamente a temperatura sob carga cont\u00ednua, melhora a efici\u00eancia energ\u00e9tica e permite que os processadores Ryzen 7000 e 9000 sustentem clocks de boost mais altos e est\u00e1veis em jogos sem perda de qualidade gr\u00e1fica.\n\nPor que acontece: As arquiteturas Zen 4 e Zen 5 operam buscando agressivamente o teto t\u00e9rmico de projeto para maximizar frequ\u00eancias. Aplicar uma curva negativa de tens\u00e3o diretamente no SMU via BIOS reduz o calor gerado por ciclo, ampliando a margem t\u00e9rmica para o algoritmo de boost manter os GHz elevados sem depender de softwares rodando no Windows.\n\nAviso de estabilidade\nEmbora n\u00e3o danifique fisicamente o processador, um valor negativo excessivo pode causar reinicializa\u00e7\u00f5es repentinas ou falhas em cargas leves/altern\u00e2ncia de n\u00facleos \u2014 e reinicializa\u00e7\u00f5es bruscas repetidas podem corromper arquivos do sistema operacional. Se notar qualquer instabilidade, reduza a magnitude (ex: de 20 para 10 ou 15) ou retorne para Auto.",
          "Video": false
        }
      ],
      "Undo": [
        {
          "Text": "Passo a passo: Reinicie e entre na BIOS (Del / F2) > Advanced > AMD Overclocking > Precision Boost Overdrive > retorne para Auto (ou mude Curve Optimizer para Disable) e salve com F10.\n\nPor que voc\u00ea poderia querer reverter (Aviso de estabilidade): Embora n\u00e3o danifique fisicamente o processador, um valor negativo excessivo pode causar reinicializa\u00e7\u00f5es repentinas ou falhas em cargas leves/altern\u00e2ncia de n\u00facleos \u2014 e reinicializa\u00e7\u00f5es bruscas repetidas podem corromper arquivos do sistema operacional. Se notar qualquer instabilidade, reduza a magnitude (ex: de 20 para 10 ou 15) ou retorne para Auto.",
          "Video": false
        }
      ]
    },
    {
      "Id": "1.6",
      "Title": "AMD Radeon \u00b7 Undervolt",
      "Steps": [
        {
          "Text": "A estabilidade varia por placa. Anote a tens\u00e3o original e teste cada passo em jogos diferentes. Volte ao padr\u00e3o se houver travamentos.\n\n1. Abra o Software AMD Adrenalin (Alt + R) > aba Desempenho > Ajustando.\n\n2. Em Controle de Ajuste, selecione Personalizado, ative Ajuste da GPU e depois ative Controle Avan\u00e7ado.\n\n3. Ajuste a tens\u00e3o conforme a gera\u00e7\u00e3o da sua placa AMD Radeon na tabela de faixas iniciais abaixo, clique em Aplicar Altera\u00e7\u00f5es e salve o backup em \u22ee > Exportar Perfil (.xml):\n\nRX 9000 (RDNA 4) \u2014 aplique inicialmente um offset de -20 mV a -40 mV. Faixa inicial mais segura (relatos de travamento em -50 mV em alguns jogos na RX 9070 / 9070 XT). Descer at\u00e9 -50 mV apenas se est\u00e1vel. Opcional: Power Limit em -10% .",
          "Video": false
        },
        {
          "Rows": [
            [
              "AMD Radeon",
              "Controle",
              "Redu\u00e7\u00e3o inicial",
              "Como testar"
            ],
            [
              "S\u00e9rie RX 6000 (RDNA 2) RX 6600 / 6650 XT / 6700 XT / 6750 XT",
              "Voltagem Absoluta (mV)",
              "-20 mV a -40 mV",
              "Subtraia do valor de f\u00e1brica. Exemplo com 1150 mV \u2192 1130 mV, depois 1110 mV se est\u00e1vel."
            ],
            [
              "S\u00e9rie RX 6000 High-End (RDNA 2) RX 6800 / 6800 XT / 6900 XT / 6950 XT",
              "Voltagem Absoluta (mV)",
              "-20 mV a -40 mV",
              "Subtraia do valor de f\u00e1brica. Exemplo com 1150 mV \u2192 1130 mV, depois 1110 mV se est\u00e1vel."
            ],
            [
              "S\u00e9rie RX 7000 (RDNA 3) RX 7600 / 7600 XT / 7700 XT / 7800 XT",
              "Voltagem Absoluta (mV)",
              "-20 mV a -40 mV",
              "Subtraia do valor de f\u00e1brica. Exemplo com 1150 mV \u2192 1130 mV, depois 1110 mV se est\u00e1vel."
            ],
            [
              "S\u00e9rie RX 7000 High-End (RDNA 3) RX 7900 GRE / 7900 XT / 7900 XTX",
              "Voltagem Absoluta (mV)",
              "-20 mV a -40 mV",
              "Subtraia do valor de f\u00e1brica. Exemplo com 1150 mV \u2192 1130 mV, depois 1110 mV se est\u00e1vel."
            ],
            [
              "S\u00e9rie RX 9000 (RDNA 4) RX 9060 / 9060 XT / 9070 / 9070 XT",
              "Voltage Offset (mV) (Deslocamento Negativo)",
              "-20 mV a -40 mV",
              "Comece em -20 mV. Teste estabilidade antes de avan\u00e7ar. H\u00e1 relatos de travamentos a -50 mV."
            ]
          ]
        }
      ],
      "Impact": [
        {
          "Text": "Qual \u00e9 o impacto: Reduz a temperatura do Hot Spot e da GPU, diminui a rota\u00e7\u00e3o/ru\u00eddo das ventoinhas e frequentemente entrega de 2% a 5% mais FPS est\u00e1veis sem comprometer 1 pixel da qualidade gr\u00e1fica.\n\nPor que acontece: As GPUs modernas operam por curva din\u00e2mica de pot\u00eancia/frequ\u00eancia. Ao baixar o teto de tens\u00e3o, o chip dissipa menos Watts para atingir a mesma frequ\u00eancia; sobrando margem dentro do limite de energia (TBP/TDP) da placa, o controlador interno sobe os MHz efetivos automaticamente.\n\nAviso de estabilidade\nEmbora o undervolt n\u00e3o queime nem danifique o chip gr\u00e1fico, se em algum jogo extremamente pesado a placa apresentar falha de driver (Driver Timeout) ou travar o sistema (reinicializa\u00e7\u00f5es bruscas podem corromper arquivos do Windows), significa que aquele motor gr\u00e1fico exige um pouco mais de tens\u00e3o no pico de carga \u2014 basta subir levemente a voltagem ou restaurar o padr\u00e3o.",
          "Video": false
        }
      ],
      "Undo": [
        {
          "Text": "Passo a passo: Abra o painel da GPU (Alt + R) > Desempenho > Ajustando > clique em Padr\u00e3o (Default) ou suba a voltagem em +15 a +25 mV.\n\nPor que voc\u00ea poderia querer reverter: Embora o undervolt n\u00e3o queime nem danifique o chip gr\u00e1fico, se em algum jogo extremamente pesado a placa apresentar falha de driver (Driver Timeout) ou travar o sistema (reinicializa\u00e7\u00f5es bruscas podem corromper arquivos do Windows), significa que aquele motor gr\u00e1fico exige um pouco mais de tens\u00e3o no pico de carga \u2014 basta subir levemente a voltagem ou restaurar o padr\u00e3o.",
          "Video": false
        }
      ]
    },
    {
      "Id": "1.7",
      "Title": "SAM e Resizable BAR",
      "Steps": [
        {
          "Text": "No painel de controle da GPU (ex: Software AMD Adrenalin Alt + R > Desempenho > Ajustando, ou Informa\u00e7\u00f5es do Sistema no Painel NVIDIA), confirme que Smart Access Memory / Resizable BAR est\u00e1 ativo. Caso apare\u00e7a desativado/esmaecido, retorne ao passo 1.2 na BIOS.\n\nSe estiver desativado, confira a configura\u00e7\u00e3o da BIOS (1.2).\nNa BIOS da placa-m\u00e3e, v\u00e1 na aba Advanced > PCI Configuration (ou PCI Subsystem Settings). Mude Above 4G Decoding para Enabled. Logo abaixo, mude Re-Size BAR Support para Enabled. (Certifique-se de que o CSM na aba Boot esteja Disabled). Salve com F10.",
          "Video": false
        }
      ],
      "Impact": [
        {
          "Text": "Qual \u00e9 o impacto: Confirma a ativa\u00e7\u00e3o no n\u00edvel do driver de v\u00eddeo para ganho direto de FPS (5%\u201315%) e menor lat\u00eancia de transfer\u00eancia de texturas entre RAM e VRAM.\n\nPor que acontece: O driver WDDM moderno habilita o mapeamento direto de endere\u00e7amento completo (BAR) do barramento PCIe 4.0/5.0 x16 entre CPUs modernas e GPUs modernas, eliminando c\u00f3pias intermedi\u00e1rias na mem\u00f3ria do sistema.\n\nQuando avaliar o ajuste\n\u00datil apenas para testar se algum jogo muito antigo ou aplicativo espec\u00edfico apresenta vazamento de VRAM ou engasgos incompat\u00edveis com o gerenciamento de mem\u00f3ria estendida.",
          "Video": false
        }
      ],
      "Undo": [
        {
          "Text": "Passo a passo: No painel da GPU > Desempenho > Ajustando > alterne a chave Smart Access Memory para Desativado (ou desative na BIOS).\n\nPor que voc\u00ea poderia querer reverter: \u00datil apenas para testar se algum jogo muito antigo ou aplicativo espec\u00edfico apresenta vazamento de VRAM ou engasgos incompat\u00edveis com o gerenciamento de mem\u00f3ria estendida.",
          "Video": false
        }
      ]
    },
    {
      "Id": "1.8",
      "Title": "Full RGB 4:4:4 e cor personalizada",
      "Steps": [
        {
          "Text": "Abra o painel da placa de v\u00eddeo (ex: AMD Adrenalin Alt + R > Jogos > Tela, ou Painel NVIDIA > Mudar resolu\u00e7\u00e3o):\n\n1. Mude Formato de Pixel / Intervalo din\u00e2mico de sa\u00edda para RGB 4:4:4 Pixel Format PC Standard (Full RGB / Completo). 2. (Opcional para cores mais vivas) Ative Cor Personalizada e ajuste a Satura\u00e7\u00e3o / Vibrance Digital para 105 a 110 (ou +5% a +10%).\n\nConex\u00f5es HDMI e escala de cores\n1. Win + I > Sistema > Tela > Exibi\u00e7\u00e3o avan\u00e7ada: selecione a taxa m\u00e1xima (144/165/240 Hz).\n\n2. Em Tela > Escala: ative corre\u00e7\u00e3o de aplicativos desfocados.\n\n3. Em HDR / Gerenciamento de cores: ative Auto HDR (se o monitor suportar) e ACM.",
          "Video": false
        }
      ],
      "Impact": [
        {
          "Text": "Qual \u00e9 o impacto: Elimina o aspecto \"lavado/acinzentado\" da tela, entregando pretos profundos, textos com contorno perfeitamente n\u00edtido e cores vibrantes sem consumir 0,1 de FPS.\n\nPor que acontece: Em conex\u00f5es HDMI, os drivers costumam assumir por padr\u00e3o o formato de TV (YCbCr 4:4:4 ou alcance limitado 16\u2013235), comprimindo os n\u00edveis de preto e branco. O modo RGB Full (0\u2013255) envia a gama completa de cores nativa para monitores de PC diretamente pelo controlador de sa\u00edda de v\u00eddeo.\n\nQuando avaliar o ajuste\nSe voc\u00ea ligar o PC em uma TV antiga que n\u00e3o suporte gama completa (onde \u00e1reas escuras ficariam excessivamente pretas perdendo detalhes nas sombras \u2014 \"black crush\") ou se precisar de fidelidade de cor estrita (sRGB 100%) para edi\u00e7\u00e3o profissional de fotos/v\u00eddeos sem satura\u00e7\u00e3o extra.",
          "Video": false
        }
      ],
      "Undo": [
        {
          "Text": "Passo a passo: Em Jogos > Tela, desative Cor Personalizada e retorne o Formato de Pixel para YCbCr 4:4:4 (ou Limitado).\n\nPor que voc\u00ea poderia querer reverter: Se voc\u00ea ligar o PC em uma TV antiga que n\u00e3o suporte gama completa (onde \u00e1reas escuras ficariam excessivamente pretas perdendo detalhes nas sombras \u2014 \"black crush\") ou se precisar de fidelidade de cor estrita (sRGB 100%) para edi\u00e7\u00e3o profissional de fotos/v\u00eddeos sem satura\u00e7\u00e3o extra.",
          "Video": false
        }
      ]
    },
    {
      "Id": "1.9",
      "Title": "Adrenalin \u00b7 Perfis por jogo",
      "Steps": [
        {
          "Text": "Abra o painel da GPU (ex: AMD Adrenalin Alt + R):\n\n1. Na aba global Jogos > Placa Gr\u00e1fica, deixe a configura\u00e7\u00e3o neutra do perfil Windows / Global para uso di\u00e1rio, \u00e1rea de trabalho e navegador.\n\n2. Na aba Jogos (onde ficam listados seus t\u00edtulos), clique em cada jogo individualmente e configure seu perfil personalizado conforme o estilo (Somente Desempenho para jogos competitivos ou Somente Qualidade para jogos de campanha):\n\nRegrasPr\u00e1ticas do AMD Fluid Motion Frames 2.1 (AFMF): Mantenha OFF no perfil global. Ligue ON apenas no perfil individual de jogos de campanha que n\u00e3o possuam Frame Generation nativo (nunca ative AFMF junto com FSR 3/4 Frame Generation nativo do jogo), garantindo que o jogo j\u00e1 rode a pelo menos 55\u201360 FPS base e mantendo o Radeon Anti-Lag ativado junto para compensar o atraso.",
          "Video": false
        },
        {
          "Rows": [
            [
              "Ajuste",
              "Windows / Global",
              "Competitivos",
              "Campanha"
            ],
            [
              "Experi\u00eancia de jogo",
              "Personalizado",
              "Personalizado",
              "Personalizado"
            ],
            [
              "Radeon\u2122 Super Resolution",
              "Desativado",
              "Desativado",
              "Desativado"
            ],
            [
              "AMD Fluid Motion Frames 2.1",
              "Desativado",
              "Desativado (lat\u00eancia)",
              "Desativado (ative s\u00f3 sem FG nativo, FPS base \u2265 55\u201360 + Anti-Lag)"
            ],
            [
              "Upscaling do AMD FSR",
              "Desativado",
              "Desativado",
              "Ativado"
            ],
            [
              "Radeon\u2122 Anti-Lag",
              "Desativado",
              "Ativado",
              "Desativado (ou Ativado se usar AFMF)*"
            ],
            [
              "Radeon\u2122 Boost / Chill",
              "Desativado",
              "Desativado",
              "Desativado"
            ],
            [
              "Radeon\u2122 Image Sharpening (RIS)",
              "Desativado",
              "Desativado",
              "Ativado (50\u201370%; zere nitidez TAA no jogo)"
            ],
            [
              "Radeon\u2122 Enhanced Sync",
              "Desativado",
              "Desativado",
              "Desativado"
            ],
            [
              "Aguardar atualiza\u00e7\u00e3o vertical (V-Sync)",
              "Desativado, a menos que o app especifique",
              "Sempre desativado",
              "Desativado, a menos que o app especifique"
            ],
            [
              "FRTC",
              "Desativado",
              "Desativado",
              "Desativado"
            ],
            [
              "Anti-aliasing / M\u00e9todo",
              "Usar app / Multiamostragem",
              "Usar app / Multiamostragem",
              "Usar app / Multiamostragem"
            ],
            [
              "Anti-aliasing morfol\u00f3gico",
              "Desativado",
              "Desativado",
              "Desativado"
            ],
            [
              "Filtragem anisotr\u00f3pica**",
              "Desativado",
              "Desativado",
              "Ativado \u2192 16x"
            ],
            [
              "Qualidade filtragem textura",
              "Padr\u00e3o",
              "Desempenho",
              "Qualidade (ou Alta)"
            ],
            [
              "Otimiza\u00e7\u00e3o formato superf\u00edcie",
              "Ativado",
              "Ativado",
              "Desativado"
            ],
            [
              "Modo de mosaicos (Tessellation)**",
              "AMD otimizado",
              "Substituir \u2192 Desativado (ou 8x)",
              "AMD otimizado (ou Usar app)"
            ],
            [
              "Buffer triplo OpenGL",
              "Desativado",
              "Desativado",
              "Desativado"
            ],
            [
              "Formato de pixel 10 bits",
              "Desativado",
              "Desativado",
              "Desativado (s\u00f3 10-bit + HDR)"
            ]
          ]
        },
        {
          "Text": "*Nota t\u00e9cnica: o Radeon Anti-Lag foi projetado justamente para cen\u00e1rios limitados por GPU (~99% de uso), mas deslig\u00e1-lo no driver em campanhas espec\u00edficas evita oscila\u00e7\u00f5es ocasionais de frametime. **Nota de API: Overrides de Filtragem Anisotr\u00f3pica 16x e Tessellation for\u00e7ados no driver costumam atuar em DirectX 9/11 e podem ser ignorados por jogos modernos em DirectX 12 e Vulkan (ajuste tamb\u00e9m dentro do jogo).",
          "Video": false
        }
      ],
      "Impact": [
        {
          "Text": "Qual \u00e9 o impacto: Automa\u00e7\u00e3o completa entre os tr\u00eas ambientes: o perfil neutro em Placa Gr\u00e1fica (Windows / Global) evita serrilhado ou borr\u00e3o em fontes do sistema e consumo desnecess\u00e1rio de energia na \u00e1rea de trabalho; nos jogos competitivos voc\u00ea obt\u00e9m o menor input lag poss\u00edvel, zero altera\u00e7\u00e3o din\u00e2mica de resolu\u00e7\u00e3o na mira e m\u00e1ximo FPS com CPUs e GPUs modernas; nos jogos de campanha voc\u00ea extrai nitidez m\u00e1xima em superf\u00edcies distantes (Filtragem Anisotr\u00f3pica 16x), relevo completo e imagem limpa sem o aspecto borrado do TAA.\n\nPor que acontece: Manter filtros 3D agressivos desligados na aba global impede interfer\u00eancias em aplicativos leves e navegadores. Nos competitivos, o Anti-Lag sincroniza o ritmo de envio da CPU com a GPU para eliminar filas de quadros pr\u00e9-renderizados, enquanto deslig\u00e1-lo em campanhas espec\u00edficas pode evitar oscila\u00e7\u00f5es ocasionais de frametime. Nos jogos de hist\u00f3ria, o RIS somado \u00e0 Filtragem Anisotr\u00f3pica 16x e \u00e0 Otimiza\u00e7\u00e3o de formato de superf\u00edcie desativada preserva toda a precis\u00e3o original das texturas sem custo relevante para placas modernas.\n\n*Nota t\u00e9cnica: o Radeon Anti-Lag foi projetado justamente para cen\u00e1rios limitados por GPU (~99% de uso), mas deslig\u00e1-lo no driver em campanhas espec\u00edficas evita oscila\u00e7\u00f5es ocasionais de frametime.\n\n**Nota de API: Overrides de Filtragem Anisotr\u00f3pica 16x e Tessellation for\u00e7ados no driver costumam atuar em DirectX 9/11 e podem ser ignorados por jogos modernos em DirectX 12 e Vulkan (ajuste tamb\u00e9m dentro do jogo).\n\nQuando avaliar o ajuste\nSe voc\u00ea notar serrilhado excessivo ou cintila\u00e7\u00e3o (\"shimmering\") na vegeta\u00e7\u00e3o/cabelos com o RIS ativado (caso esque\u00e7a de zerar a nitidez TAA dentro do jogo), ou se algum jogo antigo em OpenGL precisar de Buffer Triplo com V-Sync.",
          "Video": false
        }
      ],
      "Undo": [
        {
          "Text": "Passo a passo: Abra o painel da GPU > Jogos > clique no jogo desejado (ou na aba Placa Gr\u00e1fica) > role at\u00e9 o final e clique em Redefinir configura\u00e7\u00f5es (ou Restaurar).\n\nPor que voc\u00ea poderia querer reverter: Se voc\u00ea notar serrilhado excessivo ou cintila\u00e7\u00e3o (\"shimmering\") na vegeta\u00e7\u00e3o/cabelos com o RIS ativado (caso esque\u00e7a de zerar a nitidez TAA dentro do jogo), ou se algum jogo antigo em OpenGL precisar de Buffer Triplo com V-Sync.",
          "Video": false
        }
      ]
    },
    {
      "Id": "1.10",
      "Title": "Sobreposi\u00e7\u00e3o e replay instant\u00e2neo",
      "Steps": [
        {
          "Text": "1. No painel da placa de v\u00eddeo (ex: AMD Adrenalin Alt + R), clique na Engrenagem (Configura\u00e7\u00f5es) no canto superior direito > aba Prefer\u00eancias > desative Sobreposi\u00e7\u00e3o no Jogo (In-Game Overlay).\n\n2. V\u00e1 na aba superior Gravar e Transmitir > Configura\u00e7\u00f5es > deixe Repeti\u00e7\u00e3o Instant\u00e2nea (Instant Replay) e GIF Instant\u00e2neo em Desativado.\n\nCapturas no Windows (2.4)\n1. Pressione Win + I > Jogos.\n\n2. Desative a abertura do Game Bar pelo controle e desative Gravar o que aconteceu (capturas cont\u00ednuas em 2\u00ba plano).\n\n3. Mantenha o Modo de Jogo em Ativado.",
          "Video": false
        }
      ],
      "Impact": [
        {
          "Text": "Qual \u00e9 o impacto: Libera mem\u00f3ria VRAM e RAM reservadas para buffer de v\u00eddeo, evita escritas cont\u00ednuas no SSD NVMe e impede que atalhos como Alt + R ou Alt + Z abram menus acidentais durante partidas.\n\nPor que acontece: Com a Repeti\u00e7\u00e3o Instant\u00e2nea ligada, os blocos codificadores de m\u00eddia (VCN / NVENC) das GPUs modernas permanecem gravando continuamente em um buffer circular na mem\u00f3ria, al\u00e9m de a camada de overlay interceptar a fila de renderiza\u00e7\u00e3o DirectX/Vulkan do jogo.\n\nQuando avaliar o ajuste\nSem a Sobreposi\u00e7\u00e3o no Jogo, voc\u00ea n\u00e3o poder\u00e1 abrir o painel do driver ou a contagem de FPS na tela (Ctrl + Shift + O / Alt + R) por cima do jogo sem dar Alt+Tab.",
          "Video": false
        }
      ],
      "Undo": [
        {
          "Text": "Passo a passo: Abra o painel da GPU > Engrenagem > Prefer\u00eancias > reative Sobreposi\u00e7\u00e3o no Jogo e, se quiser salvar clipes retroativos, ative Repeti\u00e7\u00e3o Instant\u00e2nea em Gravar e Transmitir.\n\nPor que voc\u00ea poderia querer reverter: Sem a Sobreposi\u00e7\u00e3o no Jogo, voc\u00ea n\u00e3o poder\u00e1 abrir o painel do driver ou a contagem de FPS na tela (Ctrl + Shift + O / Alt + R) por cima do jogo sem dar Alt+Tab.",
          "Video": false
        }
      ]
    },
    {
      "Id": "1.12",
      "Title": "Adrenalin \u00b7 FreeSync e escala",
      "Steps": [
        {
          "Text": "1. Aba Tela (Alt + R > Jogos > Tela): Configure os par\u00e2metros globais para o Windows e personalize por jogo (na aba Jogos) conforme a tabela abaixo:\n\nAMD FreeSync \u2014 Desativado (se o FPS passar muito dos Hz do monitor) ou Otimizado para AMD (com trava de FPS 3 quadros abaixo dos Hz do monitor) nos jogos competitivos. Otimizado para AMD (mude para Ativado apenas se notar cortes na tela em algum jogo) nos jogos de campanha.",
          "Video": false
        },
        {
          "Rows": [
            [
              "Configura\u00e7\u00e3o (Aba Tela)",
              "Windows / Global",
              "Competitivos",
              "Campanha"
            ],
            [
              "AMD FreeSync",
              "Otimizado para AMD",
              "Desativado (FPS > Hz) ou Otimizado (-3 FPS)",
              "Otimizado para AMD"
            ],
            [
              "Escala de GPU",
              "Desativado",
              "Desativado (ative s\u00f3 p/ 4:3 esticado)",
              "Desativado"
            ],
            [
              "Modo de Escala",
              "Preservar propor\u00e7\u00e3o",
              "Painel inteiro (4:3) ou Preservar",
              "Preservar propor\u00e7\u00e3o"
            ],
            [
              "Escala Inteira",
              "Desativado",
              "Desativado",
              "Desativado (s\u00f3 pixel art 2D)"
            ]
          ]
        },
        {
          "Text": "2. Aba V\u00eddeo (Alt + R > V\u00eddeo): Em placas RX 7000 / RX 9000, ative AMD Video Upscale (Nitidez 50%).\n\n\nRessalva real de compatibilidade: n\u00e3o existe na s\u00e9rie RX 6000; o Google removeu a flag Media Foundation for Clear nas vers\u00f5es atuais do Chrome (fazendo o recurso falhar/n\u00e3o ativar no Chrome sem ajustes de backend DX11/ANGLE); e o Edge j\u00e1 traz upscaler pr\u00f3prio integrado. N\u00e3o h\u00e1 suporte nativo no Firefox.",
          "Video": true
        }
      ],
      "Impact": [
        {
          "Text": "Qual \u00e9 o impacto: Elimina cortes horizontais na imagem (screen tearing) sem o atraso do V-Sync tradicional, mant\u00e9m o menor tempo de resposta e Alt+Tab instant\u00e2neo nos competitivos.\n\nPor que acontece: O modo Otimizado para AMD segue estritamente o perfil certificado de f\u00e1brica do monitor (menor consumo e m\u00e1xima estabilidade), enquanto o modo Ativado for\u00e7a o VRR em monitores \"G-Sync Compatible\" sem selo oficial da AMD ou jogos antigos em janela. Manter a Escala de GPU desativada delega o trabalho ao chip nativo do monitor sem etapas extras no driver, a Escala Inteira multiplica pixels exatos (2x/3x) apenas em jogos retr\u00f4 2D sem borrar a pixel art.\n\nEm alguns monitores com painel VA ou OLED, o FreeSync/VRR pode causar leve cintila\u00e7\u00e3o de brilho (VRR flicker) em telas de carregamento escuras com FPS oscilante.",
          "Video": false
        },
        {
          "Text": "O AMD Video Upscale utiliza o pipeline de m\u00eddia moderno das arquiteturas RDNA 3 e RDNA 4 para aplicar reconstru\u00e7\u00e3o e nitidez direta nos players de v\u00eddeo acelerados por hardware compat\u00edveis.\n\nRessalva real de compatibilidade: n\u00e3o existe na s\u00e9rie RX 6000; o Google removeu a flag Media Foundation for Clear nas vers\u00f5es atuais do Chrome (fazendo o recurso falhar/n\u00e3o ativar no Chrome sem ajustes de backend DX11/ANGLE); e o Edge j\u00e1 traz upscaler pr\u00f3prio integrado. N\u00e3o h\u00e1 suporte nativo no Firefox.",
          "Video": true
        }
      ],
      "Undo": [
        {
          "Text": "Passo a passo: Em Jogos > Tela, mude AMD FreeSync para Desativado e mantenha Escala de GPU e Escala Inteira desativados.\n\nPor que voc\u00ea poderia querer reverter: Em alguns monitores com painel VA ou OLED, o FreeSync/VRR pode causar leve cintila\u00e7\u00e3o de brilho (VRR flicker) em telas de carregamento escuras com FPS oscilante.",
          "Video": false
        },
        {
          "Text": "Na aba V\u00eddeo, desative AMD Video Upscale se notar contornos artificiais em rostos ou legendas.",
          "Video": true
        }
      ]
    },
    {
      "Id": "2.2",
      "Title": "Tela \u00b7 Hz, escala DPI, HDR e ACM",
      "Steps": [
        {
          "Text": "1. Pressione Win + I > Sistema > Tela > Exibi\u00e7\u00e3o avan\u00e7ada e selecione a taxa m\u00e1xima de atualiza\u00e7\u00e3o do monitor (ex: 144 Hz, 165 Hz ou 240 Hz).\n\n2. Volte em Tela > Escala > ative Permitir que o Windows tente corrigir aplicativos para que n\u00e3o fiquem desfocados.\n\n3. Em Tela > HDR (se o monitor suportar) ative Auto HDR; em Gerenciamento de cores, ative Gerenciar automaticamente a cor dos aplicativos.\n\nFormato de pixel e intervalo din\u00e2mico (1.8)\n1. Em Alt + R > Jogos > Tela (ou Painel NVIDIA > Mudar resolu\u00e7\u00e3o), mude o Formato de Pixel para RGB 4:4:4 Pixel Format PC Standard (Full RGB / Completo). 2. (Opcional) Ative Cor Personalizada e ajuste Satura\u00e7\u00e3o / Vibrance Digital para 105 a 110 (+5% a +10%).",
          "Video": false
        }
      ],
      "Impact": [
        {
          "Text": "Qual \u00e9 o impacto: Garante que o monitor exiba todos os quadros reais gerados por GPUs modernas (reduzindo o tempo de quadro de 16,6 ms em 60Hz para 4,1 ms em 240Hz), impede que janelas de programas antigos fiquem borradas e melhora o alcance din\u00e2mico e precis\u00e3o de cores.\n\nPor que acontece: O Windows inicia por padr\u00e3o em 60Hz ap\u00f3s instala\u00e7\u00f5es limpas ou troca de cabos. O gerenciamento autom\u00e1tico de cores (ACM) do Windows 11 usa o pipeline de 10-bit/16-bit da GPU para mapear cores sRGB em monitores wide-gamut sem supersatura\u00e7\u00e3o artificial.\n\nQuando avaliar o ajuste\nSe o seu monitor tiver certificado HDR b\u00e1sico (HDR400 sem local dimming), ativar o HDR/Auto HDR no Windows pode deixar a \u00e1rea de trabalho lavada e com contraste fraco \u2014 nesse caso, desligue o HDR e use apenas o RGB Full 4:4:4 do painel da GPU.",
          "Video": false
        }
      ],
      "Undo": [
        {
          "Text": "Passo a passo: Em Win + I > Sistema > Tela, desative o HDR / Auto HDR e o Gerenciar automaticamente a cor dos aplicativos.\n\nPor que voc\u00ea poderia querer reverter: Se o seu monitor tiver certificado HDR b\u00e1sico (HDR400 sem local dimming), ativar o HDR/Auto HDR no Windows pode deixar a \u00e1rea de trabalho lavada e com contraste fraco \u2014 nesse caso, desligue o HDR e use apenas o RGB Full 4:4:4 do painel da GPU.",
          "Video": false
        }
      ]
    },
    {
      "Id": "2.5",
      "Title": "ClearType \u00b7 Calibra\u00e7\u00e3o de texto",
      "Steps": [
        {
          "Text": "1. Autom\u00e1tico (1-Clique): O script garante Ajustar para obter uma melhor apar\u00eancia (VisualFXSetting = 1), ativa Efeitos de transpar\u00eancia (EnableTransparency = 1) e ativa o suavizador de fontes (FontSmoothing = 2).\n\n2. Guia Visual (Manual + Atalho): Para calibrar o ClearType conforme a submatriz de pixels do seu monitor, clique no bot\u00e3o de atalho do aplicativo para abrir cttune.exe e avance at\u00e9 concluir.\n\n(Atalho individual): Clique no bot\u00e3o Abrir ClearType (cttune.exe) e conclua a calibra\u00e7\u00e3o das fontes.",
          "Video": false
        }
      ],
      "Impact": [
        {
          "Text": "Qual \u00e9 o impacto: Devolve toda a fluidez, sombras, efeito Mica/vidro e nitidez tipogr\u00e1fica do Windows 11 com 0% de perda de FPS nos jogos.\n\nPor que acontece: Esses efeitos controlam apenas a interface do desktop (DWM). Quando voc\u00ea entra em um jogo, o Windows suspende a composi\u00e7\u00e3o visual da \u00e1rea de trabalho; al\u00e9m disso, esses efeitos consomem menos de 150 MB de VRAM \u2014 algo irrelevante frente \u00e0 capacidade das GPUs modernas.\n\nQuando avaliar o ajuste\nQual \u00e9 o impacto: Preserva toda a est\u00e9tica Mica/transpar\u00eancias e nitidez do Windows 11 com 0% de perda de FPS nos jogos.",
          "Video": false
        }
      ],
      "Undo": [
        {
          "Text": "Abra novamente o assistente, desmarque Ativar ClearType ou refa\u00e7a a calibra\u00e7\u00e3o e conclua todas as telas. Se notar contornos coloridos, compare as amostras com a configura\u00e7\u00e3o anterior.\n\nPor que voc\u00ea poderia querer reverter: N\u00e3o causa problemas de desempenho, mas se voc\u00ea preferir que as pastas e janelas do Windows abram de forma \"seca\" e instant\u00e2nea sem a transi\u00e7\u00e3o suave de anima\u00e7\u00e3o, desativar as anima\u00e7\u00f5es cria essa sensa\u00e7\u00e3o visual.",
          "Video": false
        }
      ]
    },
    {
      "Id": "8.3",
      "Title": "\u00c1udio \u00b7 24 bits e 48 kHz",
      "Steps": [
        {
          "Text": "1. Clique no bot\u00e3o de atalho do aplicativo para abrir mmsys.cpl.\n\n2. Na aba Reprodu\u00e7\u00e3o, clique com o bot\u00e3o direito no seu Fone/Headset principal > Propriedades.\n\n3. V\u00e1 na aba Avan\u00e7ado: selecione 24 bits, 48000 Hz (Qualidade de Est\u00fadio) e desmarque Permitir que aplicativos assumam o controle exclusivo deste dispositivo.\n\n4. V\u00e1 na aba Som Espacial (e Aprimoramentos, se houver) e deixe em Desativado > OK.\n\nControle exclusivo e som espacial\nAbra mmsys.cpl > Reprodu\u00e7\u00e3o > Headset > Propriedades: em Avan\u00e7ado, selecione 24 bits, 48000 Hz e desmarque controle exclusivo. Em Som Espacial, deixe Desativado.",
          "Video": false
        }
      ],
      "Impact": [
        {
          "Text": "Qual \u00e9 o impacto: Reduz a lat\u00eancia do \u00e1udio (passos e tiros chegam sem atraso de processamento) e evita estalos/chiados ou uso desnecess\u00e1rio de CPU.\n\nPor que acontece: Os motores de \u00e1udio da maioria dos jogos s\u00e3o nativos em 48 kHz; taxas maiores exigem reamostragem em tempo real e efeitos espaciais atrasam e distorcem a dire\u00e7\u00e3o real do som est\u00e9reo.\n\nQuando avaliar o ajuste\nSe voc\u00ea utiliza DAWs profissionais em modo WASAPI Exclusivo ou prefere a simula\u00e7\u00e3o virtual surround ao assistir filmes.",
          "Video": false
        }
      ],
      "Undo": [
        {
          "Text": "Passo a passo: Abra mmsys.cpl > Propriedades do headset > marque novamente o controle exclusivo ou ative Windows Sonic para Fones de Ouvido.\n\nPor que voc\u00ea poderia querer reverter: Se voc\u00ea utiliza DAWs profissionais em modo WASAPI Exclusivo ou prefere a simula\u00e7\u00e3o virtual surround ao assistir filmes.",
          "Video": false
        }
      ]
    },
    {
      "Id": "8.4",
      "Title": "Mouse \u00b7 Polling Rate de 1000 Hz",
      "Steps": [
        {
          "Text": "Polling Rate de 1000 Hz (1 ms)\n\nLembrete exibido no app para o usu\u00e1rio abrir o software do pr\u00f3prio mouse (Logitech, Razer, etc.), definir o Polling Rate em 1000Hz (1 ms), salvar na mem\u00f3ria interna do mouse e fechar o software.\n\nAjustes complementares no Windows\n1. Autom\u00e1tico (1-Clique):\n\n\u2022 Mouse Windows: Velocidade exata em 6/11 (MouseSensitivity = \"10\") e acelera\u00e7\u00e3o desativada (MouseSpeed = \"0\", MouseThreshold1 = \"0\", MouseThreshold2 = \"0\").\n\n\u2022 Teclado: Intervalo de repeti\u00e7\u00e3o curto (KeyboardDelay = \"0\"), Taxa de repeti\u00e7\u00e3o r\u00e1pida (KeyboardSpeed = \"31\") e desativa\u00e7\u00e3o de Teclas de Ader\u00eancia, Altern\u00e2ncia e Filtro (incluindo atalho de 5x Shift).\n\n\u2022 Portas USB: Desativa a economia de energia nos dispositivos USB Root Hub / controladores.",
          "Video": false
        }
      ],
      "Impact": [
        {
          "Text": "Polling Rate de 1000 Hz (1 ms) no software do mouse, com o perfil salvo na mem\u00f3ria interna.\n\nAjustes de mouse, teclado e USB\nQual \u00e9 o impacto: Garante mira 1:1 consistente para mem\u00f3ria muscular, elimina atraso de resposta de teclas, evita minimiza\u00e7\u00f5es acidentais ao apertar Shift 5 vezes e impede micro-travadas no sensor do mouse sem fio ou chiados no headset USB.",
          "Video": false
        }
      ],
      "Undo": [
        {
          "Text": "Reabra o software do mouse, restaure a taxa anterior e salve o perfil. Se houver falhas de rastreamento ou consumo excessivo de bateria, compare com uma taxa menor.",
          "Video": false
        }
      ]
    },
    {
      "Id": "9.1",
      "Title": "ReShade, Lossless Scaling e Windhawk",
      "Steps": [
        {
          "Text": "\u2022 ReShade (Gratuito \u2014 Jogos Single-Player): Instale apontando para o execut\u00e1vel apenas de jogos offline/campanha para aplicar filtros leves de nitidez, contraste (Fake HDR) e curvas de cor.\n\n\u2022 Lossless Scaling (Steam \u2014 Jogos Antigos/Travados): Utilize os algoritmos LS1 ou FSR para dar nitidez e escala a jogos antigos que n\u00e3o possuem suporte nativo.\n\n\u2022 Windhawk (Gratuito \u2014 Interface do Windows): Mantenha os mods visuais leves (como Taskbar Styler / Start Menu Styler) ativos pelo servi\u00e7o WindhawkR* para efeito transl\u00facido na interface do Windows 11.\n\nPara jogos antigos sem suporte nativo, o item 9.2 tamb\u00e9m apresenta o Radeon Super Resolution (RSR) por perfil de jogo.",
          "Video": false
        }
      ],
      "Impact": [
        {
          "Text": "Qual \u00e9 o impacto: Permite personalizar a est\u00e9tica do Windows 11 e aprimorar a ilumina\u00e7\u00e3o/cores de jogos single-player sem afetar o desempenho competitivo.\n\nPor que acontece: O Windhawk injeta modifica\u00e7\u00f5es apenas nos processos da interface do Windows (explorer.exe), que ficam inativos durante jogos em tela cheia, enquanto o ReShade roda apenas nos execut\u00e1veis em que for instalado manualmente.\n\nQuando avaliar o ajuste\nNunca instale ReShade em jogos competitivos online, pois sistemas anti-cheat (EAC/BattlEye/Vanguard) bloqueiam a inje\u00e7\u00e3o de DLLs gr\u00e1ficas na renderiza\u00e7\u00e3o do jogo.",
          "Video": false
        }
      ],
      "Undo": [
        {
          "Text": "Passo a passo: No ReShade, execute o instalador novamente sobre o jogo e clique em Uninstall; no Lossless Scaling, encerre a escala e desative o perfil do jogo; no Windhawk, desative os mods ou desinstale o programa.\n\nPor que voc\u00ea poderia querer reverter (Aviso cr\u00edtico): Nunca instale ReShade em jogos competitivos online, pois sistemas anti-cheat (EAC/BattlEye/Vanguard) bloqueiam a inje\u00e7\u00e3o de DLLs gr\u00e1ficas na renderiza\u00e7\u00e3o do jogo.",
          "Video": false
        }
      ]
    },
    {
      "Id": "9.2",
      "Title": "Upscaling, AFMF 2.1 e nitidez",
      "Steps": [
        {
          "Text": "1. Regra de Ouro e Prioridade: Se o jogo rodar liso na resolu\u00e7\u00e3o nativa do seu monitor, mantenha todos os upscalers desligados para ter a imagem mais pura poss\u00edvel. Quando precisar de desempenho extra, priorize sempre o AMD FSR (ou NVIDIA DLSS / Intel XeSS) integrado dentro do menu do pr\u00f3prio jogo em vez de solu\u00e7\u00f5es via driver ou sistema operacional (o Auto SR nativo do Windows 11 funciona apenas em notebooks Copilot+ ARM com NPU dedicada e n\u00e3o se aplica a PCs gamer tradicionais).\n\n2. Escolha por Cen\u00e1rio de Uso:\n\nJogos antigos sem suporte no menu\nAtivar RSR no perfil individual do jogo no Adrenalin, colocar em Tela Cheia Exclusiva e baixar a resolu\u00e7\u00e3o no jogo.",
          "Video": false
        },
        {
          "Rows": [
            [
              "Cen\u00e1rio",
              "Melhor Tecnologia",
              "Recomendado",
              "Evitar"
            ],
            [
              "Campanha",
              "FSR 3.1/4 (ou DLSS/XeSS no jogo)",
              "Qualidade / Nativo AA + FG nativo (ou AFMF 2.1 \u2265 55\u201360 FPS + Anti-Lag)",
              "RSR (borra HUD)"
            ],
            [
              "Competitivos",
              "Nativo (ou FSR no jogo)",
              "Nativo + Anti-Lag",
              "Qualquer Frame Generation"
            ],
            [
              "Jogos Antigos",
              "RSR",
              "Perfil individual + Tela Cheia Exclusiva",
              "RSR global"
            ]
          ]
        },
        {
          "Text": "3. Regras Pr\u00e1ticas do AMD Fluid Motion Frames 2.1 (AFMF): Mantenha OFF no perfil global. Ligue ON apenas no perfil individual de jogos de campanha que n\u00e3o possuam Frame Generation nativo (nunca ative AFMF junto com FSR 3/4 Frame Generation nativo do jogo), garantindo que o jogo j\u00e1 rode a pelo menos 55\u201360 FPS base e mantendo o Radeon Anti-Lag ativado junto para compensar o atraso.\n\n4. Valores de Nitidez (Sharpening) sem Duplica\u00e7\u00e3o: Nunca some nitidez dentro do menu do jogo (FSR/TAA Sharpening) com o Radeon Image Sharpening (RIS) ativado no driver ao mesmo tempo \u2014 use apenas um deles conforme a resolu\u00e7\u00e3o do monitor:\n\nMonitor 1080p (Full HD) \u2014 Recupera detalhes perdidos quando a resolu\u00e7\u00e3o interna base \u00e9 menor (ex: 720p). Se surgirem halos brancos (oversharpening) ao redor de objetos/textos, baixe para 50% a 65% (0.50 a 0.65).\n\nMonitor 1440p (Quad HD) \u2014 Ponto de equil\u00edbrio ideal para manter texturas definidas sem criar serrilhado artificial.\n\nMonitor 4K (Ultra HD) \u2014 Alta densidade nativa de pixels exige apenas um toque leve para remover suavidade excessiva.",
          "Video": false
        },
        {
          "Rows": [
            [
              "Resolu\u00e7\u00e3o",
              "Nitidez (RIS / RSR)",
              "Equivalente no Jogo (FSR)"
            ],
            [
              "1080p",
              "75% a 80% (baixe p/ 50\u201365% se houver halos)",
              "0.75 a 0.80"
            ],
            [
              "1440p",
              "60% a 75%",
              "0.60 a 0.75"
            ],
            [
              "4K",
              "40% a 60%",
              "0.40 a 0.60"
            ],
            [
              "Video Upscale",
              "50% (Padr\u00e3o)",
              "N/A"
            ]
          ]
        }
      ],
      "Impact": [
        {
          "Text": "Qual \u00e9 o impacto: Aumenta drasticamente a taxa de quadros e a fluidez visual em campanhas pesadas preservando textos e menus cristalinos, mant\u00e9m a menor lat\u00eancia poss\u00edvel em jogos competitivos e evita artefatos granulados ou contornos brancos causados por excesso de nitidez.\n\nPor que acontece: O FSR/DLSS/XeSS integrado no jogo atua antes da renderiza\u00e7\u00e3o da interface (HUD/legendas) e utiliza vetores de movimento da engine para reconstruir detalhes com precis\u00e3o temporal, ao passo que o RSR escala o quadro inteiro j\u00e1 pronto (afetando textos). J\u00e1 respeitar o m\u00ednimo de 55\u201360 FPS base no AFMF garante que o interpolador tenha quadros reais suficientes para gerar quadros intermedi\u00e1rios sem sensa\u00e7\u00e3o de \"arrasto\" no mouse ou controle.\n\nQuando avaliar o ajuste\nSe o seu FPS nativo j\u00e1 estiver sobrando acima da taxa de atualiza\u00e7\u00e3o do monitor, se voc\u00ea sentir peso/atraso na c\u00e2mera ao usar gerador de quadros ou se notar granula\u00e7\u00e3o excessiva (oversharpening) em folhagens e cabelos.",
          "Video": false
        }
      ],
      "Undo": [
        {
          "Text": "Passo a passo: No menu gr\u00e1fico do jogo, mude o modo de FSR/DLSS para Desligado (ou Nativo AA) e desative o Frame Generation; no painel da GPU (Alt + R), certifique-se de que RSR, AFMF 2.1 e RIS estejam em Desativado.\n\nPor que voc\u00ea poderia querer reverter: Se o seu FPS nativo j\u00e1 estiver sobrando acima da taxa de atualiza\u00e7\u00e3o do monitor, se voc\u00ea sentir peso/atraso na c\u00e2mera ao usar gerador de quadros ou se notar granula\u00e7\u00e3o excessiva (oversharpening) em folhagens e cabelos.",
          "Video": false
        }
      ]
    }
  ],
  "Myths": [
    "Argumentos -LANPLAY e -LIMITCLIENTTICKS (n\u00e3o reduzem ping).",
    "Chaves TCPNoDelay e TcpAckFrequency (placebo para jogos UDP).",
    "netsh int tcp set global autotuninglevel=disabled (prejudica a velocidade de download).",
    "Comandos legados como chimney, ctcp, dca e rsc.",
    "Desativar IPv6 ou Teredo (pode prejudicar roteamento e chat Xbox).",
    "Plano oculto Ultimate Performance ou planos baixados de terceiros.",
    "Rodar MSI Afterburner junto com outro painel de controle de GPU, como o Adrenalin."
  ]
}
'@ | ConvertFrom-Json

    $manualState=@{ Filter=$false; Open=$null; Hardware=$null; Video=$false; Items=@{} }

    function New-ManualText([string]$Value,[string]$Color='#CBD5E1',[int]$Size=13) {
        $line=[Windows.Controls.TextBlock]::new()
        $line.Text=$Value
        $line.TextWrapping='Wrap'
        $line.Foreground=$Color
        $line.FontSize=$Size
        $line.Margin='0,4,0,6'
        $line
    }

    function Test-ManualGuide($id,$hw) {
        switch ($id) {
            '1.4' { return ($hw.Platform -eq 'Intel Core') }
            '1.5' { return ($hw.Platform -eq 'AM5') }
            { $_ -in '1.6','1.9','1.12' } {
                return [bool](@($hw.Dedicated | Where-Object { $_.Family -in 'RX 6000','RX 7000','RX 9000' }).Count)
            }
            '9.1' { return $false }
            default { return $true }
        }
    }

    function New-ManualTable($rows) {
        $grid=[Windows.Controls.Grid]::new()
        $grid.Margin='0,6,0,10'
        $cols=$rows[0].Count
        for ($col=0; $col -lt $cols; $col++) {
            $column=[Windows.Controls.ColumnDefinition]::new()
            $column.Width=[Windows.GridLength]::new(1,[Windows.GridUnitType]::Star)
            [void]$grid.ColumnDefinitions.Add($column)
        }
        $rowIndex=0
        foreach ($values in $rows) {
            if (!$manualState.Video -and $values[0] -match 'Video Upscale') { continue }
            $row=[Windows.Controls.RowDefinition]::new()
            $row.Height=[Windows.GridLength]::Auto
            [void]$grid.RowDefinitions.Add($row)
            for ($col=0; $col -lt $cols; $col++) {
                $cell=[Windows.Controls.Border]::new()
                $cell.Padding='7,3'
                $cell.Margin='0,0,1,1'
                $cell.Background=if (!$rowIndex) { '#142C43' } elseif ($rowIndex % 2) { '#101A2A' } else { '#0A101C' }
                $color=if (!$rowIndex) { '#00BFFF' } elseif (!$col) { '#F8FAFC' } else { '#CBD5E1' }
                $label=New-ManualText $values[$col] $color 12
                if (!$rowIndex -or !$col) { $label.FontWeight='SemiBold' }
                $cell.Child=$label
                [Windows.Controls.Grid]::SetColumn($cell,$col)
                [Windows.Controls.Grid]::SetRow($cell,$rowIndex)
                [void]$grid.Children.Add($cell)
            }
            $rowIndex++
        }
        $grid
    }

    function Close-ManualSection {
        $previous=$manualState.Open
        if (!$previous) { return }
        $previous.Panel.Children.Clear()
        $previous.Panel.Visibility='Collapsed'
        $previous.Button.ClearValue([Windows.Controls.Control]::BorderBrushProperty)
        $previous.Button.ClearValue([Windows.Controls.Control]::ForegroundProperty)
        $manualState.Open=$null
    }

    function Switch-ManualSection($button) {
        $same=($manualState.Open -and $manualState.Open.Button -eq $button)
        Close-ManualSection
        if ($same) { return }
        $tag=$button.Tag
        $panel=$tag.Panel
        foreach ($part in $tag.Parts) {
            if ($part.Video -and !$manualState.Video) { continue }
            if ($part.Rows) {
                [void]$panel.Children.Add((New-ManualTable $part.Rows))
            } elseif ($part.Text) {
                $color=if ($part.Video -or $part.Text.StartsWith('*Nota')) { '#80DFFF' } else { '#CBD5E1' }
                [void]$panel.Children.Add((New-ManualText $part.Text $color))
            }
        }
        $panel.Visibility='Visible'
        $button.BorderBrush='#00BFFF'
        $button.Foreground='#00BFFF'
        $manualState.Open=@{Button=$button; Panel=$panel}
        $button.BringIntoView()
    }

    function Update-ManualGuides {
        $hw=$state.Hardware
        $manualState.Hardware=$hw
        $manualState.Video=[bool](@($hw.Dedicated | Where-Object { $_.Family -in 'RX 7000','RX 9000' }).Count)
        Close-ManualSection
        $count=0
        foreach ($id in $manualState.Items.Keys) {
            $show=(!$manualState.Filter -or (Test-ManualGuide $id $hw))
            $manualState.Items[$id].Visibility=if ($show) { 'Visible' } else { 'Collapsed' }
            if ($show) { $count++ }
        }
        $manualCount.Text="$count / $($manualState.Items.Count)"
        $manualFilter.Content=if ($manualState.Filter) { 'Mostrar Todas' } else { 'Filtrar Recomendadas' }
        $manualScroll.ScrollToTop()
    }

    function Open-ManualShortcut([string]$Target) {
        try {
            switch ($Target) {
                'Display' { Start-Process 'ms-settings:display' }
                'Hz' { Start-Process 'ms-settings:display-advanced' }
                'Type' { Start-Process 'cttune.exe' }
                'Audio' { Start-Process 'mmsys.cpl' }
                'UEFI' {
                    $msg=U 'Salve seus arquivos. O PC ser&#225; reiniciado imediatamente para abrir o firmware UEFI. Continuar?'
                    $choice=Show-OPTDialog 'BIOS / UEFI' $msg @('Reiniciar','Cancelar') -Accent '#9333EA'
                    if ($choice.Button -ne 'Reiniciar') { return }
                    if ($state.Job) {
                        [void](Show-OPTDialog 'OPTManager' (U 'Aguarde o fim da opera&#231;&#227;o em andamento antes de reiniciar.'))
                        return
                    }
                    $shutdown=Join-Path $env:SystemRoot 'System32\shutdown.exe'
                    $result=& $shutdown /r /fw /t 0 2>&1
                    if ($LASTEXITCODE -ne 0) { throw "UEFI ($LASTEXITCODE) $result" }
                }
            }
        } catch { [void](Show-OPTDialog 'OPTManager' $_.Exception.Message) }
    }

    # A barra fica fora da grade bloqueada pelo worker, dentro da mesma TabManuais.
    $manualRoot=[Windows.Controls.DockPanel]::new()
    $manualTools=[Windows.Controls.StackPanel]::new()
    [Windows.Controls.DockPanel]::SetDock($manualTools,'Top')
    [void]$manualRoot.Children.Add($manualTools)
    $manualHeader=[Windows.Controls.DockPanel]::new()
    $manualHeader.Margin='4,0,4,7'
    $manualFilter=New-AutoButton 'Filtrar Recomendadas' {
        $manualState.Filter=!$manualState.Filter
        Update-ManualGuides
    }
    $manualFilter.Background=$Window.FindResource('Spectrum')
    [Windows.Controls.DockPanel]::SetDock($manualFilter,'Right')
    [void]$manualHeader.Children.Add($manualFilter)
    Add-OPTButtonHelp $manualFilter $helpText.Filter
    $manualCount=New-ManualText '' '#94A3B8' 12
    $manualCount.Margin='6,0,12,0'
    $manualCount.VerticalAlignment='Center'
    [Windows.Controls.DockPanel]::SetDock($manualCount,'Right')
    [void]$manualHeader.Children.Add($manualCount)
    $manualTitle=New-ManualText (U 'Otimiza&#231;&#245;es Manuais') '#F8FAFC' 21
    $manualTitle.FontWeight='SemiBold'
    [void]$manualHeader.Children.Add($manualTitle)
    [void]$manualTools.Children.Add($manualHeader)

    $manualLinks=[Collections.ArrayList]::new()
    $byGuide=@{'1.1'='UEFI';'1.2'='UEFI';'1.3'='UEFI';'1.5'='UEFI';'2.2'=@('Display','Hz');'2.5'='Type';'8.3'='Audio'}
    $shortcuts=[ordered]@{
        Display='Abrir Tela / Escala'
        Hz='Abrir Taxa de Atualiza&#231;&#227;o (Hz)'
        Type='Abrir ClearType'
        Audio='Abrir Som'
        UEFI='Reiniciar na BIOS/UEFI'
    }
    $guideActions=[Collections.ArrayList]::new()
    $manualScroll=[Windows.Controls.ScrollViewer]::new()
    $manualScroll.HorizontalScrollBarVisibility='Disabled'
    $manualScroll.VerticalScrollBarVisibility='Auto'
    $manualList=[Windows.Controls.StackPanel]::new()
    $manualScroll.Content=$manualList
    [void]$ui.ManualHost.Children.Add($manualScroll)
    $ui.TabManuais.Content=$null
    [void]$manualRoot.Children.Add($ui.ManualHost)
    $ui.TabManuais.Content=$manualRoot

    $sections=[ordered]@{Steps='O que fazer';Impact='Impacto Real';Undo='Como reverter?'}
    foreach ($guide in $manualCatalog.Cards) {
        $card=[Windows.Controls.Border]::new()
        $card.Style=$Window.FindResource('Card')
        $inside=[Windows.Controls.StackPanel]::new()
        $card.Child=$inside
        $heading=New-ManualText "$($guide.Id)    $($guide.Title)" '#F8FAFC' 15
        $heading.FontWeight='SemiBold'
        [void]$inside.Children.Add($heading)
        $buttons=[Windows.Controls.WrapPanel]::new()
        $panel=[Windows.Controls.StackPanel]::new()
        $panel.Margin='3,8,3,0'
        $panel.Visibility='Collapsed'
        foreach ($key in $sections.Keys) {
            $btn=New-AutoButton $sections[$key] { Switch-ManualSection $this }
            $btn.Tag=@{Panel=$panel;Parts=$guide.$key}
            $btn.Padding='10,5'
            [void]$buttons.Children.Add($btn)
            [void]$guideActions.Add($btn)
            $keyHelp=if ($key -eq 'Undo') { 'UndoGuide' } else { $key }
            Add-OPTButtonHelp $btn $helpText[$keyHelp]
        }
        [void]$inside.Children.Add($buttons)
        if ($byGuide.ContainsKey($guide.Id)) {
            $links=[Windows.Controls.WrapPanel]::new()
            foreach ($target in $byGuide[$guide.Id]) {
                $link=New-AutoButton $shortcuts[$target] { Open-ManualShortcut $this.Tag }
                $link.Tag=$target
                [void]$links.Children.Add($link)
                [void]$manualLinks.Add($link)
                Add-OPTButtonHelp $link $helpText[$target]
            }
            [void]$inside.Children.Add($links)
        }
        [void]$inside.Children.Add($panel)
        $manualState.Items[$guide.Id]=$card
        [void]$manualList.Children.Add($card)
    }

    # Secao 10: apenas texto, sem qualquer interpretacao de comandos.
    $mythCard=[Windows.Controls.Border]::new()
    $mythCard.Style=$Window.FindResource('Card')
    $mythCard.Background='#090E18'
    $mythList=[Windows.Controls.StackPanel]::new()
    $mythCard.Child=$mythList
    $mythPanel=[Windows.Controls.StackPanel]::new()
    $mythPanel.Visibility='Collapsed'
    $mythParts=@()
    foreach ($myth in $manualCatalog.Myths) {
        $mythParts+=@{Text="$($mythParts.Count+1).  $myth"}
    }
    $mythButton=New-AutoButton '10   O Que N&#195;O Fazer (Mitos Descartados)' { Switch-ManualSection $this }
    $mythButton.Tag=@{Panel=$mythPanel;Parts=$mythParts}
    $mythButton.Background='Transparent'
    $mythButton.FontSize=12
    [void]$mythList.Children.Add($mythButton)
    Add-OPTButtonHelp $mythButton $helpText.Myths
    [void]$mythList.Children.Add($mythPanel)
    [void]$manualList.Children.Add($mythCard)

    Update-ManualGuides

    if ($Check) {
        if ($ui.SemiHost.Children.Count -ne 1) { throw "TabSemi" }
        if ($checks.Count -ne 24 -or $recommended.Count -ne 21 -or $ui.AutoHost.Children.Count -ne 1) {
            throw 'Falha na montagem da aba automatica.'
        }
        if ($ui.Tabs.Items.Count -ne 4 -or $manualState.Items.Count -ne 17 -or
            $manualCatalog.Myths.Count -ne 7 -or $manualLinks.Count -ne 8 -or $guideActions.Count -ne 51 -or $descriptions.Count -ne 28 -or
            @($recommended | Where-Object { $_ -in '1.11','8.1','8.2W' }).Count) {
            throw 'Falha no inventario de abas, guias ou recomendacoes.'
        }
        $testDialog = Read-OPTWindow $dialogXml
        [void]$Window.FindResource([Windows.Controls.Button])
        $size=[Windows.Size]::new(960,720)
        [void]$Window.ApplyTemplate()
        [void]$ui.Tabs.ApplyTemplate()
        foreach ($tab in $ui.Tabs.Items) {
            $ui.Tabs.SelectedItem=$tab
            $Window.Measure($size)
            $Window.Arrange([Windows.Rect]::new(0,0,960,720))
            $Window.UpdateLayout()
        }
        $manualState.Video=$true
        foreach ($button in $guideActions) {
            Switch-ManualSection $button
            $button.Tag.Panel.Measure($size)
            Close-ManualSection
        }
        Switch-ManualSection $mythButton
        Close-ManualSection
        $testDialog.Measure($size)
        foreach ($work in @($detectHardware,$automatic,$manualPoint,$restoreCode)) {
            [void][scriptblock]::Create($workerBase.ToString()+[Environment]::NewLine+$work.ToString())
        }
        $testDialog.Close()
        $Window.Close()
        return 'OPTManager OK: 3 XAML, 4 abas, 24 ajustes, 17 guias e scripts internos.'
    }
    try {
        $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
        $principal = [Security.Principal.WindowsPrincipal]::new($identity)
        $admin = $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
        if (!$admin) {
            if ($LocalFile) {
                $choice = Show-OPTDialog 'OPTManager' 'Deseja reabrir o OPTManager como Administrador?' @('Sim',(U 'N&#227;o'))
                if ($choice.Button -eq 'Sim') {
                    $exe = if ($PSVersionTable.PSEdition -eq 'Core') { 'pwsh.exe' } else { 'powershell.exe' }
                    Start-Process -FilePath (Join-Path $PSHOME $exe) -Verb RunAs -ArgumentList ('-NoProfile -STA -File "{0}"' -f $LocalFile)
                }
            } else {
                [void](Show-OPTDialog 'OPTManager' 'Abra o PowerShell como Administrador e execute o comando novamente.')
            }
            return
        }
    } catch {
        [void](Show-OPTDialog 'Falha ao verificar ou solicitar acesso' $_.Exception.Message)
        return
    }




    try { [void]$Window.ShowDialog() } finally { $timer.Stop() }
}

# MyCommand.Path distingue arquivo real de texto passado a Invoke-Expression.
$optPath = if ($MyInvocation.MyCommand.Path -and $PSCommandPath) { $PSCommandPath } else { '' }
if ([Threading.Thread]::CurrentThread.GetApartmentState() -eq 'STA') {
    & $optEntry $optPath ([bool]$Verificar)
} else {
    $optSpace = [RunspaceFactory]::CreateRunspace()
    $optShell = [PowerShell]::Create()
    try {
        $optSpace.ApartmentState = 'STA'
        $optSpace.ThreadOptions = 'ReuseThread'
        $optSpace.Open()
        $optShell.Runspace = $optSpace
        [void]$optShell.AddScript($optEntry.ToString()).AddArgument($optPath).AddArgument([bool]$Verificar)
        $optShell.Invoke()
        if ($optShell.HadErrors) { throw $optShell.Streams.Error[0] }
    } finally {
        $optShell.Dispose()
        $optSpace.Dispose()
    }
}
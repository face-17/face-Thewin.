Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName System.Windows.Forms

[xml]$xaml = @"
<Window
    xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
    Name="window" Title="Game Optimizer" Height="450" Width="350"
    WindowStyle="None" AllowsTransparency="True" Background="Transparent"
    WindowStartupLocation="CenterScreen">
    <Window.Resources>
        <Style TargetType="CheckBox">
            <Setter Property="Foreground" Value="#E2E8F0"/>
            <Setter Property="FontSize" Value="14"/>
            <Setter Property="Margin" Value="0,8,0,8"/>
            <Setter Property="FontFamily" Value="Segoe UI"/>
        </Style>
    </Window.Resources>
    <Border Background="#1E1E2E" CornerRadius="15" BorderThickness="1" BorderBrush="#313244">
        <Grid Margin="25">
            <Grid.RowDefinitions>
                <RowDefinition Height="Auto"/>
                <RowDefinition Height="*"/>
                <RowDefinition Height="Auto"/>
                <RowDefinition Height="Auto"/>
                <RowDefinition Height="Auto"/>
            </Grid.RowDefinitions>
            <StackPanel Grid.Row="0" Margin="0,0,0,20" Background="Transparent" Name="HeaderPanel">
                <TextBlock Text="OPTIMIZER" Foreground="#89B4FA" FontSize="22" FontWeight="Bold" HorizontalAlignment="Center" FontFamily="Segoe UI"/>
                <TextBlock Text="Select options to boost performance" Foreground="#A6ADC8" FontSize="12" HorizontalAlignment="Center" Margin="0,5,0,0" FontFamily="Segoe UI"/>
            </StackPanel>
            <StackPanel Grid.Row="1" VerticalAlignment="Center">
                <CheckBox Name="cbTemp" Content="Clean Windows Temp" IsChecked="True"/>
                <CheckBox Name="cbFiveM" Content="Clear FiveM Cache" IsChecked="True"/>
                <CheckBox Name="cbDNS" Content="Flush DNS Cache" IsChecked="True"/>
                <CheckBox Name="cbFPS" Content="High Performance Plan" IsChecked="True"/>
            </StackPanel>
            <TextBlock Name="txtStatus" Grid.Row="2" Text=" By Face/Thewin " Foreground="#c524c5ff" FontSize="12" HorizontalAlignment="Center" Margin="0,15,0,0" Visibility="Visible" FontFamily="Segoe UI"/>
            <Button Name="btnRun" Grid.Row="3" Content="OPTIMIZE NOW" Height="45" Margin="0,15,0,15" Foreground="White" FontSize="15" FontWeight="Bold" BorderThickness="0" Cursor="Hand">
                <Button.Template>
                    <ControlTemplate TargetType="Button">
                        <Border x:Name="border" Background="#89B4FA" CornerRadius="8">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="border" Property="Background" Value="#74C7EC"/>
                            </Trigger>
                            <Trigger Property="IsPressed" Value="True">
                                <Setter TargetName="border" Property="Background" Value="#89DCEB"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Button.Template>
            </Button>
            <Button Name="btnClose" Grid.Row="4" Content="Close Application" Background="Transparent" Foreground="#F38BA8" BorderThickness="0" Cursor="Hand" HorizontalAlignment="Center">
                <Button.Template>
                    <ControlTemplate TargetType="Button">
                        <TextBlock Text="{TemplateBinding Content}" Foreground="{TemplateBinding Foreground}" HorizontalAlignment="Center" TextDecorations="Underline" FontFamily="Segoe UI"/>
                    </ControlTemplate>
                </Button.Template>
            </Button>
        </Grid>
    </Border>
</Window>
"@

$reader = (New-Object System.Xml.XmlNodeReader $xaml)
$window = [Windows.Markup.XamlReader]::Load($reader)

$cbTemp = $window.FindName("cbTemp")
$cbFiveM = $window.FindName("cbFiveM")
$cbDNS = $window.FindName("cbDNS")
$cbFPS = $window.FindName("cbFPS")
$btnRun = $window.FindName("btnRun")
$btnClose = $window.FindName("btnClose")
$txtStatus = $window.FindName("txtStatus")

# Make window draggable by clicking the background
$window.Add_MouseLeftButtonDown({
        $window.DragMove()
    })

$btnClose.Add_Click({
        $window.Close()
    })

$btnRun.Add_Click({
        $txtStatus.Text = "Running Optimization..."
        $txtStatus.Foreground = "#F9E2AF"
    
        # Needs to process UI update before running the heavy tasks
        [System.Windows.Forms.Application]::DoEvents() | Out-Null
        Start-Sleep -Milliseconds 100
    
        if ($cbTemp.IsChecked) {
            Remove-Item -Path "$env:TEMP\*" -Recurse -Force -ErrorAction SilentlyContinue
            Remove-Item -Path "$env:WINDIR\Temp\*" -Recurse -Force -ErrorAction SilentlyContinue
            Remove-Item -Path "$env:WINDIR\Prefetch\*" -Recurse -Force -ErrorAction SilentlyContinue
        }

        if ($cbFiveM.IsChecked) {
            $fivemPath = "$env:LocalAppData\FiveM\FiveM.app\data"
            if (Test-Path $fivemPath) {
                Remove-Item -Path "$fivemPath\cache\*" -Recurse -Force -ErrorAction SilentlyContinue
                Remove-Item -Path "$fivemPath\server-cache\*" -Recurse -Force -ErrorAction SilentlyContinue
                Remove-Item -Path "$fivemPath\server-cache-priv\*" -Recurse -Force -ErrorAction SilentlyContinue
                Remove-Item -Path "$fivemPath\nui-storage\*" -Recurse -Force -ErrorAction SilentlyContinue
            }
        }

        if ($cbDNS.IsChecked) {
            ipconfig /flushdns | Out-Null
        }

        if ($cbFPS.IsChecked) {
            powercfg -setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c | Out-Null
        }

        $txtStatus.Text = "Optimization Complete! ✓"
        $txtStatus.Foreground = "#A6E3A1"
    })

$window.ShowDialog() | Out-Null

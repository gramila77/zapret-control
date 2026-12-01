param([string]$ZapretFolder, [string]$RenderFolder, [string]$VerifyFile)
# Zapret Control by @gramila77
$systemDirectory = [Environment]::SystemDirectory
$env:Path = "$systemDirectory;$($env:SystemRoot);$systemDirectory\Wbem;$PSHOME"
$env:PSModulePath = Join-Path $PSHOME 'Modules'
$env:NoDefaultCurrentDirectoryInExePath = $null
$env:NO_UPDATE_CHECK = '1'
$mainMarkup = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Zapret Control" Width="1060" Height="760" MinWidth="855" MinHeight="600"
        WindowStartupLocation="CenterScreen" Background="#16101B" Foreground="#FFF4E3"
        FontFamily="Bahnschrift, Segoe UI" FontSize="15" UseLayoutRounding="True">
  <WindowChrome.WindowChrome>
    <WindowChrome CaptionHeight="39" ResizeBorderThickness="6" GlassFrameThickness="0" UseAeroCaptionButtons="False" />
  </WindowChrome.WindowChrome>
  <Window.Resources>
    <SolidColorBrush x:Key="Text" Color="#FFF4E3" />
    <SolidColorBrush x:Key="Muted" Color="#C8B9D1" />
    <SolidColorBrush x:Key="Accent" Color="#D9BDF4" />
    <SolidColorBrush x:Key="Mint" Color="#B176E8" />
    <Style TargetType="TextBlock">
      <Setter Property="Foreground" Value="{StaticResource Text}" />
    </Style>
    <Style x:Key="SecondaryText" TargetType="TextBlock">
      <Setter Property="Foreground" Value="{StaticResource Muted}" />
      <Setter Property="TextWrapping" Value="Wrap" />
      <Setter Property="LineHeight" Value="22" />
    </Style>
    <Style x:Key="Card" TargetType="Border">
      <Setter Property="Background" Value="#21172A" />
      <Setter Property="BorderBrush" Value="#413051" />
      <Setter Property="BorderThickness" Value="1" />
      <Setter Property="CornerRadius" Value="16" />
      <Setter Property="Padding" Value="20" />
      <Setter Property="Margin" Value="0,0,0,12" />
    </Style>
    <Style TargetType="Button">
      <Setter Property="Background" Value="#30223D" />
      <Setter Property="Foreground" Value="{StaticResource Text}" />
      <Setter Property="BorderBrush" Value="#4F3A62" />
      <Setter Property="BorderThickness" Value="1" />
      <Setter Property="Padding" Value="16,9" />
      <Setter Property="FontWeight" Value="SemiBold" />
      <Setter Property="MinHeight" Value="40" />
      <Setter Property="Cursor" Value="Hand" />
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="Surface" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}"
                    BorderThickness="{TemplateBinding BorderThickness}" Padding="{TemplateBinding Padding}" CornerRadius="9" RenderTransformOrigin="0.5,0.5">
              <Border.RenderTransform><ScaleTransform /></Border.RenderTransform>
              <ContentPresenter HorizontalAlignment="{TemplateBinding HorizontalContentAlignment}" VerticalAlignment="Center" RecognizesAccessKey="True" />
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Surface" Property="Opacity" Value="0.84" /></Trigger>
              <Trigger Property="IsPressed" Value="True"><Setter TargetName="Surface" Property="Opacity" Value="0.73" /><Setter TargetName="Surface" Property="RenderTransform"><Setter.Value><ScaleTransform ScaleX="0.97" ScaleY="0.97" /></Setter.Value></Setter></Trigger>
              <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="Surface" Property="BorderBrush" Value="#B984EA" /></Trigger>
              <Trigger Property="IsEnabled" Value="False"><Setter TargetName="Surface" Property="Opacity" Value="0.42" /></Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style x:Key="Nav" TargetType="Button" BasedOn="{StaticResource {x:Type Button}}">
      <Setter Property="Background" Value="Transparent" />
      <Setter Property="BorderBrush" Value="Transparent" />
      <Setter Property="Foreground" Value="{StaticResource Muted}" />
      <Setter Property="HorizontalContentAlignment" Value="Left" />
      <Setter Property="Margin" Value="0,0,0,5" />
      <Setter Property="Padding" Value="13,10" />
      <Setter Property="MinHeight" Value="44" />
    </Style>
    <Style TargetType="TextBox">
      <Setter Property="Background" Value="#1A1123" />
      <Setter Property="Foreground" Value="{StaticResource Text}" />
      <Setter Property="CaretBrush" Value="{StaticResource Text}" />
      <Setter Property="BorderBrush" Value="#5D4573" />
      <Setter Property="Padding" Value="10,7" />
      <Setter Property="MinHeight" Value="36" />
    </Style>
    <Style TargetType="ListBoxItem">
      <Setter Property="Foreground" Value="{StaticResource Text}" />
      <Setter Property="HorizontalContentAlignment" Value="Stretch" />
      <Setter Property="Padding" Value="14,10" />
      <Setter Property="Margin" Value="4,2" />
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="ListBoxItem">
            <Border x:Name="Item" Background="Transparent" BorderThickness="1" BorderBrush="Transparent" CornerRadius="8" Padding="{TemplateBinding Padding}">
              <ContentPresenter />
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Item" Property="Background" Value="#312040" /></Trigger>
              <Trigger Property="IsSelected" Value="True"><Setter TargetName="Item" Property="Background" Value="#39254B" /><Setter TargetName="Item" Property="BorderBrush" Value="#724E94" /></Trigger>
              <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="Item" Property="BorderBrush" Value="#B984EA" /></Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style TargetType="ScrollBar">
      <Setter Property="Width" Value="10" />
      <Setter Property="Background" Value="#1E1427" />
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="ScrollBar">
            <Track x:Name="PART_Track" IsDirectionReversed="True" Orientation="{TemplateBinding Orientation}">
              <Track.DecreaseRepeatButton><RepeatButton Command="ScrollBar.PageUpCommand" Opacity="0" Focusable="False" /></Track.DecreaseRepeatButton>
              <Track.IncreaseRepeatButton><RepeatButton Command="ScrollBar.PageDownCommand" Opacity="0" Focusable="False" /></Track.IncreaseRepeatButton>
              <Track.Thumb>
                <Thumb>
                  <Thumb.Template><ControlTemplate TargetType="Thumb"><Border Margin="2,0,0,0" CornerRadius="3" Background="#715987" /></ControlTemplate></Thumb.Template>
                </Thumb>
              </Track.Thumb>
            </Track>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style TargetType="ComboBoxItem">
      <Setter Property="Foreground" Value="{StaticResource Text}" />
      <Setter Property="Padding" Value="10,7" />
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="ComboBoxItem">
            <Border x:Name="Choice" Padding="{TemplateBinding Padding}" Background="Transparent" CornerRadius="5">
              <ContentPresenter />
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsHighlighted" Value="True"><Setter TargetName="Choice" Property="Background" Value="#422B57" /></Trigger>
              <Trigger Property="IsSelected" Value="True"><Setter TargetName="Choice" Property="Background" Value="#3E2951" /></Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style TargetType="ComboBox">
      <Setter Property="Foreground" Value="{StaticResource Text}" />
      <Setter Property="Background" Value="#1A1123" />
      <Setter Property="BorderBrush" Value="#5D4573" />
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="ComboBox">
            <Grid>
              <ToggleButton x:Name="OpenPicker" Focusable="False" ClickMode="Press"
                            IsChecked="{Binding IsDropDownOpen, RelativeSource={RelativeSource TemplatedParent}, Mode=TwoWay}"
                            BorderBrush="{TemplateBinding BorderBrush}" Background="{TemplateBinding Background}">
                <ToggleButton.Template>
                  <ControlTemplate TargetType="ToggleButton">
                    <Border x:Name="PickerSurface" BorderThickness="1" CornerRadius="7"
                            Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}">
                      <Path Data="M0,0 L4,4 8,0" Stroke="#D9BDF4" StrokeThickness="1.4" VerticalAlignment="Center" HorizontalAlignment="Right" Margin="0,0,10,0" />
                    </Border>
                    <ControlTemplate.Triggers>
                      <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="PickerSurface" Property="BorderBrush" Value="#CFC0D6" /></Trigger>
                    </ControlTemplate.Triggers>
                  </ControlTemplate>
                </ToggleButton.Template>
              </ToggleButton>
              <ContentPresenter Content="{TemplateBinding SelectionBoxItem}" ContentTemplate="{TemplateBinding SelectionBoxItemTemplate}"
                                IsHitTestVisible="False" VerticalAlignment="Center" Margin="10,0,26,0" />
              <Popup x:Name="PART_Popup" IsOpen="{TemplateBinding IsDropDownOpen}" Placement="Bottom" Focusable="False" AllowsTransparency="True">
                <Border Background="#281B35" BorderBrush="#6C5384" BorderThickness="1" CornerRadius="8" Padding="4"
                        MinWidth="{TemplateBinding ActualWidth}" MaxHeight="280">
                  <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled" CanContentScroll="True">
                    <ItemsPresenter KeyboardNavigation.DirectionalNavigation="Contained" />
                  </ScrollViewer>
                </Border>
              </Popup>
            </Grid>
            <ControlTemplate.Triggers>
              <Trigger Property="IsKeyboardFocusWithin" Value="True"><Setter TargetName="OpenPicker" Property="BorderBrush" Value="#B984EA" /></Trigger>
              <Trigger Property="IsEnabled" Value="False"><Setter Property="Opacity" Value="0.53" /></Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style x:Key="SectionTitle" TargetType="TextBlock">
      <Setter Property="FontSize" Value="17" />
      <Setter Property="FontWeight" Value="SemiBold" />
      <Setter Property="Margin" Value="0,0,0,6" />
    </Style>
  </Window.Resources>
  <DockPanel x:Name="WindowSurface">
    <DockPanel.Background>
      <LinearGradientBrush StartPoint="0,0" EndPoint="1,1"><GradientStop Color="#18101F" Offset="0"/><GradientStop Color="#120E19" Offset="0.56"/><GradientStop Color="#1C1226" Offset="1"/></LinearGradientBrush>
    </DockPanel.Background>
    <Border DockPanel.Dock="Top" Height="40" Background="#291934" BorderThickness="0,0,0,1" BorderBrush="#493259">
      <DockPanel>
        <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" WindowChrome.IsHitTestVisibleInChrome="True">
          <Button x:Name="MinimizeWindow" Content="─" FontFamily="Segoe UI" Width="46" MinHeight="0" Padding="0" BorderThickness="0" Background="Transparent" AutomationProperties.Name="Свернуть" />
          <Button x:Name="MaximizeWindow" Content="□" FontFamily="Segoe UI" Width="46" MinHeight="0" Padding="0" BorderThickness="0" Background="Transparent" AutomationProperties.Name="Развернуть" />
          <Button x:Name="CloseWindow" Content="×" FontFamily="Segoe UI" FontSize="19" Width="46" MinHeight="0" Padding="0" BorderThickness="0" Background="#44244E" AutomationProperties.Name="Закрыть" />
        </StackPanel>
        <StackPanel Orientation="Horizontal" Margin="13,0,0,0" VerticalAlignment="Center">
          <Image Source="{Binding Icon, RelativeSource={RelativeSource AncestorType=Window}}" Width="19" Height="19" Margin="0,0,9,0" />
          <TextBlock Text="Zapret Control" FontSize="13" VerticalAlignment="Center" />
        </StackPanel>
      </DockPanel>
    </Border>
  <Grid x:Name="Shell">
    <Grid.ColumnDefinitions><ColumnDefinition Width="218" /><ColumnDefinition Width="*" /></Grid.ColumnDefinitions>
    <Border BorderBrush="#3B2B4A" BorderThickness="0,0,1,0" Padding="18,25,18,22">
      <Border.Background>
        <LinearGradientBrush StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#211528" Offset="0"/><GradientStop Color="#18111F" Offset="1"/></LinearGradientBrush>
      </Border.Background>
      <DockPanel LastChildFill="True">
        <StackPanel DockPanel.Dock="Top">
          <StackPanel Orientation="Horizontal" Margin="3,0,0,42">
            <Border Width="42" Height="42">
              <Image Source="{Binding Icon, RelativeSource={RelativeSource AncestorType=Window}}" Width="42" Height="42" />
            </Border>
            <StackPanel Margin="12,0,0,0" VerticalAlignment="Center">
              <TextBlock Text="Zapret Control" FontSize="18" FontWeight="SemiBold" />
              <TextBlock x:Name="BuildLabel" Text="Windows" Foreground="{StaticResource Muted}" FontSize="11" Margin="0,3,0,0" />
              <TextBlock Text="@gramila77" Foreground="{StaticResource Accent}" FontSize="12" Margin="0,3,0,0" />
            </StackPanel>
          </StackPanel>
          <Button x:Name="NavHome" Style="{StaticResource Nav}" AutomationProperties.Name="Обзор"><StackPanel Orientation="Horizontal"><TextBlock FontFamily="Segoe MDL2 Assets" Text="&#xE80F;" Width="27" Foreground="{Binding Foreground, RelativeSource={RelativeSource AncestorType=Button}}"/><TextBlock Text="Обзор" Foreground="{Binding Foreground, RelativeSource={RelativeSource AncestorType=Button}}" /></StackPanel></Button>
          <Button x:Name="NavProfiles" Style="{StaticResource Nav}" AutomationProperties.Name="Профили"><StackPanel Orientation="Horizontal"><TextBlock FontFamily="Segoe MDL2 Assets" Text="&#xE8FD;" Width="27" Foreground="{Binding Foreground, RelativeSource={RelativeSource AncestorType=Button}}"/><TextBlock Text="Профили" Foreground="{Binding Foreground, RelativeSource={RelativeSource AncestorType=Button}}" /></StackPanel></Button>
          <Button x:Name="NavSettings" Style="{StaticResource Nav}" AutomationProperties.Name="Настройки"><StackPanel Orientation="Horizontal"><TextBlock FontFamily="Segoe MDL2 Assets" Text="&#xE713;" Width="27" Foreground="{Binding Foreground, RelativeSource={RelativeSource AncestorType=Button}}"/><TextBlock Text="Настройки" Foreground="{Binding Foreground, RelativeSource={RelativeSource AncestorType=Button}}" /></StackPanel></Button>
          <Button x:Name="NavService" Style="{StaticResource Nav}" Content="Сервис"/><Button x:Name="Guide" Style="{StaticResource Nav}" Content="Справочник"/><Button x:Name="NavOperation" Style="{StaticResource Nav}" Content="Последняя операция" Visibility="Collapsed"/>
        </StackPanel>
        <Border DockPanel.Dock="Bottom" BorderBrush="#3B2B4A" BorderThickness="0,1,0,0" Padding="4,15,0,0">
          <StackPanel Orientation="Horizontal"><TextBlock FontFamily="Segoe MDL2 Assets" Text="&#xEA18;" Foreground="{StaticResource Accent}" Margin="0,0,8,0"/><TextBlock x:Name="AdminLabel" Text="От администратора" Foreground="{StaticResource Muted}" FontSize="12" /></StackPanel>
        </Border>
        <Grid />
      </DockPanel>
    </Border>
    <Grid Grid.Column="1" Margin="34,24,34,19">
      <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
      <DockPanel Margin="0,0,0,14"><Button x:Name="Back" Content="←  Назад" DockPanel.Dock="Left" Margin="0,0,14,0" VerticalAlignment="Center"/><TextBlock x:Name="PageTitle" Text="Обзор" FontFamily="Georgia" FontSize="34" FontWeight="SemiBold" Margin="0,2,0,3" /></DockPanel>
      <ScrollViewer x:Name="HomeScroll" Grid.Row="1" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled" PanningMode="VerticalOnly">
        <StackPanel>
          <Border BorderBrush="#573F6D" BorderThickness="1" CornerRadius="23" MinHeight="278" Padding="25" ClipToBounds="True">
            <Border.Background><LinearGradientBrush StartPoint="0,0" EndPoint="1,1"><GradientStop Color="#2A1939" Offset="0"/><GradientStop Color="#23162F" Offset="0.47"/><GradientStop Color="#38234B" Offset="1"/></LinearGradientBrush></Border.Background>
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="0.76*"/></Grid.ColumnDefinitions>
              <StackPanel VerticalAlignment="Center">
                <Border HorizontalAlignment="Left" Background="#1D1129" BorderBrush="#57416B" BorderThickness="1" Padding="10,5" CornerRadius="12" Margin="0,0,0,15">
                  <StackPanel Orientation="Horizontal"><Ellipse x:Name="StatusDot" Width="8" Height="8" Fill="#CFC0D6" Margin="0,0,8,0"/><TextBlock x:Name="StateBadge" Text="Проверка" FontSize="12" FontWeight="SemiBold" /></StackPanel>
                </Border>
                <TextBlock x:Name="StateTitle" Text="Zapret" FontFamily="Georgia" FontSize="34" FontWeight="SemiBold" TextWrapping="Wrap" />
                <TextBlock x:Name="StateDetail" Text="Проверяем процесс winws.exe…" Style="{StaticResource SecondaryText}" Margin="0,8,0,18" MinHeight="40" />
                <WrapPanel>
                  <Button x:Name="ToggleConnection" Content="Запустить" MinWidth="140" Background="#D9BDF4" Foreground="#28143A" BorderBrush="#D9BDF4" Margin="0,0,8,6" FontSize="15" />
                  <Button x:Name="RestartConnection" Content="Перезапустить" Margin="0,0,0,6" Visibility="Collapsed" />
                </WrapPanel>
              </StackPanel>
              <Viewbox Grid.Column="1" MaxWidth="273" Margin="14,0,0,0" IsHitTestVisible="False">
                <Canvas Width="270" Height="220">
                  <Ellipse Canvas.Left="26" Canvas.Top="1" Width="218" Height="218" Stroke="#58406E" StrokeDashArray="1 5" StrokeThickness="1.4" />
                  <Ellipse Canvas.Left="41" Canvas.Top="16" Width="188" Height="188" Stroke="#58406E" />
                  <Ellipse Canvas.Left="57" Canvas.Top="32" Width="156" Height="156" Stroke="#64497D" StrokeThickness="1.3" />
                  <Path Stroke="#58406E" Data="M135,3 V26 M135,195 V217 M29,110 H53 M217,110 H241" />
                  <Ellipse Canvas.Left="72" Canvas.Top="47" Width="126" Height="126" Fill="#332044" Stroke="#73588D" StrokeThickness="1.3" />
                  <Path x:Name="SignalPath" Stroke="#CFC0D6" StrokeThickness="4" StrokeLineJoin="Round" StrokeStartLineCap="Round" StrokeEndLineCap="Round" Data="M 94,113 L 112,113 123,89 138,133 151,103 160,113 176,113" />
                  <Ellipse Canvas.Left="199" Canvas.Top="51" Width="7" Height="7" Fill="#BC91E4" />
                  <Ellipse Canvas.Left="56" Canvas.Top="166" Width="5" Height="5" Fill="#9575B2" />
                </Canvas>
              </Viewbox>
            </Grid>
          </Border>
          <UniformGrid Columns="2" Margin="0,14,0,0">
            <Border Style="{StaticResource Card}" Margin="0,0,7,12">
              <StackPanel><TextBlock Text="Профиль запуска" Style="{StaticResource SectionTitle}" /><TextBlock x:Name="SelectedSummary" Text="—" Foreground="{StaticResource Accent}" FontSize="17" FontWeight="SemiBold" TextTrimming="CharacterEllipsis" Margin="0,4,0,14"/><Button x:Name="ManageProfiles" Content="Выбрать профиль  →" HorizontalAlignment="Left" /></StackPanel>
            </Border>
            <Border Style="{StaticResource Card}" Margin="7,0,0,12">
              <StackPanel><TextBlock Text="Автозапуск Windows" Style="{StaticResource SectionTitle}" /><TextBlock x:Name="BootSummary" Text="Проверка…" Foreground="{StaticResource Accent}" FontSize="17" FontWeight="SemiBold" TextTrimming="CharacterEllipsis" Margin="0,4,0,14"/><Button x:Name="ManageBoot" Content="Настроить  →" HorizontalAlignment="Left" /></StackPanel>
            </Border>
          </UniformGrid>
        </StackPanel>
      </ScrollViewer>
      <Grid x:Name="ProfilesPage" Grid.Row="1" Visibility="Collapsed">
        <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
        <StackPanel Margin="0,0,0,11">
          <TextBlock Text="Поиск по имени BAT-файла" Style="{StaticResource SecondaryText}" Margin="0,0,0,7" />
          <TextBox x:Name="ProfileSearch" AutomationProperties.Name="Поиск профилей" MaxLength="120" />
        </StackPanel>
        <Border Grid.Row="1" Style="{StaticResource Card}" Padding="5" Margin="0,0,0,11">
          <Grid>
            <ListBox x:Name="ProfileList" Background="Transparent" BorderThickness="0" ScrollViewer.HorizontalScrollBarVisibility="Disabled" AutomationProperties.Name="Профили Zapret" />
            <TextBlock x:Name="EmptyProfiles" Visibility="Collapsed" Text="Профили не найдены" HorizontalAlignment="Center" VerticalAlignment="Center" Style="{StaticResource SecondaryText}" IsHitTestVisible="False" />
          </Grid>
        </Border>
        <DockPanel Grid.Row="2">
          <Button x:Name="UseProfile" DockPanel.Dock="Right" Content="Выбрать профиль" Background="#D9BDF4" BorderBrush="#D9BDF4" Foreground="#28143A" Margin="9,0,0,0" />
          <TextBlock x:Name="ProfileCount" Style="{StaticResource SecondaryText}" VerticalAlignment="Center" />
        </DockPanel>
      </Grid>
      <Grid x:Name="OperationPage" Grid.Row="1" Visibility="Collapsed">
        <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
        <StackPanel Margin="0,0,0,14">
          <TextBlock x:Name="OperationState" Foreground="{StaticResource Accent}" FontSize="16" FontWeight="SemiBold" TextWrapping="Wrap" />
          <TextBlock x:Name="OperationHint" Style="{StaticResource SecondaryText}" Margin="0,5,0,0" />
        </StackPanel>
        <TextBox x:Name="OperationOutput" Grid.Row="1" IsReadOnly="True" AcceptsReturn="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto"
                 Background="#1D1426" BorderBrush="#4F385F" Padding="16" FontFamily="Consolas" FontSize="13" AutomationProperties.Name="Результат операции"/>
        <StackPanel Grid.Row="2">
          <DockPanel x:Name="OperationEntry" Visibility="Collapsed" Margin="0,10,0,0">
            <Button x:Name="OperationSend" Content="Ответить" DockPanel.Dock="Right" Margin="8,0,0,0"/>
            <TextBox x:Name="OperationInput" MaxLength="160" AutomationProperties.Name="Ответ команде"/>
          </DockPanel>
          <WrapPanel Margin="0,10,0,0">
            <Button x:Name="OperationApply" Content="Применить" Visibility="Collapsed" Margin="0,0,8,0"/>
            <Button x:Name="ReleaseLink" Content="Страница релиза ↗" Visibility="Collapsed"/>
          </WrapPanel>
        </StackPanel>
      </Grid>
      <ScrollViewer x:Name="ServicePage" Grid.Row="1" Visibility="Collapsed" VerticalScrollBarVisibility="Auto"><StackPanel>
        <Border Style="{StaticResource Card}" Padding="24" CornerRadius="20" BorderBrush="#73568A">
          <Border.Background><LinearGradientBrush StartPoint="0,0" EndPoint="1,1"><GradientStop Color="#392349" Offset="0"/><GradientStop Color="#23162F" Offset="1"/></LinearGradientBrush></Border.Background>
          <DockPanel>
            <Button x:Name="GitHubUpdates" DockPanel.Dock="Right" VerticalAlignment="Center" Margin="16,0,0,0" Background="#D9BDF4" Foreground="#21172A" Content="Проверить GitHub"/>
            <StackPanel><TextBlock Text="Обновления Zapret" FontFamily="Georgia" FontSize="24"/><TextBlock Text="Стабильные релизы Flowseal" Style="{StaticResource SecondaryText}" Margin="0,7,0,0"/></StackPanel>
          </DockPanel>
        </Border>
        <Border Style="{StaticResource Card}"><StackPanel><TextBlock Style="{StaticResource SectionTitle}" Text="Службы"/><UniformGrid Columns="2"><Button x:Name="Service1" Tag="1" Content="Установить службу" HorizontalContentAlignment="Left" Margin="0,5,9,5"/><Button x:Name="Service2" Tag="2" Content="Удалить службы" HorizontalContentAlignment="Left" Margin="0,5,9,5"/><Button x:Name="Service3" Tag="3" Content="Проверить состояние" HorizontalContentAlignment="Left" Margin="0,5,9,5"/></UniformGrid></StackPanel></Border>
<Border Style="{StaticResource Card}"><StackPanel><TextBlock Style="{StaticResource SectionTitle}" Text="Фильтры"/><UniformGrid Columns="2"><Button x:Name="Service4" Tag="4" Content="Игровой фильтр" HorizontalContentAlignment="Left" Margin="0,5,9,5"/><Button x:Name="Service5" Tag="5" Content="Фильтр IPSet" HorizontalContentAlignment="Left" Margin="0,5,9,5"/><Button x:Name="Service6" Tag="6" Content="Проверка обновлений при запуске" HorizontalContentAlignment="Left" Margin="0,5,9,5"/><Button x:Name="Service7" Tag="7" Content="Заменить активные фейки" HorizontalContentAlignment="Left" Margin="0,5,9,5"/></UniformGrid></StackPanel></Border>
<Border Style="{StaticResource Card}"><StackPanel><TextBlock Style="{StaticResource SectionTitle}" Text="Обновления"/><UniformGrid Columns="2"><Button x:Name="Service8" Tag="8" Content="Обновить список IPSet" HorizontalContentAlignment="Left" Margin="0,5,9,5"/><Button x:Name="Service9" Tag="9" Content="Обновить файл hosts" HorizontalContentAlignment="Left" Margin="0,5,9,5"/><Button x:Name="Service10" Tag="10" Content="Проверить версию сборки" HorizontalContentAlignment="Left" Margin="0,5,9,5"/></UniformGrid></StackPanel></Border>
<Border Style="{StaticResource Card}"><StackPanel><TextBlock Style="{StaticResource SectionTitle}" Text="Инструменты"/><UniformGrid Columns="2"><Button x:Name="Service11" Tag="11" Content="Запустить диагностику" HorizontalContentAlignment="Left" Margin="0,5,9,5"/><Button x:Name="Service12" Tag="12" Content="Протестировать профили" HorizontalContentAlignment="Left" Margin="0,5,9,5"/></UniformGrid></StackPanel></Border></StackPanel></ScrollViewer>
      <ScrollViewer x:Name="SettingsScroll" Grid.Row="1" Visibility="Collapsed" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled" PanningMode="VerticalOnly">
        <StackPanel>
          <Border Style="{StaticResource Card}">
            <StackPanel>
              <TextBlock Text="Автозапуск Windows" Style="{StaticResource SectionTitle}" />
              <TextBlock x:Name="BootDetail" Style="{StaticResource SecondaryText}" Text="Запуск до входа в аккаунт." />
              <CheckBox x:Name="BootEnabled" Content="Запускать Zapret при загрузке ПК" Foreground="{StaticResource Text}" Margin="0,12,0,10" />
              <TextBlock Text="Профиль автозапуска" Style="{StaticResource SecondaryText}" Margin="0,0,0,4" />
              <WrapPanel>
                <ComboBox x:Name="BootProfile" Width="248" MinHeight="33" VerticalContentAlignment="Center" Padding="8,3" Margin="0,0,10,5" AutomationProperties.Name="Профиль автозапуска" />
                <Button x:Name="SaveBoot" Content="Сохранить автозапуск" MinHeight="33" Padding="12,6" Margin="0,0,0,5" />
              </WrapPanel>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Card}">
            <StackPanel>
              <TextBlock Text="Параметры Zapret" Style="{StaticResource SectionTitle}" />
              <TextBlock Text="Изменения фильтра применяются при следующем запуске." Style="{StaticResource SecondaryText}" />
              <WrapPanel Margin="0,9,0,3">
                <StackPanel Margin="0,0,12,7"><TextBlock Text="Игровой фильтр" Style="{StaticResource SecondaryText}" Margin="0,0,0,3"/><ComboBox x:Name="GameMode" Width="145" Height="36" Padding="8,3" VerticalContentAlignment="Center" AutomationProperties.Name="Режим игрового фильтра" /></StackPanel>
                <StackPanel Margin="0,0,12,7"><TextBlock Text="Порты TCP" Style="{StaticResource SecondaryText}" Margin="0,0,0,3"/><TextBox x:Name="TcpPorts" Width="126" MaxLength="160" AutomationProperties.Name="Порты TCP" /></StackPanel>
                <StackPanel Margin="0,0,0,7"><TextBlock Text="Порты UDP" Style="{StaticResource SecondaryText}" Margin="0,0,0,3"/><TextBox x:Name="UdpPorts" Width="126" MaxLength="160" AutomationProperties.Name="Порты UDP" /></StackPanel>
              </WrapPanel>
              <CheckBox x:Name="CheckUpdates" Content="Автоматически обновлять сборку и BAT-профили" Foreground="{StaticResource Text}" Margin="0,5,0,12" />
              <Button x:Name="SaveFilters" Content="Сохранить параметры" HorizontalAlignment="Left" MinHeight="34" Padding="12,6" />
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Card}">
            <StackPanel>
              <TextBlock Text="Файлы и обслуживание" Style="{StaticResource SectionTitle}" />
              <WrapPanel Margin="0,5,0,0">
                <Button x:Name="ChooseRoot" Content="Выбрать папку" Margin="0,0,8,6" />
                <Button x:Name="OpenRoot" Content="Открыть папку" Margin="0,0,8,6" />
                <Button x:Name="OpenHosts" Content="Мои домены" Margin="0,0,8,6" />
                <Button x:Name="OpenExclusions" Content="Исключения" Margin="0,0,8,6" />
                <Button x:Name="OpenService" Content="Сервисное меню" Margin="0,0,0,6" />
              </WrapPanel>
              <TextBlock x:Name="RootPath" Style="{StaticResource SecondaryText}" Margin="0,5,0,0" />
            </StackPanel>
          </Border>
        </StackPanel>
      </ScrollViewer>
      <StackPanel Grid.Row="2">
      <Border Background="#21172A" CornerRadius="8" Padding="10,6" Margin="0,8,0,0">
        <TextBlock x:Name="ActionHelp" Foreground="{StaticResource Muted}" FontSize="12" TextWrapping="Wrap" MinHeight="18" />
      </Border>
      <TextBlock x:Name="Feedback" MinHeight="22" Margin="0,8,0,0" TextWrapping="Wrap" Foreground="{StaticResource Muted}" AutomationProperties.LiveSetting="Polite" />
      </StackPanel>
    </Grid>
  </Grid>
  </DockPanel>
</Window>
'@
# Zapret Control by @gramila77. Upstream profiles and binaries belong to their respective authors.
$baseline = @'
{
  "general (ALT).bat": "233512A3275CD934F27B20DC33CB058794F4FCC2C5EF58694651C84B07D3B538",
  "general (ALT10).bat": "00C31EE7BC3F41A79209CBD0E9E60A04033B8B6844E1E6B8157FAF2A1DA0CB5F",
  "general (ALT11).bat": "6003F63ED86E6B5D4B6A3F3A6D38D710AF6A7D515325DFC7AD0CE77E85961B0D",
  "general (ALT12).bat": "E6F24C3048BCA3AD4DBF408AFE23C2E1A2EF3DC6FF20ECC4C37DF64022101EAD",
  "general (ALT13).bat": "0EF7279F222CED580F002C4073CC431307A368D6A70016489FC09E7A1741B0F8",
  "general (ALT2).bat": "F928A447FD312866C02E3A06519537C892424C9133A6EC91EE741664FF17595E",
  "general (ALT3).bat": "0229D59773AF1717D54906873245E3598C00457514178B0E96500780277CEA53",
  "general (ALT4).bat": "497C19483A59F3D55A740CE5D45ABB1D7429E2F6DC52E39D5E18B6941B8290CF",
  "general (ALT5).bat": "A81C276ECAE34C3C39C5D862BBF1EF841FF04864BD854485178ADF5A8121F9F8",
  "general (ALT6).bat": "ED7A09A6686191FA8A2BF733B5B4D26FEFA45C92B62266E1F94BB56AEFFCD079",
  "general (ALT7).bat": "57CB714EA0E385AB3CEA37543FD9AC7D591142571192217B39A6CE7C04F85F15",
  "general (ALT8).bat": "4FA90488F6DF6F6311FA75A811E1753567C454EBDE0EE1484550FB2BEED44204",
  "general (ALT9).bat": "56430F0594058F6A1585509A0B52A532348D9E9913C723A4952FA8009C079D43",
  "general (EXP).bat": "E5B8EB98C6A3258969BDA9274894F85551D37EEC0352DF806B0A1FB41B74F17B",
  "general (FAKE TLS AUTO ALT).bat": "AA026F4030C17F1BF515389C903DC922992DFE29F6AFFFF8494FA1548D1480A7",
  "general (FAKE TLS AUTO ALT2).bat": "0EFA20276B94EB675730DC5920C42D8606E93ADCABA186FC0306F978C49E8DD7",
  "general (FAKE TLS AUTO ALT3).bat": "604015C6716F8E52F2B95AA3B1D8690661E4DC7963B3EFBBF4AB19FE5F45B4FF",
  "general (FAKE TLS AUTO).bat": "B181D1DB261BA06D5B54BAFF123D491C6900174BBC22A2A237F9135160B7A948",
  "general (SIMPLE FAKE ALT).bat": "8BFFA109E32AABB0360B2DC6BE055687A884945FD62FCBE8FA73BDB4F3910DF5",
  "general (SIMPLE FAKE ALT2).bat": "16D3F5350F24CE87CD3EC43E0639B76CBD71A53766672939DF09CB9D50449FB1",
  "general (SIMPLE FAKE).bat": "F6371C618951DF2989DB86E717BEB4A8440AD9A405A592A85D2C7BFFAEAC0BB3",
  "general.bat": "2C0723BE1D3539A70392607B9CF2EF590EFCCEEC8E6139B1A0D2984EA1DA1947",
  "service.bat": "968CCA9BD0AE685F0DABABEB75CB9181950DA3B64FD4948FB53EE39291BAF413",
  "bin\\ACTIVE_DISCORD_UDP.bin": "2FE18B3BD20807D36704D0B072092EE49AE84EDCA907A4420AB9A0F0F28FDDCF",
  "bin\\ACTIVE_GAME_UDP.bin": "E065870CB0D13152E6132807BBF42218A9E7CD8D96F5602B61674CC540F3A56E",
  "bin\\cygwin1.dll": "103104A52E5293CE418944725DF19E2BF81AD9269B9A120D71D39028E821499B",
  "bin\\quic_initial_4pda_to.bin": "E065870CB0D13152E6132807BBF42218A9E7CD8D96F5602B61674CC540F3A56E",
  "bin\\quic_initial_5ka_ru.bin": "247DCD97F53BFAE5482E4B2B66ACDB01E48EE6C29C5CA526C9B241FA38C233B5",
  "bin\\quic_initial_lemana_pro.bin": "C2FF932A40D69A61321C1FA091A6182E16A2FB85F36881B6864F864F07508848",
  "bin\\quic_initial_rutube_ru.bin": "74B1DFBDEC125263C9407436658B0A848B8F0A934B8063D11571A6A2146A4A7B",
  "bin\\quic_initial_steam_chat_com.bin": "1DA1407166F5D2ADE80F1D3C86D828178E13F08050C40FDA2B0A4D276318642A",
  "bin\\quic_initial_steamcommunity_com.bin": "2FE18B3BD20807D36704D0B072092EE49AE84EDCA907A4420AB9A0F0F28FDDCF",
  "bin\\quic_initial_steamstatic_com.bin": "4F1468ADCC30AC7FFD9E04627C7289968F8C4AE476626D05F282DA8064FE64B4",
  "bin\\quic_initial_tencent_com.bin": "D250051D6200946A7BA0629C59C5641432957FA3513081A6C3C5AAA91A62AC03",
  "bin\\quic_initial_www_google_com.bin": "F4589C57749F956BB30538197A521D7005F8B0A8723B4707E72405E51DDAC50A",
  "bin\\stun.bin": "9CD5469309780CA56C0BD97266524A48C7EE529D02C3179CFECB20B260A59641",
  "bin\\stun2.bin": "B7C2497496039C541F7337AC8536813F0A1CF52363AB2FAA5213B7816D458813",
  "bin\\tls_clienthello_4pda_to.bin": "EEFEAF09DDE8D69B1F176212541F63C68B314A33A335ECED99A8A29F17254DA8",
  "bin\\tls_clienthello_5ka_ru.bin": "1E8871E272591C5A277D38A6166AF597C1FECB1CF58E85162E8F1968EC08D018",
  "bin\\tls_clienthello_awswaf_com.bin": "6405E264EFF9F33632E727F6D696FF39503D3652F0F0BE00921F06F97720A5B0",
  "bin\\tls_clienthello_max_ru.bin": "4EE0870ABE0A0128600B0095189987BA1D210DAE8BF963BC725AFF49CF922624",
  "bin\\tls_clienthello_sochi_park.bin": "AD552922ACFE029521DA884EA29F4BB28BB6BDCEE9B1A70B46ADBFD266C11D4D",
  "bin\\tls_clienthello_steam_chat_com.bin": "388E9A09BB2758EBBCE34A0E27D8EFA41BBD59954C9C32D8FB74B4BCE2D99C67",
  "bin\\tls_clienthello_steamstatic_com.bin": "3F8BA0B0DE17A3FEDA593EF2CD82A1B44CA566F96ACAA42F6FCCD69F2484ECEA",
  "bin\\tls_clienthello_teamspeak_com.bin": "1336B7529C050A9C5A4728368430686311C448D4B3BA61BFC8D1E10A15DE438A",
  "bin\\tls_clienthello_www_google_com.bin": "936C2BEE4CFB80AA3C426B2DCBCC834B3FBCD1ADB17172959DC569C73A14275C",
  "bin\\tls_clienthello_www_sferum_ru.bin": "E6DD8D724EECC6A7340BF64E2EBEC81C60BC4E078C6F702B4B6BA9BF184180AD",
  "bin\\WinDivert.dll": "C1E060EE19444A259B2162F8AF0F3FE8C4428A1C6F694DCE20DE194AC8D7D9A2",
  "bin\\WinDivert64.sys": "8DA085332782708D8767BCACE5327A6EC7283C17CFB85E40B03CD2323A90DDC2",
  "bin\\winws.exe": "AFFB4F69D2EA302A7ABCCD5325D81826E140DDAE014F1E070BC4A6C0DD555188",
  "lists\\ipset-all.txt": "19123A22BF1108815C07BDA3CDA8DF282B30BD63E4939949928969C0FD195873",
  "lists\\ipset-all.txt.backup": "C39BF4E1B151C7D0D42FE7DAE4C09E01AC26806A1FF4060AE456C7FB22087651",
  "lists\\ipset-exclude.txt": "96C03954012765CE4AB03B9C30F29AB1CA1B698C6752224D03828E6D182EB0FC",
  "lists\\list-exclude.txt": "E2DE8403E1D2BD8EBD9DE6B2CBFAAB488D710681CBDCDE2B219E71BC4490A56D",
  "lists\\list-general.txt": "9FF3AE9E4BF0EDBCF8FECB1BBA7AAC951AACE2036CDB732EC3EF65DFC6DB443B",
  "lists\\list-google.txt": "4104B8F5119F76A3642E3176987BBCF817D98DAA4899A7ECF9EE2C254958E33B",
  "utils\\check_updates.enabled": "C823A2779CA11474ADA5ECE9C37CC825F71C54FBC1525D9B0CF3DBC7879ABB09",
  "utils\\targets.txt": "C27AF6E8BA0A91E772B5B4A8DA5F4CDE6903B6EB6AB3A5A02B13AFE7695D0F31",
  "utils\\test zapret.ps1": "13CE2B57B35B9A0223B0EA2782752BD2E20F550E2B7F0E9DE8AE8D3999BFD402"
}
'@ | ConvertFrom-Json
$versionStore = Join-Path ([Environment]::GetFolderPath('ProgramFiles')) 'ZapretControl\versions'
$operation = @{ Process = $null; Readers = @(); Job = $null; Release = $null; Mode = ''; Path = ''; Temp = $null; Automatic = $false }

function Assert-PlainPath([string]$Path) {
    $item = [IO.Path]::GetFullPath($Path)
    while ($item) {
        if ((Test-Path -LiteralPath $item) -and ((Get-Item -Force -LiteralPath $item).Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            throw 'Для защищённой сборки требуется обычная локальная папка без ссылок.'
        }
        $item = [IO.Path]::GetDirectoryName($item)
    }
}

function Get-ProtectedRoot([string]$Source) {
    Assert-PlainPath $versionStore
    if ($Source -and [IO.Path]::GetDirectoryName([IO.Path]::GetFullPath($Source)) -eq $versionStore) {
        Assert-PlainPath $Source
        return $Source
    }
    if (-not (Test-ZapretFolder $Source) -or [IO.File]::ReadAllText((Join-Path $Source 'service.bat')) -notmatch '(?m)^set "LOCAL_VERSION=1\.10\.4"\r?$') {
        throw 'Выбери проверенную сборку из Program Files или скачай актуальную версию через GitHub.'
    }
    $dest = Join-Path $versionStore 'zapret-discord-youtube-1.10.4'
    Assert-PlainPath $dest
    if (Test-ZapretFolder $dest) { return $dest }
    [void][IO.Directory]::CreateDirectory($versionStore)
    $stage = Join-Path $versionStore ('.import-' + [Guid]::NewGuid().ToString('N'))
    try {
        foreach ($entry in $baseline.PSObject.Properties) {
            $from = Join-Path $Source $entry.Name
            $to = Join-Path $stage $entry.Name
            [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($to))
            if ($entry.Name -eq 'utils\check_updates.enabled' -and -not [IO.File]::Exists($from)) { continue }
            [IO.File]::Copy($from,$to)
            if ($entry.Name -notlike 'lists\*' -and (Get-FileHash -LiteralPath $to).Hash -ne $entry.Value) { throw "Файл отличается от официальной сборки: $($entry.Name)" }
        }
        foreach ($name in 'list-general-user.txt','list-exclude-user.txt','ipset-exclude-user.txt') {
            $from = Join-Path $Source "lists\$name"
            if ([IO.File]::Exists($from)) { [IO.File]::Copy($from,(Join-Path $stage "lists\$name")) }
        }
        $game = Join-Path $Source 'utils\game_filter.enabled'
        if ([IO.File]::Exists($game)) {
            $lines = [IO.File]::ReadAllLines($game)
            foreach ($line in $lines) {
                if ($line -notmatch '^(mode=(disabled|all|tcp|udp)|(tcp|udp)=[0-9,-]+|all|tcp|udp)$') { throw 'Некорректные параметры игрового фильтра.' }
            }
            [IO.File]::WriteAllLines((Join-Path $stage 'utils\game_filter.enabled'),$lines)
        }
        [IO.Directory]::Move($stage,$dest)
        return $dest
    } finally { if ([IO.Directory]::Exists($stage)) { [IO.Directory]::Delete($stage,$true) } }
}

function Open-Operation([string]$Title,[string]$Hint) {
    if ($operation.Process -or $operation.Job) {
        Change-Page 4
        throw 'Сначала заверши текущую операцию.'
    }
    Change-Page 4
    $operation.Title = $Title
    $ui.NavOperation.Visibility = 'Visible'
    $ui.PageTitle.Text = $Title
    $ui.OperationState.Text = $Title
    $ui.OperationHint.Text = $Hint
    $ui.OperationOutput.Clear()
    $ui.OperationOutput.IsReadOnly = $true
    $ui.OperationInput.Clear()
    $ui.OperationEntry.Visibility = 'Collapsed'
    $ui.OperationApply.Visibility = 'Collapsed'
    $ui.ReleaseLink.Visibility = 'Collapsed'
    $operation.Mode = ''
}

function Set-OperationAction([string]$Mode,[string]$Label) {
    $operation.Mode = $Mode
    $ui.OperationApply.Content = $Label
    $ui.OperationApply.Visibility = 'Visible'
}

function Open-Editor([string]$Path,[string]$Title) {
    Open-Operation $Title 'Одна запись на строку. Сохрани, чтобы применить изменения.'
    if ([IO.File]::Exists($Path)) { $ui.OperationOutput.Text = [IO.File]::ReadAllText($Path) }
    $operation.Path = $Path
    $ui.OperationOutput.IsReadOnly = $false
    Set-OperationAction 'edit' 'Сохранить'
}

function Start-ServiceOperation([int]$Number) {
    $labels = @{
        1='Установить службу'; 2='Удалить службы'; 3='Состояние служб'; 5='Фильтр IPSet'
        7='Активные фейки'; 8='Обновить список IPSet'; 11='Диагностика'; 12='Тестирование профилей'
    }
    Open-Operation $labels[$Number] 'Ход операции и запросы исходного инструмента отображаются здесь.'
    $root = Get-ProtectedRoot $state.Root
    if ($root -ne $state.Root -and $Number -in @(1,5,7,8)) {
        if (Get-Process -Name winws -ErrorAction SilentlyContinue) { throw 'Останови Zapret на главной, чтобы перейти на проверенную сборку.' }
        Put-Root $root $state.Selected
        Write-Preferences
    }
    $interactive = $Number -in @(1,7,11,12)
    $psi = [Diagnostics.ProcessStartInfo]::new()
    if ($Number -eq 12) {
        if (Get-Process -Name winws -ErrorAction SilentlyContinue) { throw 'Перед тестированием выключи работающий Zapret на главной.' }
        $original = Join-Path $root 'utils\test zapret.ps1'
        $content = [IO.File]::ReadAllText($original).Replace('-WindowStyle Minimized','-WindowStyle Hidden')
        $operation.Temp = Join-Path (Split-Path $original -Parent) ('zapret-control-test-' + [Guid]::NewGuid().ToString('N') + '.ps1')
        [IO.File]::WriteAllText($operation.Temp,$content,[Text.UTF8Encoding]::new($true))
        $psi.FileName = Join-Path $PSHOME 'powershell.exe'
        $psi.Arguments = '-NoProfile -ExecutionPolicy RemoteSigned -File "{0}"' -f $operation.Temp
    } else {
        $source = [IO.File]::ReadAllText((Join-Path $root 'service.bat'))
        $prompt = '(?im)^\s*set /p "?menu_choice=[^\r\n]*'
        if ($source -notmatch $prompt -or $source -notmatch ('(?im)^\s*if "%menu_choice%"=="{0}" goto ' -f $Number)) {
            throw 'Формат service.bat в этой сборке отличается. Команда требует адаптации.'
        }
        $body = $source -replace $prompt,'set "menu_choice=%~2"' -replace '(?i)goto menu\b','exit /b'
        $body = $body -replace '(?im)^(\s*)(pause|cls)(?=\s*$)','$1rem $2'
        $operation.Temp = Join-Path $root ('service-control-' + [Guid]::NewGuid().ToString('N') + '.bat')
        Write-LocalFile $operation.Temp $body
        $psi.FileName = $cmd
        $psi.Arguments = '/d /c ""{0}" admin {1}"' -f $operation.Temp,$Number
        $psi.StandardOutputEncoding = [Text.Encoding]::GetEncoding(437)
        $psi.StandardErrorEncoding = $psi.StandardOutputEncoding
    }
    $psi.WorkingDirectory = $root
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.RedirectStandardInput = $true
    try { $process = [Diagnostics.Process]::Start($psi) }
    catch { [IO.File]::Delete($operation.Temp); $operation.Temp = $null; throw }
    $operation.Process = $process
    $operation.CommandNumber = $Number
    $operation.Readers = foreach ($reader in @($process.StandardOutput,$process.StandardError)) {
        $buffer = New-Object 'char[]' 4096
        @{ Reader = $reader; Buffer = $buffer; Read = $reader.ReadAsync($buffer,0,$buffer.Length) }
    }
    $ui.OperationState.Text = 'Выполняется'
    if ($interactive) {
        $ui.OperationEntry.Visibility = 'Visible'
        $ui.OperationHint.Text = 'Когда появится запрос, введи ответ и нажми Enter. Пустой ответ выбирает указанное значение по умолчанию.'
    } else { $process.StandardInput.Close() }
}

function Send-OperationInput {
    $process = $operation.Process
    if (-not $process -or $process.HasExited) { return }
    $line = $ui.OperationInput.Text
    $pattern = switch ($operation.CommandNumber) {
        11 { '^[yYnN]?$' }
        7 { '^([0-9]+( [0-9]+)?)?$' }
        12 { '^[0-9, -]*$' }
        default { '^[0-9]*$' }
    }
    if ($line -notmatch $pattern) { throw 'Введи номер варианта или ответ из показанного меню.' }
    $process.StandardInput.WriteLine($line)
    $ui.OperationOutput.AppendText("> $line`r`n")
    $ui.OperationInput.Clear()
    [void]$ui.OperationInput.Focus()
}

function Update-Operation {
    if ($operation.Process) {
        foreach ($stream in $operation.Readers) {
            for ($chunk = 0; $chunk -lt 32 -and $stream.Read -and $stream.Read.IsCompleted; $chunk++) {
                $read = $stream.Read.GetAwaiter().GetResult()
                if (-not $read) { $stream.Read = $null; break }
                $ui.OperationOutput.AppendText([string]::new($stream.Buffer,0,$read))
                $ui.OperationOutput.ScrollToEnd()
                $stream.Read = $stream.Reader.ReadAsync($stream.Buffer,0,$stream.Buffer.Length)
            }
        }
        if ($operation.Process.HasExited -and -not ($operation.Readers | Where-Object { $_.Read })) {
            $code = $operation.Process.ExitCode
            $operation.Process.Dispose()
            $operation.Process = $null
            if ($operation.Temp) { [IO.File]::Delete($operation.Temp); $operation.Temp = $null }
            $ui.OperationEntry.Visibility = 'Collapsed'
            $ui.OperationState.Text = if ($code -eq 0) { 'Завершено' } else { "Завершено с кодом $code" }
        }
    }
    if ($operation.Job -and $operation.Job.Invocation.IsCompleted) {
        $job = $operation.Job
        $operation.Job = $null
        try { & $job.Finish ($job.Shell.EndInvoke($job.Invocation)) }
        catch { $ui.OperationState.Text = 'Операция не завершена'; $ui.OperationOutput.Text = $_.Exception.Message }
        finally { $job.Shell.Dispose() }
    }
}

function Start-OperationJob([scriptblock]$Work,[object[]]$Arguments,[scriptblock]$Finish) {
    $runner = [PowerShell]::Create()
    [void]$runner.AddScript("`$ErrorActionPreference = 'Stop'`n& {`n" + $Work.ToString() + "`n} @args")
    foreach ($argument in $Arguments) { [void]$runner.AddArgument($argument) }
    try { $operation.Job = @{ Shell = $runner; Invocation = $runner.BeginInvoke(); Finish = $Finish } }
    catch { $runner.Dispose(); throw }
}

function Check-Release([bool]$Automatic = $false) {
    if (-not $Automatic) { Open-Operation 'Обновления Zapret' 'Стабильные релизы официального репозитория Flowseal.' }
    $operation.Automatic = $Automatic
    $ui.OperationState.Text = 'Связь с GitHub…'
    $local = if ($state.Root) {
        [regex]::Match([IO.File]::ReadAllText((Join-Path $state.Root 'service.bat')),'LOCAL_VERSION=(\d+\.\d+(?:\.\d+){0,2})').Groups[1].Value
    }
    Start-OperationJob {
        param($Local)
        $repo = 'Flowseal/zapret-discord-youtube'
        $release = Invoke-RestMethod -Uri "https://api.github.com/repos/$repo/releases/latest" -UseBasicParsing -TimeoutSec 25 -Headers @{ 'User-Agent' = 'ZapretControl'; 'Accept' = 'application/vnd.github+json' }
        if ($release.tag_name -notmatch '^v?(\d+\.\d+(?:\.\d+){0,2})$' -or $release.draft -or $release.prerelease) { throw 'GitHub не вернул распознаваемый стабильный релиз.' }
        $version = $Matches[1]
        $file = "zapret-discord-youtube-$version.zip"
        $url = "https://github.com/$repo/releases/download/$($release.tag_name)/$file"
        $asset = $release.assets | Where-Object { $_.name -ceq $file -and $_.browser_download_url -ceq $url -and $_.state -eq 'uploaded' } | Select-Object -First 1
        $digest = if ($asset.digest -match '^sha256:([a-fA-F0-9]{64})$') { $Matches[1] }
        [pscustomobject]@{
            Version = $version; Local = $Local; Changes = $release.body
            Link = "https://github.com/$repo/releases/tag/$($release.tag_name)"
            Newer = -not $Local -or [version]$version -gt [version]$Local
            Asset = $url; Digest = $digest; Size = $asset.size
        }
    } -Arguments @([string]$local) -Finish {
        param($Result)
        $release = $Result[0]
        $operation.Release = $release
        $ui.ReleaseLink.Visibility = 'Visible'
        $ui.OperationState.Text = if ($release.Newer) { "Доступна версия $($release.Version)" } else { "Установлена актуальная версия $($release.Local)" }
        $ui.OperationHint.Text = 'Текущая сборка сохраняется. Для переключения нужно отдельное подтверждение в приложении.'
        $ui.OperationOutput.Text = "GitHub · $($release.Version)`r`n`r`n" + $release.Changes
        if ($release.Newer -and $release.Digest -and $release.Size -gt 0 -and $release.Size -le 100MB) {
            if ($operation.Automatic) {
                $cached = Join-Path $versionStore ("zapret-discord-youtube-" + $release.Version)
                if (Test-ZapretFolder $cached) { $operation.PendingRoot = $cached }
                else { Download-Release }
            } else { Set-OperationAction 'download' 'Скачать обновление' }
        } elseif ($release.Newer) { $ui.OperationHint.Text = 'У релиза нет ZIP с контрольной суммой. Открой страницу релиза, чтобы посмотреть доступные файлы.' }
    }
}

function Update-AutomaticProfiles {
    if ($operation.Process -or $operation.Job -or $state.Pending -or -not $state.Root) { return }
    $updatesEnabled = Test-Path -LiteralPath (Join-Path $state.Root 'utils\check_updates.enabled')
    if (-not $updatesEnabled) { $operation.PendingRoot = $null; $operation.NextCheck = $null; return }
    if ($operation.PendingRoot) {
        if ($state.Worker -or $state.OtherWorker) {
            if ($state.Boot.Enabled -and -not $state.Boot.Conflict -and $state.Boot.Folder -ne $operation.PendingRoot -and
                $state.Boot.Profile -in @(Read-Profiles $operation.PendingRoot)) {
                Save-Boot $true $state.Boot.Profile $operation.PendingRoot
                $state.Boot = Read-Boot (Get-BootTask)
                Put-Boot
            }
            return
        }
        if ($operation.Mode -eq 'edit') { return }
        $next = $operation.PendingRoot
        $operation.PendingRoot = $null
        Assert-PlainPath $next
        $previous = $state.Root
        $profile = $state.Selected
        $boot = $state.Boot
        Put-Root $next $profile
        try {
            if ($boot.Enabled -and -not $boot.Conflict -and $boot.Profile -in $state.Profiles) {
                Save-Boot $true $boot.Profile
                $state.Boot = Read-Boot (Get-BootTask)
                Put-Boot
            }
            Write-Preferences
        } catch { Put-Root $previous $profile; throw }
        Show-Feedback 'Профили обновлены. Новая версия готова к запуску.'
        return
    }
    if ($state.Page -ne 0 -or ($operation.NextCheck -and [DateTime]::UtcNow -lt $operation.NextCheck)) { return }
    $operation.NextCheck = [DateTime]::UtcNow.AddHours(6)
    Check-Release $true
}

function Download-Release {
    $release = $operation.Release
    $base = $versionStore
    Assert-PlainPath $base
    $ui.OperationState.Text = 'Скачивание и проверка SHA-256…'
    $ui.OperationApply.Visibility = 'Collapsed'
    Start-OperationJob {
        param($Url,$Digest,$Size,$Version,$Base,$Current)
        [void][IO.Directory]::CreateDirectory($Base)
        $stage = Join-Path $Base ('.download-' + [Guid]::NewGuid().ToString('N'))
        $dest = Join-Path $Base "zapret-discord-youtube-$Version"
        if (Test-Path -LiteralPath $dest) { throw 'Папка этой версии уже существует. Её можно выбрать в настройках.' }
        [void][IO.Directory]::CreateDirectory($stage)
        try {
            $zip = Join-Path $stage 'release.zip'
            Invoke-WebRequest -Uri $Url -UseBasicParsing -TimeoutSec 90 -OutFile $zip
            if ((Get-Item -LiteralPath $zip).Length -ne $Size -or (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash -ne $Digest) {
                throw 'Размер или контрольная сумма ZIP не совпадают с данными GitHub.'
            }
            Add-Type -AssemblyName System.IO.Compression.FileSystem
            $expanded = Join-Path $stage 'content'
            $archive = [IO.Compression.ZipFile]::OpenRead($zip)
            try {
                $limit = [IO.Path]::GetFullPath($expanded).TrimEnd('\') + '\'
                if ($archive.Entries.Count -gt 4096) { throw 'Слишком много файлов в архиве.' }
                $bytes = 0L
                foreach ($entry in $archive.Entries) {
                    $path = [IO.Path]::GetFullPath((Join-Path $expanded $entry.FullName))
                    $bytes += $entry.Length
                    if ([IO.Path]::IsPathRooted($entry.FullName) -or ($entry.ExternalAttributes -band 1024) -or
                        (($entry.ExternalAttributes -shr 16) -band 0xF000) -eq 0xA000) { throw 'Ссылки и абсолютные пути в ZIP запрещены.' }
                    if ($entry.FullName.Contains(':') -or -not $path.StartsWith($limit,[StringComparison]::OrdinalIgnoreCase) -or $bytes -gt 300MB) {
                        throw 'ZIP содержит недопустимые пути или превышает размер распаковки.'
                    }
                }
            } finally { $archive.Dispose() }
            [IO.Compression.ZipFile]::ExtractToDirectory($zip,$expanded)
            $root = @(@($expanded) + @(Get-ChildItem -LiteralPath $expanded -Directory | Select-Object -ExpandProperty FullName)) |
                Where-Object { (Test-Path -LiteralPath (Join-Path $_ 'service.bat') -PathType Leaf) -and (Test-Path -LiteralPath (Join-Path $_ 'bin\winws.exe') -PathType Leaf) } |
                Select-Object -First 1
            if (-not $root) { throw 'В ZIP не найдена полная сборка Zapret.' }
            foreach ($relative in @('lists\list-general-user.txt','lists\list-exclude-user.txt','lists\ipset-exclude-user.txt','utils\game_filter.enabled','utils\check_updates.enabled')) {
                if (-not $Current) { break }
                $old = Join-Path $Current $relative
                $new = Join-Path $root $relative
                if ($relative -eq 'utils\game_filter.enabled' -and [IO.File]::Exists($old)) {
                    $invalid = [IO.File]::ReadAllLines($old) | Where-Object { $_ -notmatch '^(mode=(disabled|all|tcp|udp)|(tcp|udp)=[0-9,-]+|all|tcp|udp)$' }
                    if ($invalid) { throw 'Не удалось перенести параметры фильтра.' }
                }
                if ((Test-Path -LiteralPath $old -PathType Leaf) -and (Test-Path -LiteralPath (Split-Path $new -Parent))) { [IO.File]::Copy($old,$new,$true) }
            }
            [IO.Directory]::Move($root,$dest)
            $dest
        } finally {
            if ([IO.Directory]::Exists($stage)) { [IO.Directory]::Delete($stage,$true) }
        }
    } -Arguments @($release.Asset,$release.Digest,$release.Size,$release.Version,$base,[string]$state.Root) -Finish {
        param($Result)
        $operation.Path = [string]$Result[0]
        $ui.OperationState.Text = 'Обновление скачано и проверено'
        $ui.OperationOutput.Text = $operation.Path
        $ui.OperationHint.Text = 'Останови текущий профиль на главной, затем вернись на этот экран или выбери новую папку в настройках.'
        Set-OperationAction 'activate' 'Использовать эту версию'
        if ($operation.Automatic) { $operation.PendingRoot = $operation.Path; Show-Feedback 'Обновление проверено. Профили переключатся после остановки Zapret.' }
    }
}

function Show-HostsUpdate {
    Open-Operation 'Обновление hosts' 'Загружаем рекомендуемые записи из репозитория Flowseal.'
    Start-OperationJob {
        [string](Invoke-WebRequest -Uri 'https://raw.githubusercontent.com/Flowseal/zapret-discord-youtube/main/.service/hosts' -UseBasicParsing -TimeoutSec 25).Content
    } -Finish {
        param($Result)
        $path = Join-Path $env:SystemRoot 'System32\drivers\etc\hosts'
        $old = [IO.File]::ReadAllText($path)
        $lines = foreach ($line in ([string]$Result[0] -split '\r?\n')) {
            $record = ($line -split '#',2)[0].Trim()
            if (-not $record) { continue }
            $parts = $record -split '\s+'
            $ip = $null
            if ($parts.Count -ne 2 -or -not [Net.IPAddress]::TryParse($parts[0],[ref]$ip) -or $parts[1] -notmatch '^[a-zA-Z0-9.-]+$') { continue }
            $name = [regex]::Escape($parts[1])
            if ($old -notmatch "(?im)^\s*[^#\s]+\s+[^#\r\n]*\b$name(?=\s|#|$)") { $record }
        }
        $operation.Path = $path
        $operation.HostsOriginal = $old
        $operation.HostsEntries = @($lines) -join "`r`n"
        $ui.OperationOutput.Text = $operation.HostsEntries
        $ui.OperationState.Text = if ($lines) { 'Новые записи для просмотра' } else { 'Новых записей нет' }
        if ($lines) { Set-OperationAction 'hosts' 'Добавить записи' }
    }
}

function Apply-Operation {
    switch ($operation.Mode) {
        'edit' { Write-LocalFile $operation.Path $ui.OperationOutput.Text; Show-Feedback 'Файл сохранён.' }
        'download' { Download-Release }
        'activate' {
            if (Get-Process -Name winws -ErrorAction SilentlyContinue) { throw 'Сначала выключи Zapret на главной.' }
            if (-not (Test-ZapretFolder $operation.Path)) { throw 'Папка скачанной версии недоступна.' }
            Put-Root $operation.Path $state.Selected
            Write-Preferences
            Refresh-Worker
            $ui.OperationState.Text = 'Новая версия выбрана'
            $ui.OperationApply.Visibility = 'Collapsed'
            $ui.OperationHint.Text = 'Если используешь автозапуск, выбери и сохрани новый профиль в настройках или переустанови службу.'
        }
        'hosts' {
            if ([IO.File]::ReadAllText($operation.Path) -cne $operation.HostsOriginal) { throw 'Файл hosts изменился. Открой проверку ещё раз.' }
            if ([Windows.MessageBox]::Show($window,'Добавить показанные записи в системный файл hosts?','Обновление hosts','YesNo','Question','No') -ne 'Yes') { return }
            [IO.File]::Copy($operation.Path,($operation.Path + '.zapret-' + [Guid]::NewGuid().ToString('N') + '.bak'))
            [IO.File]::AppendAllText($operation.Path,("`r`n" + $operation.HostsEntries + "`r`n"),[Text.Encoding]::ASCII)
            $ui.OperationApply.Visibility = 'Collapsed'
            $ui.OperationState.Text = 'Записи добавлены. Резервная копия сохранена.'
        }
    }
}

# Zapret Control · @gramila77

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase, System.Windows.Forms
$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
$isAdmin = $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin -and -not $RenderFolder) {
    try {
        $powerShell = Join-Path $PSHOME 'powershell.exe'
        $arguments = '-NoProfile -STA -WindowStyle Hidden -ExecutionPolicy RemoteSigned -File "{0}"' -f $PSCommandPath
        if ($ZapretFolder) { $arguments += ' -ZapretFolder "{0}"' -f $ZapretFolder.TrimEnd('\') }
        if ($VerifyFile) { $arguments += ' -VerifyFile "{0}"' -f $VerifyFile }
        $parameters = @{ FilePath = $powerShell; ArgumentList = $arguments; Verb = 'RunAs'; WindowStyle = 'Hidden' }
        if ($VerifyFile) {
            $verification = Start-Process @parameters -Wait -PassThru
            exit $verification.ExitCode
        }
        Start-Process @parameters
    } catch {
        if ($VerifyFile) { $_.ToString() | Set-Content ($VerifyFile + '.error.txt'); exit 1 }
        if ($_.Exception.NativeErrorCode -ne 1223 -and $_.Exception.InnerException.NativeErrorCode -ne 1223) {
            [void][Windows.MessageBox]::Show($_.Exception.Message, 'Zapret Control')
        }
    }
    return
}

$appTitle = 'Zapret Control'
$taskName = 'Zapret General (EXP) - Autostart'
$preferred = 'general (EXP).bat'
$cmd = Join-Path ([Environment]::SystemDirectory) 'cmd.exe'
$modes = @('disabled', 'all', 'tcp', 'udp')
$defaultPorts = '1024-65535'
$configDir = Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) 'ZapretControl'
$configFile = Join-Path $configDir 'preferences.json'
$state = @{
    Root = $null; Profiles = @(); Selected = $null; Page = -1; Boot = $null; Worker = $null
    WorkerKnown = $false; Pending = $null; Active = $null; Config = $null; OtherWorker = $false
}

function Test-ZapretFolder([string]$Path) {
    return $Path -and $Path -match '^[A-Za-z]:\\' -and $Path -notmatch '[%!"&|<>^\r\n]' -and
        (Test-Path -LiteralPath (Join-Path $Path 'service.bat') -PathType Leaf) -and
        (Test-Path -LiteralPath (Join-Path $Path 'bin\winws.exe') -PathType Leaf)
}

function Find-ZapretFolder {
    $remembered = if ($state.Config.launcher -eq $PSScriptRoot) { $state.Config.root }
    foreach ($candidate in @($remembered, $ZapretFolder, (Join-Path $PSScriptRoot 'zapret'), $PSScriptRoot)) {
        if (Test-ZapretFolder $candidate) { return (Get-Item -LiteralPath $candidate).FullName.TrimEnd('\') }
    }
    foreach ($folder in Get-ChildItem -LiteralPath $PSScriptRoot -Directory -Filter 'zapret*') {
        if (Test-ZapretFolder $folder.FullName) { return $folder.FullName }
    }
}

function Write-LocalFile([string]$Path, [string]$Value) {
    $temp = $Path + '.' + [Guid]::NewGuid().ToString('N') + '.tmp'
    try {
        [IO.File]::WriteAllText($temp, $Value, (New-Object Text.UTF8Encoding($false)))
        if ([IO.File]::Exists($Path)) { [IO.File]::Replace($temp, $Path, [NullString]::Value) }
        else { [IO.File]::Move($temp, $Path) }
    } finally {
        if ([IO.File]::Exists($temp)) { [IO.File]::Delete($temp) }
    }
}

function Write-Preferences {
    [void][IO.Directory]::CreateDirectory($configDir)
    Write-LocalFile $configFile (@{ launcher = $PSScriptRoot; root = $state.Root; profile = $state.Selected } | ConvertTo-Json -Compress)
}

function Read-Profiles([string]$Folder) {
    if (-not $Folder) { return }
    Get-ChildItem -LiteralPath $Folder -File -Filter '*.bat' |
        Where-Object { $_.Name -match '^general(?: \([A-Za-z0-9 _-]+\))?\.bat$' -and -not ($_.Attributes -band [IO.FileAttributes]::ReparsePoint) } |
        Sort-Object @{ Expression = { if ($_.Name -eq $preferred) { 0 } elseif ($_.Name -eq 'general.bat') { 1 } else { 2 } } },
            @{ Expression = { [regex]::Replace($_.Name, '\d+', { param($match) $match.Value.PadLeft(8, '0') }) } } |
        Select-Object -ExpandProperty Name
}

function Get-ProfilePath([string]$Name) {
    if (-not $Name -or $Name -notin @(Read-Profiles $state.Root)) { throw 'BAT-профиль не найден в папке Zapret.' }
    Join-Path $state.Root $Name
}

function Get-BatchArgument([string]$Path) { '/d /c ""{0}""' -f $Path }

function Read-Worker {
    if (-not $state.Root) { return }
    $program = Join-Path $state.Root 'bin\winws.exe'
    Get-Process -Name winws -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $program } | Select-Object -First 1
}

function Stop-Zapret {
    if (-not $state.Root) { return }
    $program = Join-Path $state.Root 'bin\winws.exe'
    foreach ($process in Get-Process -Name winws -ErrorAction SilentlyContinue) {
        if ($process.Path -ne $program -or $process.HasExited) { continue }
        $service = Get-CimInstance Win32_Service -Filter "Name='zapret' AND ProcessId=$($process.Id)"
        if ($service) { Stop-Service -Name zapret }
        elseif (-not $process.HasExited) {
            $process.Kill()
            if (-not $process.WaitForExit(6500)) { throw 'Windows ещё не остановила winws.exe.' }
        }
    }
}

function Start-Zapret {
    if (Read-Worker) { throw 'Zapret уже работает. Сначала останови его.' }
    if (Get-Process -Name winws -ErrorAction SilentlyContinue) { throw 'Уже запущен winws.exe из другой папки. Сначала останови его в той сборке.' }
    $protected = Get-ProtectedRoot $state.Root
    if ($protected -ne $state.Root) {
        Put-Root $protected $state.Selected
        Write-Preferences
    }
    $path = Get-ProfilePath $state.Selected
    $process = Start-Process -FilePath $cmd -ArgumentList (Get-BatchArgument $path) -WorkingDirectory $state.Root -WindowStyle Hidden -PassThru
    $state.Pending = @{ Deadline = [DateTime]::UtcNow.AddSeconds(14); Command = $process; Name = $state.Selected; Candidate = $null }
}

function Get-BootTask {
    try { Get-ScheduledTask -TaskName $taskName -TaskPath '\' }
    catch { if ($_.CategoryInfo.Category -ne 'ObjectNotFound') { throw } }
}

function Test-SystemAccount([string]$Account) {
    if ($Account -in @('S-1-5-18', 'SYSTEM')) { return $true }
    if (-not $Account) { return $false }
    try {
        $identity = New-Object Security.Principal.NTAccount($Account)
        return $identity.Translate([Security.Principal.SecurityIdentifier]).Value -eq 'S-1-5-18'
    } catch [Security.Principal.IdentityNotMappedException] { return $false }
}

function Read-Boot($Task) {
    $result = @{ Exists = [bool]$Task; Enabled = $false; Profile = $null; Folder = $null; Conflict = $false }
    if (-not $Task) { return $result }
    $result.Enabled = $Task.Settings.Enabled
    $result.Conflict = $true
    if (@($Task.Actions).Count -ne 1 -or @($Task.Triggers).Count -ne 1 -or
        $Task.Triggers[0].CimClass.CimClassName -ne 'MSFT_TaskBootTrigger' -or -not $Task.Triggers[0].Enabled -or
        -not (Test-SystemAccount $Task.Principal.UserId)) { return $result }

    $action = $Task.Actions[0]
    if ($action.Execute -ne $cmd -or $action.Arguments -notmatch '^/d /c ""([^"%]+\.bat)""$') { return $result }
    $path = $Matches[1]
    if (-not [IO.Path]::IsPathRooted($path) -or [IO.Path]::GetDirectoryName($path) -ne $action.WorkingDirectory) { return $result }
    $result.Profile = [IO.Path]::GetFileName($path)
    $result.Folder = $action.WorkingDirectory
    $result.Conflict = $false
    return $result
}

function Save-Boot([bool]$Enabled, [string]$Name, [string]$Root = $state.Root) {
    $task = Get-BootTask
    $original = Read-Boot $task
    if ($original.Conflict) { throw 'Проверь одноимённое задание в Планировщике заданий Windows.' }
    if (-not $Enabled) {
        if ($task -and $original.Enabled) { Disable-ScheduledTask -InputObject $task | Out-Null }
        return
    }
    if ($Name -notin @(Read-Profiles $Root)) { throw 'Выбранный BAT-профиль отсутствует.' }
    $protected = Get-ProtectedRoot $Root
    $path = Join-Path $protected $Name
    if (-not [IO.File]::Exists($path)) { throw 'Профиль отсутствует в проверенной сборке.' }
    if ($task -and $original.Folder -eq $protected -and $original.Profile -eq $Name) {
        if (-not $original.Enabled) { Enable-ScheduledTask -InputObject $task | Out-Null }
        return
    }

    $action = New-ScheduledTaskAction -Execute $cmd -Argument (Get-BatchArgument $path) -WorkingDirectory $protected
    if ($task) {
        $task = Set-ScheduledTask -TaskName $taskName -TaskPath '\' -Action $action
        if (-not $original.Enabled) { Enable-ScheduledTask -InputObject $task | Out-Null }
    } else {
        $runAs = New-ScheduledTaskPrincipal -UserId 'S-1-5-18' -LogonType ServiceAccount -RunLevel Highest
        $settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries `
            -ExecutionTimeLimit ([TimeSpan]::Zero) -MultipleInstances IgnoreNew
        Register-ScheduledTask -TaskName $taskName -TaskPath '\' -Action $action -Trigger (New-ScheduledTaskTrigger -AtStartup) `
            -Principal $runAs -Settings $settings -Description 'Starts the selected Zapret batch file when Windows boots.' | Out-Null
    }
}

function Test-PortRange([string]$Value) {
    foreach ($part in $Value.Split(',')) {
        if ($part -notmatch '^([1-9][0-9]{0,4})(?:-([1-9][0-9]{0,4}))?$') { return $false }
        $first = [int]$Matches[1]
        $last = if ($Matches[2]) { [int]$Matches[2] } else { $first }
        if ($last -gt 65535 -or $first -gt $last) { return $false }
    }
    return $true
}

function Read-Filters {
    $filters = @{ Mode = 'disabled'; Tcp = $defaultPorts; Udp = $defaultPorts; Updates = $false }
    if (-not $state.Root) { return $filters }
    $game = Join-Path $state.Root 'utils\game_filter.enabled'
    $filters.Updates = Test-Path -LiteralPath (Join-Path $state.Root 'utils\check_updates.enabled') -PathType Leaf
    if (Test-Path -LiteralPath $game -PathType Leaf) {
        foreach ($line in Get-Content -LiteralPath $game) {
            $name, $value = $line.Trim().ToLowerInvariant() -split '=', 2
            if ($value) { $value = $value.Trim() }
            if ($name -eq 'mode' -and $value -in $modes) { $filters.Mode = $value }
            if ($name -eq 'all' -or ($name -in @('tcp','udp') -and -not $value)) { $filters.Mode = $name }
            if ($name -in @('tcp','udp') -and (Test-PortRange $value)) { $filters[$name] = $value }
        }
    }
    return $filters
}

function Save-Filters {
    if (-not $state.Root) { throw 'Сначала выбери папку Zapret.' }
    $tcp = $ui.TcpPorts.Text.Replace(' ', '')
    $udp = $ui.UdpPorts.Text.Replace(' ', '')
    if (-not (Test-PortRange $tcp) -or -not (Test-PortRange $udp)) {
        throw 'Введи порты от 1 до 65535. Пример: 443,3074-3076.'
    }
    $mode = $modes[$ui.GameMode.SelectedIndex]
    Write-LocalFile (Join-Path $state.Root 'utils\game_filter.enabled') "mode=$mode`r`ntcp=$tcp`r`nudp=$udp`r`n"
    $updates = Join-Path $state.Root 'utils\check_updates.enabled'
    $exists = Test-Path -LiteralPath $updates -PathType Leaf
    if ($ui.CheckUpdates.IsChecked -and -not $exists) { Write-LocalFile $updates "ENABLED`r`n" }
    if (-not $ui.CheckUpdates.IsChecked -and $exists) { Remove-Item -LiteralPath $updates }
    $ui.TcpPorts.Text = $tcp
    $ui.UdpPorts.Text = $udp
}

function Fade-In([Windows.UIElement]$Element) {
    if (-not $window.IsLoaded -or -not [Windows.SystemParameters]::ClientAreaAnimation) { return }
    $fade = [Windows.Media.Animation.DoubleAnimation]::new(0.62, 1.0, [Windows.Duration]::new([TimeSpan]::FromMilliseconds(170)))
    $fade.FillBehavior = 'Stop'
    $Element.BeginAnimation([Windows.UIElement]::OpacityProperty, $fade)
}

function Set-ButtonLabel($Button, [string]$Label, [string]$Glyph) {
    if ($Button.Content -is [Windows.Controls.StackPanel] -and $Button.Content.Children[1].Text -eq $Label) { return }
    $row = [Windows.Controls.StackPanel]::new()
    $row.Orientation = 'Horizontal'
    $icon = [Windows.Controls.TextBlock]::new()
    $icon.FontFamily = 'Segoe MDL2 Assets'
    $icon.Text = [char][Convert]::ToInt32($Glyph,16)
    $icon.Margin = '0,0,8,0'
    $icon.VerticalAlignment = 'Center'
    $text = [Windows.Controls.TextBlock]::new()
    $text.Text = $Label
    foreach ($block in @($icon,$text)) {
        $binding = [Windows.Data.Binding]::new('Foreground')
        $binding.Source = $Button
        [void]$block.SetBinding([Windows.Controls.TextBlock]::ForegroundProperty,$binding)
        [void]$row.Children.Add($block)
    }
    $Button.Content = $row
    [Windows.Automation.AutomationProperties]::SetName($Button,$Label)
}

function Initialize-ActionHelp {
    $actions = [ordered]@{
        NavHome = 'E80F|Состояние Zapret и управление запуском.'
        NavProfiles = 'E8FD|Найди и выбери BAT-профиль.'
        NavSettings = 'E713|Настройки автозапуска, игрового фильтра и папок.'
        NavService = 'E90F|Команды службы, обновления и диагностика.'
        GitHubUpdates = 'E895|Проверить стабильный релиз и скачать официальную сборку.'
        Guide = 'E82D|Открыть инструкции по настройке Zapret.'
        Back = 'E72B|Вернуться на предыдущий экран.'
        ToggleConnection = 'E768|Запустить выбранный профиль или остановить работающий Zapret.'
        RestartConnection = 'E72C|Остановить текущий процесс и запустить выбранный профиль.'
        ManageProfiles = 'E8FD|Перейти к списку BAT-профилей.'
        ManageBoot = 'E713|Выбрать профиль для запуска при загрузке Windows.'
        ProfileSearch = 'E721|Фильтровать список по имени BAT-файла.'
        UseProfile = 'E73E|Сделать выделенный профиль основным для ручного запуска.'
        Service1 = 'E896|Установить выбранный профиль как службу Windows.'
        Service2 = 'E74D|Остановить и удалить службы Zapret и WinDivert.'
        Service3 = 'E946|Показать состояние процесса и служб.'
        Service4 = 'E7FC|Настроить фильтрацию TCP и UDP для игр.'
        Service5 = 'E71C|Выбрать режим обработки списка IP-адресов.'
        Service6 = 'E72C|Настроить проверку новой версии при старте.'
        Service7 = 'E8AB|Открыть выбор файлов подмены для активных профилей.'
        Service8 = 'E896|Скачать актуальный список IP-адресов.'
        Service9 = 'E8A5|Проверить рекомендуемые записи для файла hosts.'
        Service10 = 'E895|Сравнить версию сборки с опубликованной.'
        Service11 = 'E9D9|Проверить службы и состояние системы.'
        Service12 = 'E9D2|Проверить доступность сайтов с разными профилями.'
        BootEnabled = 'E7E8|Включить или отключить задание автозапуска Windows.'
        BootProfile = 'E8FD|Выбрать BAT, который запустится при загрузке Windows.'
        SaveBoot = 'E74E|Применить параметры автозапуска.'
        GameMode = 'E7FC|Выбрать, какие протоколы обрабатывает игровой фильтр.'
        TcpPorts = 'E8A4|Указать TCP-порты и диапазоны через запятую.'
        UdpPorts = 'E8A4|Указать UDP-порты и диапазоны через запятую.'
        CheckUpdates = 'E72C|Проверять и скачивать стабильные релизы Flowseal, пока приложение открыто.'
        SaveFilters = 'E74E|Записать параметры фильтра и проверки обновлений.'
        ChooseRoot = 'E8DA|Указать другую папку со сборкой Zapret.'
        OpenRoot = 'E838|Открыть папку Zapret в Проводнике.'
        OpenHosts = 'E8A5|Редактировать список своих доменов.'
        OpenExclusions = 'E711|Редактировать список доменов, исключённых из фильтрации.'
        OpenService = 'E90F|Перейти к управлению службой и диагностике.'
        MinimizeWindow = 'E921|Свернуть окно на панель задач.'
        MaximizeWindow = 'E922|Развернуть окно или восстановить его размер.'
        CloseWindow = 'E8BB|Закрыть интерфейс. Запущенный профиль продолжит работу.'
    }
    foreach ($key in $actions.Keys) {
        $control = $ui[$key]
        $glyph, $description = $actions[$key].Split('|',2)
        if ($control -is [Windows.Controls.ContentControl] -and $control.Content -is [string] -and
            $key -notin @('MinimizeWindow','MaximizeWindow','CloseWindow','ToggleConnection')) {
            $label = if ($key -eq 'Back') { 'Назад' } else { $control.Content }
            Set-ButtonLabel $control $label $glyph
        }
        $control.ToolTip = $description
        [Windows.Controls.ToolTipService]::SetShowOnDisabled($control,$true)
        [Windows.Automation.AutomationProperties]::SetHelpText($control,$description)
        $control.Add_MouseEnter({ param($sender) $ui.ActionHelp.Text = $sender.ToolTip })
        $control.Add_GotKeyboardFocus({ param($sender) $ui.ActionHelp.Text = $sender.ToolTip })
    }
    $ui.ActionHelp.Text = 'Наведи на действие, чтобы прочитать, что оно делает.'
}

function Show-Feedback([string]$Message, [switch]$Failure) {
    $changed = $ui.Feedback.Text -ne $Message
    $ui.Feedback.Text = $Message
    $ui.Feedback.Foreground = if ($Failure) { $warning } else { $muted }
    if ($Message -and $changed) { Fade-In $ui.Feedback }
}

function Update-BootControls {
    $canEdit = $null -ne $state.Boot -and -not $state.Boot.Conflict
    $ui.BootEnabled.IsEnabled = $canEdit -and ($state.Root -or $state.Boot.Exists)
    $ui.BootProfile.IsEnabled = $canEdit -and $state.Root -and $ui.BootEnabled.IsChecked
    $ui.SaveBoot.IsEnabled = $ui.BootEnabled.IsEnabled -and (-not $ui.BootEnabled.IsChecked -or $ui.BootProfile.SelectedItem)
}

function Put-Boot {
    $boot = $state.Boot
    $current = $boot -and $boot.Folder -eq $state.Root
    $ui.BootSummary.Text = if (-not $boot) { 'Статус неизвестен' } elseif ($boot.Conflict) { 'Проверь задание' }
        elseif (-not $boot.Enabled) { 'Выключен' } elseif (-not $current) { 'Другая папка' } else { $boot.Profile }
    $ui.BootSummary.ToolTip = $boot.Profile
    $ui.BootDetail.Text = if (-not $boot) { 'Планировщик заданий недоступен.' }
        elseif ($boot.Conflict) { 'Одноимённое задание уже есть. Проверь его в Планировщике Windows.' }
        elseif ($boot.Enabled -and -not $current) { 'Автозапуск указывает на другую папку. Сохрани, чтобы привязать выбранную сборку.' }
        elseif ($boot.Enabled -and $boot.Profile -notin $state.Profiles) { 'BAT-файл автозапуска не найден. Выбери другой профиль.' }
        else { 'Запуск до входа в аккаунт. Профиль можно выбрать отдельно от ручного запуска.' }
    $ui.BootEnabled.IsChecked = $boot -and $boot.Enabled
    $ui.BootProfile.ItemsSource = [string[]]$state.Profiles
    $ui.BootProfile.SelectedItem = if ($current -and $boot.Profile -in $state.Profiles) { $boot.Profile } else { $state.Selected }
    Update-BootControls
}

function Put-Filters {
    $filters = Read-Filters
    $ui.GameMode.SelectedIndex = [array]::IndexOf($modes, $filters.Mode)
    $ui.TcpPorts.Text = $filters.Tcp
    $ui.UdpPorts.Text = $filters.Udp
    $ui.CheckUpdates.IsChecked = $filters.Updates
}

function Put-Root([string]$Path, [string]$Profile) {
    $state.Root = if ($Path) { $Path } else { $null }
    $state.Profiles = @(Read-Profiles $Path)
    $state.Selected = if ($Profile -in $state.Profiles) { $Profile } else { $state.Profiles | Select-Object -First 1 }
    $ui.RootPath.Text = if ($Path) { $Path } else { 'Укажи папку, где находятся service.bat и bin\winws.exe.' }
    $ui.BuildLabel.Text = if ($Path -match '(\d+\.\d+\.\d+)(?:[\\/])?$') { 'Windows · ' + $Matches[1] } else { 'Windows' }
    foreach ($control in @('OpenRoot', 'OpenHosts', 'OpenExclusions', 'OpenService', 'GameMode', 'TcpPorts', 'UdpPorts', 'CheckUpdates', 'SaveFilters')) {
        $ui[$control].IsEnabled = [bool]$Path
    }
    Put-Boot
    Put-Filters
}

function Set-ProfileList {
    $candidate = if ($ui.ProfileList.SelectedItem) { $ui.ProfileList.SelectedItem } else { $state.Selected }
    $needle = $ui.ProfileSearch.Text.Trim()
    $results = @($state.Profiles | Where-Object { $_.IndexOf($needle, [StringComparison]::OrdinalIgnoreCase) -ge 0 })
    $ui.ProfileList.ItemsSource = [string[]]$results
    if ($candidate -in $results) {
        $ui.ProfileList.SelectedItem = $candidate
        $ui.ProfileList.ScrollIntoView($candidate)
    }
    $ui.ProfileCount.Text = 'Найдено: {0} из {1}' -f $results.Count, $state.Profiles.Count
    $ui.EmptyProfiles.Visibility = if ($results.Count) { 'Collapsed' } else { 'Visible' }
    $ui.UseProfile.IsEnabled = [bool]$ui.ProfileList.SelectedItem
}

function Update-Overview {
    $worker = $state.Worker
    $active = $state.WorkerKnown -and $null -ne $worker
    $starting = $null -ne $state.Pending
    $previousBadge = $ui.StateBadge.Text
    $ui.StateBadge.Text = if ($starting) { 'Запускается' } elseif (-not $state.Root) { 'Сборка не выбрана' }
        elseif ($state.OtherWorker) { 'Другая сборка' }
        elseif (-not $state.WorkerKnown) { 'Статус неизвестен' } elseif ($active) { 'Запущен' } else { 'Остановлен' }
    $ui.StateTitle.Text = if ($starting) { 'Запускаем Zapret' } elseif ($active) { 'Zapret работает' }
        elseif ($state.OtherWorker) { 'Zapret уже запущен' }
        elseif ($state.WorkerKnown -and $state.Root) { 'Zapret остановлен' } else { 'Zapret' }
    $ui.StateDetail.Text = if ($starting) { $state.Pending.Name }
        elseif (-not $state.Root) { 'Выбери папку со сборкой в настройках.' }
        elseif (-not $state.WorkerKnown) { 'Не удалось определить состояние winws.exe.' }
        elseif ($state.OtherWorker) { 'Работает winws.exe из другой папки. Выбери эту папку в настройках или останови ту сборку.' }
        elseif ($active -and $state.Active -and $worker.Id -eq $state.Active.Id -and $worker.StartTime -eq $state.Active.StartTime) { 'Активный профиль: ' + $state.Active.Name }
        elseif ($active) { 'Процесс winws.exe активен. PID ' + $worker.Id + '.' }
        elseif ($state.Selected) { 'Запусти выбранный BAT-профиль.' } else { 'В папке нет BAT-профилей.' }
    $ui.SelectedSummary.Text = if ($state.Selected) { $state.Selected } else { 'Нет профиля' }
    $ui.SelectedSummary.ToolTip = $state.Selected
    $statusColor = if ($active) { $mint } else { $muted }
    $ui.StatusDot.Fill = $statusColor
    $ui.SignalPath.Stroke = $statusColor
    $actionLabel = if (-not $state.Root) { 'Выбрать папку' } elseif ($starting) { 'Запускается…' } elseif ($active) { 'Выключить Zapret' } else { 'Запустить' }
    $actionGlyph = if (-not $state.Root) { 'E838' } elseif ($starting) { 'E72C' } elseif ($active) { 'E71A' } else { 'E768' }
    Set-ButtonLabel $ui.ToggleConnection $actionLabel $actionGlyph
    if ($previousBadge -ne $ui.StateBadge.Text) { Fade-In $ui.StateBadge; Fade-In $ui.SignalPath }
    $ui.ToggleConnection.IsEnabled = -not $starting -and (-not $state.Root -or ($state.WorkerKnown -and -not $state.OtherWorker -and ($active -or $state.Selected)))
    $ui.RestartConnection.Visibility = if ($active -and -not $starting) { 'Visible' } else { 'Collapsed' }
    $ui.RestartConnection.IsEnabled = [bool]$state.Selected
    $ui.ChooseRoot.IsEnabled = -not $starting -and -not $active
}

function Refresh-Worker {
    $state.Worker = Read-Worker
    $state.WorkerKnown = $true
    $state.OtherWorker = $state.Root -and -not $state.Worker -and [bool](Get-Process -Name winws -ErrorAction SilentlyContinue)
    if ($state.Pending) {
        $pending = $state.Pending
        $worker = $state.Worker
        if ($worker -and $pending.Candidate -eq $worker.Id) {
            $state.Active = @{ Id = $worker.Id; StartTime = $worker.StartTime; Name = $pending.Name }
            $state.Pending = $null
            $pending.Command.Dispose()
            Show-Feedback 'BAT-профиль запущен.'
        } elseif ([DateTime]::UtcNow -ge $pending.Deadline) {
            $exitInfo = if ($pending.Command.HasExited) { ' Код BAT: ' + $pending.Command.ExitCode + '.' } else { '' }
            $state.Pending = $null
            $pending.Command.Dispose()
            Show-Feedback ('winws.exe не запустился. Попробуй другой профиль.' + $exitInfo) -Failure
        } else {
            $pending.Candidate = if ($worker) { $worker.Id } else { $null }
        }
    }
    Update-Overview
}

function Run-Safely([scriptblock]$Action) {
    try { & $Action }
    catch { Show-Feedback $_.Exception.Message -Failure }
}

function Change-Page([int]$Index, [bool]$Remember = $true) {
    if ($state.Page -eq $Index) { return }
    if ($Index -eq 0) { $history.Clear() }
    elseif ($Remember -and $state.Page -ge 0) { $history.Push($state.Page) }
    $ui.Back.Visibility = if ($Index -ne 0 -and $history.Count) { "Visible" } else { "Collapsed" }
    $state.Page = $Index
    $ui.PageTitle.Text = @('Обзор','Профили','Настройки','Сервис','Операция')[$Index]
    if ($Index -eq 4 -and $operation.Title) { $ui.PageTitle.Text = $operation.Title }
    for ($i = 0; $i -lt $pages.Length; $i++) {
        $active = $i -eq $Index
        $pages[$i].Visibility = if ($active) { 'Visible' } else { 'Collapsed' }
        if ($i -ge $nav.Count) { continue }
        $nav[$i].Background = if ($active) { $activeNav } else { [Windows.Media.Brushes]::Transparent }
        $nav[$i].BorderBrush = if ($active) { $activeStroke } else { [Windows.Media.Brushes]::Transparent }
        $nav[$i].Foreground = if ($active) { $light } else { $muted }
    }
    Show-Feedback ''
    if ($Index -eq 1) { Set-ProfileList }
    Fade-In $pages[$Index]
}

function Invoke-ServiceAction([int]$Number) {
    if (-not $state.Root) { throw 'Сначала выбери папку Zapret в настройках.' }
    if ($Number -in @(4,6)) {
        Put-Filters
        Change-Page 2
        $field = if ($Number -eq 4) { $ui.GameMode } else { $ui.CheckUpdates }
        $field.BringIntoView()
        [void]$field.Focus()
        return
    }
    if ($Number -notin (1..12)) { throw 'Неизвестная команда.' }
    if ($Number -in @(1,2)) {
        $message = if ($Number -eq 1) { 'Установить службу Windows? После выбора профиля служба будет запускаться при загрузке ПК. Если включено задание автозапуска, сначала выключи его в настройках.' }
                   else { 'Удалить службы Zapret и WinDivert и остановить запущенный winws.exe?' }
        if ([Windows.MessageBox]::Show($window,$message,'Службы Zapret','YesNo','Question','No') -ne 'Yes') { return }
    }
    if ($Number -eq 10) { Check-Release; return }
    if ($Number -eq 9) { Show-HostsUpdate; return }
    Start-ServiceOperation $Number
}

function Show-Guide {
    $guide = [Windows.Window]::new()
    $guide.Title = 'Справочник · Zapret Control'
    $guide.Owner = $window
    $guide.WindowStartupLocation = 'CenterOwner'
    $guide.Width = 690
    $guide.Height = [Math]::Min(705,[Windows.SystemParameters]::WorkArea.Height)
    $guide.MinWidth = 410
    $guide.Resources = $window.Resources
    $guide.Background = $window.Background
    $guide.Icon = $window.Icon
    $chrome = [Windows.Shell.WindowChrome]::new()
    $chrome.CaptionHeight = 38
    $chrome.GlassFrameThickness = '0'
    $chrome.UseAeroCaptionButtons = $false
    [Windows.Shell.WindowChrome]::SetWindowChrome($guide,$chrome)
    $guide.FontFamily = $window.FontFamily
    $guide.FontSize = 16
    $dock = [Windows.Controls.DockPanel]::new()
    $bodyDock = [Windows.Controls.DockPanel]::new()
    $bodyDock.Margin = '25,12,25,20'
    $titleBar = [Windows.Controls.DockPanel]::new()
    $titleBar.Height = 39
    $titleBar.Background = $brushes.ConvertFromString('#291934')
    [Windows.Controls.DockPanel]::SetDock($titleBar,'Top')
    $caption = [Windows.Controls.TextBlock]::new()
    $caption.Text = $guide.Title
    $caption.Margin = '13,0,0,0'
    $caption.FontSize = 13
    $caption.VerticalAlignment = 'Center'
    $close = [Windows.Controls.Button]::new()
    $close.Content = '×'
    $close.MinHeight = 0
    $close.Width = 46
    $close.Padding = '0'
    [Windows.Automation.AutomationProperties]::SetName($close,'Закрыть справочник')
    [Windows.Shell.WindowChrome]::SetIsHitTestVisibleInChrome($close,$true)
    [Windows.Controls.DockPanel]::SetDock($close,'Right')
    $close.Add_Click({ $guide.Close() })
    [void]$titleBar.Children.Add($close)
    [void]$titleBar.Children.Add($caption)
    [void]$dock.Children.Add($titleBar)
    $back = [Windows.Controls.Button]::new()
    $back.Content = '←  Назад'
    $back.HorizontalAlignment = 'Left'
    $back.Add_Click({ $guide.Close() })
    [Windows.Controls.DockPanel]::SetDock($back,'Top')
    [void]$bodyDock.Children.Add($back)
    $scroll = [Windows.Controls.ScrollViewer]::new()
    $scroll.VerticalScrollBarVisibility = 'Auto'
    $panel = [Windows.Controls.StackPanel]::new()
    foreach ($entry in @(
        @('Первый запуск','Распакуй архив целиком. Открой Start Zapret Control.cmd и подтверди запрос Windows. На экране «Обзор» нажми «Запустить», затем проверь нужный сайт или звонок в Discord.'),
        @('Как подобрать профиль','В разделе «Сервис» открой «Протестировать профили». В тестах выбери Standard tests, затем All configs. Вернись в «Профили», выбери подходящий BAT и запусти его. Если Zapret уже работает, нажми «Перезапустить».'),
        @('Запуск вместе с Windows','В настройках отметь автозапуск, выбери проверенный профиль и сохрани. Другой вариант — установить службу через «Сервис». Выбери один способ автозапуска, чтобы две копии не стартовали одновременно.'),
        @('Игры и списки адресов','В игровом фильтре выбери протокол игры и диапазон портов, сохрани и перезапусти профиль. Для добавления домена открой «Мои домены». Добавь по одному имени на строку. Для доменов, которые нужно пропускать, используй «Исключения».'),
        @('Если сайт не открывается','Проверь состояние службы в разделе «Сервис». Затем запусти диагностику и прочитай результат. Если процесс запущен, попробуй другой профиль и снова проверь сайт.'),
        @('Обновление hosts','Команда в разделе «Сервис» проверяет список и при необходимости открывает предложенные записи. Просмотри их перед сохранением в системный файл hosts.')
    )) {
        $title = [Windows.Controls.TextBlock]::new()
        $title.Text = $entry[0]
        $title.FontFamily = 'Georgia'
        $title.FontSize = 24
        $title.Margin = '0,20,0,6'
        [void]$panel.Children.Add($title)
        $body = [Windows.Controls.TextBlock]::new()
        $body.Text = $entry[1]
        $body.TextWrapping = 'Wrap'
        $body.LineHeight = 25
        [void]$panel.Children.Add($body)
    }
    $sourceButton = [Windows.Controls.Button]::new()
    $sourceButton.Content = 'Инструкция Flowseal на GitHub ↗'
    $sourceButton.Margin = '0,22,0,8'
    $sourceButton.Add_Click({ Start-Process 'https://github.com/Flowseal/zapret-discord-youtube#readme' })
    [void]$panel.Children.Add($sourceButton)
    $scroll.Content = $panel
    [void]$bodyDock.Children.Add($scroll)
    [void]$dock.Children.Add($bodyDock)
    $guide.Content = $dock
    [void]$guide.ShowDialog()
}

function Choose-Root {
    if ($operation.Process -or $operation.Job) { throw 'Дождись завершения операции.' }
    if ($state.Pending -or $state.Worker) { throw 'Останови Zapret перед сменой папки.' }
    $picker = New-Object Windows.Forms.FolderBrowserDialog
    try {
        $picker.Description = 'Выбери папку с service.bat и bin\winws.exe'
        $picker.ShowNewFolderButton = $false
        if ($state.Root) { $picker.SelectedPath = $state.Root }
        if ($picker.ShowDialog() -ne [Windows.Forms.DialogResult]::OK) { return }
        if (-not (Test-ZapretFolder $picker.SelectedPath)) { throw 'В выбранной папке должны быть service.bat и bin\winws.exe.' }
        $source = (Get-Item -LiteralPath $picker.SelectedPath).FullName.TrimEnd('\')
        Put-Root (Get-ProtectedRoot $source) $preferred
        Write-Preferences
        Refresh-Worker
        Show-Feedback 'Папка Zapret выбрана.'
    } finally { $picker.Dispose() }
}

function Select-Profile {
    if (-not $ui.ProfileList.SelectedItem) { return }
    $state.Selected = [string]$ui.ProfileList.SelectedItem
    Write-Preferences
    Change-Page 0
    Update-Overview
    if ($state.Worker) { Show-Feedback 'Профиль выбран. Нажми «Перезапустить», чтобы применить его.' }
    elseif (-not $state.Pending) { Show-Feedback 'Профиль выбран и готов к запуску.' }
}

function Change-Connection([bool]$Restart) {
    if ($operation.Process) { throw 'Дождись завершения сервисной команды.' }
    if ($state.Pending) { return }
    if (-not $state.Root) { Change-Page 2; Choose-Root; return }
    $wasRunning = [bool](Read-Worker)
    if ($Restart -or -not $wasRunning) { [void](Get-ProfilePath $state.Selected) }
    try {
        if ($wasRunning) { Stop-Zapret }
        if ($Restart -or -not $wasRunning) { Start-Zapret; Show-Feedback '' }
        else { Show-Feedback 'Zapret остановлен.' }
    } finally { Refresh-Worker }
}

function Edit-List([string]$Name) {
    if (-not $state.Root) { throw 'Сначала выбери папку Zapret.' }
    $path = Join-Path $state.Root ('lists\' + $Name)
    Open-Editor $path $(if ($Name -eq 'list-general-user.txt') { 'Мои домены' } else { 'Исключения' })
}

function Export-Views([string]$Directory) {
    [void][IO.Directory]::CreateDirectory($Directory)
    $state.WorkerKnown = $true
    $state.Worker = @{ Id = 10988; StartTime = [DateTime]::Now }
    $state.Active = @{ Id = $state.Worker.Id; StartTime = $state.Worker.StartTime; Name = $preferred }
    $state.Boot = @{ Exists = $true; Enabled = $true; Profile = $preferred; Folder = $state.Root; Conflict = $false }
    Put-Boot
    Update-Overview
    $shell = $ui.WindowSurface
    for ($index = 0; $index -lt 6; $index++) {
        $title = @('overview', 'profiles', 'settings', 'settings-compact', 'overview-off', 'service')[$index]
        Change-Page @(0,1,2,2,0,3)[$index]
        if ($index -eq 4) { $state.Worker = $null; Update-Overview }
        $width, $height = if ($index -in @(3,4)) { 840, 555 } else { 1044, 695 }
        $shell.Measure([Windows.Size]::new($width, $height))
        $shell.Arrange([Windows.Rect]::new(0, 0, $width, $height))
        $shell.UpdateLayout()
        $bitmap = [Windows.Media.Imaging.RenderTargetBitmap]::new($width, $height, 96, 96, [Windows.Media.PixelFormats]::Pbgra32)
        $bitmap.Render($shell)
        $png = [Windows.Media.Imaging.PngBitmapEncoder]::new()
        $png.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($bitmap))
        $output = [IO.File]::Create((Join-Path $Directory ($title + '.png')))
        try { $png.Save($output) } finally { $output.Dispose() }
    }
}

try {
    if ($RenderFolder) {
        $root = Find-ZapretFolder
    } else {
        if (Test-Path -LiteralPath $configFile -PathType Leaf) {
            try { $state.Config = Get-Content -LiteralPath $configFile -Raw | ConvertFrom-Json } catch { $state.Config = $null }
        }
        $root = Find-ZapretFolder
    }

    if ($root -and -not $RenderFolder -and -not $VerifyFile) {
        $running = @(Get-Process -Name winws -ErrorAction SilentlyContinue | Where-Object { $_.Path })
        $managed = $running | Where-Object { [IO.Path]::GetDirectoryName([IO.Path]::GetDirectoryName([IO.Path]::GetDirectoryName($_.Path))) -eq $versionStore } | Select-Object -First 1
        if ($managed) { $root = [IO.Path]::GetDirectoryName([IO.Path]::GetDirectoryName($managed.Path)) }
        elseif (-not $running.Count -and [IO.File]::ReadAllText((Join-Path $root 'service.bat')) -match 'LOCAL_VERSION=1\.10\.4"') {
            $root = Get-ProtectedRoot $root
        }
    }
    $window = [Windows.Markup.XamlReader]::Parse($mainMarkup)
    $window.ShowInTaskbar = $true
    $iconPath = Join-Path $PSScriptRoot 'Zapret W.ico'
    if (Test-Path -LiteralPath $iconPath) {
        $iconStream = [IO.File]::OpenRead($iconPath)
        try {
            $decoder = [Windows.Media.Imaging.BitmapDecoder]::Create($iconStream,'None','OnLoad')
            $window.Icon = $decoder.Frames | Sort-Object PixelWidth -Descending | Select-Object -First 1
        }
        finally { $iconStream.Dispose() }
    }
    $ui = @{}
    foreach ($match in [regex]::Matches($mainMarkup, 'x:Name="(\w+)"')) {
        $name = $match.Groups[1].Value
        $element = $window.FindName($name)
        if ($element) { $ui[$name] = $element }
    }
    $history = [Collections.Generic.Stack[int]]::new()
    Initialize-ActionHelp
    $ui.MinimizeWindow.Add_Click({ [Windows.SystemCommands]::MinimizeWindow($window) })
    $ui.MaximizeWindow.Add_Click({
        if ($window.WindowState -eq 'Maximized') { [Windows.SystemCommands]::RestoreWindow($window) }
        else { [Windows.SystemCommands]::MaximizeWindow($window) }
    })
    $window.Add_StateChanged({ $ui.MaximizeWindow.Content = if ($window.WindowState -eq 'Maximized') { '❐' } else { '□' } })
    $ui.CloseWindow.Add_Click({ $window.Close() })
    $nav = @($ui.NavHome, $ui.NavProfiles, $ui.NavSettings, $ui.NavService)
    $pages = @($ui.HomeScroll, $ui.ProfilesPage, $ui.SettingsScroll, $ui.ServicePage, $ui.OperationPage)
    $brushes = [Windows.Media.BrushConverter]::new()
    $muted = $brushes.ConvertFromString('#CFC0D6')
    $light = $brushes.ConvertFromString('#FFF4E3')
    $mint = $brushes.ConvertFromString('#B176E8')
    $warning = $brushes.ConvertFromString('#DDC4F5')
    $activeNav = $brushes.ConvertFromString('#38234B')
    $activeStroke = $brushes.ConvertFromString('#543A6D')
    $ui.GameMode.ItemsSource = [string[]]@('Выключен', 'TCP и UDP', 'Только TCP', 'Только UDP')
    $bootError = $null
    if (-not $RenderFolder) { try { $state.Boot = Read-Boot (Get-BootTask) } catch { $bootError = $_ } }
    $selected = if ($state.Config.root -eq $root -and $state.Config.profile) { $state.Config.profile } else { $preferred }
    Put-Root $root $selected
    Change-Page 0

    if ($RenderFolder) { Export-Views $RenderFolder; return }
    Refresh-Worker
    if ($VerifyFile) {
        if ($bootError) { throw $bootError }
        $filters = Read-Filters
        @{
            Admin = $isAdmin; Folder = $state.Root; Profiles = $state.Profiles.Count; Selected = $state.Selected
            BootEnabled = $state.Boot.Enabled; BootProfile = $state.Boot.Profile; BootConflict = $state.Boot.Conflict
            Pid = if ($state.Worker) { $state.Worker.Id } else { $null }; Mode = $filters.Mode
            ValidPorts = (Test-PortRange $filters.Tcp) -and (Test-PortRange $filters.Udp)
            Validation = (Test-PortRange '443,3074-3076') -and -not (Test-PortRange '65536') -and -not (Test-PortRange '101-100')
        } | ConvertTo-Json | Set-Content -LiteralPath $VerifyFile -Encoding UTF8
        return
    }

    $mutex = [Threading.Mutex]::new($false, 'Local\ZapretControlWindow')
    $acquired = $false
    try {
        try { $acquired = $mutex.WaitOne(0) } catch [Threading.AbandonedMutexException] { $acquired = $true }
        if (-not $acquired) { [void][Windows.MessageBox]::Show('Zapret Control уже открыт.', $appTitle); return }
        $ui.NavHome.Add_Click({ Change-Page 0 })
        $ui.NavProfiles.Add_Click({ Change-Page 1 })
        $ui.NavSettings.Add_Click({ Change-Page 2 })
        $ui.ManageProfiles.Add_Click({ Change-Page 1 })
        $ui.ManageBoot.Add_Click({ Change-Page 2 })
        $ui.ToggleConnection.Add_Click({ Run-Safely { Change-Connection $false } })
        $ui.RestartConnection.Add_Click({ Run-Safely { Change-Connection $true } })
        $ui.ChooseRoot.Add_Click({ Run-Safely { Choose-Root } })
        $ui.OpenRoot.Add_Click({ Run-Safely { Start-Process -FilePath $state.Root } })
        $ui.OpenHosts.Add_Click({ Run-Safely { Edit-List 'list-general-user.txt' } })
        $ui.OpenExclusions.Add_Click({ Run-Safely { Edit-List 'list-exclude-user.txt' } })
        $ui.OpenService.Add_Click({ Change-Page 3 })
        $ui.NavService.Add_Click({ Change-Page 3 })
        $ui.NavOperation.Add_Click({ Change-Page 4 })
        $ui.Back.Add_Click({ if ($history.Count) { Change-Page ($history.Pop()) $false } })
        $ui.GitHubUpdates.Add_Click({ Run-Safely { Check-Release } })
        $ui.OperationSend.Add_Click({ Run-Safely { Send-OperationInput } })
        $ui.OperationInput.Add_KeyDown({ param($sender,$eventArgs)
            if ($eventArgs.Key -eq 'Enter') { $eventArgs.Handled = $true; Run-Safely { Send-OperationInput } }
        })
        $ui.OperationApply.Add_Click({ Run-Safely { Apply-Operation } })
        $ui.ReleaseLink.Add_Click({ Run-Safely { Start-Process -FilePath $operation.Release.Link } })
        $window.Add_Closing({ param($sender,$eventArgs)
            if ($operation.Process -or $operation.Job) { $eventArgs.Cancel = $true; Show-Feedback 'Дождись завершения операции.' }
        })
        $ui.Guide.Add_Click({ Run-Safely { Show-Guide } })
        foreach ($number in 1..12) {
            $ui["Service$number"].Add_Click({ param($sender,$eventArgs) Run-Safely { Invoke-ServiceAction ([int]$sender.Tag) } })
        }
        $ui.ProfileSearch.Add_TextChanged({ Set-ProfileList })
        $ui.ProfileList.Add_SelectionChanged({ $ui.UseProfile.IsEnabled = [bool]$ui.ProfileList.SelectedItem })
        $ui.ProfileList.Add_MouseDoubleClick({ param($sender, $eventArgs)
            if ([Windows.Controls.ItemsControl]::ContainerFromElement($sender, $eventArgs.OriginalSource) -is [Windows.Controls.ListBoxItem]) {
                Run-Safely { Select-Profile }
            }
        })
        $ui.ProfileList.Add_KeyDown({ param($sender, $eventArgs)
            if ($eventArgs.Key -eq 'Enter') { Run-Safely { Select-Profile }; $eventArgs.Handled = $true }
        })
        $ui.UseProfile.Add_Click({ Run-Safely { Select-Profile } })
        $ui.BootEnabled.Add_Checked({ Update-BootControls })
        $ui.BootEnabled.Add_Unchecked({ Update-BootControls })
        $ui.BootProfile.Add_SelectionChanged({ Update-BootControls })
        $ui.SaveBoot.Add_Click({ Run-Safely {
            Save-Boot $ui.BootEnabled.IsChecked $ui.BootProfile.SelectedItem
            $state.Boot = Read-Boot (Get-BootTask)
            Put-Boot
            if ($state.Boot.Enabled) { Show-Feedback ('Автозапуск включён для ' + $state.Boot.Profile + '.') }
            else { Show-Feedback 'Автозапуск выключен.' }
        } })
        $ui.SaveFilters.Add_Click({ Run-Safely {
            Save-Filters
            if ($state.Worker) { Show-Feedback 'Параметры сохранены. Перезапусти Zapret, чтобы применить игровой фильтр.' }
            else { Show-Feedback 'Параметры сохранены.' }
        } })
        $timer = [Windows.Threading.DispatcherTimer]::new()
        $timer.Interval = [TimeSpan]::FromMilliseconds(600)
        $timer.Add_Tick({ Run-Safely { Refresh-Worker; Update-Operation; Update-AutomaticProfiles } })
        $timer.Start()
        if (-not $state.Root) { Change-Page 2 }
        if ($bootError) { Show-Feedback $bootError.Exception.Message -Failure }
        try {
            Add-Type -Namespace ZapretControl -Name Taskbar -MemberDefinition @'
                [System.Runtime.InteropServices.DllImport("shell32.dll", CharSet = System.Runtime.InteropServices.CharSet.Unicode)]
                public static extern int SetCurrentProcessExplicitAppUserModelID(string id);
'@
            [void][ZapretControl.Taskbar]::SetCurrentProcessExplicitAppUserModelID('ZapretControl.Desktop')
        } catch { Write-Verbose 'Using Windows default taskbar grouping.' }
        [void]$window.ShowDialog()
    } finally {
        if ($timer) { $timer.Stop() }
        if ($acquired) { $mutex.ReleaseMutex() }
        $mutex.Dispose()
    }
} catch {
    if ($RenderFolder -or $VerifyFile) {
        $logPath = if ($RenderFolder) { $RenderFolder } else { $VerifyFile }
        $_ | Format-List * -Force | Out-String | Set-Content -LiteralPath ($logPath + '.error.txt') -Encoding UTF8
    } else { [void][Windows.MessageBox]::Show($_.Exception.Message, $appTitle, 'OK', 'Error') }
    exit 1
}

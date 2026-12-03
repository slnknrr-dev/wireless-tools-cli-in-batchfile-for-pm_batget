@rem iwconfig([-n] [iface [essid name|off]]): N in env:ERRORLEVEL
@rem   showOrConfigureWirelessInterface(arguments)
:iwconfig
@set ".iwc.dry="
@goto .argp.parse

@rem arg: -n --dry-run
:arg[-n][--dry-run]
@set ".iwc.dry=1"&@goto .argp.next

@rem arg: -h --help
:arg[-h][--help][-?]
@echo usage: %~n0 [-n] [interface [essid name^|off]]
@echo   essid name  connect with the saved profile "name"
@echo   essid off   disconnect
@echo   -n          print the netsh commands instead of running them
@set ".iwc.dry="&@set ".iwc.rc="&@goto .argp.stop

@rem main(): N in env:ERRORLEVEL
@rem   showOrChangeWireless()
:main
@set ".iwc.rc=0"&@set ".iwc.name="&@set ".iwc.miss="
@call "%~dp0..\..\.balib\ifname\ifname.cmd" :.ifn.load
  @if %argc% GEQ 1 (@set ".iwc.name=%argv[1]%")
  @if %argc% GEQ 1 (@call "%~dp0..\..\.balib\ifname\ifname.cmd" :.ifn.of.lx "%argv[1]%")
  @if %argc% GEQ 1 @if defined .ifn.r (@set ".iwc.name=%.ifn.r%")
  @if %argc% GEQ 2 (@call :.iwc.change&@goto main.end)
@call :.iwc.load
  @if NOT defined .iwc.name (@echo(lo        no wireless extensions.&@echo()
  @if /i "%.iwc.name%" == "lo" (@set ".iwc.hit=1"&@echo(lo        no wireless extensions.&@echo()
@for /l %%I in (1,1,%.ifn.n%) do @call :.iwc.row %%I
@for /l %%I in (1,1,%.iwc.n%) do @call :.iwc.show %%I
  @if defined .iwc.miss (@call :.iwc.none)
  @if defined .iwc.name @if NOT defined .iwc.hit (@set ".iwc.rc=1"&@echo(%argv[1]%: No such device>&2)
  :main.end
@call "%~dp0..\..\.balib\ifname\ifname.cmd" :.ifn.clean&@call :.iwc.clean&@set "ERRORLEVEL=%.iwc.rc%"&@goto .std.err.out

@rem iwc.row(nameIndex): void
@rem   printOneNamedInterface(pseudoInterfaceIndex)
:.iwc.row
@call set ".iwc.r.live=%%.ifn.live[%~1]%%"
  @if NOT defined .iwc.r.live (@goto .iwc.row.end)
@call set ".iwc.r.win=%%.ifn.win[%~1]%%"
@call set ".iwc.r.lx=%%.ifn.lx[%~1]%%"
@call set ".iwc.r.kind=%%.ifn.kind[%~1]%%"
  @if defined .iwc.name @if /i NOT "%.iwc.r.win%" == "%.iwc.name%" (@goto .iwc.row.end)
@set ".iwc.r.i="
@for /l %%J in (1,1,%.iwc.n%) do @call :.iwc.row.find %%J
  @if defined .iwc.r.i (@set ".iwc.lx=%.iwc.r.lx%"&@call :.iwc.show %.iwc.r.i%&@set ".iwc.lx="&@set ".iwc.done[%.iwc.r.i%]=1"&@goto .iwc.row.end)
@set ".iwc.hit=1"
  @if "%.iwc.r.kind%" == "wlan" (@set ".iwc.miss=1"&@goto .iwc.row.end)
@set ".iwc.r.lx=%.iwc.r.lx%          "
@echo(%.iwc.r.lx:~0,10%no wireless extensions.
@echo(
  :.iwc.row.end
@for /f "delims==" %%V in ('@set .iwc.r. 2^>NUL') do @set "%%V="
@goto :eof
  :.iwc.row.find
@call set ".iwc.t=%%.iwc.name[%~1]%%"
  @if /i "%.iwc.t%" == "%.iwc.r.win%" (@set ".iwc.r.i=%~1")
@goto :eof

@rem iwc.load(): void in env:.iwc.n .iwc.<field>[i]
@rem   readWirelessInterfacesFromNetsh()
:.iwc.load
@set ".iwc.n=0"&@set ".iwc.first="
  @if defined .iwc.input (@goto .iwc.load.file)
@for /f "delims=" %%L in ('@call "%WinDir%\System32\netsh.exe" wlan show interfaces 2^>NUL') do @set ".iwc.l=%%L"&@call :.iwc.load.line
@goto .iwc.load.end
  :.iwc.load.file
@for /f "usebackq delims=" %%L in ("%.iwc.input%") do @set ".iwc.l=%%L"&@call :.iwc.load.line
  :.iwc.load.end
@for %%V in (.iwc.l .iwc.v .iwc.lab .iwc.t .iwc.first) do @set "%%V="
@goto :eof
  :.iwc.load.line
@set ".iwc.l=%.iwc.l:"={q}%"
  @if NOT "%.iwc.l:~0,1%" == " " (@goto :eof)
@set ".iwc.lab="&@set ".iwc.v="
@for /f "tokens=1* delims=:" %%A in ("%.iwc.l%") do @set ".iwc.lab=%%A"&@for /f "tokens=*" %%V in ("%%B") do @set ".iwc.v=%%V"
  @if NOT defined .iwc.lab (@goto :eof)
@set ".iwc.lab=%.iwc.lab: =%"
  @if NOT defined .iwc.first (@set ".iwc.first=%.iwc.lab%")
  @if "%.iwc.lab%" == "%.iwc.first%" (@set /a ".iwc.n+=1"&@goto .iwc.load.name)
  @if "%.iwc.n%" == "0" (@goto :eof)
  @if NOT defined .iwc.v (@goto :eof)
@call :.iwc.trim
@set ".iwc.i=%.iwc.n%"
  @if /i "%.iwc.lab%" == "Rssi" (@set ".iwc.rssi[%.iwc.i%]=%.iwc.v%"&@goto :eof)
  @if /i "%.iwc.lab%" == "SSID" (@set ".iwc.ssid[%.iwc.i%]=%.iwc.v%"&@goto :eof)
  @if /i "%.iwc.lab%" == "BSSID" (@set ".iwc.ap[%.iwc.i%]=%.iwc.v%"&@goto :eof)
  @if /i "%.iwc.lab%" == "APBSSID" (@set ".iwc.ap[%.iwc.i%]=%.iwc.v%"&@goto :eof)
  @if "%.iwc.v:~0,6%" == "802.11" (@set ".iwc.radio[%.iwc.i%]=%.iwc.v:~6%"&@goto :eof)
  @if "%.iwc.v:~-1%" == "%%" (@set ".iwc.sig[%.iwc.i%]=%.iwc.v:~0,-1%"&@goto :eof)
  @if /i "%.iwc.v:~-3%" == "GHz" (@set ".iwc.band[%.iwc.i%]=%.iwc.v:~0,1%"&@goto :eof)
@call :.iwc.kind
  @if "%.iwc.k%" == "mac" (@call :.iwc.set.once mac&@goto :eof)
@set ".iwc.t=%.iwc.lab:(=%"
  @if NOT "%.iwc.t%" == "%.iwc.lab%" @if NOT "%.iwc.k%" == "text" (@call :.iwc.set.once rate&@goto :eof)
  @if "%.iwc.k%" == "int" (@call :.iwc.set.once chan)
@goto :eof
  :.iwc.load.name
@call :.iwc.trim
@set ".iwc.name[%.iwc.n%]=%.iwc.v%"
@goto :eof
  :.iwc.trim
  @if NOT defined .iwc.v (@goto :eof)
  @if "%.iwc.v:~-1%" == " " (@set ".iwc.v=%.iwc.v:~0,-1%"&@goto .iwc.trim)
@goto :eof
  :.iwc.set.once
@call set ".iwc.t=%%.iwc.%~1[%.iwc.i%]%%"
  @if NOT defined .iwc.t (@set ".iwc.%~1[%.iwc.i%]=%.iwc.v%")
@goto :eof

@rem iwc.kind(): S in env:.iwc.k
@rem   classifyValueByShape(valueIn.iwc.v)
:.iwc.kind
@set ".iwc.k=text"
@set ".iwc.t=x%.iwc.v%"
@for %%D in (0 1 2 3 4 5 6 7 8 9) do @call set ".iwc.t=%%.iwc.t:%%D=%%"
  @if "%.iwc.t%" == "x" (@set ".iwc.k=int"&@goto :eof)
  @if "%.iwc.t%" == "x." (@set ".iwc.k=dec"&@goto :eof)
  @if "%.iwc.t%" == "x," (@set ".iwc.k=dec"&@goto :eof)
  @if NOT "%.iwc.v:~17%" == "" (@goto :eof)
  @if "%.iwc.v:~16,1%" == "" (@goto :eof)
@set ".iwc.t=%.iwc.v:~2,1%%.iwc.v:~5,1%%.iwc.v:~8,1%%.iwc.v:~11,1%%.iwc.v:~14,1%"
  @if "%.iwc.t%" == ":::::" (@set ".iwc.k=mac")
@goto :eof

@rem iwc.show(index): void
@rem   printInterfaceLikeWirelessTools(interfaceIndex)
:.iwc.show
@call set ".iwc.t=%%.iwc.done[%~1]%%"
  @if defined .iwc.t (@goto :eof)
@for %%F in (name ssid ap radio sig band rate chan rssi) do @call set ".iwc.s.%%F=%%.iwc.%%F[%~1]%%"
  @if defined .iwc.name @if /i NOT "%.iwc.s.name%" == "%.iwc.name%" (@goto .iwc.show.end)
@set ".iwc.hit=1"
  @if defined .iwc.lx (@set ".iwc.s.name=%.iwc.lx%")
@set ".iwc.s.name=%.iwc.s.name%          "
@set ".iwc.say=%.iwc.s.name:~0,10%IEEE 802.11%.iwc.s.radio%  ESSID:"
  @if defined .iwc.s.ssid (@set ".iwc.say=%.iwc.say%{q}%.iwc.s.ssid%{q}") else (@set ".iwc.say=%.iwc.say%off/any")
@call :.iwc.say
  @if NOT defined .iwc.s.ssid (@echo(          Mode:Managed  Access Point: Not-Associated&@goto .iwc.show.blank)
@call :.iwc.freq
@set ".iwc.s.ap=%.iwc.s.ap:-=:%"
@for %%C in (A B C D E F) do @call set ".iwc.s.ap=%%.iwc.s.ap:%%C=%%C%%"
@echo(          Mode:Managed  %.iwc.s.freq%Access Point: %.iwc.s.ap%
  @if defined .iwc.s.rate (@echo(          Bit Rate=%.iwc.s.rate% Mb/s)
  @if NOT defined .iwc.s.sig (@goto .iwc.show.blank)
@set /a ".iwc.s.q=%.iwc.s.sig%*70/100"&@set /a ".iwc.s.dbm=%.iwc.s.sig%/2-100"
  @if defined .iwc.s.rssi (@set ".iwc.s.dbm=%.iwc.s.rssi%")
@echo(          Link Quality=%.iwc.s.q%/70  Signal level=%.iwc.s.dbm% dBm
  :.iwc.show.blank
@echo(
  :.iwc.show.end
@for /f "delims==" %%V in ('@set .iwc.s. 2^>NUL') do @set "%%V="
@goto :eof

@rem iwc.freq(): S in env:.iwc.s.freq
@rem   channelToFrequencyText(channelIn.iwc.s.chan, bandIn.iwc.s.band)
:.iwc.freq
@set ".iwc.s.freq="
  @if NOT defined .iwc.s.chan (@goto :eof)
@set /a ".iwc.t=5000+5*%.iwc.s.chan%"
  @if %.iwc.s.chan% LEQ 14 (@set /a ".iwc.t=2407+5*%.iwc.s.chan%")
  @if "%.iwc.s.chan%" == "14" (@set ".iwc.t=2484")
  @if "%.iwc.s.band%" == "6" (@set /a ".iwc.t=5950+5*%.iwc.s.chan%")
@set /a ".iwc.s.f1=%.iwc.t%/1000"&@set /a ".iwc.s.f2=%.iwc.t%%%1000+1000"
@set ".iwc.s.f2=%.iwc.s.f2:~1%"
  :.iwc.freq.trim
  @if "%.iwc.s.f2:~-1%" == "0" (@set ".iwc.s.f2=%.iwc.s.f2:~0,-1%"&@goto .iwc.freq.trim)
@set ".iwc.s.freq=Frequency:%.iwc.s.f1%"
  @if defined .iwc.s.f2 (@set ".iwc.s.freq=%.iwc.s.freq%.%.iwc.s.f2%")
@set ".iwc.s.freq=%.iwc.s.freq% GHz  "
@goto :eof

@rem iwc.say(): void
@rem   echoNeutralText(textIn.iwc.say)
:.iwc.say
@set ".iwc.say=%.iwc.say:^=^^%"
@set ".iwc.say=%.iwc.say:&=^&%"
@set ".iwc.say=%.iwc.say:|=^|%"
@set ".iwc.say=%.iwc.say:<=^<%"
@set ".iwc.say=%.iwc.say:>=^>%"
@echo(%.iwc.say:{q}=^"%
@set ".iwc.say="
@goto :eof

@rem iwc.none(): N in env:.iwc.rc
@rem   reportNoWirelessData()
:.iwc.none
@set ".iwc.rc=1"
  @if defined .iwc.input (@echo(%~n0: no wireless data in %.iwc.input%>&2&@goto :eof)
@call "%WinDir%\System32\netsh.exe" wlan show interfaces 1>&2
@goto :eof

@rem iwc.change(): N in env:.iwc.rc
@rem   connectOrDisconnect(argv[1..argc])
:.iwc.change
@set ".iwc.key=%argv[2]%"&@set ".iwc.val="
  @if NOT "%argc%" == "3" (@set ".iwc.rc=2"&@echo(%~n0: expected: interface essid name^|off>&2&@goto :eof)
  @if /i NOT "%.iwc.key%" == "essid" (@set ".iwc.rc=1"&@echo(%~n0: %.iwc.key%: not supported on Windows; only essid>&2&@goto :eof)
@set ".iwc.val=%argv[3]%"
  @if /i "%.iwc.val%" == "off" (@goto .iwc.change.off)
  @if defined .iwc.dry (@echo(netsh wlan connect name="%.iwc.val%" ssid="%.iwc.val%" interface="%.iwc.name%"&@goto :eof)
@"%WinDir%\System32\netsh.exe" wlan connect name="%.iwc.val%" ssid="%.iwc.val%" interface="%.iwc.name%"
  @if errorlevel 1 (@set ".iwc.rc=1")
@goto :eof
  :.iwc.change.off
  @if defined .iwc.dry (@echo(netsh wlan disconnect interface="%.iwc.name%"&@goto :eof)
@"%WinDir%\System32\netsh.exe" wlan disconnect interface="%.iwc.name%"
  @if errorlevel 1 (@set ".iwc.rc=1")
@goto :eof

@rem iwc.clean(): void
@rem   removeCommandVariables()
:.iwc.clean
@for %%P in (.iwc. argv[ argk[) do @for /f "delims==" %%V in ('@set %%P 2^>NUL') do @set "%%V="
@set "argc="
@goto :eof

@rem argp.parse(args...): goto main
@rem   parseCommandLineArgumentsInCallerFrame(commandLine)
:.argp.parse
@set ".argp.src=%~f0"&@set ".argp.name=%~n0"&@set ".argp.cli="
  @if NOT exist "%~f0" (@for %%E in (.cmd .bat) do @if exist "%~f0%%E" @set ".argp.src=%~f0%%E")
  :.argp.parse.init
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.begin
  @if defined .argp.err (@goto .argp.parse.fail)
  :.argp.parse.cap
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.cap.pre
@(
  @echo on
  @for %%# in (%%#) do rem # %1 #
) >"%.argp.tmp%"
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.cap.post
  @if defined .argp.end (@goto .argp.parse.run)
@shift /1
@goto .argp.parse.cap
  :.argp.parse.run
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.step
  @if defined .argp.err (@goto .argp.parse.fail)
  @if defined .argp.done (@goto .argp.parse.done)
@call :%.argp.hit%
  @if defined .argp.halt (@set ".argp.halt="&@goto .std.err.out)
@goto .argp.parse.run
  :.argp.parse.done
  @if defined .argp.cli (@echo(argc=%argc%&@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.clean&@set "ERRORLEVEL=0"&@goto .std.err.out)
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.clean
@goto main
  :.argp.parse.fail
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.fail.out
@goto .std.err.out

@rem argp.next(): void
@rem   returnFromHandlerToParser()
:.argp.next
@goto :eof

@rem argp.stop(): void in env:.argp.halt
@rem   endProgramFromHandler()
:.argp.stop
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.clean all
@set ".argp.halt=1"&@goto :eof

@rem argp.take(): goto .argp.ret
@rem   takeValueForHandler()
:.argp.take
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.pop
@goto %.argp.ret%

@rem argp.peek(): goto .argp.ret
@rem   lookAtNextWordForHandler()
:.argp.peek
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.look
@goto %.argp.ret%

@rem argp.need(): void in env:.argp.halt ERRORLEVEL
@rem   failForMissingValue()
:.argp.need
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.need.err
  :.argp.fail
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.fail.out
@set ".argp.halt=1"&@goto :eof

@rem std.errOut(): N in env:ERRORLEVEL
@rem   returnFrozenErrorLevel()
:.std.err.out
  @set "ERRORLEVEL="&@call "%WinDir%\System32\cmd.exe" /D /K @exit /B %ERRORLEVEL%

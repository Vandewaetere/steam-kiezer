-- Steam Kiezer: kies bij het starten tussen Steam voor Mac en Steam in CrossOver.

property bottleName : "Steam"
property wineTool : "/Applications/CrossOver.app/Contents/SharedSupport/CrossOver/bin/wine"
property steamExe : "C:\\Program Files (x86)\\Steam\\steam.exe"
property nativeApp : "/Applications/Steam.app"
property quitTimeout : 30

on run
	try
		set choice to button returned of (display dialog "Welke Steam wil je openen?" with title "Steam Kiezer" buttons {"Annuleer", "CrossOver", "Native"} default button "Native" cancel button "Annuleer")
	on error number -128
		return
	end try
	if choice is "Native" then
		openNative()
	else
		openCrossOver()
	end if
end run

on openNative()
	if not pathExists(nativeApp) then
		showError("Steam voor Mac staat niet in Programma's.")
		return
	end if
	if crossOverRunning() then
		runSteamExe("-shutdown")
		if not waitUntilClosed("crossover") then
			showError("Steam in CrossOver sluit niet af. Sluit het zelf en probeer opnieuw.")
			return
		end if
	end if
	do shell script "/usr/bin/open " & quoted form of nativeApp
end openNative

on openCrossOver()
	if not pathExists(wineTool) then
		showError("CrossOver staat niet in Programma's.")
		return
	end if
	if not pathExists(steamExePath()) then
		showError("Steam is nog niet geïnstalleerd in de CrossOver-bottle \"" & bottleName & "\". Installeer het eerst via CrossOver.")
		return
	end if
	if nativeRunning() then
		try
			tell application id "com.valvesoftware.steam" to quit
		end try
		if not waitUntilClosed("native") then
			showError("Steam voor Mac sluit niet af. Sluit het zelf en probeer opnieuw.")
			return
		end if
	end if
	runSteamExe("")
end openCrossOver

on steamExePath()
	return (POSIX path of (path to home folder)) & "Library/Application Support/CrossOver/Bottles/" & bottleName & "/drive_c/Program Files (x86)/Steam/steam.exe"
end steamExePath

on runSteamExe(extraArgument)
	do shell script quoted form of wineTool & " --bottle " & quoted form of bottleName & " --cx-app " & quoted form of steamExe & " " & extraArgument & " >/dev/null 2>&1 &"
end runSteamExe

on nativeRunning()
	return shellSucceeds("/usr/bin/pgrep -x steam_osx")
end nativeRunning

on crossOverRunning()
	-- [s] voorkomt dat de zoekopdracht zichzelf vindt.
	return shellSucceeds("/usr/bin/pgrep -i -f '[\\\\/][s]team\\.exe'")
end crossOverRunning

on waitUntilClosed(which)
	repeat quitTimeout times
		if which is "native" then
			if not nativeRunning() then return true
		else
			if not crossOverRunning() then return true
		end if
		delay 1
	end repeat
	return false
end waitUntilClosed

on pathExists(thePath)
	return shellSucceeds("/bin/test -e " & quoted form of thePath)
end pathExists

on shellSucceeds(command)
	try
		do shell script command & " >/dev/null 2>&1"
		return true
	on error
		return false
	end try
end shellSucceeds

on showError(message)
	display dialog message with title "Steam Kiezer" buttons {"OK"} default button "OK" with icon caution
end showError

# GoldenRatio Radial 3.5 | Windows

Extract the entire folder into a writable location. Exit the old wheel and timer once before upgrading. Standalone Radial reloads without prompting. When included, its single-instance directive applies to the host script too.
Use AutoHotkey 1.1.33+ Unicode on Windows 10/11 with Segoe MDL2 Assets.
Run Radial/Radial.ahk or include it once at the bottom of GoldenRatio with
#Include %A_ScriptDir%\Radial\Radial.ahk
Keep Vector.ahk and Radial.ini beside it. No Python or Flight.dat required.

## Wheel
Hold the physical key left of 1 and tap R. Release and select by click or outward flick.
Esc or right-click cancels. Set Gesture=0 for click only. Focus loss cancels.
Scroll over the central disc for a smooth 45 degree turn. Change StepDegrees (1 to 90) and RotateMs (milliseconds) in [Display] for finer turns or slower movement. Try StepDegrees=7.5. The new orientation
is saved immediately to Radial.ini. Labels stay upright.
Scroll in the completely open wedge between Save and Paste to cycle Edit,
Layout and Navigation. The gap rotates too. Three dots stay at upper left.
A fresh wheel starts in Edit. Return to the centre before another flick.
Click or dwell over Paste for its fan. Move back to the centre to collapse it.

Settings opens Radial.ini. Use v1 SendInput shortcuts, with executable sections
overriding Default. Layout uses an example InDesign.exe profile. Check your
bindings before working on live documents. App-specific actions marked DISABLED
are silent outside configured programs. F23/F24 require editor bindings.
Plain Text types the clipboard text without modifying the clipboard.

## Timer
Tick + S or the Timer sector toggles the timer built into Radial.ahk.
Hiding it retains the countdown. For the shortcut leave Radial running.
Scroll over the centre to add/subtract one minute. Single click starts or
pauses after the Windows double-click interval. Double click opens time entry.
Enter whole minutes, MM:SS or HH:MM:SS up to 99:59:59. Confirming pauses.
Press the centre to pulse the rim and ticks. Digits remain readable.
Above one hour a second arc adds 30 degrees per additional hour. At 2:30
the outer arc covers two hour marks and the inner arc covers 30 minutes.
At exactly 2:00 the inner arc is full and the outer arc adds one hour.
Beyond a full outer turn the small +12 h (or multiple) counts completed turns.
The controls move outward while that arc is present. The digits show total
time. Drag from the centre to move. A movement of at least five pixels cancels
the click. Right-click the centre to clear. The background fades away over
250 ms when the pointer leaves. The markings stay bright.

Three controls follow the upper-left arc. The lower bell enables a single gong
at zero. The higher pin keeps the timer above other windows. Scroll over the upper diagonal arrows to scale the dial from 50% to 200% in five percentage point steps. The arrows stay under the pointer. The three icons retain their size. ScalePercent is saved under [Timer]. A bright toggle icon means enabled. All three preferences are saved in Radial.ini.
At zero, even a hidden timer returns with TIME UP. The white markings flash red once a second for five seconds, including when muted. Exit Radial to stop it.
The gong is embedded in Radial.ahk. No separate sound or timer file is needed.

## Windows smoke test
In an unsaved scratch document, select dummy text. Check Copy, Paste fan,
Esc and focus loss. Rotate, close, reopen and check orientation. Scroll through
all layers in the gap and check that the underlying document does not scroll.
Test a short 00:05 timer, hide it, check completion, then test pause and drag.
Repeat muted. Check pinning behind another window, then reopen the wheel while the timer runs.

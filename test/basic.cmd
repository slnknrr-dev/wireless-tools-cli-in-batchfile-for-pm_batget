@echo off
rem iwconfig on an interface without radio prints the Linux message.
setlocal
call "%BIN%\iwconfig" lo
echo exit %errorlevel%

@echo off
set DIR=%~dp0
set PORT_ARGS=
if not "%~1"=="" set PORT_ARGS=--port %1
python -m esptool --chip esp32c5 %PORT_ARGS% --baud 460800 write-flash 0x0 "%DIR%firmware.factory.bin" 0x410000 "%DIR%littlefs.bin"

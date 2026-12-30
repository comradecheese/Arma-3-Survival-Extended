/* ----------------------------------------------------------------------------
Function: ASX_fnc_log

Description:
    Writes a formatted ASX message to the local RPT log.

Parameters:
    0: _message : STRING - Message to log
    1: _level   : STRING - Logging severity
    2: _system  : STRING - Originating subsystem

Returns:
    BOOL - Whether the message was logged

Examples:
    ["Economy initialised", "INFO", "ECONOMY"] call ASX_fnc_log;
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_log";

params [
    ["_message", "", [""]],
    ["_level", "INFO", [""]],
    ["_system", "CORE", [""]]
];

// =============================================================
// VALIDATION
// =============================================================

if (_message isEqualTo "") exitWith {false};

_level = toUpper _level;
_system = toUpper _system;

if !(_level in ["DEBUG", "INFO", "WARN", "ERROR"]) exitWith {false};

// =============================================================
// DEBUG MODE
// =============================================================

private _defaultDebugMode = (getNumber (missionConfigFile >> "ASX_Settings" >> "debugMode")) > 0;

private _debugMode = localNamespace getVariable ["ASX_debugMode", _defaultDebugMode];

if (_level isEqualTo "DEBUG" && {!_debugMode}) exitWith {false};

// =============================================================
// MACHINE TYPE
// =============================================================

private _machine = switch (true) do {
    case (isServer && hasInterface): {"HOST"};
    case (isServer): {"SERVER"};
    case (hasInterface): {"CLIENT"};
    default {"HEADLESS"};
};

// =============================================================
// WRITE LOG
// =============================================================

diag_log format [
    "[ASX][%1][%2][%3] %4",
    _machine,
    _system,
    _level,
    _message
];

true
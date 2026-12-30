#include "..\..\..\Headers\Build Objects Properties Defines.hpp"

/* ----------------------------------------------------------------------------
Function: ASX_fnc_getPoolCatalogueEntry

Description:
    Retrieves an item's information from the existing catalogue.

Parameters:
    0: _itemType  : STRING - BUILD or SUPPORT
    1: _itemClass : STRING - Catalogue class

Returns:
    ARRAY - [className, displayName, price]
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_getPoolCatalogueEntry";

params [
    ["_itemType", "", [""]],
    ["_itemClass", "", [""]]
];

if (_itemClass isEqualTo "") exitWith {[]};

switch (toUpper _itemType) do {

    // =============================================================
    // CONSTRUCTION
    // =============================================================

    case "BUILD": {

        private _config = configFile >> "CfgVehicles" >> _itemClass;

        if (!isClass _config) exitWith {[]};

        private _catalogue = missionNamespace getVariable ["BLWK_buildableObjectsHash", createHashMap];

        private _properties = _catalogue getOrDefault [toLowerANSI _itemClass, []];

        if (_properties isEqualTo []) exitWith {[]};

        [
            configName _config,
            _properties select DISPLAY_NAME,
            _properties select PRICE
        ]
    };

    // =============================================================
    // SUPPORT
    // =============================================================

    case "SUPPORT": {

        private _catalogue = missionNamespace getVariable ["BLWK_supports_array", []];

        private _index = _catalogue findIf {
            (toLowerANSI (_x select 1)) isEqualTo (toLowerANSI _itemClass)
        };

        if (_index < 0) exitWith {[]};

        private _support = _catalogue select _index;

        private _className = _support select 1;

        private _displayName = getText (missionConfigFile >> "CfgCommunicationMenu" >> _className >> "text");

        if (_displayName isEqualTo "") then {
            _displayName = _className;
        };

        [
            _className,
            _displayName,
            _support select 0
        ]
    };

    default {[]};
};
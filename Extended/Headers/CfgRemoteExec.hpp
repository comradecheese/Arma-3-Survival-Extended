class CfgRemoteExec
{
    class Functions
    {
        // Restricted remote execution
        mode = 1;
        jip = 0;

        // =============================================================
        // VANILLA ARMA COMPATIBILITY
        // =============================================================

        class BIS_fnc_reviveInitAddPlayer
        {
            allowedTargets = 2;
            jip = 0;
        };

        class BIS_fnc_objectVar
        {
            allowedTargets = 0;
            jip = 0;
        };

        // =============================================================
        // ASX NETWORKING
        // =============================================================

        class ASX_fnc_netPing
        {
            allowedTargets = 2;
            jip = 0;
        };

        class ASX_fnc_netPong
        {
            allowedTargets = 0;
            jip = 0;
        };

        class ASX_fnc_requestBuildOwnership
        {
            allowedTargets = 2;
            jip = 0;
        };

        class ASX_fnc_requestCurator
        {
            allowedTargets = 2;
            jip = 0;
        };

		// =============================================================
		// ASX ECONOMY
		// =============================================================

		class ASX_fnc_requestAccount
		{
			allowedTargets = 2;
			jip = 0;
		};

		class ASX_fnc_receiveBalances
		{
			allowedTargets = 0;
			jip = 0;
		};

        class ASX_fnc_requestBuildPurchase
        {
            allowedTargets = 2;
            jip = 0;
        };

        class ASX_fnc_receiveBuildPurchase
        {
            allowedTargets = 1;
            jip = 0;
        };

        class ASX_fnc_completeBuildPurchase
        {
            allowedTargets = 2;
            jip = 0;
        };

        class ASX_fnc_requestBuildSale
        {
            allowedTargets = 2;
            jip = 0;
        };

        class ASX_fnc_receiveBuildSale
        {
            allowedTargets = 0;
            jip = 0;
        };

        // =============================================================
        // ASX PERSONAL SUPPORT PURCHASES
        // =============================================================

        class ASX_fnc_requestSupportPurchase
        {
            allowedTargets = 2;
            jip = 0;
        };

        class ASX_fnc_receiveSupportPurchase
        {
            allowedTargets = 0;
            jip = 0;
        };

        class ASX_fnc_completeSupportPurchase
        {
            allowedTargets = 2;
            jip = 0;
        };

        // =============================================================
        // ASX COMMUNITY TRANSFERS
        // =============================================================

        class ASX_fnc_requestCommunityTransfer
        {
            allowedTargets = 2;
            jip = 0;
        };

        class ASX_fnc_receiveCommunityTransfer
        {
            allowedTargets = 0;
            jip = 0;
        };

        class ASX_fnc_receiveCommunityBalance
        {
            allowedTargets = 0;
            jip = 0;
        };

        // =============================================================
        // ASX COMMUNITY ITEM POOLS
        // =============================================================

        class ASX_fnc_requestPoolAction
        {
            allowedTargets = 2;
            jip = 0;
        };

        class ASX_fnc_receivePoolAction
        {
            allowedTargets = 0;
            jip = 0;
        };

        class ASX_fnc_completePoolWithdrawal
        {
            allowedTargets = 2;
            jip = 0;
        };

        class ASX_fnc_receivePoolWithdrawalResult
        {
            allowedTargets = 0;
            jip = 0;
        };

        // =============================================================
        // ASX ITEM RECLAIMER
        // =============================================================

        class ASX_fnc_registerItemReclaimer
        {
            allowedTargets = 2;
            jip = 0;
        };

        class ASX_fnc_requestItemReclaim
        {
            allowedTargets = 2;
            jip = 0;
        };

        // =============================================================
        // ASX SERVICE PURCHASES
        // =============================================================

        class ASX_fnc_requestServicePurchase
        {
            allowedTargets = 2;
            jip = 0;
        };

        class ASX_fnc_receiveServicePurchase
        {
            allowedTargets = 0;
            jip = 0;
        };

        // =============================================================
        // ASX LOOT REWARDS
        // =============================================================

        class ASX_fnc_requestLootReward
        {
            allowedTargets = 2;
            jip = 0;
        };

        class ASX_fnc_receiveLootReward
        {
            allowedTargets = 0;
            jip = 0;
        };

        // =============================================================
        // ASX CIVILIAN PENALTIES
        // =============================================================

        class BLWK_fnc_handleCivilianKilledEventPlayer
        {
            allowedTargets = 0;
            jip = 0;
        };

        class ASX_fnc_receiveCombatReward
        {
            allowedTargets = 0;
            jip = 0;
        };

        // =============================================================
        // LEGACY CONSTRUCTION NETWORKING
        // =============================================================

        class BLWK_fnc_buildItemPurchasedEvent_remote
        {
            allowedTargets = 0;
            jip = 1;
        };

        class BLWK_fnc_registerObjectPickup
        {
            allowedTargets = 0;
            jip = 1;
        };

        class BLWK_fnc_disableCollisionWithAllPlayers
        {
            allowedTargets = 0;
            jip = 0;
        };

        class BLWK_fnc_enableCollisionWithAllPlayers
        {
            allowedTargets = 0;
            jip = 0;
        };

        class BLWK_fnc_satelliteShop_preparePlayer
        {
            allowedTargets = 0;
            jip = 1;
        };

        class BLWK_fnc_satelliteShop_addDeleteEvent
        {
            allowedTargets = 2;
            jip = 0;
        };

        // =============================================================
        // LEGACY DRAG SYSTEM
        // =============================================================

        class BLWK_fnc_addDragAction
        {
            allowedTargets = 0;
            jip = 1;
        };

        class BLWK_fnc_removeDragAction
        {
            allowedTargets = 0;
            jip = 1;
        };

        class BLWK_fnc_handleReviveAfterDrag
        {
            allowedTargets = 0;
            jip = 0;
        };

        // =============================================================
        // LEGACY SUPPORT AND MISSION NETWORKING
        // =============================================================

        class BLWK_fnc_lootReveal
        {
            allowedTargets = 0;
            jip = 0;
        };

        class BLWK_fnc_reconUAV
        {
            allowedTargets = 2;
            jip = 0;
        };

        class BLWK_fnc_hideFoliage
        {
            allowedTargets = 2;
            jip = 0;
        };

        class BLWK_fnc_faksToMedkitLoop
        {
            allowedTargets = 2;
            jip = 0;
        };

        class BLWK_fnc_updateFlareEffects
        {
            allowedTargets = 0;
            jip = 1;
        };

        class BLWK_fnc_closeArsenal
        {
            allowedTargets = 0;
            jip = 0;
        };

        class KISKA_fnc_removeBISArsenalAction
        {
            allowedTargets = 0;
            jip = 1;
        };

        class KISKA_fnc_staticLine_eject
        {
            allowedTargets = 0;
            jip = 0;
        };

        // =============================================================
        // LEGACY AI NETWORKING
        // =============================================================

        class BLWK_fnc_addToMustKillArray
        {
            allowedTargets = 2;
            jip = 0;
        };

        class BLWK_fnc_playBomberAudio
        {
            allowedTargets = 0;
            jip = 0;
        };

        class BLWK_fnc_playAreaEnforcementLoop
        {
            allowedTargets = 0;
            jip = 0;
        };

        // =============================================================
        // KISKA UTILITIES
        // =============================================================

        class KISKA_fnc_notification
        {
            allowedTargets = 0;
            jip = 0;
        };

        class KISKA_fnc_errorNotification
        {
            allowedTargets = 0;
            jip = 0;
        };

        class KISKA_fnc_getVariableTarget_sendBack
        {
            allowedTargets = 2;
            jip = 0;
        };

        class KISKA_fnc_paramsMenu_paramChangedRemote
        {
            allowedTargets = 2;
            jip = 0;
        };

        class KISKA_fnc_paramsMenu_dedicatedPreload
        {
            allowedTargets = 2;
            jip = 0;
        };

        // =============================================================
        // MUSIC MANAGER
        // =============================================================

        class BLWK_fnc_musicManager_addSongToPlaylist
        {
            allowedTargets = 0;
            jip = 1;
        };

        class BLWK_fnc_musicManager_removeSongFromPlaylist
        {
            allowedTargets = 0;
            jip = 1;
        };

        class BLWK_fnc_musicManager_setPlayListServer
        {
            allowedTargets = 2;
            jip = 0;
        };

        class KISKA_fnc_randomMusic
        {
            allowedTargets = 2;
            jip = 0;
        };

        class KISKA_fnc_randomMusic_stopServer
        {
            allowedTargets = 2;
            jip = 0;
        };

        class KISKA_fnc_randomMusic_setTrackInterval
        {
            allowedTargets = 2;
            jip = 0;
        };
    };

    class Commands
    {
        mode = 1;
        jip = 0;

        // =============================================================
        // LEGACY CONSTRUCTION COMMANDS
        // =============================================================

        class setDir
        {
            allowedTargets = 0;
            jip = 0;
        };

        class setVectorDirAndUp
        {
            allowedTargets = 0;
            jip = 0;
        };

        class setVectorUp
        {
            allowedTargets = 0;
            jip = 0;
        };

        class enableSimulationGlobal
        {
            allowedTargets = 2;
            jip = 0;
        };

        class enableCollisionWith
        {
            allowedTargets = 0;
            jip = 0;
        };

        class disableCollisionWith
        {
            allowedTargets = 0;
            jip = 0;
        };

        // =============================================================
        // LEGACY DRAG SYSTEM COMMANDS
        // =============================================================

        class switchMove
        {
            allowedTargets = 0;
            jip = 1;
        };

        class playActionNow
        {
            allowedTargets = 0;
            jip = 0;
        };

        // =============================================================
        // AI AND HEADLESS CLIENT COMMANDS
        // =============================================================

        class move
        {
            allowedTargets = 0;
            jip = 0;
        };

        class setSpeedMode
        {
            allowedTargets = 0;
            jip = 0;
        };

        class leaveVehicle
        {
            allowedTargets = 0;
            jip = 0;
        };

        class removeFromRemainsCollector
        {
            allowedTargets = 2;
            jip = 0;
        };

        class addCuratorEditableObjects
        {
            allowedTargets = 2;
            jip = 0;
        };

        // =============================================================
        // COMMUNICATION
        // =============================================================

        class sideRadio
        {
            allowedTargets = 0;
            jip = 0;
        };
    };
};
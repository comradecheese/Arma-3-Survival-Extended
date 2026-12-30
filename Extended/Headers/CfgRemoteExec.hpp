class CfgRemoteExec
{
    class Functions
    {
        // Legacy compatibility mode
        mode = 2;
        jip = 1;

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

        class ASX_fnc_recordBuildPurchase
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

        class ASX_fnc_recordSupportPurchase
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
    };

    class Commands
    {
        // Legacy compatibility mode
        mode = 2;
        jip = 1;
    };
};
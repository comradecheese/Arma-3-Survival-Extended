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
    };

    class Commands
    {
        // Legacy compatibility mode
        mode = 2;
        jip = 1;
    };
};
class ASX
{
    tag = "ASX";

    class Init
    {
        file = "Extended\Functions\Init";

        class initServer {};
        class initClient {};
    };

    class Networking
    {
        file = "Extended\Functions\Networking";

        class netPing {};
        class netPong {};

        class requestBuildOwnership {};
        class waitForBuildOwnership {};
        class requestCurator {};
    };

    class Utilities
    {
        file = "Extended\Functions\Utilities";

        class log {};
    };

    class Economy
    {
        file = "Extended\Functions\Economy";

        class initEconomy {};
        class requestAccount {};
        class receiveBalances {};
        class creditAccount {};
        class recordCombatReward {};
        class receiveCombatReward {};
        class recordBuildPurchase {};
        class requestBuildSale {};
        class receiveBuildSale {};
        class recordSupportPurchase {};

        // Community transfers
        class submitCommunityTransfer {};
        class requestCommunityTransfer {};
        class receiveCommunityTransfer {};
        class receiveCommunityBalance {};
        
        // Community item pools
        class getPoolCatalogueEntry {};
        class requestPoolAction {};
        class submitPoolAction {};
        class receivePoolAction {};

        // Community item pool withdrawals
        class finishPoolWithdrawal {};
        class completePoolWithdrawal {};
        class receivePoolWithdrawalResult {};

        // Item reclaimer
        class registerItemReclaimer {};
        class requestItemReclaim {};

        // Service purchases
        class submitServicePurchase {};
        class requestServicePurchase {};
        class receiveServicePurchase {};

        // Loot rewards
        class requestLootReward {};
        class receiveLootReward {};

        // Civilian penalties
        class recordCivilianPenalty {};

        // Transaction validation
        class isValidPointAmount {};
    };
};
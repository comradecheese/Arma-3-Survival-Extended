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
        class getClientBalances {};
        class creditAccount {};
        class debitAccount {};
        class recordCombatReward {};
        class receiveCombatReward {};

        class requestBuildPurchase {};
        class completeBuildPurchase {};
        class submitBuildPurchase {};
        class receiveBuildPurchase {};
        class finishBuildPurchase {};
        class requestBuildSale {};
        class receiveBuildSale {};

        // Authoritative personal support purchases
        class submitSupportPurchase {};
        class requestSupportPurchase {};
        class receiveSupportPurchase {};
        class completeSupportPurchase {};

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
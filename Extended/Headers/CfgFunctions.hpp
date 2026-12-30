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
    };

    class Utilities
    {
        file = "Extended\Functions\Utilities";

        class log {};
    };
};
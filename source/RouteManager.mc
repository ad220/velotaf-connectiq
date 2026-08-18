import Toybox.Lang;
import Toybox.Activity;
import Toybox.Application;

module RouteManager {

    enum BikeType {
        BIKE_ANY        = Activity.SUB_SPORT_GENERIC,
        BIKE_ROAD       = Activity.SUB_SPORT_ROAD,
        BIKE_MTB        = Activity.SUB_SPORT_MOUNTAIN,
        BIKE_GRAVEL     = Activity.SUB_SPORT_GRAVEL_CYCLING,
    }

    typedef SerializedRoute as [Number, Number, Number, BikeType, Number, Number];

    class Route {

        private enum RouteFields {
            ID,
            DISTANCE,
            ELEVATION,
            BIKE_TYPE,
            PERSONAL_BEST,
            WEEKLY_BEST,
        }

        var id              as Number;
        var distance        as Number;
        var elevation       as Number;
        var bikeType        as BikeType;
        var personalBest    as Number;
        var weeklyBest      as Number;

        function initialize(id as Number) {
            self.id             = id;

            self.distance       = 0;
            self.elevation      = 0;
            self.bikeType       = BIKE_ANY;
            self.personalBest   = -1 >> 1;
            self.weeklyBest     = -1 >> 1;
        }

        static function fromTuple(tuple as SerializedRoute) as Route {
            var route = new Route(tuple[ID] as Number);

            route.distance      = tuple[DISTANCE]       as Number;
            route.elevation     = tuple[ELEVATION]      as Number;
            route.bikeType      = tuple[BIKE_TYPE]      as BikeType;
            route.personalBest  = tuple[PERSONAL_BEST]  as Number;
            route.weeklyBest    = tuple[WEEKLY_BEST]    as Number;

            return route;
        }

        function toTuple() as SerializedRoute {
            return [id, distance, elevation, bikeType, personalBest, weeklyBest];
        }
    }

    var routes as Array<Route> = [];

    function loadRoutes() as Void {
        var store = Application.Storage.getValue(VelotafApp.SK_ROUTES) as Array?;
        if (store == null) { return; }

        for (var i=0; i<store.size(); i++) {
            store[i] = Route.fromTuple(store[i] as SerializedRoute);
        }
        routes = store as Array<Route>;
    }

    function storeRoutes() as Void {
        var store = [];
        for (var i=0; i<routes.size(); i++) {
            store.add(routes[i].toTuple());
        }

        Application.Storage.setValue(VelotafApp.SK_ROUTES, store);
    }


    function formatDistance(meters as Number) as String {
        return (meters / 1000.0).format(".1f") + " km";
    }

    function formatTime(milliseconds as Number) as String {
        return (milliseconds / 3600000) + ":"
                + (milliseconds % 3600000 / 60000).format("02d") + ":"
                + (milliseconds % 60000 / 1000).format("02d");
    }

    function formatTimeAccurate(milliseconds as Number) as String {
        return formatTime(milliseconds) + "." + (milliseconds % 1000 / 100);
    }
}
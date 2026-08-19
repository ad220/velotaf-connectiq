import Toybox.Lang;
import Toybox.Activity;
import Toybox.Application;
import Toybox.WatchUi;

module RouteManager {

    enum BikeType {
        BIKE_ANY        = Activity.SUB_SPORT_GENERIC,
        BIKE_ROAD       = Activity.SUB_SPORT_ROAD,
        BIKE_MTB        = Activity.SUB_SPORT_MOUNTAIN,
        BIKE_GRAVEL     = Activity.SUB_SPORT_GRAVEL_CYCLING,
    }

    typedef SerializedRoute as [Number, Number, Number, BikeType, Number, Number];


    public enum RouteLabel {
        ROUTE_WORK,
        ROUTE_BOULANGERIE,
        ROUTE_GROCERIES,

        ROUTE_RETURN,
        ROUTE_LABEL_MAX     = ROUTE_RETURN,
    }

    const ROUTE_LABELS_TABLE as Array<String> = [
        WatchUi.loadResource(Rez.Strings.Work)          as String,
        WatchUi.loadResource(Rez.Strings.Boulangerie)   as String,
        WatchUi.loadResource(Rez.Strings.Groceries)     as String,
        WatchUi.loadResource(Rez.Strings.Return)        as String,
    ];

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

        function initialize(tuple as SerializedRoute) {
            self.id             = tuple[ID]             as Number;
            self.distance       = tuple[DISTANCE]       as Number;
            self.elevation      = tuple[ELEVATION]      as Number;
            self.bikeType       = tuple[BIKE_TYPE]      as BikeType;
            self.personalBest   = tuple[PERSONAL_BEST]  as Number;
            self.weeklyBest     = tuple[WEEKLY_BEST]    as Number;
            self.id             = id;
        }

        function toTuple() as SerializedRoute {
            return [id, distance, elevation, bikeType, personalBest, weeklyBest];
        }

        function toString() as String {
            // var ret = ROUTE_LABELS_TABLE[id & 0x7F];
            // if (id & 0x80)  { ret += ROUTE_LABELS_TABLE[ROUTE_RETURN]; }

            // var idx = id >> 8;
            // if (idx != 0)   { ret += idx.format(" (%d)"); }

            // return ret;

            return formatDistance(distance);
        }

        function autoUpdate(info as Activity.Info) as Void {
            var value = info.elapsedDistance;
            if (value == null) {
                // TODO: error screen
                return;
            }
            distance = value.toNumber();

            value = info.totalAscent;
            if (value != null) { elevation = value & 0xFFFF; }
            value = info.totalDescent;
            if (value != null) { elevation += value << 16; }
        }

        function updateTimes(info as Activity.Info) as Void {
            var time = info.timerTime;
            if (time == null) { return; } // TODO: error ?

            if (time < personalBest or personalBest == 0) { personalBest = time; }
            if (time < weeklyBest or weeklyBest == 0) { weeklyBest = time; }
        }
    }

    function createRouteDraft() as Route {
        return new Route ([0, 0, 0, BIKE_ANY, -1 >> 1, -1 >> 1]);
    }

    (:release)
    var routes as Array<Route> = [];

    (:debug)
    var routes as Array<Route> = [
        new Route([0, 4269, 0, BIKE_GRAVEL, 0, 0]),
        new Route([0x0180, 6942, 0, BIKE_ROAD, 0, 0]),
    ];

    function loadRoutes() as Void {
        var store = Application.Storage.getValue(VelotafApp.SK_ROUTES) as Array?;
        if (store == null) { return; }

        for (var i=0; i<store.size(); i++) {
            store[i] = new Route(store[i] as SerializedRoute);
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
        return (meters / 1000.0).format("%.1f") + " km";
    }

    function formatTime(milliseconds as Number) as String {
        return (milliseconds / 3600000) + ":"
                + (milliseconds % 3600000 / 60000).format("%02d") + ":"
                + (milliseconds % 60000 / 1000).format("%02d");
    }

    function formatTimeAccurate(milliseconds as Number) as String {
        return formatTime(milliseconds) + "." + (milliseconds % 1000 / 100);
    }
}
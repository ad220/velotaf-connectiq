import Toybox.Lang;
import Toybox.Activity;
import Toybox.Application;
import Toybox.WatchUi;
import Toybox.Graphics;

module RouteManager {

    enum BikeType {
        BIKE_ANY,
        BIKE_ROAD,
        BIKE_MTB,
        BIKE_GRAVEL,

        BIKE_END,
    }

    const BIKE_ACTIVITY_TABLE = [
        Activity.SUB_SPORT_GENERIC,
        Activity.SUB_SPORT_ROAD,
        Activity.SUB_SPORT_MOUNTAIN,
        Activity.SUB_SPORT_GRAVEL_CYCLING,
    ];

    const BIKE_LABELS_TABLE = [
        Rez.Strings.BikeAny,
        Rez.Strings.Road,
        Rez.Strings.MTB,
        Rez.Strings.Gravel,
    ];

    typedef SerializedRoute as [Number, Number, Number, BikeType, Number, Number];


    public enum RouteDestination {
        ROUTE_WORK,
        ROUTE_BOULANGERIE,
        ROUTE_GROCERIES,

        ROUTE_RETURN,
    }

    const ROUTE_LABELS_TABLE as Array<String> = [
        WatchUi.loadResource(Rez.Strings.Work)          as String,
        WatchUi.loadResource(Rez.Strings.Boulangerie)   as String,
        WatchUi.loadResource(Rez.Strings.Groceries)     as String,
        WatchUi.loadResource(Rez.Strings.Return)        as String,
    ];

    const ROUTE_ICONS_TABLE as Array<BitmapResource> = [
        WatchUi.loadResource(Rez.Drawables.Work)        as BitmapResource,
        WatchUi.loadResource(Rez.Drawables.Croissant)   as BitmapResource,
        WatchUi.loadResource(Rez.Drawables.Groceries)   as BitmapResource,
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
        var icon            as BitmapResource?;

        function initialize(tuple as SerializedRoute) {
            self.id             = tuple[ID]             as Number;
            self.distance       = tuple[DISTANCE]       as Number;
            self.elevation      = tuple[ELEVATION]      as Number;
            self.bikeType       = tuple[BIKE_TYPE]      as BikeType;
            self.personalBest   = tuple[PERSONAL_BEST]  as Number;
            self.weeklyBest     = tuple[WEEKLY_BEST]    as Number;
            self.id             = id;

            var destination = id & 0x7F;
            if (destination >= 0 and destination < ROUTE_RETURN) {
                icon = ROUTE_ICONS_TABLE[destination];
            }
        }

        function toTuple() as SerializedRoute {
            return [id, distance, elevation, bikeType, personalBest, weeklyBest];
        }

        function toString() as String {
            var ret = ROUTE_LABELS_TABLE[id & 0x7F];
            if (id & 0x80)  { ret += ROUTE_LABELS_TABLE[ROUTE_RETURN]; }

            // var idx = id >> 8;
            // if (idx != 0)   { ret += " #" + (idx + 1); }

            return ret;
        }

        function setDestination(dest as Number) as Void {
            var id;
            var max = 0;
            for (var i=0; i<routes.size(); i++) {
                id = routes[i].id;
                if (id & 0xFF == dest and id & 0xFFFFFF00 > max) {
                    max = id & 0xFFFFFF00;
                }
            }
            self.id = dest + max + 0x100;
        }

        function setDistance(meters as Number) as Void {
            self.distance = meters;
        }

        function setAscent(meters as Number) as Void {
            self.elevation ^= (elevation ^ meters) & 0xFFFF;
        }

        function setDescent(meters as Number) as Void {
            self.elevation ^= (elevation ^ (meters << 16)) & 0xFFFF0000;
        }

        function formatSpecs() as String {
            var ret = formatDistance(distance);
            if (elevation != 0) { ret += " (D+ " + elevation & 0xFFFF + "m)"; }
            return ret;
        }

        function autoUpdate(info as Activity.Info) as Void {
            var value = info.elapsedDistance;
            if (value == null) {
                // TODO: error screen
                return;
            }
            distance = value.toNumber();

            value = info.totalAscent;
            if (value != null) { elevation = value.toNumber() & 0xFFFF; }
            value = info.totalDescent;
            if (value != null) { elevation += value.toNumber() << 16; }
        }

        function updateTimes(info as Activity.Info) as Void {
            var time = info.timerTime;
            if (time == null) { return; } // TODO: error ?

            if (time < personalBest or personalBest == 0) { personalBest = time; }
            if (time < weeklyBest or weeklyBest == 0) { weeklyBest = time; }

            stackUp();
        }

        function stackUp() as Void {
            routes.remove(self);
            routes = ([self] as Array<Route>).addAll(routes);
        }

        const ICON_SIZE = Screen.WIDTH * 0.18;

        function drawIcon(dc as Dc, locX as Numeric, locY as Numeric) as Void {
            // Draw route icon from (locX;locY) based on id and biketype

            if      (bikeType == BIKE_MTB) {
                dc.setColor(0x00AA55, Graphics.COLOR_TRANSPARENT);

                dc.fillPolygon([
                    [locX + 0.500 * ICON_SIZE, locY - 0.100 * ICON_SIZE],
                    [locX + 1.100 * ICON_SIZE, locY + 0.500 * ICON_SIZE],
                    [locX + 0.500 * ICON_SIZE, locY + 1.100 * ICON_SIZE],
                    [locX - 0.100 * ICON_SIZE, locY + 0.500 * ICON_SIZE],
                ] as Array<Point2D>);
            }
            else if (bikeType == BIKE_GRAVEL) {
                dc.setColor(0xFFAA00, Graphics.COLOR_TRANSPARENT);
                // dc.fillRoundedRectangle(locX, locY, ICON_SIZE, ICON_SIZE, 0.1 * ICON_SIZE);

                dc.fillPolygon([
                    [locX + 0.500 * ICON_SIZE, locY - 0.077 * ICON_SIZE],
                    [locX + 1.000 * ICON_SIZE, locY + 0.212 * ICON_SIZE],
                    [locX + 1.000 * ICON_SIZE, locY + 0.788 * ICON_SIZE],
                    [locX + 0.500 * ICON_SIZE, locY + 1.077 * ICON_SIZE],
                    [locX + 0.000 * ICON_SIZE, locY + 0.788 * ICON_SIZE],
                    [locX + 0.000 * ICON_SIZE, locY + 0.212 * ICON_SIZE],
                ] as Array<Point2D>);
            }
            else if (bikeType == BIKE_ROAD) { // bikeType == ROAD or ANY
                dc.setColor(0xFF0000, Graphics.COLOR_TRANSPARENT);
                dc.fillCircle(locX + ICON_SIZE / 2, locY + ICON_SIZE / 2, ICON_SIZE / 2);
            }

            if (icon != null) {
                dc.drawBitmap(locX - 0.046 * Screen.WIDTH + ICON_SIZE / 2, locY - 0.046 * Screen.WIDTH + ICON_SIZE / 2, icon);
            }
        }
    }

    function createRouteDraft() as Route {
        return new Route ([0, 0, 0, BIKE_ANY, 0, 0]);
    }

    var routes as Array<Route> = [];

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
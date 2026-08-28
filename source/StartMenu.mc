import Toybox.Lang;
import Toybox.WatchUi;

class StartMenuDelegate extends WatchUi.Menu2InputDelegate {

    private var route as RouteManager.Route;

    public function initialize(menu as Rez.Menus.StartMenu, route as RouteManager.Route) {
        Menu2InputDelegate.initialize();

        menu.setTitle(route.toString());
        self.route = route;
    }

    public function onSelect(item as MenuItem) as Void {
        var id = item.getId();

        if      (id == :edit) {
            var dlgt = new FormMenu.FormDelegate(route);
            switchToView(dlgt.getMenu(), dlgt, SLIDE_LEFT);
        }
        else if (id == :delete) {
            RouteManager.routes.remove(route);
            onBack();
        }
    }

    public function onBack() as Void {
        var view = new StartView();
        switchToView(view, new StartDelegate(view), SLIDE_LEFT);
    }
}
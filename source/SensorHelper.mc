import Toybox.Lang;
import Toybox.ActivityRecording;
import Toybox.Sensor;
import Toybox.Position;

module SensorHelper {

    var locationStatus as Boolean = false;

    (:sysgt6 :inline)
    function enableHR() as Void {
        $.Toybox.Sensor.enableSensorType(Sensor.SENSOR_HEARTRATE);
    }

    (:syslt6 :inline)
    function enableHR() as Void {
        $.Toybox.Sensor.setEnabledSensors([Sensor.SENSOR_HEARTRATE]);
    }

    (:sysgt6 :inline)
    function disableHR() as Void {
        $.Toybox.Sensor.disableSensorType(Sensor.SENSOR_HEARTRATE);
    }

    (:syslt6 :inline)
    function disableHR() as Void {
        $.Toybox.Sensor.setEnabledSensors([]);
    }

    (:sysgt6)
    function enableLocation() as Void {
        var config = Position.hasConfigurationSupport(Position.CONFIGURATION_SAT_IQ);
        config = config ? Position.CONFIGURATION_SAT_IQ : Position.CONFIGURATION_GPS;
        Position.enableLocationEvents({
                :acquisitionType => Position.LOCATION_CONTINUOUS,
                :configuration => config
            },
            null
        );
        locationStatus = true;
    }

    (:syslt6)
    function enableLocation() as Void {
        Position.enableLocationEvents(Position.LOCATION_CONTINUOUS, null);
        locationStatus = false;
    }

    function disableLocation() as Void {
        Position.enableLocationEvents(Position.LOCATION_DISABLE, null);
    }
}
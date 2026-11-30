.pragma library

// Angles are measured counterclockwise from the right-hand side of the dial.
var actions = [
    { id: "logout", title: "Logout", icon: "logout", angle: 75,
      description: "Ends your current session and closes all\nopen applications." },
    { id: "shutdown", title: "Poweroff", icon: "power_settings_new", angle: 55,
      description: "Closes all open applications, flushes system\ncaches, and safely powers off the machine\ncompletely." },
    { id: "hibernate", title: "Hibernate", icon: "bedtime", angle: 32,
      description: "Snapshots your current memory state to disk\nand powers down to consume zero battery." },
    { id: "reboot", title: "Reboot", icon: "restart_alt", angle: 9,
      description: "Terminates all running services and cleanly\nrestarts the system kernel and display manager." }
];

function angleAt(x, y) {
    return Math.atan2(-y, x) * 180 / Math.PI;
}

function selectionAt(x, y, scale) {
    var radius = Math.sqrt(x * x + y * y) / scale;
    if (radius < 64)
        return -1;
    var angle = angleAt(x, y);
    if (angle < 0 || angle > 90)
        return -1;
    var nearest = -1;
    var distance = Infinity;
    for (var i = 0; i < actions.length; ++i)
        if (Math.abs(angle - actions[i].angle) < distance) {
            nearest = i;
            distance = Math.abs(angle - actions[i].angle);
        }
    return nearest;
}

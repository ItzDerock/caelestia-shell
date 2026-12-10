pragma Singleton

import Quickshell
import Quickshell.Io

Singleton {
    // Launches an app in its own transient systemd scope. A plain execDetached child stays in the
    // shell's cgroup, so stopping/restarting the shell's service would kill every app it launched.
    function launch(command: list<string>, workingDirectory: string): void {
        const ctx = {
            command: ["systemd-run", "--user", "--scope", "--slice=app-graphical.slice", "--collect", "--quiet", "--", ...command]
        };
        if (workingDirectory)
            ctx.workingDirectory = workingDirectory;
        Quickshell.execDetached(ctx);
    }
}

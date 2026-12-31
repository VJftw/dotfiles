use std/log
use mise.nu
use nu.nu
use systemd.nu

export def bootstrap [] {
    mise write_conf_d "rclone" {
        tools: {
            "rclone": "latest"
        },
    }

    let rcloneBin = [(mise shim_dir), rclone] | path join


    systemd write_user_service "rclone-gdrive" {
        Service: {
            Type: "notify"
            ExecStartPre: "/bin/mkdir -p %h/GoogleDrive"
            ExecStart: $"($rcloneBin) mount gdrive: %h/GoogleDrive --vfs-cache-mode full --dir-cache-time 168h --poll-interval 15s --rc --rc-addr 127.0.0.1:5572 --rc-no-auth"
            ExecStop: "/bin/fusermount3 -u %h/GoogleDrive"
            Restart: "on-failure"
        }
    }

}

def main [] {
    bootstrap
}

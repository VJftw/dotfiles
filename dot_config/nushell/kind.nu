use mise.nu
use systemd.nu

# Installs kind. The cluster I run with it is in https://github.com/VJftw/veranda
export def bootstrap [] {
    mise write_conf_d "kind" {
        tools: {
            "kind" : "latest"
        }
    }

    systemd write_user_environment "kind" {
        KIND_EXPERIMENTAL_PROVIDER: "podman"
    }
}

def main [] {
    bootstrap
}

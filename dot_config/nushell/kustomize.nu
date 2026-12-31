use std/log
use mise.nu
use nu.nu

export def bootstrap [] {
    mise write_conf_d "kustomize" {
        tools: {
            "kustomize": "latest"
        },
    }

}

def main [] {
    bootstrap
}

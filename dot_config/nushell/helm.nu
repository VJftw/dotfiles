use std/log
use mise.nu
use nu.nu

export def bootstrap [] {
    mise write_conf_d "helm" {
        tools: {
            "helm": "latest"
            "helmfile": "latest"
        },
    }

    ^helm plugin install --verify=false https://github.com/databus23/helm-diff

}

def main [] {
    bootstrap
}

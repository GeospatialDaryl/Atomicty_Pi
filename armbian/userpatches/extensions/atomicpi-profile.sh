# atomicpi-profile.sh — Armbian extension for Atomic Pi package injection.
# Enabled via ENABLE_EXTENSIONS="atomicpi-profile" in config-atomicpi-common.conf.
#
# Hook naming: function <hookname>__<extension_name>() { ... }
# Armbian calls hooks in registration order; double-underscore separates hook
# from the extension name so multiple extensions can use the same hook safely.

function atomicpi_resolve_features() {
    local features="${ATOMICPI_FEATURES:-core}"
    local normalized="core"
    local item
    IFS=',' read -ra atomicpi_feature_items <<< "${features}"
    for item in "${atomicpi_feature_items[@]}"; do
        item="${item//[[:space:]]/}"
        [[ -z "${item}" || "${item}" == "core" ]] && continue
        case "${item}" in
            media|camera-mdg217|k3s-node)
                normalized+=",${item}"
                ;;
            i2c-gpio-experimental|spi-gpio-experimental)
                display_alert "Atomic Pi" "Experimental bit-banged bus feature enabled: ${item}" "wrn"
                normalized+=",${item}"
                ;;
            *)
                exit_with_error "Unknown Atomic Pi feature '${item}' in ATOMICPI_FEATURES"
                ;;
        esac
    done
    export ATOMICPI_FEATURES="${normalized}"
}

function post_aggregate_packages__atomicpi_add_packages() {
    atomicpi_resolve_features
    display_alert "Atomic Pi" "Injecting Atomic Pi package set" "info"

    # Core utilities
    PACKAGE_LIST_ADDITIONAL+=" \
        openssh-server sudo vim git curl wget tmux \
        htop iotop lm-sensors lshw \
        usbutils pciutils ethtool smartmontools \
        avahi-daemon"

    # Hardware / bus tools
    PACKAGE_LIST_ADDITIONAL+=" \
        i2c-tools alsa-utils \
        gpiod \
        dkms build-essential"

    # Non-free firmware: Realtek RTL8111G, MediaTek RT5572 WiFi, misc BT
    PACKAGE_LIST_ADDITIONAL+=" \
        firmware-linux firmware-misc-nonfree \
        firmware-realtek firmware-mediatek"

    # Network security baseline
    PACKAGE_LIST_ADDITIONAL+=" nftables fail2ban unattended-upgrades"

    # Container runtime — Podman preferred (in Debian repos, no external repo needed)
    PACKAGE_LIST_ADDITIONAL+=" podman"

    case ",${ATOMICPI_FEATURES:-core}," in
        *,media,*) PACKAGE_LIST_ADDITIONAL+=" vainfo intel-media-va-driver mesa-va-drivers ffmpeg" ;;
    esac
    case ",${ATOMICPI_FEATURES:-core}," in
        *,camera-mdg217,*) PACKAGE_LIST_ADDITIONAL+=" v4l-utils libv4l-dev libv4l2rds0" ;;
    esac
    case ",${ATOMICPI_FEATURES:-core}," in
        *,k3s-node,*) PACKAGE_LIST_ADDITIONAL+=" nftables iptables conntrack socat" ;;
    esac
}

function post_build_image__atomicpi_manifest() {
    display_alert "Atomic Pi" "Image complete: ${FINAL_IMAGE_FILE:-unknown}" "info"
}

function pre_customize_image__atomicpi_validate_features() {
    atomicpi_resolve_features
    display_alert "Atomic Pi" "Resolved features: ${ATOMICPI_FEATURES}" "info"
}

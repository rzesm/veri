import argparse
import os

from installer.profile.profile import Profile, generate_profile
from installer.shell import sh
from installer.runtime import ensure_runtime
from installer.config import Config, parse_config, generate_empty_config
from installer.hardware.hardware import scan_hardware

def ask_to_generate_config():
    print("Would you like to generate an empty config? [Y/n] ", end="")
    if input().strip() not in ["y", "Y", ""]: exit(1)
    
    generate_empty_config()
    
    exit()
    
def get_available_package_version(name):
    return sh(
        f"LC_ALL=C yay -Si {name} | sed -n 's/^Version\\s*:\\s*//p' | head -n 1",
        capture=True).stdout.strip()

def print_changes(config: Config, profile: Profile):
    print("\nChanges summary:")
    
    # packages
    if profile.packages_versions:
        version_mismatches = 0
        print("\nPackages that will be installed:")
        for (package, required_version) in profile.packages_versions:
            available_version = get_available_package_version(package)
            if not required_version or (available_version == required_version):
                print(f"- {package} {available_version}")
            else:
                version_mismatches += 1
                print(f"- {package} {available_version} ({required_version} required)")
        if version_mismatches:
            print(
                f"Some packages are available with different versions than required. "
                "They should not cause issues, but keep them in mind if something breaks. "
                "Downgrading or modifying configuration files may be necessary."
            )

    # services
    if profile.services:
        print("\nServices that will be enabled:")
        print(", ".join(profile.services))

    # gsettings
    if profile.gsettings:
        print("\nGsettings that will be set:")
        strings = [' '.join(gsetting) for gsetting in profile.gsettings]
        print("\n".join(strings))

    # files
    print("\nFiles that will be modified:")
    sh(f"tree -a --prune {profile.filesystem_path}")

    # flag dependent
    actions = []
    if "nosyu" not in config.flags:
        actions.append("Full system update will run.")
    if "nozsh" not in config.flags:
        actions.append("Shell will be set to Zsh.")
    if "noplugins" not in config.flags:
        actions.append("Hyprland plugins will be configured.")
    if "nochaotic" not in config.flags:
        actions.append("Chaotic AUR will be configured.")

    if actions:
        print()
        for action in actions:
            print(f"{action}")
    
def make_changes(config: Config, profile: Profile):
    # update system
    if "nosyu" not in config.flags:
        if sh(f"yay --noconfirm").returncode != 0:
            print(f"Failed to update the system. See the output above.")
            exit(1)

    # set up chaotic aur 
    if "nochaotic" not in config.flags:
        if sh("installer/set_up_chaotic.sh").returncode:
            print(
                f"Failed to set up Chaotic AUR. See the output above.\n"
                "You can skip this step with the 'nochaotic' flag,\n"
                "but installing packages will take much longer."
            )
            exit(1)

    errors = False

    # install packages
    if sh(
        f"yay -S --needed --noconfirm {
            " ".join([name for name, _ in profile.packages_versions])
        }"
    ).returncode:
        errors = True

    # enable services
    for service in profile.services:
        if sh(f"sudo systemctl enable {service}").returncode:
            errors = True

    # copy files
    if sh(
        f"sudo rsync -aHAXP --backup --suffix=.bak {profile.filesystem_path}/ /"
    ).returncode:
        errors = True
    
    # set gsettings
    for gsetting in profile.gsettings:
        if sh(f"dbus-run-session gsettings set {" ".join(gsetting)}").returncode:
            errors = True

    # change shell
    if "nozsh" not in config.flags:
        if sh("sudo chsh -s /usr/bin/zsh $USER").returncode:
            errors = True
        
    # set up hyprland plugins
    if "noplugins" not in config.flags:
        if sh("installer/set_up_plugins.sh").returncode:
            errors = True
        
    # clean up
    sh(f"sudo rm -rf {profile.filesystem_path}")
    
    print("Synchronisation finished.")
    if errors:
        print(
            "Some errors were encountered. See the output above.\n"
            "You can try running the installer again.\n"
            "Manual intervention may be needed."
        )

def main():
    try:
        parser = argparse.ArgumentParser()
        parser.add_argument(
            "--flags",
            nargs="*",
            default=[],
            help="Additional flags (same as in installer config)",
        )
        args = parser.parse_args()
        
        if not ensure_runtime(): exit(1)

        config = parse_config() or ask_to_generate_config()
        hardware = scan_hardware()
        profile = generate_profile(config, hardware)

        for flag in args.flags:
            if flag not in config.flags:
                config.flags.append(flag)

        print_changes(config, profile)
        print("\nProceed? [Y/n] ", end="")
        if input().strip() not in ["y", "Y", ""]: exit(1)
        
        make_changes(config, profile)
    except KeyboardInterrupt:
        pass
    
if __name__ == "__main__":
    main()
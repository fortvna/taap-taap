"""Validate an explicit ad hoc iOS profile and generate manual Xcode export options."""
import datetime
import plistlib
import re
import sys
from pathlib import Path
from uuid import UUID


def export_options(profile):
    entitlements = profile["Entitlements"]
    if ("iOS" not in profile.get("Platform", []) or not profile.get("ProvisionedDevices")
            or profile.get("ProvisionsAllDevices") or entitlements.get("get-task-allow") is not False):
        raise ValueError("Use an iOS ad hoc distribution profile containing registered devices")
    expiry = profile["ExpirationDate"].replace(tzinfo=datetime.timezone.utc)
    if expiry <= datetime.datetime.now(datetime.timezone.utc):
        raise ValueError("The provisioning profile has expired")
    prefix, _, bundle_id = entitlements["application-identifier"].partition(".")
    if prefix not in profile["ApplicationIdentifierPrefix"] or not re.fullmatch(r"[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)+", bundle_id):
        raise ValueError("The profile needs an explicit app bundle identifier")
    profile_id = profile["UUID"]
    UUID(profile_id)
    return {
        "method": "release-testing",
        "destination": "export",
        "teamID": profile["TeamIdentifier"][0],
        "signingStyle": "manual",
        "signingCertificate": "Apple Distribution",
        "provisioningProfiles": {bundle_id: profile_id},
    }


if __name__ == "__main__":
    source, destination = map(Path, sys.argv[1:])
    destination.write_bytes(plistlib.dumps(export_options(plistlib.loads(source.read_bytes()))))

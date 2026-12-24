"""Writes Crew.shortcut (unsigned): one action, Wristcrew's Talk. Siri runs a shortcut when you say its name.
Apple's `shortcuts sign` on a Mac then signs it, because iOS adds only signed shortcuts. No address, token or data inside."""
import plistlib, sys, uuid

talk = {
    "WFWorkflowActionIdentifier": "com.iganapolsky.projectdesk.StartTalk",
    "WFWorkflowActionParameters": {
        "AppIntentDescriptor": {
            "ActionRequiresAppInstallation": True,
            "AppIntentIdentifier": "StartTalk",
            "BundleIdentifier": "com.iganapolsky.projectdesk",
            "Name": "Wristcrew",
            "TeamIdentifier": "9GMM26JC5X",
        },
        "UUID": str(uuid.uuid4()).upper(),
    },
}
shortcut = {
    "WFQuickActionSurfaces": [],
    "WFWorkflowActions": [talk],
    "WFWorkflowClientVersion": "5206.0.5",
    "WFWorkflowHasOutputFallback": False,
    "WFWorkflowHasShortcutInputVariables": False,
    "WFWorkflowIcon": {"WFWorkflowIconGlyphNumber": 59511, "WFWorkflowIconStartColor": 463140863},
    "WFWorkflowImportQuestions": [],
    "WFWorkflowInputContentItemClasses": [],
    "WFWorkflowMinimumClientVersion": 900,
    "WFWorkflowMinimumClientVersionString": "900",
    "WFWorkflowOutputContentItemClasses": [],
    "WFWorkflowTypes": ["WatchKit"],
}
with open(sys.argv[1], "wb") as f:
    plistlib.dump(shortcut, f, fmt=plistlib.FMT_BINARY)

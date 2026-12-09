# Spec Delta

## MODIFIED Requirements

### Requirement: Deleting is a trash icon
Wherever a screen lets the user delete something, the app SHALL offer it as a trash icon at the top right of that screen's app bar. A menu that offers Delete SHALL show the same trash icon beside its Delete item. A screen with nothing saved to delete SHALL NOT show the icon. The one exception is Delete everything in Settings, which is not about one item and is a labelled list tile in the Storage section.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DA-001 | Trash on a screen | user opens a screen that has something saved to delete | a trash icon is shown at the top right of its app bar |
| DA-002 | Trash in a menu | user opens a menu that offers Delete | the Delete item shows the same trash icon |
| DA-003 | Nothing to delete | user opens a screen with nothing saved to delete | no trash icon is shown |
| DA-008 | Delete everything is a button | user opens Settings | Delete everything is a labelled list tile in the Storage section and Settings has no trash icon in its app bar |

# Motion public contract

Module Hasu.Motion 1.0, release 0.1.0-alpha.1. Link Hasu::Motion and use Q_IMPORT_QML_PLUGIN(Hasu_MotionPlugin) with the shared Qt SDK and static Motion plugin.

| Type | Contract |
| --- | --- |
| Theme | Singleton per QML engine. Writable dark and reducedMotion booleans. Readonly colors canvas, surface, ink, accent and onAccent. Layout unit is 8 logical pixels and corner is 32. Pair ink with canvas or surface and onAccent with accent. |
| Spring | SpringAnimation with default spring 4.2 and damping 0.34. Use it within a Behavior disabled when reducedMotion is true. |
| Surface | Qt Quick Controls Pane with theme-backed surface, corners and padding. Uses the inherited Pane content API. |
| Action | Qt Quick Controls Button with emphasized, true by default. Inherits text, clicked, focus, enabled and accessibility semantics. Press and release retarget from the current value. |

Tokens update reactively. Consumers own user preference storage and system preference mapping. Animations must remain interruptible and resolve immediately under reduced motion. Keep keyboard and focus behavior. Resource URLs for the shader and SVG are private.

Coordinate changes to public names, defaults and inherited behavior with Desktop before merging. Additive APIs extend the minor version. Incompatible changes require a new module major and consumer migration.

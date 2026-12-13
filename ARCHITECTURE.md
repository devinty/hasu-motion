# Motion architecture

Theme tokens feed generic QML controls. The spring primitive uses Qt animation behaviors. GLSL is compiled offline by Qt Shader Tools and stored as a resource. Native rendering extensions belong here when a component requires them. The standalone gallery exercises the public module.

Motion owns generic controls, tokens, animation primitives, rendering resources and the gallery. Kernel owns assessment and learning. Desktop owns its screens and integration. Motion is independently buildable.

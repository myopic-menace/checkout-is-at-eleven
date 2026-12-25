shader_type spatial;
render_mode cull_back, specular_disabled;

// A building you're near. Where it hides something outside that you can see, that much of it isn't drawn.
// It's one of its own because leaving bits out is slow: everything else is drawn with world.gdshader.
#define BUILDING
#include "world_paint.gdshaderinc"

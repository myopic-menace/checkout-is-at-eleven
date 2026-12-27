shader_type spatial;
render_mode cull_back, specular_disabled;

// A building you're near. When it's in the way it goes down until it's only as high as LOW (Place._see_round).
// It's one of its own because leaving bits out is slow: everything else is drawn with world.gdshader.
#define BUILDING
#include "world_paint.gdshaderinc"

#version 150

uniform mat4 transformMatrix;
uniform mat4 texMatrix;

in vec4 position;
in vec4 color;
in vec2 texCoord;

out vec4 vertColor;
out vec2 vertTexCoord;

void main()
{
    gl_Position = round( transformMatrix * position ); // this randomly left a pixel wide space on the top and left side of the screen. rounding to -1 and 1 seems to help but this shader cannot be used for arbitrary sizes anymore

    vertColor = color;
    vertTexCoord = (texMatrix * vec4(texCoord, 1.0, 1.0)).xy;
}

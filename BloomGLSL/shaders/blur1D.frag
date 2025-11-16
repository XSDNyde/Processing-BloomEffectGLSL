#version 150

uniform sampler2D tex;
uniform ivec2 texSize; // (texture width, height)
uniform ivec2 direction;      // (1, 0) for horizontal blur, (0, 1) for vertical blur

in vec2 vertTexCoord;
out vec4 fragColor;


void main()
{
    ivec2 center = ivec2( vertTexCoord * vec2( texSize ) );

    // symmetric, separable approximation, normalized to sum up to 1
	//float weights[1] = float[]( 1.0 );
	//float weights[3] = float[]( 0.7865707, 0.106450774, 2.6386508E-4 );
    //float weights[5] = float[]( 0.227027, 0.1945946, 0.1216216, 0.054054, 0.016216 );
	//float weights[5] = float[]( 0.13465835, 0.13051535, 0.11883558, 0.10164546, 0.08167442 );
	//float weights[9] = float[]( 0.19947465, 0.17603576, 0.12098749, 0.06475994, 0.026995959, 0.008764304, 0.002215963, 4.3634904E-4, 6.691629E-5 );
	//float weights[11] = float[]( 0.3989423, 0.24197073, 0.053990968, 0.0044318484, 1.3383022E-4, 1.4867195E-6, 6.0758825E-9, 9.134721E-12, 5.052271E-15, 1.0279774E-18, 7.6945985E-23 );
	//float weights[11] = float[](0.08271846, 0.081080526, 0.07635876, 0.069092266, 0.06006593, 0.050171282, 0.040263396, 0.031045156, 0.022998817, 0.016369876, 0.0111947255 );
	//float weights[11] = float[]( 0.06575596, 0.06508839, 0.06312608, 0.059986144, 0.055850867, 0.05095018, 0.04554056, 0.039883006, 0.0342227, 0.02877249, 0.023701591 );
	//float weights[11] = float[]( 0.049811143, 0.04974892, 0.04956271, 0.04925391, 0.048824817, 0.048278615, 0.047619328, 0.04685177, 0.04598148, 0.045014683, 0.04395818 );
	float weights[11] = float[]( 0.047706366, 0.04770398, 0.047696825, 0.047684904, 0.04766822, 0.047646772, 0.047620572, 0.047589626, 0.04755395, 0.04751355, 0.047468428 );
	//float weights[21] = float[]( 0.07979164, 0.07821166, 0.07365696, 0.06664758, 0.05794062, 0.048396077, 0.03883876, 0.029946689, 0.022185052, 0.015790662, 0.010798624, 0.0070952014, 0.004479084, 0.002716702, 0.0015831534, 8.86405E-4, 4.7683672E-4, 2.4645362E-4, 1.2238526E-4, 5.8391724E-5, 2.6767113E-5 );
	//float weights[5] = float[]( 0.8, 0.8, 0.65, 0.25, 0.10 );

    vec4 sum = texelFetch( tex, center, 0 ) * weights[0];
	// Additive blending!
    //vec4 sum = texelFetch( tex, center, 0 );

    for (int i = 1; i < weights.length(); ++i)
    {
		ivec2 d = ivec2( direction * i );
		
		// Clamp to image edges
		ivec2 coord = clamp(center + d, ivec2(0), texSize - 1);
		sum += texelFetch(tex, coord, 0) * weights[i];
		
		coord = clamp(center - d, ivec2(0), texSize - 1);
		sum += texelFetch(tex, coord, 0) * weights[i];
    }

    fragColor = sum;
    //fragColor = max( sum, texelFetch( tex, center, 0 ) );
    //fragColor = vec4( vec2(center.st) / vec2(texSize.st), 0.0, 1.0 );
}
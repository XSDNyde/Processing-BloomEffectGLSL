


void swapBuffers()
{
  var tmp = bufferRenderTarget;
  bufferRenderTarget = bufferReadFrom;
  bufferReadFrom = tmp;
}



void renderFullScreenQuad( PGraphics g )
{
  g.beginShape(QUADS);
  
  g.fill( color( 0 ) );
  g.textureMode( NORMAL );
  g.vertex(0,              0, 0, 1);
  g.vertex(0,       g.height, 0, 0);
  g.vertex(g.width, g.height, 1, 0);
  g.vertex(g.width,        0, 1, 1);

  g.endShape();
}



void showBuffers()
{
  g.resetShader();
  g.image( bufferReadFrom, 0, 0 );
}



void printGaussianKernel(int radius, float sigma)
{
    int size = radius + 1; // only need one side
    float[] kernel = new float[size];
    float sum = 0;

    for (int i = 0; i < size; i++) {
        float x = i;
        float weight = (float) Math.exp(-(x * x) / (2 * sigma * sigma));
        kernel[i] = weight;
        sum += (i == 0) ? weight : 2 * weight; // account for symmetry
    }

    // Normalize so weights sum to 1
    for (int i = 0; i < size; i++) {
        kernel[i] /= sum;
    }

    print( "float weights["+kernel.length+"] = float[]( " );
    for( var f : kernel )
      print( f + ", " );
    println( ");" );
    
    sum = kernel[0];
    for( int i = 1; i < kernel.length; i++ )
      sum += 2f*kernel[i];
    println( sum );
}

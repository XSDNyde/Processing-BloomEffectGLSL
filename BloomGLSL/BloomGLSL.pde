


PGraphics bufferRenderTarget, bufferReadFrom;
BloomEffect bloom;


void setup()
{
  size( 1600, 900, P2D );
  assert g.isGL() : "This sketch must be run with the P2D or P3D renderer." ;
  
  //printGaussianKernel( 10, 100 );
  
  bufferRenderTarget = createGraphics( width, height, P2D );
  bufferReadFrom = createGraphics( width, height, P2D );
  bufferReadFrom.beginDraw();
  bufferReadFrom.endDraw();
  
  bloom = new BloomEffect( 1f / 1f, 1, 2 );
}



void draw()
{
  g.blendMode( BLEND );
  g.background( color( 0 ) );
  
  bloom.clearBackBuffer();
  
  bufferRenderTarget.resetShader();
  bufferRenderTarget.beginDraw();
  bufferRenderTarget.background( color( 0 ) );
  bufferRenderTarget.rectMode( CENTER );
  bufferRenderTarget.strokeWeight( 10 );
  for( int y = 0; y < 9; y++)
    for( int x = 0; x < 16; x++)
    {
      bufferRenderTarget.fill( color( 127 ) );
      bufferRenderTarget.stroke( color( 127 ) );
      if(((x+y)%2)==0) bufferRenderTarget.noStroke(); else bufferRenderTarget.noFill();
      bufferRenderTarget.square( 50+x*100, 50+y*100, 50 );
    }
  bloom.writeSourceIntensities();
    
  if( mousePressed && ( mouseButton == LEFT ) )
  {
    bufferRenderTarget.noStroke();
    bufferRenderTarget.fill( color( 127 ) );
    bufferRenderTarget.circle( mouseX, mouseY, 500 );
  }
  else if( mousePressed && ( mouseButton == RIGHT ) )
  {
    bufferRenderTarget.noStroke();
    bufferRenderTarget.fill( color( 0 ) );
    bufferRenderTarget.circle( mouseX, mouseY, 500 );
  }
  bufferRenderTarget.endDraw();
  swapBuffers();
  
  showBuffers();
  
  bloom.postProcessOnto( this.g );
}

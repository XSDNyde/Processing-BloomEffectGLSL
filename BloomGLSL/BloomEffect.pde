


public class BloomEffect
{
  PShader shaderGlowBlur1D;
  PGraphics bufferGlowRenderTarget, bufferGlowReadFrom;
  final float glowScale;
  final int distance;
  final int passes;
  
  
  
  public BloomEffect( float textureScale, int distance, int passes )
  {
    this.glowScale = textureScale;
    this.distance = distance;
    this.passes = passes;
    this.bufferGlowRenderTarget = createGraphics( ceil( width*glowScale ), ceil( height*glowScale ), P2D );
    this.bufferGlowReadFrom = createGraphics( ceil( width*glowScale ), ceil( height*glowScale ), P2D );
    
    this.shaderGlowBlur1D = loadShader( "shaders/blur1D.frag", "shaders/blur.vert" );
    this.shaderGlowBlur1D.set( "tex", bufferGlowReadFrom );
    this.shaderGlowBlur1D.set( "texSize", bufferGlowReadFrom.width, bufferGlowReadFrom.height );
    this.shaderGlowBlur1D.set( "direction", 1, 0 );
  }
  
  
  
  void clearBackBuffer()
  {
    bufferGlowRenderTarget.resetShader();
    bufferGlowRenderTarget.beginDraw();
    bufferGlowRenderTarget.background( color( 0 ) );
    bufferGlowRenderTarget.endDraw();
    this.swapBuffers();
    bufferGlowRenderTarget.resetShader();
    bufferGlowRenderTarget.beginDraw();
    bufferGlowRenderTarget.background( color( 0 ) );
    bufferGlowRenderTarget.endDraw();
    this.swapBuffers();
  }
  
  
  
  void writeSourceIntensities()
  {
    bufferGlowRenderTarget.beginDraw();
    bufferGlowRenderTarget.scale( glowScale );
    bufferGlowRenderTarget.noStroke();
    bufferGlowRenderTarget.blendMode( ADD );
    bufferGlowRenderTarget.image( bufferGlowReadFrom, 0, 0 );
    bufferGlowRenderTarget.push();
    bufferGlowRenderTarget.translate( 1*width/4, height/2 );
    bufferGlowRenderTarget.rotate( millis() * 0.001 );
    bufferGlowRenderTarget.fill( color( 255, 0, 0 ) );
    bufferGlowRenderTarget.circle(  width/4, 0, 200 );
    bufferGlowRenderTarget.circle( -width/4, 0, 200 );
    bufferGlowRenderTarget.circle( 0,  width/4, 200 );
    bufferGlowRenderTarget.circle( 0, -width/4, 200 );
    bufferGlowRenderTarget.pop();
    bufferGlowRenderTarget.push();
    bufferGlowRenderTarget.translate( 1*width/4, height/2 );
    bufferGlowRenderTarget.rotate( millis() * 0.001 );
    bufferGlowRenderTarget.fill( color( 255, 0, 0 ) );
    bufferGlowRenderTarget.pop();
    bufferGlowRenderTarget.push();
    bufferGlowRenderTarget.translate( 2*width/4, height/2 );
    bufferGlowRenderTarget.fill( color( 0, 255, 0 ) );
    bufferGlowRenderTarget.circle( 0, height/2 * sin( millis() * 0.001 ), 200 );
    bufferGlowRenderTarget.pop();
    bufferGlowRenderTarget.push();
    bufferGlowRenderTarget.translate( 3*width/4, height/2 );
    bufferGlowRenderTarget.rotate( millis() * 0.001 );
    bufferGlowRenderTarget.fill( color( 0, 0, 255 ) );
    bufferGlowRenderTarget.circle(  1*width/4, 0, 200 );
    bufferGlowRenderTarget.pop();
    bufferGlowRenderTarget.push();
    bufferGlowRenderTarget.translate( 3*width/4, height/2 );
    bufferGlowRenderTarget.rotate( -millis() * 0.001 );
    bufferGlowRenderTarget.fill( color( 0, 0, 255 ) );
    bufferGlowRenderTarget.circle( -1*width/4, 0, 200 );
    bufferGlowRenderTarget.pop();
    bufferGlowRenderTarget.rectMode( CENTER );
    bufferGlowRenderTarget.strokeWeight( 25 );  // made area bigger by making stroke wider!
    for( int y = 0; y < 9; y++)
      for( int x = 0; x < 16; x++)
      {
        bufferGlowRenderTarget.fill( color( x*255f/16f, y*255f/9f, 0 ) );
        bufferGlowRenderTarget.stroke( color( x*255f/16f, y*255f/9f, 0 ) );
        if(((x+y)%2)==0) ; else bufferGlowRenderTarget.noFill();
        bufferGlowRenderTarget.square( 50+x*100, 50+y*100, 50 );
      }
    bufferGlowRenderTarget.endDraw();
    this.swapBuffers();
  }
  
  
  
  private void blurBuffers()
  {
    for( int p = 0; p < passes; p++ )
    {
      // horizontal pass
      shaderGlowBlur1D.set( "tex", bufferGlowReadFrom );
      shaderGlowBlur1D.set( "texSize", bufferGlowReadFrom.width, bufferGlowReadFrom.height );
      shaderGlowBlur1D.set( "direction", distance, 0 );
      bufferGlowRenderTarget.shader( shaderGlowBlur1D );
      
      bufferGlowRenderTarget.beginDraw();
      bufferGlowRenderTarget.blendMode( BLEND );
      renderFullScreenQuad( bufferGlowRenderTarget );
      bufferGlowRenderTarget.endDraw();
      this.swapBuffers();
      
      // vertical pass
      shaderGlowBlur1D.set( "tex", bufferGlowReadFrom );
      shaderGlowBlur1D.set( "texSize", bufferGlowReadFrom.width, bufferGlowReadFrom.height );
      shaderGlowBlur1D.set( "direction", 0, distance );
      bufferGlowRenderTarget.shader( shaderGlowBlur1D );
      
      bufferGlowRenderTarget.beginDraw();
      bufferGlowRenderTarget.blendMode( BLEND );
      renderFullScreenQuad( bufferGlowRenderTarget );
      bufferGlowRenderTarget.endDraw();
      this.swapBuffers();
    }
  }
  
  
  
  private void swapBuffers()
  {
    var tmp = bufferGlowRenderTarget;
    bufferGlowRenderTarget = bufferGlowReadFrom;
    bufferGlowReadFrom = tmp;
  }
  
  
  
  private void show( PGraphics g )
  {
    g.push();
    g.blendMode( ADD );
    g.image( bufferGlowReadFrom, 0, 0, g.width, g.height );
    g.pop();
  }
  
  
  
  public void postProcessOnto( PGraphics g )
  {
    this.blurBuffers();
    this.show( g );
  }
}

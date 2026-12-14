// A1 is a fully assigned strip of unit panels, all layers, no unfolding.
// This literal versions both the move semantics and the serialized shape.
export const MODEL = 'crease/strip-a1/v1'         

                             
                                                                    
                                                              
                                                      
  

                                
                     
                 
                        
  

export function assertPattern(value         )                          {globalThis.__c.n++;
  if (typeof value !== 'string' || !/^[MV]{1,64}$/.test(value))
    throw new Error('Expected a strip with 1–64 M/V bends')
}

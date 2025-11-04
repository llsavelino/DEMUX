auto main(void) -> signed int 
{

  auto loop = [
    &
  ](
    void
  ) -> void
  {

    extern "C"
    {
      /*\
              """ Funções deselvolvidas em ASM """
      \*/

      void DEMUX_0x01_74HC4067_DEMUX_1 (

      );
      void DEMUX_0x02_74HC4067_DEMUX_2 (

      );
    }

    while
    (
      (bool)1
    )
    {
      delay((unsigned)-1);
      DEMUX_0x01_74HC4067_DEMUX_1();
      DEMUX_0x02_74HC4067_DEMUX_2();
      delay((unsigned)-1);
    }
  };
  
  loop();

  return 0;
}
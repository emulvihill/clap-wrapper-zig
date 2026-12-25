#import <Cocoa/Cocoa.h>

#include "detail/standalone/entry.h"
#if CLAP_WRAPPER_STANDALONE_MACOS_MENU_IN_CODE
#include "detail/standalone/macos/MainMenu.h"
#endif

int main(int argc, const char *argv[])
{
  if (freeaudio::clap_wrapper::standalone::mainListAudioDevices(argc, argv)) return 0;

#if CLAP_WRAPPER_STANDALONE_MACOS_MENU_IN_CODE
  freeaudio::clap_wrapper::standalone::makeMainMenu();
#endif
  return NSApplicationMain(argc, argv);
}

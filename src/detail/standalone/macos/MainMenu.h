#pragma once

namespace freeaudio::clap_wrapper::standalone
{
// What loading MainMenu.xib does, without the nib: the menu bar, the window and the app
// delegate, handed to NSApp. For CLAP_WRAPPER_STANDALONE_MACOS_MENU_IN_CODE; called once,
// before NSApplicationMain.
void makeMainMenu();
}  // namespace freeaudio::clap_wrapper::standalone

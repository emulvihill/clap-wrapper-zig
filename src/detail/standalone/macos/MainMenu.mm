#import "AppDelegate.h"

#include "detail/standalone/macos/MainMenu.h"

// MainMenu.xib in code. A change to either goes into the other.

namespace
{
// a target of nil sends the action down the responder chain, which ends at the app delegate:
// the xib's First Responder
NSMenuItem *addItem(NSMenu *menu, NSString *title, SEL action, NSString *key = @"", id target = nil)
{
  NSMenuItem *item = [menu addItemWithTitle:title action:action keyEquivalent:key];
  [item setTarget:target];
  return item;
}

void addSeparator(NSMenu *menu)
{
  [menu addItem:[NSMenuItem separatorItem]];
}

NSMenu *addSubmenu(NSMenu *bar, NSString *title)
{
  NSMenu *menu = [[[NSMenu alloc] initWithTitle:title] autorelease];
  [bar setSubmenu:menu forItem:[bar addItemWithTitle:title action:nil keyEquivalent:@""]];
  return menu;
}

NSMenu *makeMenuBar(NSString *app, ClapWrapperAppDelegate *delegate)
{
  NSMenu *bar = [[[NSMenu alloc] initWithTitle:@"Main Menu"] autorelease];

  NSMenu *appMenu = addSubmenu(bar, app);
  addItem(appMenu, [@"About " stringByAppendingString:app], @selector(orderFrontStandardAboutPanel:));
  addSeparator(appMenu);
  addItem(appMenu, @"Audio/MIDI Settings", @selector(openAudioSettingsWindow:), @"", delegate);
  addSeparator(appMenu);
  addItem(appMenu, [@"Hide " stringByAppendingString:app], @selector(hide:), @"h");
  [addItem(appMenu, @"Hide Others", @selector(hideOtherApplications:), @"h")
      setKeyEquivalentModifierMask:NSEventModifierFlagOption | NSEventModifierFlagCommand];
  addItem(appMenu, @"Show All", @selector(unhideAllApplications:));
  addSeparator(appMenu);
  addItem(appMenu, [@"Quit " stringByAppendingString:app], @selector(terminate:), @"q");

  NSMenu *fileMenu = addSubmenu(bar, @"File");
  addItem(fileMenu, @"Open…", @selector(openWrapperFile:), @"o");
  addItem(fileMenu, @"Save As…", @selector(streamWrapperFileAs:), @"S");
  addItem(fileMenu, @"Reset State", @selector(resetState:));
  addSeparator(fileMenu);
  addItem(fileMenu, @"Restore Last Session", @selector(toggleRestoreLastSession:));

  NSMenu *windowMenu = addSubmenu(bar, @"Window");
  addItem(windowMenu, @"Minimize", @selector(performMiniaturize:), @"m");
  addItem(windowMenu, @"Zoom", @selector(performZoom:));
  addSeparator(windowMenu);
  addItem(windowMenu, @"Bring All to Front", @selector(arrangeInFront:));
  // AppKit lists the open windows in it
  [NSApp setWindowsMenu:windowMenu];

  return bar;
}

NSWindow *makeWindow(NSString *app)
{
  NSWindow *window = [[NSWindow alloc]
      initWithContentRect:NSMakeRect(335, 390, 480, 360)
                styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable |
                          NSWindowStyleMaskMiniaturizable | NSWindowStyleMaskResizable
                  backing:NSBackingStoreBuffered
                    defer:YES];
  [window setTitle:app];
  [window setAllowsToolTipsWhenApplicationIsInactive:NO];
  [window setAutorecalculatesKeyViewLoop:NO];
  return window;
}
}  // namespace

void freeaudio::clap_wrapper::standalone::makeMainMenu()
{
  @autoreleasepool
  {
    [NSApplication sharedApplication];

    // the output name, which the build writes into the Info.plist
    NSString *app = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleName"];
    if (![app length]) app = [[NSProcessInfo processInfo] processName];

    // the delegate and the window live as long as the app, as a main nib's objects do; NSApp
    // does not retain its delegate
    ClapWrapperAppDelegate *delegate = [[ClapWrapperAppDelegate alloc] init];
    [delegate setWindow:makeWindow(app)];
    [NSApp setMainMenu:makeMenuBar(app, delegate)];
    [NSApp setDelegate:delegate];
  }
}

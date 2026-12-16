#import <Cocoa/Cocoa.h>

// Resolve all paths from the app bundle, never from Finder's working directory.
static int report(BOOL check, NSString *message) {
    if (check) {
        fprintf(stderr, "%s\n", message.UTF8String);
    } else {
        [NSApplication sharedApplication];
        [NSApp setActivationPolicy:NSApplicationActivationPolicyAccessory];
        [NSApp activateIgnoringOtherApps:YES];
        NSAlert *alert = [[NSAlert alloc] init];
        alert.messageText = @"打工熊的一天";
        alert.informativeText = message;
        [alert addButtonWithTitle:@"知道了"];
        [alert runModal];
    }
    return 1;
}

static NSString *findGodot(NSFileManager *manager) {
    NSArray<NSString *> *candidates = @[
        @"/Applications/Godot.app",
        [NSHomeDirectory() stringByAppendingPathComponent:@"Applications/Godot.app"],
        [NSHomeDirectory() stringByAppendingPathComponent:@"Downloads/google download/Godot.app"]
    ];
    for (NSString *candidate in candidates) {
        NSString *binary = [candidate stringByAppendingPathComponent:@"Contents/MacOS/Godot"];
        if ([manager isExecutableFileAtPath:binary]) return binary;
    }
    return nil;
}

static int launch(NSString *binary, NSURL *root, BOOL importing, BOOL check) {
    NSMutableArray<NSString *> *args = [NSMutableArray arrayWithObjects:@"--path", root.path, nil];
    if (importing) [args addObjectsFromArray:@[@"--headless", @"--import"]];
    if (check) {
        printf("%s %s\n", binary.UTF8String, [args componentsJoinedByString:@" "].UTF8String);
        return 0;
    }

    NSTask *task = [[NSTask alloc] init];
    task.executableURL = [NSURL fileURLWithPath:binary];
    task.currentDirectoryURL = root;
    task.arguments = args;
    NSError *error = nil;
    if (![task launchAndReturnError:&error]) {
        return report(NO, [NSString stringWithFormat:@"启动 Godot 失败。%@\n%@",error.localizedDescription,binary]);
    }
    if (importing) {
        [task waitUntilExit];
        if (task.terminationStatus != 0)
            return report(NO, @"素材导入失败。请在 Godot 4 中导入同目录的 project.godot 检查资源。");
    }
    return 0;
}

int main(int argc, const char *argv[]) {
    @autoreleasepool {
        BOOL check = argc > 1 && strcmp(argv[1], "--check") == 0;
        NSFileManager *manager = NSFileManager.defaultManager;
        NSURL *root = NSBundle.mainBundle.bundleURL.URLByDeletingLastPathComponent;
        NSString *project = [root.path stringByAppendingPathComponent:@"project.godot"];
        if (![manager isReadableFileAtPath:project]) {
            return report(check, @"找不到 project.godot。请将启动器放在游戏工程根目录，与 project.godot 并列。");
        }
        NSString *binary = findGodot(manager);
        if (!binary) {
            return report(check, @"找不到可用的 Godot 4。请将 Godot.app 放入“应用程序”文件夹，再双击游戏。");
        }
        NSString *cache = [root.path stringByAppendingPathComponent:@".godot/imported"];
        BOOL needsImport = [manager contentsOfDirectoryAtPath:cache error:nil].count == 0;
        if (check) printf("Project: %s\nImport required: %s\n",project.UTF8String,needsImport?"yes":"no");
        if (needsImport && launch(binary, root, YES, check)) return 1;
        return launch(binary, root, NO, check);
    }
}

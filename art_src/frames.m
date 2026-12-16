// Decode selected frames of the supplied clip. The UI is clipped at draw time in Godot.
#import <AVFoundation/AVFoundation.h>
#import <ImageIO/ImageIO.h>

static void frame(AVAssetImageGenerator *g, int n, NSString *file) {
    NSError *error = nil;
    CGImageRef im = [g copyCGImageAtTime:CMTimeMake(n, 24) actualTime:NULL error:&error];
    if (!im) { NSLog(@"%@", error); exit(1); }
    CGImageDestinationRef dest = CGImageDestinationCreateWithURL((__bridge CFURLRef)[NSURL fileURLWithPath:file], CFSTR("public.jpeg"), 1, NULL);
    CGImageDestinationAddImage(dest,im,(__bridge CFDictionaryRef)@{(__bridge NSString *)kCGImageDestinationLossyCompressionQuality:@0.95});
    if (!CGImageDestinationFinalize(dest)) exit(2);
    CFRelease(dest);
    CGImageRelease(im);
}

int main(int argc, char *argv[]) {
    @autoreleasepool {
        if (argc != 2) return 1;
        AVURLAsset *asset = [AVURLAsset URLAssetWithURL:[NSURL fileURLWithPath:@(argv[1])] options:nil];
        AVAssetImageGenerator *g = [AVAssetImageGenerator assetImageGeneratorWithAsset:asset];
        g.requestedTimeToleranceBefore = kCMTimeZero;
        g.requestedTimeToleranceAfter = kCMTimeZero;
        g.appliesPreferredTrackTransform = YES;
        for (NSNumber *n in @[@0,@32,@64,@135,@159,@220,@257,@293,@320,@352])
            frame(g,n.intValue,[NSString stringWithFormat:@"docs/refs/%03d.jpg",n.intValue]);
        g.maximumSize = CGSizeMake(896,504);
        for (int i=0; i<20; ++i) frame(g,59+i*2,[NSString stringWithFormat:@"assets/clips/wash%02d.jpg",i]);
        for (int i=0; i<10; ++i) frame(g,282+i*2,[NSString stringWithFormat:@"assets/clips/boss%02d.jpg",i]);
    }
}

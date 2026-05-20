# my_journal

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

# Sample Journal notes

Health
I feel a little sluggish today. I am planning to go play tennis in the evening. I should stretch a little. I was smoking yesterday, and I would like to quit

Finance & Career
I have been doing well. Taking a look at my investments and thinking on secondary investment opportunities

Relationships
I have been building a better bond with my family. My relationship with my colleagues have improved as well. My priority has been to find a partner for myself, but I am still struggling with it

Fun & Leisure
I was listening to music today

Environment
I enjoy a calm environment.

## IOS Setup

Setup steps you still need to do manually:

iOS — since your Podfile hasn't been generated yet, run flutter create . or open the iOS folder in Xcode, then add to ios/Podfile:

platform :ios, '16.0'
use_frameworks! :linkage => :static
Then run cd ios && pod install.

Model download — flutter_gemma doesn't bundle a model; you download it once to the device. To trigger it from your app, call:

context.read<JournalProvider>().downloadAiModel(
'https://huggingface.co/google/gemma-3-270m-it-litert-preview/resolve/main/gemma-3-270m-it-int4.task',
);

## Setup

You'll need to accept the Gemma licence on HuggingFace first (free, just requires login). The recommended starting model is Gemma 3 270M IT int4 (~300 MB). You can add a settings screen or a one-time setup prompt to trigger this — provider.modelDownloading and provider.modelDownloadProgress are already exposed for building a progress UI.

What's now wired end-to-end:

When What happens
App starts initAi() checks if a model is already on the device and loads it
Journal screen opens Shows a curated prompt immediately; replaces it with a Gemma-generated one (with "Thinking…" spinner) if a model is loaded
Refresh button tapped Re-runs async Gemma prompt for that area
Area changes Same — instant curated fallback + async Gemma upgrade
Summary screen opens Shows "Generating insights…" spinner; replaces with Gemma response or rule-based insights

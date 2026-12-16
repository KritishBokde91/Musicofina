import 'package:material_ui/material_ui.dart';

enum PlayerRepeatMode { off, all, one }

enum VisualizerStyle { bars, wave, orb }

class LyricLine {
  const LyricLine({
    required this.timestamp,
    required this.text,
  });

  final Duration timestamp;
  final String text;
}

class Track {
  const Track({
    required this.id,
    required this.title,
    required this.artistId,
    required this.artistName,
    required this.albumId,
    required this.albumTitle,
    required this.coverAsset,
    required this.audioAsset,
    required this.duration,
    required this.genre,
    required this.bpm,
    required this.license,
    required this.lyrics,
  });

  final String id;
  final String title;
  final String artistId;
  final String artistName;
  final String albumId;
  final String albumTitle;
  final String coverAsset;
  final String audioAsset;
  final Duration duration;
  final String genre;
  final int bpm;
  final String license;
  final List<LyricLine> lyrics;
}

class Artist {
  const Artist({
    required this.id,
    required this.name,
    required this.avatarAsset,
    required this.bannerAsset,
    required this.monthlyListeners,
    required this.genre,
    required this.bio,
  });

  final String id;
  final String name;
  final String avatarAsset;
  final String bannerAsset;
  final String monthlyListeners;
  final String genre;
  final String bio;
}

class Album {
  const Album({
    required this.id,
    required this.title,
    required this.artistId,
    required this.artistName,
    required this.coverAsset,
    required this.year,
    required this.genre,
    required this.trackIds,
  });

  final String id;
  final String title;
  final String artistId;
  final String artistName;
  final String coverAsset;
  final int year;
  final String genre;
  final List<String> trackIds;
}

class Playlist {
  const Playlist({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.coverAsset,
    required this.trackIds,
    this.isUserCreated = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final String coverAsset;
  final List<String> trackIds;
  final bool isUserCreated;

  Playlist copyWith({
    String? title,
    String? subtitle,
    List<String>? trackIds,
  }) {
    return Playlist(
      id: id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      coverAsset: coverAsset,
      trackIds: trackIds ?? this.trackIds,
      isUserCreated: isUserCreated,
    );
  }
}

class GenreCategory {
  const GenreCategory({
    required this.id,
    required this.name,
    required this.description,
    required this.gradient,
    required this.coverAsset,
  });

  final String id;
  final String name;
  final String description;
  final List<Color> gradient;
  final String coverAsset;
}

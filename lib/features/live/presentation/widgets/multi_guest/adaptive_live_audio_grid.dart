import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_participant.dart';
import 'audio_participant_tile.dart';
import 'live_open_seat_tile.dart';

/// Audio counterpart of `AdaptiveLiveVideoGrid`: renders the host + guest
/// tiles for an audio-only live session using the exact same layout
/// arrangements, just with `AudioParticipantTile` instead of a video
/// tile. Kept as a fully separate widget (rather than a mode flag on the
/// video grid) so audio-side layout work can never affect video
/// rendering.
///
/// NOTE: this duplicates `AdaptiveLiveVideoGrid`'s layout-dispatch
/// algorithm on purpose — keep the two in sync if that algorithm ever
/// changes:
/// - 2, 3, 4, 6: host on the left (62.5% width), guests stacked in a
///   single column on the right.
/// - 5, 7: host alone across the top, guests filling a 2- or 3-column
///   grid below.
/// - 8, 9: host on the left (42.86% width), guests filling a 2-column
///   grid on the right.
/// - 10 (max): host + a promoted second tile side by side on top, the
///   remaining 8 filling a 4-column grid below.
class AdaptiveLiveAudioGrid extends StatelessWidget {
  final List<LiveParticipant> participants;
  final VoidCallback? onRequestSeatTap;

  /// Host-configured number of open guest seats (0-9). Only drives how
  /// many empty "+ Request" tiles are shown alongside real participants —
  /// it never caps or drops participants who have actually joined.
  final int maxGuestSlots;

  /// Whether empty "+ Request" seats are rendered at all. The host's own
  /// screen has no one to request from itself, so it sets this to false
  /// and only ever sees real participant tiles.
  final bool showOpenSeats;

  static const double _gap = 3;

  const AdaptiveLiveAudioGrid({
    super.key,
    required this.participants,
    required this.maxGuestSlots,
    this.onRequestSeatTap,
    this.showOpenSeats = true,
  });

  @override
  Widget build(BuildContext context) {
    if (participants.isEmpty) return Container(color: Colors.black);

    final maxTotalSeats = 1 + maxGuestSlots;

    final sortedParticipants = List<LiveParticipant>.from(participants)
      ..sort((a, b) {
        if (a.role == LiveParticipantRole.host) return -1;
        if (b.role == LiveParticipantRole.host) return 1;
        return a.seatIndex.compareTo(b.seatIndex);
      });

    final realCount = sortedParticipants.length;
    if (realCount == 1 && maxGuestSlots <= 0) {
      return _buildTile(sortedParticipants[0], cardStyle: false);
    }

    final openSeats = (!showOpenSeats || maxGuestSlots <= 0)
        ? 0
        : (maxTotalSeats - realCount).clamp(0, maxGuestSlots);

    final cells = <Widget>[
      for (final p in sortedParticipants) _buildTile(p),
      for (var i = 0; i < openSeats; i++)
        LiveOpenSeatTile(onTap: onRequestSeatTap),
    ];

    final totalSeats = cells.length;
    if (totalSeats == 5) return _buildHostTopGrid(cells, columns: 2);
    if (totalSeats <= 6) return _buildRailLayout(cells, railColumns: 1);
    if (totalSeats == 7) return _buildHostTopGrid(cells, columns: 3);
    if (totalSeats <= 9) return _buildRailLayout(cells, railColumns: 2);
    return _buildDualHostGrid(cells);
  }

  Widget _buildRailLayout(List<Widget> cells, {required int railColumns}) {
    final rail = cells.sublist(1);
    final rows = _chunkIntoRows(rail, railColumns);

    return Row(
      children: [
        Expanded(flex: railColumns == 1 ? 5 : 3, child: cells[0]),
        SizedBox(width: _gap.w),
        Expanded(flex: railColumns == 1 ? 3 : 4, child: _stackRows(rows)),
      ],
    );
  }

  Widget _buildHostTopGrid(List<Widget> cells, {required int columns}) {
    final guests = cells.sublist(1);
    final rows = _chunkIntoRows(guests, columns);

    return Column(
      children: [
        Expanded(flex: 4, child: cells[0]),
        SizedBox(height: _gap.h),
        Expanded(flex: 5, child: _stackRows(rows)),
      ],
    );
  }

  Widget _buildDualHostGrid(List<Widget> cells) {
    final topRow = cells.sublist(0, 2);
    final gridRows = _chunkIntoRows(cells.sublist(2), 4);

    return Column(
      children: [
        Expanded(
          flex: 5,
          child: Row(
            children: [
              Expanded(child: topRow[0]),
              SizedBox(width: _gap.w),
              Expanded(child: topRow[1]),
            ],
          ),
        ),
        SizedBox(height: _gap.h),
        Expanded(flex: 4, child: _stackRows(gridRows)),
      ],
    );
  }

  List<Widget> _chunkIntoRows(List<Widget> cells, int columns) {
    final rows = <Widget>[];
    for (var i = 0; i < cells.length; i += columns) {
      final rowCells = cells.skip(i).take(columns).toList();
      rows.add(
        Row(
          children: [
            for (var j = 0; j < rowCells.length; j++) ...[
              if (j > 0) SizedBox(width: _gap.w),
              Expanded(child: rowCells[j]),
            ],
          ],
        ),
      );
    }
    return rows;
  }

  Widget _stackRows(List<Widget> rows) {
    return Column(
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) SizedBox(height: _gap.h),
          Expanded(child: rows[i]),
        ],
      ],
    );
  }

  Widget _buildTile(LiveParticipant p, {bool cardStyle = true}) {
    return AudioParticipantTile(participant: p, cardStyle: cardStyle);
  }
}

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_participant.dart';
import 'live_open_seat_tile.dart';
import 'live_participant_tile.dart';

/// Renders the host + guest video tiles for a live session as a set of
/// rounded, gapped cards.
///
/// The host tile stays the most prominent cell. As guests join, a rail on
/// the right grows — first as a single column, then (once it's full) as a
/// 2-column grid — and shrinks the host to make room. At full capacity
/// a second tile is promoted to sit alongside the host and the rest fill
/// a 4-column grid below. Every remaining open seat, up to the host-set
/// [maxGuestSlots], is shown as an empty "+ Request" tile so viewers can
/// see exactly how much room is left.
class AdaptiveLiveVideoGrid extends StatelessWidget {
  final List<LiveParticipant> participants;
  final RtcEngine engine;
  final String channelName;
  final int localUid;
  final VoidCallback? onRequestSeatTap;

  /// Host-configured number of open guest seats (0-9). Drives both the
  /// total seat cap (1 host + this many guests) and how many empty
  /// "+ Request" tiles are shown.
  final int maxGuestSlots;

  static const double _gap = 3;

  const AdaptiveLiveVideoGrid({
    super.key,
    required this.participants,
    required this.engine,
    required this.channelName,
    required this.localUid,
    required this.maxGuestSlots,
    this.onRequestSeatTap,
  });

  @override
  Widget build(BuildContext context) {
    debugPrint(
      '[LIVE_GRID][BUILD] participantCount=${participants.length} '
      'seatIndexes=${participants.map((p) => p.seatIndex).toList()}',
    );
    if (participants.isEmpty) return Container(color: Colors.black);

    // 1 host + however many guest seats the host has opened up.
    final maxTotalSeats = 1 + maxGuestSlots;

    // Sort by authoritative role/seat so the host is always first and
    // tile order is deterministic across viewers, regardless of the
    // order Agora happened to report remote UIDs in.
    final sortedParticipants = List<LiveParticipant>.from(participants)
      ..sort((a, b) {
        if (a.role == LiveParticipantRole.host) return -1;
        if (b.role == LiveParticipantRole.host) return 1;
        return a.seatIndex.compareTo(b.seatIndex);
      });

    var visible = sortedParticipants;
    if (visible.length > maxTotalSeats) {
      debugPrint(
        '[LIVE_GRID] ${visible.length} participants exceeds the '
        '$maxTotalSeats-seat cap; showing the first $maxTotalSeats, '
        'dropping ${visible.length - maxTotalSeats}.',
      );
      visible = visible.sublist(0, maxTotalSeats);
    }

    final realCount = visible.length;
    // Solo host with no guest seats opened: fill the whole screen instead
    // of reserving space for seats nobody can request yet.
    if (realCount == 1 && maxGuestSlots <= 0) {
      return _buildTile(visible[0], cardStyle: false);
    }

    final openSeats = maxGuestSlots <= 0
        ? 0
        : (maxTotalSeats - realCount).clamp(0, maxGuestSlots);

    final cells = <Widget>[
      for (final p in visible) _buildTile(p),
      for (var i = 0; i < openSeats; i++)
        LiveOpenSeatTile(onTap: onRequestSeatTap),
    ];

    final totalSeats = cells.length;
    if (totalSeats <= 5) return _buildRailLayout(cells, railColumns: 1);
    if (totalSeats <= 9) return _buildRailLayout(cells, railColumns: 2);
    return _buildDualHostGrid(cells);
  }

  /// Host large on the left; the rest stacked in a rail of 1 or 2 columns
  /// on the right.
  Widget _buildRailLayout(List<Widget> cells, {required int railColumns}) {
    final rail = cells.sublist(1);
    final rows = _chunkIntoRows(rail, railColumns);

    return Row(
      children: [
        Expanded(flex: railColumns == 1 ? 1 : 3, child: cells[0]),
        SizedBox(width: _gap.w),
        Expanded(
          flex: railColumns == 1 ? 1 : 4,
          child: _stackRows(rows, axis: Axis.vertical),
        ),
      ],
    );
  }

  /// Full capacity layout: host + a promoted second tile side by side up
  /// top, remaining seats fill a 4-column grid below.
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
        Expanded(flex: 4, child: _stackRows(gridRows, axis: Axis.vertical)),
      ],
    );
  }

  /// Splits [cells] into rows of at most [columns] tiles, laid out as
  /// horizontal [Row]s with gaps between them.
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

  /// Stacks pre-built rows vertically, each taking equal height, with gaps
  /// between them.
  Widget _stackRows(List<Widget> rows, {required Axis axis}) {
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
    return LiveParticipantTile(
      participant: p,
      engine: engine,
      isLocal: p.agoraUid == localUid,
      channelName: channelName,
      cardStyle: cardStyle,
    );
  }
}

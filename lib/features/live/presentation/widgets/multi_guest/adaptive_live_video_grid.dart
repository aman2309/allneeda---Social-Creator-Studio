import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_participant.dart';
import 'live_open_seat_tile.dart';
import 'live_participant_tile.dart';

/// Renders the host + guest video tiles for a live session as a set of
/// rounded, gapped cards.
///
/// The host tile stays the most prominent cell. Total participant count
/// (host + guests + open "+ Request" seats) selects one of several fixed
/// arrangements, matching a design reference rather than one smooth
/// formula:
/// - 2: host on top, co-host on bottom, each getting half the height.
/// - 3, 4, 6: host on the left (62.5% width), guests stacked in a
///   single column on the right.
/// - 5, 7: host alone across the top, guests filling a 2- or 3-column
///   grid below.
/// - 8, 9: host on the left (42.86% width), guests filling a 2-column
///   grid on the right.
/// - 10 (max): host + a promoted second tile side by side on top, the
///   remaining 8 filling a 4-column grid below.
/// Every remaining open seat, up to the host-set [maxGuestSlots], is
/// shown as an empty "+ Request" tile so viewers can see exactly how
/// much room is left.
class AdaptiveLiveVideoGrid extends StatelessWidget {
  final List<LiveParticipant> participants;
  final RtcEngine engine;
  final String channelName;
  final int localUid;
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

  const AdaptiveLiveVideoGrid({
    super.key,
    required this.participants,
    required this.engine,
    required this.channelName,
    required this.localUid,
    required this.maxGuestSlots,
    this.onRequestSeatTap,
    this.showOpenSeats = true,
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

    // Real, already-joined participants must never be dropped from the
    // layout — maxGuestSlots only limits how many *additional* empty
    // "+ Request" tiles are offered, not who's actually on stage. This
    // value can be stale/out of sync on a viewer's device (it's host-local
    // client state, not broadcast over the socket), so treating it as a
    // hard cap on real participants would silently hide already-joined
    // guests — including the local viewer's own tile right after they're
    // promoted to co-host.
    final realCount = sortedParticipants.length;
    // Solo host with no guest seats opened: fill the whole screen instead
    // of reserving space for seats nobody can request yet.
    if (realCount == 1 && maxGuestSlots <= 0) {
      return _buildTile(sortedParticipants[0], cardStyle: false);
    }

    final openSeats = (!showOpenSeats || maxGuestSlots <= 0)
        ? 0
        : (maxTotalSeats - realCount).clamp(0, maxGuestSlots);

    // Exactly one co-host alongside the host gets its own stacked layout
    // (below), where the co-host tile shows a first-name label instead of
    // the compact pill used everywhere else — the tile is full-width there
    // so a name reads more like a caption than a badge.
    final isDuo = sortedParticipants.length == 2;

    final cells = <Widget>[
      for (var i = 0; i < sortedParticipants.length; i++)
        _buildTile(sortedParticipants[i], useFirstNameOnly: isDuo && i == 1),
      for (var i = 0; i < openSeats; i++)
        LiveOpenSeatTile(onTap: onRequestSeatTap),
    ];

    // Per the confirmed design reference, layout doesn't scale as one
    // smooth progression — 5 and 7 total participants each get a
    // "host-on-top + grid below" treatment instead of continuing the
    // side rail, while 3, 4, and 6 use the rail and 8-9-10 keep their
    // existing arrangements untouched. Exactly 2 total seats (host + one
    // co-host, or host + one open seat) stack top/bottom instead.
    final totalSeats = cells.length;
    if (totalSeats == 2) return _buildDuoStackedLayout(cells);
    if (totalSeats == 5) return _buildHostTopGrid(cells, columns: 2);
    if (totalSeats <= 6) return _buildRailLayout(cells, railColumns: 1);
    if (totalSeats == 7) return _buildHostTopGrid(cells, columns: 3);
    if (totalSeats <= 9) return _buildRailLayout(cells, railColumns: 2);
    return _buildDualHostGrid(cells);
  }

  /// Host on top, co-host on bottom, each getting half the available
  /// height. Used only when there are exactly 2 total seats — every other
  /// count keeps its existing rail/grid treatment untouched.
  Widget _buildDuoStackedLayout(List<Widget> cells) {
    return Column(
      children: [
        Expanded(child: cells[0]),
        SizedBox(height: _gap.h),
        Expanded(child: cells[1]),
      ],
    );
  }

  /// Host large on the left; the rest stacked in a rail of 1 or 2 columns
  /// on the right. Host:rail width ratios are 5:3 (62.5%/37.5%) for a
  /// single-column rail (2, 3, 4, 6 total participants) and 3:4
  /// (42.86%/57.14%) for a two-column rail (8-9).
  Widget _buildRailLayout(List<Widget> cells, {required int railColumns}) {
    final rail = cells.sublist(1);
    final rows = _chunkIntoRows(rail, railColumns);

    return Row(
      children: [
        Expanded(flex: railColumns == 1 ? 5 : 3, child: cells[0]),
        SizedBox(width: _gap.w),
        Expanded(
          flex: railColumns == 1 ? 3 : 4,
          child: _stackRows(rows, axis: Axis.vertical),
        ),
      ],
    );
  }

  /// Host alone, full width, across the top; the rest fill a grid of
  /// [columns] columns below (used for 5 total participants at 2 columns,
  /// 7 at 3 columns).
  Widget _buildHostTopGrid(List<Widget> cells, {required int columns}) {
    final guests = cells.sublist(1);
    final rows = _chunkIntoRows(guests, columns);

    return Column(
      children: [
        Expanded(flex: 4, child: cells[0]),
        SizedBox(height: _gap.h),
        Expanded(flex: 5, child: _stackRows(rows, axis: Axis.vertical)),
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

  Widget _buildTile(
    LiveParticipant p, {
    bool cardStyle = true,
    bool useFirstNameOnly = false,
  }) {
    return LiveParticipantTile(
      key: ValueKey('participant_tile_${p.agoraUid}'),
      participant: p,
      engine: engine,
      isLocal: p.agoraUid == localUid,
      channelName: channelName,
      cardStyle: cardStyle,
      useFirstNameOnly: useFirstNameOnly,
    );
  }
}

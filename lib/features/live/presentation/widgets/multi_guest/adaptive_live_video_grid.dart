import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_participant.dart';
import 'live_participant_tile.dart';

class AdaptiveLiveVideoGrid extends StatelessWidget {
  final List<LiveParticipant> participants;
  final RtcEngine engine;
  final String channelName;
  final int localUid;
  final bool isHost;
  final Function(String userId)? onRemoveGuest;

  const AdaptiveLiveVideoGrid({
    super.key,
    required this.participants,
    required this.engine,
    required this.channelName,
    required this.localUid,
    this.isHost = false,
    this.onRemoveGuest,
  });

  @override
  Widget build(BuildContext context) {
    debugPrint(
      '[STATIC_GRID][BUILD] participantCount=${participants.length} seatIndexes=${participants.map((p) => p.seatIndex).toList()}',
    );
    if (participants.isEmpty) return Container(color: Colors.black);

    return LayoutBuilder(
      builder: (context, constraints) {
        final count = participants.length;
        debugPrint('[STATIC_GRID][LAYOUT] participantCount=$count');

        if (count == 1) return _buildSingleLayout();
        if (count == 2) return _buildTwoLayout();
        if (count == 3) return _buildThreeLayout();
        if (count == 4) return _buildFourLayout();
        if (count == 5) return _buildFiveLayout();
        return _buildSixLayout();
      },
    );
  }

  Widget _buildSingleLayout() {
    return _buildTile(participants[0]);
  }

  Widget _buildTwoLayout() {
    return Column(
      children: [
        Expanded(child: _buildTile(participants[0])),
        const Divider(height: 1, color: Colors.black),
        Expanded(child: _buildTile(participants[1])),
      ],
    );
  }

  Widget _buildThreeLayout() {
    return Column(
      children: [
        Expanded(child: _buildTile(participants[0])),
        const Divider(height: 1, color: Colors.black),
        Expanded(
          child: Row(
            children: [
              Expanded(child: _buildTile(participants[1])),
              const VerticalDivider(width: 1, color: Colors.black),
              Expanded(child: _buildTile(participants[2])),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFourLayout() {
    return Column(
      children: [
        Expanded(
          child: Row(
            children: [
              Expanded(child: _buildTile(participants[0])),
              const VerticalDivider(width: 1, color: Colors.black),
              Expanded(child: _buildTile(participants[1])),
            ],
          ),
        ),
        const Divider(height: 1, color: Colors.black),
        Expanded(
          child: Row(
            children: [
              Expanded(child: _buildTile(participants[2])),
              const VerticalDivider(width: 1, color: Colors.black),
              Expanded(child: _buildTile(participants[3])),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFiveLayout() {
    return Column(
      children: [
        Expanded(flex: 1, child: _buildTile(participants[0])),
        const Divider(height: 1, color: Colors.black),
        Expanded(
          flex: 2,
          child: Column(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Expanded(child: _buildTile(participants[1])),
                    const VerticalDivider(width: 1, color: Colors.black),
                    Expanded(child: _buildTile(participants[2])),
                  ],
                ),
              ),
              const Divider(height: 1, color: Colors.black),
              Expanded(
                child: Row(
                  children: [
                    Expanded(child: _buildTile(participants[3])),
                    const VerticalDivider(width: 1, color: Colors.black),
                    Expanded(child: _buildTile(participants[4])),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSixLayout() {
    return Column(
      children: [
        for (int row = 0; row < 3; row++) ...[
          Expanded(
            child: Row(
              children: [
                Expanded(child: _buildTile(participants[row * 2])),
                const VerticalDivider(width: 1, color: Colors.black),
                Expanded(child: _buildTile(participants[row * 2 + 1])),
              ],
            ),
          ),
          if (row < 2) const Divider(height: 1, color: Colors.black),
        ],
      ],
    );
  }

  Widget _buildTile(LiveParticipant p) {
    return LiveParticipantTile(
      participant: p,
      engine: engine,
      isLocal: p.agoraUid == localUid,
      channelName: channelName,
      showRemoveButton: isHost,
      onRemove: () => onRemoveGuest?.call(p.appUserId),
    );
  }
}

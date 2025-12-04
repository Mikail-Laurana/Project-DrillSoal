import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LeaderboardPage extends StatelessWidget {
  const LeaderboardPage({super.key});

  Color _getRankColor(int rank) {
    switch (rank) {
      case 0:
        return Colors.amber;
      case 1:
        return Colors.grey[400]!;
      case 2:
        return Colors.brown[300]!;
      default:
        return Colors.blueGrey[200]!;
    }
  }

  IconData _getRankIcon(int rank) {
    switch (rank) {
      case 0:
        return Icons.emoji_events;
      case 1:
        return Icons.workspace_premium;
      case 2:
        return Icons.military_tech;
      default:
        return Icons.person;
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .orderBy('poin', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.red),
                  SizedBox(height: 16),
                  Text(
                    "Error mengambil data",
                    style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                  ),
                ],
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text(
                    'Memuat peringkat...',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.leaderboard,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                  SizedBox(height: 16),
                  Text(
                    "Belum ada data",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[700],
                    ),
                  ),
                ],
              ),
            );
          }

          final users = snapshot.data!.docs;
          final top3 = users.length >= 3 ? users.take(3).toList() : users.toList();
          final rest = users.length > 3 ? users.skip(3).toList() : [];

          // Find current user rank
          int? currentUserRank;
          String? currentUserName;
          int? currentUserPoints;

          for (int i = 0; i < users.length; i++) {
            if (users[i].id == currentUserId) {
              currentUserRank = i + 1;
              currentUserName = users[i]['username'];
              currentUserPoints = users[i]['poin'] ?? 0;
              break;
            }
          }

          return CustomScrollView(
            slivers: [
              // App Bar
              SliverAppBar(
                expandedHeight: 80,
                floating: false,
                pinned: true,
                elevation: 0,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    'Leaderboard',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                  centerTitle: true,
                ),
              ),

              // Top 3 Podium
              if (top3.isNotEmpty)
                SliverToBoxAdapter(
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Theme.of(context).primaryColor.withOpacity(0.1),
                          Colors.transparent,
                        ],
                      ),
                    ),
                    child: _buildPodium(top3, currentUserId),
                  ),
                ),

              // Current User Card (if not in top 3)
              if (currentUserRank != null && currentUserRank > 3)
                SliverToBoxAdapter(
                  child: Container(
                    margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.blue[400]!,
                          Colors.blue[600]!,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blue.withOpacity(0.3),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.3),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '#$currentUserRank',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Peringkat Anda',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: 12,
                                ),
                              ),
                              Text(
                                currentUserName ?? 'You',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.stars,
                                color: Colors.white,
                                size: 18,
                              ),
                              SizedBox(width: 4),
                              Text(
                                '$currentUserPoints',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // Section Header
              if (rest.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Text(
                      'Peringkat Lainnya',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[700],
                      ),
                    ),
                  ),
                ),

              // Rest of the users (4th and below)
              if (rest.isNotEmpty)
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                        (context, index) {
                      final user = rest[index];
                      final rank = index + 4; // Start from 4th place
                      final username = user['username'] ?? 'Unknown';
                      final points = user['poin'] ?? 0;
                      final isCurrentUser = user.id == currentUserId;

                      return _buildRankCard(
                        rank: rank,
                        username: username,
                        points: points,
                        isCurrentUser: isCurrentUser,
                      );
                    },
                    childCount: rest.length,
                  ),
                ),

              // Show message if only top 3 exists
              if (rest.isEmpty && top3.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(
                      child: Text(
                        top3.length == 1
                            ? 'Hanya ada 1 peserta'
                            : top3.length == 2
                            ? 'Hanya ada 2 peserta'
                            : 'Hanya ada 3 peserta',
                        style: TextStyle(
                          color: Colors.grey[500],
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ),

              // Bottom Padding
              SliverToBoxAdapter(
                child: SizedBox(height: 16),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPodium(List<QueryDocumentSnapshot> top3, String? currentUserId) {
    // Handle different cases
    if (top3.isEmpty) return SizedBox.shrink();

    // Arrange as: 2nd, 1st, 3rd (only if all 3 exist)
    List<int> arrangement;
    if (top3.length >= 3) {
      arrangement = [1, 0, 2];
    } else if (top3.length == 2) {
      arrangement = [1, 0]; // Show 2nd and 1st
    } else {
      arrangement = [0]; // Only show 1st
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: arrangement.map((index) {
        final user = top3[index];
        final username = user['username'] ?? 'User';
        final points = user['poin'] ?? 0;
        final isCurrentUser = user.id == currentUserId;
        final rank = index + 1;

        // Heights for podium
        double height;
        double avatarSize;
        if (index == 0) {
          height = 140;
          avatarSize = 70;
        } else if (index == 1) {
          height = 110;
          avatarSize = 60;
        } else {
          height = 90;
          avatarSize = 55;
        }

        return Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Crown for 1st place
                if (index == 0)
                  Icon(
                    Icons.emoji_events,
                    color: Colors.amber,
                    size: 32,
                  ),
                if (index == 0) SizedBox(height: 4),

                // Avatar
                Container(
                  width: avatarSize,
                  height: avatarSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: index == 0
                          ? [Colors.amber, Colors.orange]
                          : index == 1
                          ? [Colors.grey[400]!, Colors.grey[600]!]
                          : [Colors.brown[300]!, Colors.brown[500]!],
                    ),
                    border: Border.all(
                      color: Colors.white,
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _getRankColor(index).withOpacity(0.5),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      username[0].toUpperCase(),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: avatarSize * 0.4,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 8),

                // Username
                Text(
                  username,
                  style: TextStyle(
                    fontSize: index == 0 ? 14 : 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 4),

                // Points
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.stars,
                      size: 14,
                      color: _getRankColor(index),
                    ),
                    SizedBox(width: 4),
                    Text(
                      '$points',
                      style: TextStyle(
                        fontSize: index == 0 ? 14 : 12,
                        fontWeight: FontWeight.bold,
                        color: _getRankColor(index),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8),

                // Podium
                Container(
                  height: height,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: index == 0
                          ? [Colors.amber[300]!, Colors.amber[600]!]
                          : index == 1
                          ? [Colors.grey[300]!, Colors.grey[500]!]
                          : [Colors.brown[200]!, Colors.brown[400]!],
                    ),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(12),
                      topRight: Radius.circular(12),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _getRankIcon(index),
                          color: Colors.white,
                          size: index == 0 ? 40 : 32,
                        ),
                        SizedBox(height: 4),
                        Text(
                          '#$rank',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: index == 0 ? 24 : 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildRankCard({
    required int rank,
    required String username,
    required int points,
    required bool isCurrentUser,
  }) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: isCurrentUser ? Colors.blue[50] : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: isCurrentUser
            ? Border.all(color: Colors.blue, width: 2)
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isCurrentUser
                    ? Colors.blue.withOpacity(0.2)
                    : Colors.grey[200],
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '#$rank',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: isCurrentUser ? Colors.blue : Colors.grey[700],
                  ),
                ),
              ),
            ),
            SizedBox(width: 12),
            CircleAvatar(
              radius: 24,
              backgroundColor: isCurrentUser
                  ? Colors.blue
                  : Colors.grey[300],
              child: Text(
                username[0].toUpperCase(),
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
          ],
        ),
        title: Text(
          username,
          style: TextStyle(
            fontSize: 16,
            fontWeight: isCurrentUser ? FontWeight.bold : FontWeight.w600,
            color: Colors.grey[800],
          ),
        ),
        trailing: Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isCurrentUser
                ? Colors.blue.withOpacity(0.2)
                : Colors.amber.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.stars,
                size: 18,
                color: isCurrentUser ? Colors.blue : Colors.amber[700],
              ),
              SizedBox(width: 4),
              Text(
                '$points',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: isCurrentUser ? Colors.blue : Colors.amber[700],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class ReelsScreen extends StatefulWidget {
  const ReelsScreen({super.key});

  @override
  State<ReelsScreen> createState() => _ReelsScreenState();
}

class _ReelsScreenState extends State<ReelsScreen> {
  final PageController _pageController = PageController();

  final List<Map<String, dynamic>> reels = [
    {
      'id': 1,
      'videoUrl':
          'https://res.cloudinary.com/dwsdxem8w/video/upload/v1766667087/_punjabireels_viralvideo_punjabisong_480P_w8s0yy.mp4',
      'title': 'Punjabi Viral Song',
      'description': 'Latest Punjabi viral video and song trends.',
      'likes': '25.5K',
      'comments': '1.2K',
      'shares': '5K',
      'color': const Color(0xFFF43F5E),
      'products': [
        {
          'name': 'Traditional Wear',
          'price': 'Rs. 4500',
          'category': 'Fashion',
        },
        {'name': 'Music Pass', 'price': 'Rs. 199', 'category': 'Subscription'},
      ],
    },
    {
      'id': 2,
      'videoUrl':
          'https://res.cloudinary.com/dwsdxem8w/video/upload/v1766667098/Land_Rover_Rang_Rover_SV_shortvideo_shorts_shortvideo_rangerover_720P_l4bdso.mp4',
      'title': 'Range Rover SV',
      'description': 'Luxury redefined with the Land Rover Range Rover SV.',
      'likes': '45.2K',
      'comments': '3.4K',
      'shares': '12K',
      'color': const Color(0xFF2DD4BF),
      'products': [
        {'name': 'Car Care Kit', 'price': 'Rs. 2500', 'category': 'Auto'},
        {'name': 'SV Keychain', 'price': 'Rs. 899', 'category': 'Accessories'},
      ],
    },
    {
      'id': 3,
      'videoUrl':
          'https://res.cloudinary.com/dwsdxem8w/video/upload/v1766667087/_punjabireels_viralvideo_punjabisong_480P_w8s0yy.mp4',
      'title': 'Style Preview',
      'description': 'Modern, responsive, and high-converting.',
      'likes': '8.2K',
      'comments': '210',
      'shares': '456',
      'color': const Color(0xFF6366F1),
      'products': [
        {'name': 'Web Template', 'price': 'Rs. 3500', 'category': 'Websites'},
        {
          'name': 'Hero Components',
          'price': 'Rs. 1200',
          'category': 'Templates',
        },
      ],
    },
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        title: const Text(
          'Trending Reels',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: PageView.builder(
        controller: _pageController,
        scrollDirection: Axis.vertical,
        itemCount: reels.length,
        itemBuilder: (context, index) {
          return ReelCard(reel: reels[index]);
        },
      ),
    );
  }
}

class ReelCard extends StatefulWidget {
  final Map<String, dynamic> reel;
  const ReelCard({super.key, required this.reel});

  @override
  State<ReelCard> createState() => _ReelCardState();
}

class _ReelCardState extends State<ReelCard> {
  late VideoPlayerController _controller;
  bool _isMuted = false;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _controller =
        VideoPlayerController.networkUrl(Uri.parse(widget.reel['videoUrl']))
          ..initialize().then((_) {
            if (mounted) {
              setState(() {
                _isInitialized = true;
              });
              _controller.setLooping(true);
              _controller.play();
              _controller.setVolume(1.0);
            }
          });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleMute() {
    setState(() {
      _isMuted = !_isMuted;
      _controller.setVolume(_isMuted ? 0.0 : 1.0);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GestureDetector(
          onTap: _toggleMute,
          child: Container(
            width: double.infinity,
            height: double.infinity,
            color: const Color(0xFF0F172A),
            child: _isInitialized
                ? Center(
                    child: AspectRatio(
                      aspectRatio: _controller.value.aspectRatio,
                      child: VideoPlayer(_controller),
                    ),
                  )
                : const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
          ),
        ),
        if (_isMuted)
          const Center(
            child: Icon(Icons.volume_off, color: Colors.white54, size: 80),
          ),
        Positioned(
          right: 12,
          bottom: 120,
          child: Column(
            children: [
              _buildActionButton(
                Icons.favorite,
                widget.reel['likes'],
                Colors.red,
              ),
              const SizedBox(height: 20),
              _buildActionButton(
                Icons.mode_comment,
                widget.reel['comments'],
                Colors.white,
              ),
              const SizedBox(height: 20),
              _buildActionButton(
                Icons.share,
                widget.reel['shares'],
                Colors.white,
              ),
              const SizedBox(height: 20),
              _buildActionButton(Icons.bookmark, '', Colors.white),
              const SizedBox(height: 24),
              _buildMusicRecord(),
            ],
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, const Color(0xFF0F172A).withValues(alpha: 0.9)],
              ),
            ),
            padding: const EdgeInsets.fromLTRB(16, 60, 16, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildUserInfo(),
                const SizedBox(height: 20),
                _buildFeaturedProducts(),
              ],
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: VideoProgressIndicator(
            _controller,
            allowScrubbing: true,
            colors: const VideoProgressColors(
              playedColor: Colors.white,
              bufferedColor: Colors.white24,
              backgroundColor: Colors.transparent,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUserInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const CircleAvatar(
              radius: 20,
              backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=12'),
            ),
            const SizedBox(width: 12),
            const Text(
              'DigitalPro',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 16,
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: Colors.white),
              ),
              child: const Text(
                'Follow',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          widget.reel['description'],
          style: const TextStyle(color: Colors.white, fontSize: 14),
        ),
        const SizedBox(height: 8),
        const Row(
          children: [
            Icon(Icons.music_note, color: Colors.white, size: 14),
            SizedBox(width: 4),
            Text(
              'Original Audio - DigitalPro • 2025 Trends',
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFeaturedProducts() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.shopping_bag, color: widget.reel['color'], size: 18),
              const SizedBox(width: 8),
              const Text(
                'Featured Items',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              const Icon(
                Icons.arrow_forward_ios,
                color: Colors.white54,
                size: 12,
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 70,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: widget.reel['products'].length,
              itemBuilder: (context, index) {
                final prod = widget.reel['products'][index];
                return GestureDetector(
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      '/product-detail',
                      arguments: {
                        'productName': prod['name'],
                        'price': prod['price'],
                        'rating': '4.9',
                      },
                    );
                  },
                  child: Container(
                    width: 220,
                    margin: const EdgeInsets.only(right: 12),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.shopping_cart,
                            color: widget.reel['color'],
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                prod['name'],
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                prod['price'],
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(IconData icon, String label, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 30),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildMusicRecord() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF0F172A).withValues(alpha: 0.5),
        border: Border.all(color: Colors.white24, width: 2),
      ),
      child: const Icon(Icons.music_note, color: Colors.white, size: 20),
    );
  }
}





import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/skin_model.dart';
import '../../data/skin_data.dart';
import '../../data/repositories/skin_repo.dart';
import '../widgets/animated_background.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    final skinRepo = Provider.of<SkinRepo>(context);

    return Scaffold(
      body: Stack(
        children: [
          const AnimatedBackground(),
          SafeArea(
            child: Column(
              children: [
                _buildAppBar(context, skinRepo),
                _buildTabBar(),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildSkinsTab(skinRepo),
                      const Center(child: Text("DNA Items Coming Soon", style: TextStyle(color: Colors.white54))),
                      const Center(child: Text("Boosters Coming Soon", style: TextStyle(color: Colors.white54))),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, SkinRepo repo) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          const Text(
            'SHOP',
            style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.black),
          ),
          const Spacer(),
          _buildCurrencyBadge(Icons.dna, repo.getDNA().toString(), Colors.purpleAccent),
          const SizedBox(width: 10),
          _buildCurrencyBadge(Icons.monetization_on, repo.getCoins().toString(), Colors.orangeAccent),
        ],
      ),
    );
  }

  Widget _buildCurrencyBadge(IconData icon, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black45,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 5),
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return TabBar(
      controller: _tabController,
      indicatorColor: Colors.cyan,
      labelColor: Colors.cyan,
      unselectedLabelColor: Colors.white54,
      tabs: const [
        Tab(text: "SKINS"),
        Tab(text: "DNA ITEMS"),
        Tab(text: "BOOSTERS"),
      ],
    );
  }

  Widget _buildSkinsTab(SkinRepo repo) {
    final categories = ['All', 'Basic', 'Animals', 'Flags', 'Special'];
    final filteredSkins = SkinData.skins.where((s) => selectedCategory == 'All' || s.category == selectedCategory).toList();

    return Column(
      children: [
        // Category Filter
        Container(
          height: 50,
          margin: const EdgeInsets.symmetric(vertical: 10),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            padding: const EdgeInsets.symmetric(horizontal: 15),
            itemBuilder: (context, index) {
              final cat = categories[index];
              final isSelected = selectedCategory == cat;
              return GestureDetector(
                onTap: () => setState(() => selectedCategory = cat),
                child: Container(
                  margin: const EdgeInsets.only(right: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.cyan : Colors.white10,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    cat,
                    style: TextStyle(color: isSelected ? Colors.black : Colors.white70, fontWeight: FontWeight.bold),
                  ),
                ),
              );
            },
          ),
        ),
        // Grid
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(15),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 15,
              childAspectRatio: 0.8,
            ),
            itemCount: filteredSkins.length,
            itemBuilder: (context, index) {
              final skin = filteredSkins[index];
              final isOwned = repo.isOwned(skin.id);
              return _buildSkinCard(skin, isOwned, repo);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSkinCard(SkinModel skin, bool isOwned, SkinRepo repo) {
    return GestureDetector(
      onTap: () => _showSkinPreview(skin, isOwned, repo),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: _buildSkinPreview(skin, 40),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Text(
                skin.name,
                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (isOwned)
              const Icon(Icons.check_circle, color: Colors.green, size: 16)
            else
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.dna, color: Colors.purpleAccent, size: 12),
                  Text(
                    " ${skin.dnaCost}",
                    style: const TextStyle(color: Colors.purpleAccent, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            const SizedBox(height: 5),
          ],
        ),
      ),
    );
  }

  Widget _buildSkinPreview(SkinModel skin, double radius) {
    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: skin.primaryColor ?? Colors.grey,
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: ClipOval(
        child: Stack(
          children: [
             if (skin.type == SkinType.pattern && skin.id == 'dots')
              _buildDotsPattern(radius),
             if (skin.type == SkinType.pattern && skin.id == 'stripes')
              _buildStripesPattern(radius),
             // Gradient is handled by primary/secondary on container decoration in real cell
             // but here we just show a simple version
          ],
        ),
      ),
    );
  }

  Widget _buildDotsPattern(double r) {
    return CustomPaint(
      size: Size(r * 2, r * 2),
      painter: PatternPainter('dots'),
    );
  }

  Widget _buildStripesPattern(double r) {
    return CustomPaint(
      size: Size(r * 2, r * 2),
      painter: PatternPainter('stripes'),
    );
  }

  void _showSkinPreview(SkinModel skin, bool isOwned, SkinRepo repo) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A3E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 20),
            _buildSkinPreview(skin, 60),
            const SizedBox(height: 20),
            Text(
              skin.name,
              style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
            ),
            Text(
              skin.category,
              style: const TextStyle(color: Colors.white54, fontSize: 16),
            ),
            const SizedBox(height: 30),
            if (isOwned)
              ElevatedButton(
                onPressed: () {
                  repo.equipSkin(skin.id);
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  minimumSize: const Size(200, 50),
                ),
                child: const Text("EQUIP", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              )
            else
              ElevatedButton(
                onPressed: repo.getDNA() >= skin.dnaCost ? () async {
                  bool success = await repo.buySkin(skin.id, skin.dnaCost, true);
                  if (success) {
                    setState(() {});
                    Navigator.pop(context);
                  }
                } : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purpleAccent,
                  minimumSize: const Size(200, 50),
                ),
                child: Text(
                  repo.getDNA() >= skin.dnaCost ? "BUY FOR ${skin.dnaCost} DNA" : "INSUFFICIENT DNA",
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class PatternPainter extends CustomPainter {
  final String type;
  PatternPainter(this.type);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withOpacity(0.3);
    if (type == 'dots') {
      for (double x = 0; x < size.width; x += 15) {
        for (double y = 0; y < size.height; y += 15) {
          canvas.drawCircle(Offset(x, y), 2, paint);
        }
      }
    } else if (type == 'stripes') {
      paint.strokeWidth = 4;
      for (double i = -size.width; i < size.width * 2; i += 10) {
        canvas.drawLine(Offset(i, 0), Offset(i + size.width, size.height), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

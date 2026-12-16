import 'package:material_ui/material_ui.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 250,
            pinned: false,
            snap: false,
            stretch: true,
            onStretchTrigger: () async {
                          debugPrint('Stretch Triggered: Refresh');
                        },
            floating: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text('Musicofina', selectionColor: Color(0x000000ff),),
              background: Image.network(
                'https://t4.ftcdn.net/jpg/20/72/80/35/360_F_2072803578_PVoln08dfHiW8QoOpURbYZJzmUvYXpVl.jpg',
                fit: BoxFit.cover,
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildListDelegate.fixed([
              for (int i = 0; i < 20; i++)
                Container(
                  height: 100,
                  width: double.infinity,
                  color: Colors.primaries[i % Colors.primaries.length],
                ),
            ]),
          ),
        ],
      ),
    );
  }
}

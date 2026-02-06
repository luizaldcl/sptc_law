import 'package:flutter/material.dart';
import '../widgets/sptc_app_bar.dart';

class SearchPage extends StatelessWidget {
  SearchPage({Key? key}) : super(key: key);

  final TextEditingController _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SptcAppBar(),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: _controller.clear,
                ),
                hintText: 'Palavras-chave',
              ),
            ),
            const SizedBox(height: 30),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.white,
                image: DecorationImage(
                  image: const AssetImage("images/brasao_sptc.jpg"),
                  colorFilter: ColorFilter.mode(
                    Colors.white.withOpacity(0.15),
                    BlendMode.dstATop,
                  ),
                  fit: BoxFit.contain,
                ),
              ),
              child: const Text(
                'Em implementação.\n'
                    '\nCaso tenha normativas para ajudar a alimentar o nosso banco de dados, '
                    'envie uma mensagem.\n'
                    '\nAgradecemos a colaboração.',
                style: TextStyle(fontSize: 18),
                textAlign: TextAlign.justify,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

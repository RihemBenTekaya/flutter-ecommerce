import 'package:flutter/material.dart';
import 'package:projet/projet_e_commerce/myWidgets/un_produit.dart';
import 'package:projet/projet_e_commerce/provider/produits_provider.dart';
import 'package:provider/provider.dart';

class ProduitListPage extends StatefulWidget {
  const ProduitListPage({super.key});

  @override
  State<ProduitListPage> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<ProduitListPage> {
  @override
  void initState() {
    super.initState();
    // Fetch products from Firestore when page loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProduitsProvider>().fetchProduits();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Page Liste des produits"),
        centerTitle: true,
        backgroundColor: Colors.blue,
      ),
      body: Consumer<ProduitsProvider>(
        builder: (context, produitsProvider, child) {
          if (produitsProvider.isLoading) {
            return Center(
              child: CircularProgressIndicator(),
            );
          }

          if (produitsProvider.errorMessage != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error, color: Colors.red, size: 48),
                  SizedBox(height: 16),
                  Text(
                    'Erreur: ${produitsProvider.errorMessage}',
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<ProduitsProvider>().fetchProduits();
                    },
                    child: Text('Réessayer'),
                  ),
                ],
              ),
            );
          }

          if (produitsProvider.produits.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_bag, color: Colors.grey, size: 48),
                  SizedBox(height: 16),
                  Text('Aucun produit disponible'),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<ProduitsProvider>().fetchProduits();
                    },
                    child: Text('Charger les produits'),
                  ),
                ],
              ),
            );
          }

          return GridView.count(
            crossAxisCount: 2,
            childAspectRatio: 0.4,
            children: List.generate(produitsProvider.produits.length, (index) {
              return InkWell(
                onTap: () {
                  //Implémenter la navigation pour charger la page Detail produits
                  Navigator.pushNamed(context, 'detailProduit', arguments: index);
                  // ProduitDetailPage(produit: produitsProvider.produits[index]);
                },
                child: WidgetProduit(p: produitsProvider.produits[index]),
              );
            }),
          );
        },
      ),
    );
  }
}

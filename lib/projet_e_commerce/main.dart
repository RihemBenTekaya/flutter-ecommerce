import 'package:flutter/material.dart';
import 'package:projet/firebase_options.dart';
import 'package:projet/projet_e_commerce/pages/barre_navigation.dart';
import 'package:projet/projet_e_commerce/pages/favoris.dart';
import 'package:projet/projet_e_commerce/pages/home_page.dart';
import 'package:projet/projet_e_commerce/pages/page_user.dart';
import 'package:projet/projet_e_commerce/pages/panier.dart';
import 'package:projet/projet_e_commerce/pages/produit_detail.dart';
import 'package:projet/projet_e_commerce/pages/produit_list.dart';
import 'package:projet/projet_e_commerce/provider/cart_provider.dart';
import 'package:projet/projet_e_commerce/provider/produits_provider.dart';
import 'package:projet/projet_e_commerce/data/firestore_initialization_service.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';


void main() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print("firebase initialisé avec succès");

    // Initialize products in Firestore
    await FirestoreInitializationService.initializeProducts();
  } catch (e) {
    print("Erreur lors de l'initialisation de Firebase: $e");
  }
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PanierProvider()),
        ChangeNotifierProvider(create: (_) => ProduitsProvider()),
      ],
      child: EcommerceApp(),
    ),
  );
}

class EcommerceApp extends StatelessWidget {
  const EcommerceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      routes: {
        'home': (context) => HomePage(),
        'listProduit': (context) => ProduitListPage(),
        'detailProduit': (context) => ProduitDetailPage(),
        'panier': (context) => PanierScreen(),
        'favorite': (context) => FavoriPage(),
        'profile': (context) => UserInfoPage(),
        'barreNavigation': (context) => BarreNavigationScreen(),
      },
      initialRoute: 'barreNavigation',
      //home: BarreNavigationScreen()
      //HomePage()
    );
  }
}

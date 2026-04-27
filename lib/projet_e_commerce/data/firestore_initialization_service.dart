import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:projet/projet_e_commerce/data/list_produits.dart';
import 'package:projet/projet_e_commerce/model/class_produit.dart';

class FirestoreInitializationService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Initialize Firestore with products from local data
  /// This will check if Firestore has products, if not, it will add them
  static Future<void> initializeProducts() async {
    try {
      // Check if collection exists and has documents
      final snapshot =
          await _firestore.collection('Produits').limit(1).get();

      if (snapshot.docs.isEmpty) {
        print('Firestore vide. Ajout des produits...');
        await _addAllProducts();
      } else {
        print('Firestore contient déjà des produits. Initialisation ignorée.');
      }
    } catch (e) {
      print('Erreur lors de la vérification Firestore: $e');
      rethrow;
    }
  }

  /// Add all products to Firestore
  static Future<void> _addAllProducts() async {
    try {
      final List<Produit> produits = AllProductData.Produits;
      final batch = _firestore.batch();

      for (Produit produit in produits) {
        final docRef = _firestore.collection('Produits').doc(produit.id);
        batch.set(docRef, produit.toMap());
      }

      await batch.commit();
      print('${produits.length} produits ajoutés à Firestore avec succès!');
    } catch (e) {
      print('Erreur lors de l\'ajout des produits à Firestore: $e');
      rethrow;
    }
  }

  /// Force refresh: Delete all and re-add products
  static Future<void> forceRefreshProducts() async {
    try {
      print('Réinitialisation des produits Firestore...');

      // Delete all products
      final snapshot =
          await _firestore.collection('Produits').get();
      final batch1 = _firestore.batch();

      for (DocumentSnapshot doc in snapshot.docs) {
        batch1.delete(doc.reference);
      }

      await batch1.commit();
      print('Produits existants supprimés.');

      // Add all products again
      await _addAllProducts();
    } catch (e) {
      print('Erreur lors de la réinitialisation: $e');
      rethrow;
    }
  }
}

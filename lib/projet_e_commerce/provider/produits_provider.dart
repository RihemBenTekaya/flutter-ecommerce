import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:projet/projet_e_commerce/model/class_produit.dart';

class ProduitsProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<Produit> _produits = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  List<Produit> get produits => _produits;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Fetch products from Firestore
  Future<void> fetchProduits() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final QuerySnapshot snapshot =
          await _firestore.collection('Produits').get();

      _produits = snapshot.docs
          .map((doc) => Produit.fromMap(doc.data() as Map<String, dynamic>))
          .toList();

      print('Produits chargés: ${_produits.length}');
    } catch (e) {
      _errorMessage = 'Erreur lors du chargement des produits: $e';
      print(_errorMessage);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Save a single product to Firestore
  Future<void> saveProduit(Produit produit) async {
    try {
      await _firestore
          .collection('Produits')
          .doc(produit.id)
          .set(produit.toMap());
      print('Produit sauvegardé: ${produit.title}');
    } catch (e) {
      print('Erreur lors de la sauvegarde du produit: $e');
      rethrow;
    }
  }

  // Save all products to Firestore
  Future<void> sauvegarderTousProduits(List<Produit> produits) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final batch = _firestore.batch();

      for (Produit produit in produits) {
        final docRef =
            _firestore.collection('Produits').doc(produit.id);
        batch.set(docRef, produit.toMap());
      }

      await batch.commit();
      print('${produits.length} produits sauvegardés avec succès');
      
      // Refresh the products list
      await fetchProduits();
    } catch (e) {
      _errorMessage =
          'Erreur lors de la sauvegarde des produits: $e';
      print(_errorMessage);
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Delete a product from Firestore
  Future<void> supprimerProduit(String id) async {
    try {
      await _firestore.collection('Produits').doc(id).delete();
      print('Produit supprimé: $id');
      await fetchProduits();
    } catch (e) {
      print('Erreur lors de la suppression du produit: $e');
      rethrow;
    }
  }

  // Delete all products from collection
  Future<void> supprimerTousProduits() async {
    _isLoading = true;
    notifyListeners();

    try {
      final batch = _firestore.batch();
      final snapshot =
          await _firestore.collection('Produits').get();

      for (DocumentSnapshot doc in snapshot.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
      _produits = [];
      print('Tous les produits ont été supprimés');
    } catch (e) {
      print('Erreur lors de la suppression de tous les produits: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update product quantity
  Future<void> mettreAJourQuantite(String id, int nouvelleQuantite) async {
    try {
      await _firestore
          .collection('Produits')
          .doc(id)
          .update({'quantity': nouvelleQuantite});
      
      // Update local list
      final index = _produits.indexWhere((p) => p.id == id);
      if (index != -1) {
        _produits[index].quantity = nouvelleQuantite;
        notifyListeners();
      }
    } catch (e) {
      print('Erreur lors de la mise à jour de la quantité: $e');
      rethrow;
    }
  }
}

# MaisonFamille

Application familiale iOS native, construite avec SwiftUI et compatible avec
iOS 17 ou une version ultérieure. Les journaux, listes et routines sont
sauvegardés localement sur l'appareil avec `UserDefaults`.

## Ouvrir et compiler

Ouvrez `MaisonFamille.xcodeproj` dans Xcode, puis lancez la cible
`MaisonFamille` sur un iPhone ou un simulateur.

Le workflow GitHub Actions de compilation se lance manuellement depuis
**Actions > Build MaisonFamille > Run workflow**. Il produit un artifact
`MaisonFamille.ipa` non signé, conservé pendant un jour.
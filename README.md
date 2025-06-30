# Chatbot Widget – Démo & Intégration

Ce dépôt contient un widget de chatbot JavaScript prêt à intégrer sur n’importe quel site web, ainsi qu’une page de test d’intégration.

---

## 🚀 Aperçu

- **chatbot_widget.js** : le widget à inclure sur vos pages web.
- **test_integration.html** : une page de démonstration pour tester facilement le chatbot.

Le widget communique avec l’API :  
`https://w5hni7coqy13.manus.space/api`

---

## 🔧 Intégration rapide

Ajoutez ce code avant la balise `</body>` de votre site :

```html
<script>
  window.chatbotConfig = {
    domain: 'votre-domaine.com', // personnalisez avec votre domaine si besoin
    apiUrl: 'https://w5hni7coqy13.manus.space/api'
  };
</script>
<script src="https://millionnaire2025.github.io/chatbot-demo/chatbot_widget.js"></script>
```

---

## 👀 Tester en ligne

Accédez à la page de test :  
[https://millionnaire2025.github.io/chatbot-demo/test_integration.html](https://millionnaire2025.github.io/chatbot-demo/test_integration.html)

---

## 📝 Personnalisation

Vous pouvez surcharger la configuration par défaut via `window.chatbotConfig` :

- `domain` : le domaine courant (détecté automatiquement sinon)
- `apiUrl` : URL de l’API du chatbot (par défaut celle de production)
- `primaryColor` : couleur principale du widget (ex: `#007bff`)
- `position` : position à l’écran (`bottom-right`, `bottom-left`)

---

## 📁 Fichiers principaux

- **chatbot_widget.js**  
  Widget à intégrer côté client.

- **test_integration.html**  
  Page de démonstration (utilise le widget ci-dessus).

---

## 💡 Exemples de fonctionnalités testables

- Salutations ("Bonjour", "Salut")
- Informations produit ("Quels sont vos produits ?")
- Contact ("Comment vous contacter ?")
- Support ("J’ai un problème")
- Extraction d’email ("Mon email est test@example.com")

---

## 🛠️ Développement

Pour modifier le widget ou la page de test :  
1. Clonez le repo
2. Mettez à jour les fichiers
3. Poussez vos modifications
4. GitHub Pages sert automatiquement la dernière version

---

## 📝 Licence

Ce projet est proposé à des fins de démonstration.  
Contactez l’auteur pour tout usage spécifique ou question.

---

**Auteur** : [millionnaire2025](https://github.com/millionnaire2025)

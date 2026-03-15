// ============================================================
//  Sample Academic Report
//  Commande PID d'un Système de Chauffage Industriel
// ============================================================
#import "report.typ": project

#show: project.with(
  title:      "Commande PID d'un Système de Chauffage Industriel",
  subtitle:   "Modélisation, Simulation et Validation Expérimentale",
  authors:    ("Younes Aboudrar", "Salma El Fassi"),
  teacher:    "Younes Aboudrar",
  department: "Génie Électrique",
  major:      "Digitalisation des Processus Industriels (GE-DPI)",
  year:       "2025-2026",
  
  // -- Nouveaux paramètres graphiques --
  logo-left:   "ensem.png",
  logo-right:  "univh2c.png",
  bg-image:    "ensemfront1.jpg",
  header-text: [
    UNIVERSITÉ HASSAN II \
    ÉCOLE NATIONALE SUPÉRIEURE \
    D'ÉLECTRICITÉ ET DE MÉCANIQUE \
    CASABLANCA
  ]
)

// ================================================================
= Introduction

Dans le cadre de la digitalisation des processus industriels, la maîtrise
de la température constitue un enjeu fondamental dans de nombreux secteurs
(agroalimentaire, pharmaceutique, sidérurgie). Ce rapport présente la
conception, la simulation et la validation d'un régulateur PID numérique
appliqué à un four industriel à résistance électrique.

L'objectif principal est d'atteindre un temps de réponse inférieur à
*5 secondes* avec un dépassement maximal de *5 %* et une erreur statique
nulle en régime permanent.

== Organisation du document

Ce rapport est structuré en quatre chapitres :

- *Chapitre 1* : description du système et modélisation mathématique.
- *Chapitre 2* : synthèse et réglage du régulateur PID.
- *Chapitre 3* : validation par simulation sous Python/Scipy.
- *Chapitre 4* : résultats expérimentaux et analyse comparative.

// ================================================================
= Modélisation du Système

== Description du procédé

Le four industriel étudié est un système *SISO* (Single Input, Single Output) dont :

- l'*entrée* est la puissance électrique $P(t)$ (W) fournie à la résistance chauffante.
- la *sortie* est la température interne $T(t)$ (°C) mesurée par un thermocouple de type K.

=== Hypothèses simplificatrices

Les hypothèses retenues pour la modélisation sont les suivantes :

+ Le four est assimilé à un système du *premier ordre avec retard pur*.
+ Les pertes thermiques vers l'environnement sont modélisées par un
  coefficient d'échange constant $h$.
+ La capacité thermique de la paroi est négligée devant celle de l'air
  intérieur.

== Fonction de transfert

En appliquant le bilan enthalpique et en effectuant la transformée de
Laplace, on obtient la fonction de transfert suivante :

$ G(s) = K/(tau s + 1) dot e^(-theta s) $ <eq-tf>

avec les paramètres identifiés expérimentalement récapitulés dans
@tab-params.

#figure(
  table(
    columns: (auto, 1fr, auto),
    [Paramètre], [Description], [Valeur], // Plus besoin de text(fill: white)[...] !
    [$K$],       [Gain statique],      [2,4 °C/W],
    [$tau$],     [Constante de temps], [18 s],
    [$theta$],   [Retard pur],         [2 s],
  ),
  caption: [Paramètres du modèle identifiés par la méthode de la tangente],
) <tab-params>

== Réponse indicielle du modèle

La réponse indicielle théorique du modèle @eq-tf pour un échelon de
puissance $P_0 = 100$ W est donnée par :

$ T(t) = K P_0 (1 - e^(-(t - theta)/tau)) dot u(t - theta) $ <eq-step>

où $u(t - theta)$ est la fonction échelon unitaire retardée de $theta$.

// ================================================================
= Synthèse du Régulateur PID

== Structure du correcteur

Le correcteur PID parallèle retenu a pour expression dans le domaine de
Laplace :

$ C(s) = K_p (1 + 1/(T_i s) + T_d s) $ <eq-pid>

== Méthode de réglage — Ziegler-Nichols modifiée

Les paramètres sont calculés selon les abaques de *Ziegler-Nichols en
boucle ouverte* adaptés aux systèmes à retard dominant. Les résultats
obtenus sont :

$ K_p = 1.2 tau / (K theta) = 4.5, quad
  T_i = 2 theta = 4 "s", quad
  T_d = 0.5 theta = 1 "s" $

== Implémentation numérique

La discrétisation du PID par la méthode de *Tustin* (bilinéaire) avec une
période d'échantillonnage $T_e = 0.1$ s donne la récurrence :

$ u[k] = u[k-1] + q_0 e[k] + q_1 e[k-1] + q_2 e[k-2] $

L'algorithme est implémenté en Python :

```python
class PIDController:
    """Controleur PID numérique — discrétisation de Tustin."""

    def __init__(self, Kp: float, Ti: float, Td: float, Te: float = 0.1) -> None:
        self.Kp, self.Ti, self.Td, self.Te = Kp, Ti, Td, Te
        # Coefficients de la récurrence
        self.q0 = Kp * (1 + Te / (2 * Ti) + 2 * Td / Te)
        self.q1 = Kp * (Te / (2 * Ti) - 1 - 4 * Td / Te)
        self.q2 = Kp * (2 * Td / Te)
        self._e  = [0.0, 0.0, 0.0]   # e[k], e[k-1], e[k-2]
        self._u  = 0.0

    def step(self, setpoint: float, measured: float) -> float:
        self._e = [setpoint - measured] + self._e[:2]
        self._u += (self.q0 * self._e[0]
                  + self.q1 * self._e[1]
                  + self.q2 * self._e[2])
        return max(0.0, min(self._u, 1000.0))   # saturation [0, 1000 W]


# Instanciation
pid = PIDController(Kp=4.5, Ti=4.0, Td=1.0, Te=0.1)
```

// ================================================================
= Validation par Simulation

== Environnement de simulation

La simulation est réalisée sous *Python 3.11* à l'aide de la bibliothèque
`scipy.signal`. Le schéma fonctionnel en boucle fermée est illustré en
@fig-bloc.

#figure(
  rect(width: 10cm, height: 3.5cm, fill: rgb("#eef2f9"), radius: 6pt,
       stroke: 0.6pt + luma(160))[
    #align(center + horizon)[
      #text(size: 9pt, fill: rgb("#003366"))[
        $R(s)$ → ⊕ → $C(s)$ → $G(s)$ → $Y(s)$ \
        #h(3.5cm) ↑ #h(6.2cm) | \
        #h(2.6cm) ←————————————
      ]
    ]
  ],
  caption: [Schéma fonctionnel du système en boucle fermée],
) <fig-bloc>

== Résultats de simulation

Les performances mesurées en simulation sont résumées dans @tab-perf.

#figure(
  table(
    columns: (1fr, 1fr, 1fr),
    [Critère], [Spécification], [Résultat simulé],
    [Temps de réponse à 95 %], [< 5 s],    [*4,2 s* ✓],
    [Dépassement maximal],     [< 5 %],    [*3,1 %* ✓],
    [Erreur statique],         [0 °C],     [*0,0 °C* ✓],
    [Temps de montée],         [—],        [2,8 s],
  ),
  caption: [Performances du système en boucle fermée (simulation)],
) <tab-perf>

// ================================================================
= Résultats Expérimentaux et Conclusion

== Protocole expérimental

Les essais ont été conduits sur le banc *TB-Heat-01* du laboratoire de
commande automatique. Le régulateur numérique tourne sur un Raspberry Pi 4
(Python 3.11, période d'échantillonnage $T_e = 100$ ms). Le profil de
consigne est un échelon de 20 °C → 80 °C.

== Performances mesurées

Les résultats expérimentaux confirment les prévisions de simulation avec
un écart inférieur à *8 %* sur tous les critères :

- Temps de réponse à 95 % : *4,6 s*
- Dépassement maximal : *3,8 %*
- Erreur statique en régime permanent : *0,12 °C*

== Conclusion

Ce projet a permis de concevoir et de valider un régulateur PID numérique
pour un four industriel. Les performances obtenues satisfont pleinement
aux spécifications initiales, aussi bien en simulation qu'en conditions
réelles de laboratoire.

=== Perspectives

Les travaux futurs pourront porter sur :

- l'extension à un *régulateur adaptatif* (auto-tuning en ligne) ;
- l'intégration du régulateur dans une architecture *IIoT* via MQTT ;
- la gestion multi-zone pour des fours à profils de température variables.

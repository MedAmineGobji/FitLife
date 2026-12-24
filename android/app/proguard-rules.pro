# Regles pour R8, qui reduit la version release. Flutter lit ce fichier tout
# seul.
#
# google_mobile_ads utilise WorkManager, qui cree ces classes par reflexion,
# au demarrage de l'application. Ses propres regles gardent les classes mais
# pas leur constructeur : R8 le retire et l'application plante a l'ouverture
# (« Failed to create an instance of androidx.work.impl.WorkDatabase »).
-keep class * extends androidx.room.RoomDatabase { <init>(); }
-keep class * extends androidx.work.InputMerger { <init>(); }

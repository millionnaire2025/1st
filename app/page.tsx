import Link from "next/link";
import { Button } from "@/components/ui/button";
import {
  Card,
  CardContent,
  CardDescription,
  CardHeader,
  CardTitle,
} from "@/components/ui/card";

export default function HomePage() {
  return (
    <main className="container mx-auto flex min-h-screen flex-col items-center justify-center gap-10 py-12">
      <div className="flex flex-col items-center gap-3 text-center">
        <h1 className="font-display text-6xl tracking-wide text-laurex-black">
          LAUREX
        </h1>
        <div className="brand-divider w-48" />
        <p className="text-sm uppercase tracking-[0.3em] text-muted-foreground">
          Facturation pro forma et reçus
        </p>
      </div>

      <div className="grid w-full max-w-3xl gap-4 md:grid-cols-3">
        <Card>
          <CardHeader>
            <CardTitle className="font-display text-2xl tracking-wide">
              Dashboard
            </CardTitle>
            <CardDescription>
              Liste des pro forma et reçus, filtres
            </CardDescription>
          </CardHeader>
          <CardContent>
            <Button asChild className="w-full" disabled>
              <Link href="#">Bientôt</Link>
            </Button>
          </CardContent>
        </Card>

        <Card>
          <CardHeader>
            <CardTitle className="font-display text-2xl tracking-wide">
              Nouveau pro forma
            </CardTitle>
            <CardDescription>
              Créer une facture pro forma en moins de 90 secondes
            </CardDescription>
          </CardHeader>
          <CardContent>
            <Button asChild className="w-full" disabled>
              <Link href="#">Bientôt</Link>
            </Button>
          </CardContent>
        </Card>

        <Card>
          <CardHeader>
            <CardTitle className="font-display text-2xl tracking-wide">
              Paramètres
            </CardTitle>
            <CardDescription>
              Sceau, signature, logo, taux de change
            </CardDescription>
          </CardHeader>
          <CardContent>
            <Button asChild className="w-full" disabled>
              <Link href="#">Bientôt</Link>
            </Button>
          </CardContent>
        </Card>
      </div>

      <p className="text-xs text-muted-foreground">
        Étape 1 : initialisation du projet. En attente de validation.
      </p>
    </main>
  );
}

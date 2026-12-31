import SwiftUI

struct PorQueVista: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                Text("Qué hace esto en el cuerpo").font(.largeTitle.weight(.bold)).accessibilityAddTraits(.isHeader)
                parte("Es un suspiro a propósito", "Coges aire por la nariz, das un sorbo más para llenar del todo y lo sueltas largo por la boca. El corazón va algo más rápido al coger aire y más lento al soltarlo. Es normal y pasa siempre que respiras.")
                parte("Lo que se midió", "En un ensayo se pidió a 108 personas un ejercicio de cinco minutos al día durante 28 días. A unas les tocó esto, a otras respirar de otra forma y a otras meditar. De media lo hicieron entre 18 y 20 días. Quienes soltaban el aire largo mejoraron más el ánimo que quienes meditaban, y respiraban más despacio.")
                if let u = URL(string: "https://pmc.ncbi.nlm.nih.gov/articles/PMC9873947") {
                    Link(destination: u) { Text("Balban y otros, Cell Reports Medicine, 2023").underline() }.font(.footnote)
                }
                parte("Lo que no se vio", "La ansiedad bajó igual que meditando. El pulso en reposo, su variabilidad y el sueño no cambiaron. Eran grupos pequeños, unas 30 personas con este ejercicio, y nadie comprobó en casa si lo hacían bien. Tampoco hubo un grupo que no hiciera nada, así que parte de la mejora pudo venir de otra cosa. No se probó contra las redes sociales.")
                VStack(alignment: .leading, spacing: 10) {
                    Text("Ten cuidado").font(.title2.weight(.bold)).accessibilityAddTraits(.isHeader)
                    Text("Si te mareas, te duele algo o te falta el aire, para y respira normal. Si no se te pasa, pide ayuda médica.")
                    Text("No lo hagas conduciendo, de pie en un sitio alto ni en el agua.")
                    Text("El estudio dejó fuera los embarazos y los problemas de salud, físicos o mentales, de moderados a graves que pudieran empeorar: enfermedad del corazón, glaucoma, antecedentes de convulsiones, psicosis, trastorno bipolar, ideas de suicidio o adicciones, por ejemplo. Si es tu caso, pregunta antes a tu médico.")
                    Text("Tampoco se probó con menores de 18 años.")
                    if let u = URL(string: "https://www.bhf.org.uk/informationsupport/heart-matters-magazine/wellbeing/breathing-exercises") {
                        Link(destination: u) { Text("Cuándo parar y quién debe consultar: British Heart Foundation").underline().multilineTextAlignment(.leading) }.font(.footnote)
                    }
                }
                .padding(18).frame(maxWidth: .infinity, alignment: .leading).background(Color.mar.opacity(0.35), in: .rect(cornerRadius: 20))
                Text("Resuello no es un tratamiento ni un producto sanitario.").font(.footnote).foregroundStyle(Color.suave)
            }
            .padding(24).frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Color.arena.ignoresSafeArea()).foregroundStyle(Color.tinta).navigationBarTitleDisplayMode(.inline)
    }
    private func parte(_ t: String, _ x: String) -> some View {
        VStack(alignment: .leading, spacing: 10) { Text(t).font(.title2.weight(.bold)).accessibilityAddTraits(.isHeader); Text(x) }
    }
}

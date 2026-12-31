import SwiftUI

struct PorQueVista: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                Text("Qué hace esto en el cuerpo").font(.largeTitle.weight(.bold)).accessibilityAddTraits(.isHeader)
                parte("Es un suspiro a propósito", "Coges aire por la nariz, das un sorbo más para llenar del todo y lo sueltas largo por la boca. Al soltar el aire despacio, el corazón tiende a ir más lento.")
                parte("Lo que se midió", "En un ensayo, 108 personas hicieron un ejercicio de cinco minutos al día durante un mes. A unas les tocó esto, a otras respirar de otra forma y a otras meditar. Quienes soltaban el aire largo mejoraron más el ánimo que quienes meditaban, y respiraban más despacio.")
                if let u = URL(string: "https://pmc.ncbi.nlm.nih.gov/articles/PMC9873947") {
                    Link(destination: u) { Text("Balban y otros, Cell Reports Medicine, 2023").underline() }.font(.footnote)
                }
                parte("Lo que no se vio", "La ansiedad bajó igual que meditando. La variabilidad del pulso no cambió. Eran grupos pequeños, unas 30 personas con este ejercicio, y nadie comprobó en casa si lo hacían bien. No se probó contra las redes sociales.")
                VStack(alignment: .leading, spacing: 10) {
                    Text("Ten cuidado").font(.title2.weight(.bold)).accessibilityAddTraits(.isHeader)
                    Text("Si te mareas, para y respira normal. No lo hagas conduciendo, de pie en un sitio alto ni en el agua.")
                    Text("El estudio dejó fuera a personas con enfermedad del corazón, glaucoma, antecedentes de convulsiones, embarazo o problemas graves de salud mental. Si es tu caso, pregunta antes a tu médico.")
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

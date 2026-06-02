<p align="center">
  <img src="assets/logo.png" height="90" alt="LDRT" />
  &nbsp;&nbsp;&nbsp;
  <img src="assets/logo2.png" height="90" alt="CEREST Botucatu" />
</p>

# LDRT — Lista de Doenças Relacionadas ao Trabalho 🩺

[![Play Store](https://img.shields.io/badge/Google%20Play-Instalar-brightgreen?logo=googleplay&logoColor=white)](https://play.google.com/store/apps/details?id=com.ldrtcrst.app&hl=pt_BR)
![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)
![Platform](https://img.shields.io/badge/platform-Android-3DDC84?logo=android&logoColor=white)
![Offline first](https://img.shields.io/badge/offline-first-success)
![Sem anúncios](https://img.shields.io/badge/sem%20an%C3%BAncios-yes-brightgreen)
![LGPD](https://img.shields.io/badge/LGPD-compliant-brightgreen)
![License: MIT](https://img.shields.io/badge/license-MIT-blue)

**LDRT é um aplicativo Android gratuito, sem anúncios e 100% offline, criado para apoiar profissionais e estudantes de saúde na consulta rápida à Lista de Doenças Relacionadas ao Trabalho (LDRT), baseada na PORTARIA GM/MS Nº 1.999, de 27 de novembro de 2023.** Você abre o app, escolhe o modo de busca (Doença ou Agente/Fator de Risco), digita o termo ou CID-10 e navega por uma rede bidirecional que liga cada doença aos seus fatores de risco — e cada fator às doenças que ele provoca.

Desenvolvido por **Hiago Wállacy Marques Silva (Médico — CEREST Botucatu)**, com revisão e divulgação da equipe do **CEREST Botucatu**.

📲 **Instale agora:** [Google Play — com.ldrtcrst.app](https://play.google.com/store/apps/details?id=com.ldrtcrst.app&hl=pt_BR)

> [!WARNING]
> **Este aplicativo não é oficial** e não substitui a consulta direta à portaria oficial do Ministério da Saúde. Use como ferramenta de apoio à prática clínica e ao ensino, não como fonte normativa única.

> [!TIP]
> Nada é enviado para servidor. Tudo roda no aparelho — **nenhum dado sai do seu dispositivo**. Funciona sem internet após o download.

## Principais Recursos ⭐

- 🚀 **Zero login, zero cadastro**: Baixa da Play Store e usa. Sem conta, sem permissões invasivas.

- 🔒 **100% offline e LGPD-compliant**: Todos os dados (`assets/LDRT.json`) ficam empacotados no APK. Sem backend, sem analytics, sem trackers, sem chamadas de rede. Nenhuma busca é registrada.

- 🔍 **Busca bidirecional**: Dois modos no mesmo botão. Procure por **Doença** (nome ou CID-10 com/sem ponto) para listar agentes e fatores de risco associados. Procure por **Agente/Fator de Risco** para listar doenças associadas.

- ♾️ **Navegação infinita**: Toque numa doença → vê fatores. Toque num fator → vê outras doenças. Continue indefinidamente, montando o mapa de relações sem voltar ao topo.

- 🏷️ **Filtro por categoria**: No modo Fator de Risco, filtre por **Físico**, **Químico**, **Biológico** ou **Outro**.

- 🔤 **Busca tolerante a acentos e caixa**: Normalização interna remove diacríticos e ignora maiúsculas/minúsculas — `pneumoconiose` acha `Pneumoconioses`, `h833` acha `H83.3`.

- 📖 **Texto expandido para fatores psicossociais**: Categorias como *gestão organizacional*, *contexto da organização do trabalho*, *jornada de trabalho* etc. trazem definição completa expandível inline (`expansionTexts` em `condition_detail_screen.dart`).

- 📋 **Cópia rápida**: Toque-e-segure em qualquer item para copiar individualmente. Ícone de cópia no AppBar copia título + lista inteira (incluindo textos expandidos) de uma vez.

- 🎨 **Modo visual por contexto**: Azul escuro (`#1A237E`) para Doença, ciano escuro (`#006064`) para Fator de Risco — pista visual constante sobre o modo ativo.

- 📱 **Mobile-first, Material Design**: Layout responsivo, sem banner de debug, ícone próprio (`flutter_launcher_icons`).

- 🆓 **Gratuito e sem anúncios**: Utilidade pública para a saúde do trabalhador.

## Como Usar 🚀

### Instalar (recomendado) 📲

**👉 [Play Store — LDRT](https://play.google.com/store/apps/details?id=com.ldrtcrst.app&hl=pt_BR)**

Pesquise por *LDRT* na Play Store ou use o link direto. Compatível com Android.

### Rodar localmente (desenvolvimento) 💻

Para compilar do código-fonte, estudar ou modificar:

```bash
git clone <repo-url>
cd ldrt
flutter pub get
flutter run                       # roda no dispositivo/emulador conectado
flutter build apk --release       # gera APK release
flutter build appbundle --release # gera AAB para Play Store
```

Requisitos: Flutter SDK `^3.7.2`, Android SDK, dispositivo/emulador Android.

### Fluxo de uso

1. Abra o app — splash screen → tela de busca.
2. Escolha o **modo de busca** (botão central): `Doença` ou `Fator de Risco`.
3. Digite o termo (nome, CID com ou sem ponto, ou agente). Resultados filtram em tempo real.
4. Toque num item → tela de detalhes com a rede de relações.
5. Toque em qualquer item da rede para continuar navegando. **Segure** para copiar. Use o ícone 📋 do AppBar para copiar tudo.
6. Para fatores psicossociais, expanda (▼) a descrição oficial completa.

## Arquitetura Técnica ⚙️

```
┌──────────────────────────────────────────────────────────┐
│  OFFLINE-FIRST   ████████████  Dados embarcados no APK   │
│  ZERO BACKEND    ████████████  Sem servidor, sem rede    │
│  ZERO TRACKING   ████████████  Sem GA, sem telemetria    │
│  ZERO ADS        ████████████  Sem SDK de publicidade    │
└──────────────────────────────────────────────────────────┘
```

| Camada | Tecnologia | Função |
|---|---|---|
| Runtime | Flutter (Dart SDK `^3.7.2`) | App nativo Android (Material Design) |
| UI | `MaterialApp` + widgets stateful | Splash, busca, detalhes, expansões |
| Dados | `assets/LDRT.json` (lista de objetos) | Fonte única: fator, CID, nome, categoria |
| Carga | `rootBundle.loadString` + `dart:convert` | `DataService.loadDiseases()` |
| Modelo | `Disease` (`lib/models/disease.dart`) | Mapeamento `fromJson` dos campos oficiais |
| Estado | `setState` local por tela | Sem state-management externo |
| Cópia | `flutter/services` `Clipboard` | Copia item, título ou bloco completo |
| Ícone | `flutter_launcher_icons` | Gera ícones Android/iOS a partir de `assets/logo.png` |

### Módulos principais

- **`lib/main.dart`** — bootstrap do `MaterialApp`, entra na `SplashScreen`.
- **`lib/widgets/splash_screen.dart`** — tela inicial.
- **`lib/widgets/search_screen.dart`** — busca com toggle Doença ↔ Fator de Risco, filtro de categoria (Físico/Químico/Biológico/Outro), normalização sem acentos, cópia por long-press, diálogo de informações/disclaimer.
- **`lib/widgets/condition_detail_screen.dart`** — rede de relações bidirecional, textos expandidos de fatores psicossociais (`expansionTexts`), cópia individual e cópia total (título + itens + expansões), botão Home para voltar à raiz.
- **`lib/services/data_service.dart`** — carrega e decodifica `assets/LDRT.json` em `List<Disease>`.
- **`lib/models/disease.dart`** — modelo com `fatorDeRisco`, `cidComPonto`, `cidSemPonto`, `nomeCondicao`, `categoria`.

## Estrutura do Projeto 📁

```
ldrt/
├── lib/
│   ├── main.dart                        Bootstrap MaterialApp
│   ├── models/
│   │   └── disease.dart                 Modelo de dados (Disease)
│   ├── services/
│   │   └── data_service.dart            Loader do LDRT.json
│   └── widgets/
│       ├── splash_screen.dart           Tela inicial
│       ├── search_screen.dart           Busca + filtro + toggle modo
│       └── condition_detail_screen.dart Detalhes + navegação infinita
│
├── assets/
│   ├── LDRT.json                        Base oficial (Portaria GM/MS 1.999/2023)
│   ├── logo.png                         Ícone do app
│   └── logo2.png                        Logo institucional
│
├── android/                             Projeto Android nativo
├── ios/                                 Projeto iOS nativo
├── pubspec.yaml                         Dependências Flutter
├── analysis_options.yaml                Lints (flutter_lints)
└── README.md                            (este arquivo)
```

## Base Normativa 📜

Os dados de fatores de risco, CIDs e doenças são extraídos da **PORTARIA GM/MS Nº 1.999, de 27 de novembro de 2023**, que atualiza a Lista de Doenças Relacionadas ao Trabalho do Ministério da Saúde. O arquivo `assets/LDRT.json` é a fonte autoritativa do app.

## Privacidade & LGPD 🔒

O app lida com termos que podem refletir hipóteses diagnósticas. Por isso:

- ✅ **100% offline** — buscas não saem do aparelho.
- ✅ **Sem Google Analytics, Firebase Analytics, Crashlytics** ou trackers de terceiros.
- ✅ **Sem permissões sensíveis** (sem localização, contatos, câmera).
- ✅ **Sem SDK de publicidade**.
- ✅ **Dados estáticos embarcados** — nenhum download dinâmico após instalação.

Em conformidade com a **Lei Geral de Proteção de Dados (LGPD — Lei 13.709/2018)**.

## Contexto Institucional 🤝

Aplicativo desenvolvido por **Hiago Wállacy Marques Silva** (Médico — CEREST Botucatu), com revisão e divulgação pela equipe do **CEREST Botucatu** (Centro de Referência em Saúde do Trabalhador). Ferramenta de utilidade pública para apoiar o ensino e a prática em saúde do trabalhador.

## Avisos Legais ⚠️

- Este aplicativo **não é oficial**.
- **Não substitui** a consulta direta à portaria oficial do Ministério da Saúde.
- Destina-se a apoio à prática clínica, ensino e pesquisa, **não a fins normativos**.

## Licença 📄

[MIT](./LICENSE) — uso, modificação e distribuição livres, com atribuição.

## Suporte 💬

Dúvidas, sugestões ou problemas? Entre em contato com o CEREST Botucatu ou abra uma issue no repositório.

Feito por [Hiago](https://github.com/hiagowms) — CEREST Botucatu

# Meu Mundo Pet 3D

Jogo Android offline de adoção e cuidados. Este projeto é o protótipo jogável da Fase 1, feito em Godot 4 e GDScript, com modelos 3D e ilustrações originais.

## Como jogar

Siga a trilha até o Centro de Adoção. Quando o cartão de interação aparecer, toque em **Conhecer os pets** e escolha Pingo, Nina ou Nuvem. Toque no retrato do seu companheiro para alimentá-lo, dar banho, fazer carinho ou brincar. A casa também oferece pontos de cuidado. Abra **Pets** para trocar o companheiro ativo e use **Chamar** para trazê-lo para perto.

| Ação | Android | Computador |
| --- | --- | --- |
| Andar | Joystick esquerdo | WASD, setas ou arrastar o joystick |
| Girar a câmera | Arrastar o cenário | Arrastar com o botão direito |
| Pular | Pular | Espaço |
| Interagir | Cartão no rodapé | E |
| Chamar | Chamar | C |
| Mapa / Pets | Botões no topo | M / P |

As necessidades só diminuem durante a exploração ativa e têm um limite inferior. O perfil, os pets, os cuidados e os ajustes ficam no dispositivo. O jogo não precisa de cadastro ou de conexão para funcionar.

## Executar e testar

Abra `project.godot` no Godot **4.6.3**, aguarde a importação e pressione **F5** para executar a cena principal.

Em Linux, execute a suíte automatizada com um perfil descartável.

```bash
GODOT=/caminho/para/godot ./tests/run.sh
```

A suíte cobre toque, movimento, salto, câmera, adoção, seguimento, cuidados, casa, crescimento, PIN, salvamento e recuperação do JSON. Para validar em Android, instale o APK e repita o percurso da seção **Como jogar**. Feche e reabra o jogo para verificar o perfil.

## Compilar para Android

1. Instale o Godot 4.6.3 e os templates de exportação correspondentes. Instale o JDK 17 e o Android SDK com Platform Tools e Build Tools 36.1.0 e Platform 36. Configure os caminhos em **Configurações do Editor → Exportação → Android**. Veja o [guia oficial de exportação Android](https://docs.godotengine.org/en/4.6/tutorials/export/exporting_for_android.html).
2. Em **Projeto → Exportar**, selecione **Android APK** e exporte com a assinatura de depuração do editor. Pela linha de comando:

   ```bash
   mkdir -p dist
   godot --headless --path . --editor --import --quit
   godot --headless --path . --export-debug "Android APK" dist/Meu-Mundo-Pet-3D.apk
   ```

3. Para AAB, instale o template de compilação Android em **Projeto → Instalar modelo de compilação Android**. O preset **Android AAB** usa Gradle e requer o NDK 29.0.14206865 e os componentes adicionais indicados no guia oficial. Para publicar, configure sua chave de distribuição na seção **Keystore** do preset e faça a exportação release. Mantenha a chave e as credenciais fora do repositório.

O APK de teste é gravado em `dist/Meu-Mundo-Pet-3D.apk` e inclui ARM de 64 e 32 bits e x86_64 para emulação. Requer Android 7.0 ou superior. O identificador Android é `com.meumundopet.vila`.

## Estrutura

| Caminho | Responsabilidade |
| --- | --- |
| `scenes/` | Jogo, avatar e companheiro como cenas reutilizáveis |
| `scripts/game.gd` | Interações de proximidade, troca de região e ligação entre sistemas |
| `scripts/town.gd`, `art.gd` | Geometria low poly, materiais, animações e agrupamento de objetos estáticos |
| `scripts/avatar.gd`, `pet.gd` | Movimento, câmera com detecção de colisões e seguimento por pontos do trajeto |
| `scripts/hud.gd`, `skin.gd` | HUD adaptável, menus em PT-BR e controles mobile |
| `scripts/profile.gd`, `catalog.gd` | Perfil local, regras de cuidados e catálogo |
| `assets/`, `tools/make_assets.py` | Ícones, retratos, áudio e geração dos recursos originais |
| `tests/` | Teste integrado do protótipo |

O perfil versionado fica em `user://perfil.json`. O jogo grava em arquivo temporário e substitui o JSON após concluir a escrita. A versão anterior válida pode recuperar um perfil ilegível. A região é reiniciada na praça ao abrir o jogo. A renderização usa Compatibility, com limite padrão de 30 FPS, opção de 60 FPS e sombras ajustáveis.

A Fase 1 inclui uma vila, a casa, o centro, três espécies, quatro cuidados, crescimento inicial, personalização básica de apelido e roupa e configurações locais. A cidade expandida, os 20 animais, a economia, a decoração e os minijogos são entregas das fases seguintes.

## Créditos e licenças

A geometria, os desenhos e os efeitos sonoros sintéticos foram produzidos para este protótipo. A pasta de fontes contém a Nunito, distribuída sob a [SIL Open Font License 1.1](assets/fonts/OFL.txt). Consulte [ASSETS.md](ASSETS.md) para os créditos, a origem dos arquivos e a licença das mídias originais.

**W skrócie:** aplikacje okienkowe w Javie tworzy się w bibliotece **Swing** (starsza, wbudowana w JDK, klasy z prefiksem `J`: `JFrame`, `JButton`, `JTextField`) albo **JavaFX** (nowocześniejsza, osobna biblioteka OpenJFX, z widokiem opisanym w **FXML** i stylami CSS). Widok w JavaFX projektuje się wizualnie w programie **Scene Builder**, a logikę pisze w klasie **kontrolera** połączonej z FXML przez `fx:controller`, `fx:id` i `onAction`. Oba podejścia są **zdarzeniowe** — kod reaguje na kliknięcia i zmiany.

## Swing — podstawy

| Klasa | Rola |
|---|---|
| `JFrame` | główne okno |
| `JPanel` | kontener (panel) na inne komponenty |
| `JLabel` | etykieta tekstowa |
| `JButton` | przycisk |
| `JTextField` / `JPasswordField` / `JTextArea` | pole tekstowe jednoliniowe / hasła / wieloliniowe |
| `JCheckBox`, `JRadioButton` (+ `ButtonGroup`) | pola wyboru |
| `JComboBox` | lista rozwijana |
| `JList`, `JTable` | lista, tabela |
| `JOptionPane` | gotowe okna dialogowe (komunikat, pytanie, wprowadzanie) |

```java
import javax.swing.*;
import java.awt.*;

public class Kalkulator extends JFrame {
    private final JTextField poleA = new JTextField(8);
    private final JTextField poleB = new JTextField(8);
    private final JLabel wynik = new JLabel("Wynik: ");

    public Kalkulator() {
        super("Kalkulator");
        setLayout(new FlowLayout());               // menedżer układu
        add(new JLabel("a:")); add(poleA);
        add(new JLabel("b:")); add(poleB);

        JButton suma = new JButton("Dodaj");
        suma.addActionListener(e -> oblicz());     // obsługa kliknięcia (lambda)
        add(suma);
        add(wynik);

        setSize(400, 120);
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        setLocationRelativeTo(null);               // wyśrodkowanie
    }

    private void oblicz() {
        try {
            double a = Double.parseDouble(poleA.getText());
            double b = Double.parseDouble(poleB.getText());
            wynik.setText("Wynik: " + (a + b));
        } catch (NumberFormatException ex) {
            JOptionPane.showMessageDialog(this, "Podaj poprawne liczby", "Blad",
                    JOptionPane.ERROR_MESSAGE);
        }
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> new Kalkulator().setVisible(true));  // wątek GUI
    }
}
```

**Menedżery układu** (layout managers): `FlowLayout` (w rzędzie), `BorderLayout` (NORTH, SOUTH, EAST, WEST, CENTER — domyślny dla `JFrame`), `GridLayout` (siatka), `BoxLayout`, `GridBagLayout` (elastyczna siatka). Kreator graficzny Swing ma np. **NetBeans** (GUI Builder).

Zasada: GUI tworzy się i modyfikuje w **wątku obsługi zdarzeń** (EDT) — stąd `SwingUtilities.invokeLater`. Długich operacji nie wykonuje się w procedurze kliknięcia, bo okno „zamarza” (do tego `SwingWorker`).

## JavaFX — architektura

```text
Stage (okno) → Scene (scena) → korzeń (Parent, np. VBox) → węzły (Button, Label, TextField...)
```

| Pojęcie | Znaczenie |
|---|---|
| `Application` | klasa bazowa aplikacji, metoda `start(Stage)` |
| `Stage` | okno |
| `Scene` | zawartość okna (graf sceny) |
| `Node` | każdy element: kontrolka lub kontener |
| **Kontenery (layouty)** | `VBox` (pionowo), `HBox` (poziomo), `GridPane` (siatka), `BorderPane` (5 regionów), `StackPane` (warstwy), `AnchorPane` (kotwiczenie do krawędzi) |
| **Kontrolki** | `Label`, `Button`, `TextField`, `PasswordField`, `TextArea`, `CheckBox`, `RadioButton` + `ToggleGroup`, `ComboBox`, `ListView`, `TableView`, `Slider`, `DatePicker`, `ImageView` |

### FXML — widok

```xml
<?xml version="1.0" encoding="UTF-8"?>
<?import javafx.scene.control.*?>
<?import javafx.scene.layout.*?>

<VBox xmlns:fx="http://javafx.com/fxml"
      fx:controller="pl.szkola.KontrolerLogowania"
      spacing="10" alignment="CENTER" prefWidth="300">
    <Label text="Logowanie" style="-fx-font-size: 18px;"/>
    <TextField fx:id="poleLogin" promptText="Login"/>
    <PasswordField fx:id="poleHaslo" promptText="Haslo"/>
    <Button text="Zaloguj" onAction="#zaloguj" defaultButton="true"/>
    <Label fx:id="komunikat"/>
</VBox>
```

- `fx:controller` — pełna nazwa klasy kontrolera,
- `fx:id` — nazwa pola w kontrolerze, do którego zostanie wstrzyknięta kontrolka,
- `onAction="#zaloguj"` — metoda kontrolera wywoływana po kliknięciu.

### Kontroler

```java
package pl.szkola;

import javafx.fxml.FXML;
import javafx.scene.control.*;

public class KontrolerLogowania {
    @FXML private TextField poleLogin;       // nazwa = fx:id
    @FXML private PasswordField poleHaslo;
    @FXML private Label komunikat;

    @FXML
    private void initialize() {              // wywoływana po załadowaniu FXML
        komunikat.setText("");
    }

    @FXML
    private void zaloguj() {
        if (poleLogin.getText().isBlank() || poleHaslo.getText().isBlank()) {
            komunikat.setText("Uzupelnij wszystkie pola");
            komunikat.setStyle("-fx-text-fill: red;");
            return;
        }
        komunikat.setText("Witaj, " + poleLogin.getText() + "!");
    }
}
```

### Klasa startowa

```java
public class Aplikacja extends javafx.application.Application {
    @Override
    public void start(Stage stage) throws Exception {
        Parent root = FXMLLoader.load(getClass().getResource("logowanie.fxml"));
        stage.setTitle("Logowanie");
        stage.setScene(new Scene(root, 320, 240));
        stage.show();
    }
    public static void main(String[] args) { launch(args); }
}
```

## Scene Builder

Program do **wizualnego projektowania FXML** (przeciągnij i upuść):
- panel **Library** — kontrolki i kontenery,
- **Hierarchy** — drzewo elementów sceny,
- **Inspector**: **Properties** (tekst, czcionka, styl), **Layout** (rozmiary, marginesy, wyrównanie), **Code** (`fx:id`, `On Action`),
- w **Document → Controller** wpisuje się klasę kontrolera,
- **View → Show Sample Controller Skeleton** generuje szkielet kontrolera z polami `@FXML`.

Integracja z IDE: w IntelliJ / Eclipse plik `.fxml` można otworzyć w Scene Builderze (trzeba wskazać ścieżkę do programu).

## Zdarzenia i właściwości w JavaFX

```java
przycisk.setOnAction(e -> licznik++);
pole.textProperty().addListener((obs, stara, nowa) -> walidacja(nowa));
suwak.valueProperty().addListener((obs, s, n) -> etykieta.setText(String.format("%.0f", n)));
etykieta.textProperty().bind(pole.textProperty());   // wiązanie danych (binding)
poleTekst.setOnKeyReleased(e -> { if (e.getCode() == KeyCode.ENTER) szukaj(); });
```

Okna dialogowe: `Alert` (`AlertType.INFORMATION`, `ERROR`, `CONFIRMATION`), `TextInputDialog`, `FileChooser`.

Stylowanie: arkusz CSS z właściwościami `-fx-...` podpięty przez `scene.getStylesheets().add(...)`.

## Swing a JavaFX

| | Swing | JavaFX |
|---|---|---|
| Dostępność | w JDK | osobna biblioteka (OpenJFX), w projektach przez Maven/Gradle |
| Projektowanie widoku | kod lub kreator NetBeans | **FXML + Scene Builder** |
| Wygląd | „klasyczny” | nowoczesny, CSS, animacje, efekty |
| Wiązanie danych | ręczne | właściwości i `bind` |
| Model | komponenty `J...` | graf sceny `Stage → Scene → Node` |

## Na egzaminie

- Swing: `JFrame`, `JButton`, `JTextField`, `addActionListener`, `JOptionPane`.
- JavaFX: `Stage` → `Scene` → węzły; layouty `VBox`, `HBox`, `GridPane`, `BorderPane`.
- FXML: `fx:controller`, `fx:id`, `onAction="#metoda"`; w kontrolerze adnotacja `@FXML`.
- Scene Builder — wizualny edytor FXML.
- Odczyt pola tekstowego `getText()`, ustawienie `setText()`.

## Sprawdź się

1. Jak w FXML powiązać przycisk z metodą `oblicz` kontrolera?
2. Do czego służy atrybut `fx:id`?
3. Jaki kontener JavaFX ułoży elementy jeden pod drugim?
4. Jak w Swingu wyświetlić okno z komunikatem o błędzie?
5. Czym jest Scene Builder?

**Odpowiedzi:** 1. Atrybutem `onAction="#oblicz"` (metoda w kontrolerze oznaczona `@FXML`). 2. Nadaje kontrolce identyfikator — pole o tej nazwie z adnotacją `@FXML` w kontrolerze dostaje do niej referencję. 3. `VBox`. 4. `JOptionPane.showMessageDialog(okno, "Treść", "Błąd", JOptionPane.ERROR_MESSAGE);`. 5. Wizualnym edytorem plików FXML (projektowanie interfejsu JavaFX metodą przeciągnij i upuść).

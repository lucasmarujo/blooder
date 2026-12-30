# Add a language

All the app and command line texts are in [`pkg/words`](../pkg/words). Each text has a key in `text.blood`, and each language has one file with every key.

Example with Spanish:

1. In `pkg/words/text.blood`, add `Es` to `Lang`, and `.Es => spanish(t)` to `Text.say`.
2. Copy `pkg/words/english.blood` to `pkg/words/spanish.blood`. Rename the function to `spanish` and translate the texts. Keep names that start with `$`, such as `$count`, and the commands.
3. In `pkg/words/lang.blood`, add the language to `LANGS`, `Lang.code`, `Lang.title`, `Lang.of` and `of_windows`. Check `Lang.tenths` (decimal comma or point) and `Lang.date`.
4. In `pkg/words/words_tests.blood`, compare the new file with the English one in `every text exists and is not empty in every language`.
5. In `tools/pacote/windows.nsi`, add the `MUI_LANGUAGE` line and one `LangString` for each text.
6. Run `blood test`. A missing text does not compile, and an empty one fails the test.
7. Open `Blooder.exe demo` in the new language, make the window small, and see if every text fits.

**Settings** shows the new language by itself.

## Add a text

Add the key to `text.blood` and the text to every language file, in the same order. Never write a text for the user straight in the code.

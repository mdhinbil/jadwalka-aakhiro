/// Jadwalka Aakhiro - every Somali word in the app, in one place.
///
/// The English text in the code IS the key, so a screen reads as English and
/// nothing needs a lookup table to follow. A missing key falls back to English
/// rather than showing a blank or a code.
///
/// The seven topics themselves are not in here: they are data, not screen
/// furniture, and each one carries its own Somali and English on the deed - so
/// a person who adds their own line gets the same treatment as the seven.
///
/// Reviewing the Somali is a read of this one file. tools/check_phrases.py
/// proves every key here still matches real text in lib/.
library;

const soPhrases = <String, String>{
  'AH': 'H',
  'Add': 'Ku dar',
  'Add to the schedule': 'Ku dar jadwalka',
  'All of it': 'Dhammaan',
  'Back to the seven, with the whole record wiped. This cannot be undone.': 'Waxaad ku noqonaysaa toddobada, diiwaankana waa la tirtirayaa. Lama celin karo.',
  'Cancel': 'Jooji',
  'Clear everything': 'Wax walba tirtir',
  'Clear everything?': 'Wax walba ma tirtiraa?',
  'Copied.': 'Waa la koobiyeeyay.',
  'Copy a backup': 'Qaado nuqul kayd ah',
  'Counted': 'La tiriyo',
  'Done or not': 'La sameeyay',
  'Edit': 'Wax ka beddel',
  'Every day': 'Maalin kasta',
  'Every day you have recorded will be gone. Copy a backup first if you want to keep it.': 'Maalin kasta oo aad diiwaan gelisay way baabbi\'aysaa. Marka hore nuqul kayd ah qaado haddii aad rabto inaad haysato.',
  'How many make a full day': 'Imisa ayaa maalin buuxda ka dhigaysa',
  'How many?': 'Imisa?',
  'At most 201 pages a day': 'Ugu badnaan 201 bog maalintii',
  'Jadwalka Aakhiro': 'Jadwalka Aakhiro',
  'Keep every line today and the run starts tomorrow.': 'Maanta dhammaan buuxi, berritana tirintu way bilaabanaysaa.',
  'Keeping this schedule since': 'Jadwalkan waad haysaa tan iyo',
  'Language': 'Luqadda',
  'More': 'Dheeraad',
  'Name': 'Magaca',
  'Nothing counted on the schedule.': 'Jadwalka wax la tiriyo kuma jiro.',
  'Nothing is on the schedule for this day.': 'Maalintan waxba jadwalka kuma jiraan.',
  'Nothing you record here leaves this phone.': 'Waxaad halkan ku diiwaan geliso taleefankan kama baxaan.',
  'One of the white days': 'Maalmaha cad midkood',
  'Over the last 30 days': 'Muddadii 30ka maalmood',
  'Paste the backup here': 'Halkan ku dheji kaydka',
  'Puts everything on the clipboard. Paste it somewhere safe - a note to yourself, or a message.': 'Wax walba wuu koobiyeeyaa. Meel ammaan ah ku dheji - qoraal aad naftaada u haysato ama farriin.',
  'Record': 'Diiwaanka',
  'Remove': 'Ka saar',
  'Remove this from the schedule?': 'Tan ma ka saaraa jadwalka?',
  'Replaces what is on this phone with what you paste in.': 'Waxa taleefankan ku jira waxaa lagu beddelayaa waxa aad ku dhejiso.',
  'Restore': 'Soo celi',
  'Restore from a backup': 'Ka soo celi kayd',
  'Restored.': 'Waa la soo celiyay.',
  'Save': 'Keydi',
  'Schedule': 'Jadwalka',
  'Start again': 'Dib u bilow',
  'Switch off anything you do not keep, and set each number to what you actually do.': 'Wixii aadan qaban dami, tiro kastana u dhig waxa aad dhab ahaan samayso.',
  'That does not look like a Jadwalka Aakhiro backup.': 'Kaasi uma eka kayd Jadwalka Aakhiro.',
  'The Hijri date': 'Taariikhda Hijriga',
  'The app works the date out on the phone. If it is a day or two off from what your mosque says, move it here.': 'App-ku taariikhda wuxuu ku xisaabiyaa taleefanka. Haddii ay maalin ama laba ka duwan tahay tan masaajidkaagu sheego, halkan ka saxo.',
  'The schedule': 'Jadwalka',
  'Today': 'Maanta',
  'What you have already recorded stays as it is.': 'Wixii aad hore u diiwaan gelisay sidiisii ayuu u sii jiraa.',
  'Which days': 'Maalmaha',
  'Your record': 'Diiwaankaaga',
  'day in a row': 'maalin isku xigta',
  'days in a row': 'maalmood isku xiga',
  'last 30 days': '30kii maalmood',
  'this week': 'toddobaadkan',
};

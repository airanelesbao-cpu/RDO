// Acrescenta as permissões do aparelho (câmera e galeria) nos projetos Android e iOS gerados pelo Capacitor.
// Pode rodar quantas vezes quiser: não duplica nada. Uso: node patch-nativo.js
const fs = require('fs'), path = require('path');
let feito = 0;

const man = path.join(__dirname, 'android/app/src/main/AndroidManifest.xml');
if (fs.existsSync(man)) {
  let x = fs.readFileSync(man, 'utf8');
  const linhas = [
    '<uses-permission android:name="android.permission.CAMERA" />',
    '<uses-permission android:name="android.permission.READ_MEDIA_IMAGES" />',
    '<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" android:maxSdkVersion="32" />',
    '<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" android:maxSdkVersion="28" />',
    '<uses-feature android:name="android.hardware.camera" android:required="false" />'
  ];
  const novas = linhas.filter(l => !x.includes(l.match(/android:name="([^"]+)"/)[1]));
  if (novas.length) {
    x = x.replace('<application', novas.map(l => '    ' + l).join('\n') + '\n\n    <application');
    fs.writeFileSync(man, x); feito++;
    console.log('Android: ' + novas.length + ' permissão(ões) acrescentada(s).');
  } else console.log('Android: permissões já estavam lá.');
} else console.log('Android: projeto ainda não existe (rode "npx cap add android" antes).');

// Assinatura automática do pacote quando compilar no Codemagic (usa as variáveis CM_KEYSTORE_*).
const gr = path.join(__dirname, 'android/app/build.gradle');
if (fs.existsSync(gr)) {
  let g = fs.readFileSync(gr, 'utf8');
  if (!g.includes('CM_KEYSTORE_PATH')) {
    const bloco = '    signingConfigs {\n        release {\n            if (System.getenv("CM_KEYSTORE_PATH")) {\n                storeFile file(System.getenv("CM_KEYSTORE_PATH"))\n                storePassword System.getenv("CM_KEYSTORE_PASSWORD")\n                keyAlias System.getenv("CM_KEY_ALIAS")\n                keyPassword System.getenv("CM_KEY_PASSWORD")\n            }\n        }\n    }\n\n';
    if (/buildTypes\s*\{\s*release\s*\{/.test(g)) {
      g = g.replace(/(\n\s*)buildTypes\s*\{(\s*)release\s*\{/, (m, a, b) => '\n' + bloco + '    buildTypes {' + b + 'release {\n            if (System.getenv("CM_KEYSTORE_PATH")) { signingConfig signingConfigs.release }');
      fs.writeFileSync(gr, g); feito++;
      console.log('Android: assinatura automática (Codemagic) configurada.');
    } else console.log('Android: não achei o bloco release no build.gradle; assine pelo Android Studio (Build > Generate Signed Bundle).');
  }
}

const plist = path.join(__dirname, 'ios/App/App/Info.plist');
if (fs.existsSync(plist)) {
  let x = fs.readFileSync(plist, 'utf8');
  const chaves = {
    NSCameraUsageDescription: 'O RDO Digital usa a câmera para fotografar as atividades da obra.',
    NSPhotoLibraryUsageDescription: 'O RDO Digital acessa suas fotos para anexar imagens ao relatório.',
    NSPhotoLibraryAddUsageDescription: 'O RDO Digital salva na galeria as fotos tiradas no aplicativo.'
  };
  let add = '';
  for (const [k, v] of Object.entries(chaves)) if (!x.includes('<key>' + k + '</key>')) add += '\t<key>' + k + '</key>\n\t<string>' + v + '</string>\n';
  if (add) {
    x = x.replace(/<\/dict>\s*<\/plist>\s*$/, add + '</dict>\n</plist>\n');
    fs.writeFileSync(plist, x); feito++;
    console.log('iOS: textos de permissão acrescentados.');
  } else console.log('iOS: textos de permissão já estavam lá.');
} else console.log('iOS: projeto ainda não existe (rode "npx cap add ios" antes).');

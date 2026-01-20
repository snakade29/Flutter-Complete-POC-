const {
    getWidgets,
    getKeys,
    getTexts
} = require('./utils');

async function debugScreen() {
    console.log('--- Screen Debug Dump ---');

    console.log('\ntexts:');
    const texts = await getTexts();
    texts.forEach(t => console.log(`"${t.text}" at (${t.position.left}, ${t.position.top}) Size:${t.size.width}x${t.size.height}`));

    console.log('\nkeys:');
    const keys = await getKeys();
    keys.forEach(k => console.log(`Key: ${k.key}`)); // Assuming keys structure has 'key' property
}

debugScreen();

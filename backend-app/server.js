const express = require('express');
const cors = require('cors');

const app = express();
const PORT = 8080;

app.use(cors());

const greetings = [
  { language: 'English', message: 'Hello, I am Ralph Jayson' },
  { language: 'Filipino', message: 'Kumusta, ako si Ralph Jayson' },
  { language: 'Spanish', message: 'Hola, soy Ralph Jayson' },
  { language: 'Irish', message: 'Dia duit, is mise Ralph Jayson' },
  { language: 'Arabic', message: 'مرحبا، أنا رالف جايسون' },
];

app.get('/api/greet', (req, res) => {
  const random = greetings[Math.floor(Math.random() * greetings.length)];
  res.json(random);
});

app.get('/health', (req, res) => {
  res.status(200).send('ok');
});

app.listen(PORT, '0.0.0.0', () => {
  console.log(`Backend running on port ${PORT}`);
});

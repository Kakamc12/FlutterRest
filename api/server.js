const express = require('express');
const cors = require('cors');
const mysql = require('mysql2/promise');

// ====== CONFIGURE AQUI SUA CONEXÃO COM O MYSQL ======
const pool = mysql.createPool({
    host: 'localhost',
    user: 'user',
    password: 'password',
    database: 'feira_organica',
    waitForConnections: true,
    connectionLimit: 10,
});

const app = express();
app.use(cors());
app.use(express.json());

// DECIMAL volta como string do MySQL; converte para número (double)
const formatar = (r) => ({
    id: r.id,
    nome: r.nome,
    origem: r.origem,
    preco: Number(r.preco),
});

function validar(body) {
    const { nome, origem, preco } = body || {};
    if (typeof nome !== 'string' || !nome.trim()) return 'nome é obrigatório';
    if (typeof origem !== 'string' || !origem.trim()) return 'origem é obrigatória';
    const p = Number(preco);
    if (preco === undefined || preco === null || preco === '' || Number.isNaN(p) || p < 0) {
        return 'preco inválido';
    }
    return null;
}

// GET /hortalicas -> lista
app.get('/hortalicas', async (req, res) => {
    try {
        const [rows] = await pool.query('SELECT id, nome, origem, preco FROM hortalicas ORDER BY id');
        res.json(rows.map(formatar));
    } catch (e) {
        console.error(e);
        res.status(500).json({ erro: 'Erro ao listar hortaliças' });
    }
});

// POST /hortalicas -> cadastra
app.post('/hortalicas', async (req, res) => {
    const erro = validar(req.body);
    if (erro) return res.status(400).json({ erro });
    try {
        const { nome, origem, preco } = req.body;
        const [result] = await pool.query(
            'INSERT INTO hortalicas (nome, origem, preco) VALUES (?, ?, ?)',
            [nome.trim(), origem.trim(), Number(preco)]
        );
        res.status(201).json({ id: result.insertId, nome: nome.trim(), origem: origem.trim(), preco: Number(preco) });
    } catch (e) {
        console.error(e);
        res.status(500).json({ erro: 'Erro ao cadastrar hortaliça' });
    }
});

// PUT /hortalicas/:id -> atualiza
app.put('/hortalicas/:id', async (req, res) => {
    const erro = validar(req.body);
    if (erro) return res.status(400).json({ erro });
    try {
        const { nome, origem, preco } = req.body;
        const [result] = await pool.query(
            'UPDATE hortalicas SET nome = ?, origem = ?, preco = ? WHERE id = ?',
            [nome.trim(), origem.trim(), Number(preco), req.params.id]
        );
        if (result.affectedRows === 0) return res.status(404).json({ erro: 'Hortaliça não encontrada' });
        res.json({ id: Number(req.params.id), nome: nome.trim(), origem: origem.trim(), preco: Number(preco) });
    } catch (e) {
        console.error(e);
        res.status(500).json({ erro: 'Erro ao atualizar hortaliça' });
    }
});

// DELETE /hortalicas/:id -> remove
app.delete('/hortalicas/:id', async (req, res) => {
    try {
        const [result] = await pool.query('DELETE FROM hortalicas WHERE id = ?', [req.params.id]);
        if (result.affectedRows === 0) return res.status(404).json({ erro: 'Hortaliça não encontrada' });
        res.json({ mensagem: 'Hortaliça removida' });
    } catch (e) {
        console.error(e);
        res.status(500).json({ erro: 'Erro ao excluir hortaliça' });
    }
});

// 0.0.0.0 permite acesso do emulador Android (10.0.2.2) e de celular na rede
app.listen(3000, '0.0.0.0', () => {
    console.log('API rodando em http://localhost:3000/hortalicas');
});
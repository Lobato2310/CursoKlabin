
-- QUERIES SQL - OFICINA MECÂNICA


USE oficina;


-- 1. RECUPERAÇÕES SIMPLES COM SELECT

-- Pergunta: Quais são todos os clientes cadastrados?
SELECT * FROM cliente;

-- Pergunta: Quais veículos estão cadastrados?
SELECT placa, modelo, marca, ano FROM veiculo;

-- Pergunta: Listar todos os mecânicos
SELECT nome, especialidade FROM mecanico;


-- 2. FILTROS COM WHERE

-- Pergunta: Quais clientes são Pessoa Jurídica?
SELECT nome, CNPJ, telefone 
FROM cliente 
WHERE tipoCliente = 'PJ';

-- Pergunta: Quais ordens de serviço estão em andamento?
SELECT idOS, idVeiculo, dataEmissao, statusOS 
FROM ordemServico 
WHERE statusOS = 'Em Andamento';

-- Pergunta: Quais veículos são da marca Honda?
SELECT placa, modelo, marca, ano 
FROM veiculo 
WHERE marca = 'Honda';


-- 3. ATRIBUTOS DERIVADOS (EXPRESSÕES)

-- Pergunta: Qual o valor total de peças e serviços por OS?
SELECT 
    os.idOS,
    os.statusOS,
    COALESCE(SUM(sos.valorCobrado), 0) AS totalServicos,
    COALESCE(SUM(pos.valorCobrado * pos.quantidade), 0) AS totalPecas,
    COALESCE(SUM(sos.valorCobrado), 0) + COALESCE(SUM(pos.valorCobrado * pos.quantidade), 0) AS valorTotal
FROM ordemServico os
LEFT JOIN servicoOS sos ON os.idOS = sos.idOS
LEFT JOIN pecaOS pos ON os.idOS = pos.idOS
GROUP BY os.idOS, os.statusOS;

-- Pergunta: Qual o tempo médio de conclusão das OS?
SELECT 
    AVG(DATEDIFF(dataConclusao, dataEmissao)) AS diasMedios,
    MIN(DATEDIFF(dataConclusao, dataEmissao)) AS menorTempo,
    MAX(DATEDIFF(dataConclusao, dataEmissao)) AS maiorTempo
FROM ordemServico
WHERE dataConclusao IS NOT NULL;


-- 4. ORDENAÇÃO COM ORDER BY

-- Pergunta: Peças ordenadas por valor (mais caras primeiro)
SELECT nomePeca, valorPeca, estoque 
FROM peca 
ORDER BY valorPeca DESC;

-- Pergunta: OS ordenadas por data de emissão (mais recentes primeiro)
SELECT idOS, idVeiculo, dataEmissao, statusOS 
FROM ordemServico 
ORDER BY dataEmissao DESC;

-- Pergunta: Serviços ordenados por valor de mão de obra
SELECT descricao, valorMaoObra 
FROM servico 
ORDER BY valorMaoObra ASC;


-- 5. FILTROS DE GRUPO COM HAVING

-- Pergunta: Quais clientes têm mais de 1 veículo cadastrado?
SELECT 
    c.nome,
    COUNT(v.idVeiculo) AS totalVeiculos
FROM cliente c
INNER JOIN veiculo v ON c.idCliente = v.idCliente
GROUP BY c.idCliente, c.nome
HAVING COUNT(v.idVeiculo) > 1;

-- Pergunta: Quais OS têm valor total acima de 300 reais?
SELECT 
    os.idOS,
    SUM(sos.valorCobrado + (pos.valorCobrado * pos.quantidade)) AS valorTotal
FROM ordemServico os
LEFT JOIN servicoOS sos ON os.idOS = sos.idOS
LEFT JOIN pecaOS pos ON os.idOS = pos.idOS
GROUP BY os.idOS
HAVING SUM(sos.valorCobrado + (pos.valorCobrado * pos.quantidade)) > 300;

-- Pergunta: Quais equipes atenderam mais de 1 OS?
SELECT 
    e.nomeEquipe,
    COUNT(os.idOS) AS totalOS
FROM equipe e
INNER JOIN ordemServico os ON e.idEquipe = os.idEquipe
GROUP BY e.idEquipe, e.nomeEquipe
HAVING COUNT(os.idOS) > 1;



-- 6. JUNÇÕES ENTRE TABELAS (JOINS)

-- Pergunta: Listar OS com dados do cliente e veículo
SELECT 
    os.idOS,
    c.nome AS cliente,
    v.placa,
    v.modelo,
    v.marca,
    os.dataEmissao,
    os.statusOS,
    os.valorTotal
FROM ordemServico os
INNER JOIN veiculo v ON os.idVeiculo = v.idVeiculo
INNER JOIN cliente c ON v.idCliente = c.idCliente
ORDER BY os.dataEmissao DESC;

-- Pergunta: Quais mecânicos pertencem a cada equipe?
SELECT 
    e.nomeEquipe,
    m.nome AS mecanico,
    m.especialidade
FROM equipe e
INNER JOIN mecanicoEquipe me ON e.idEquipe = me.idEquipe
INNER JOIN mecanico m ON me.idMecanico = m.idMecanico
ORDER BY e.nomeEquipe, m.nome;

-- Pergunta: Detalhamento completo das OS (cliente, veículo, serviços, peças)
SELECT 
    os.idOS,
    c.nome AS cliente,
    v.placa,
    v.modelo,
    s.descricao AS servico,
    sos.valorCobrado AS valorServico,
    p.nomePeca,
    pos.quantidade AS qtdPeca,
    pos.valorCobrado AS valorPeca
FROM ordemServico os
INNER JOIN veiculo v ON os.idVeiculo = v.idVeiculo
INNER JOIN cliente c ON v.idCliente = c.idCliente
LEFT JOIN servicoOS sos ON os.idOS = sos.idOS
LEFT JOIN servico s ON sos.idServico = s.idServico
LEFT JOIN pecaOS pos ON os.idOS = pos.idOS
LEFT JOIN peca p ON pos.idPeca = p.idPeca
ORDER BY os.idOS;

-- Pergunta: Receita gerada por cada equipe
SELECT 
    e.nomeEquipe,
    COUNT(os.idOS) AS totalOS,
    SUM(os.valorTotal) AS receitaTotal,
    AVG(os.valorTotal) AS ticketMedio
FROM equipe e
INNER JOIN ordemServico os ON e.idEquipe = os.idEquipe
WHERE os.statusOS = 'Concluída'
GROUP BY e.idEquipe, e.nomeEquipe
ORDER BY receitaTotal DESC;

-- Pergunta: Serviços mais realizados
SELECT 
    s.descricao,
    COUNT(sos.idOS) AS vezesRealizado,
    SUM(sos.valorCobrado) AS receitaTotal
FROM servico s
INNER JOIN servicoOS sos ON s.idServico = sos.idServico
GROUP BY s.idServico, s.descricao
ORDER BY vezesRealizado DESC;

-- Pergunta: Peças mais utilizadas
SELECT 
    p.nomePeca,
    SUM(pos.quantidade) AS totalUtilizado,
    SUM(pos.valorCobrado * pos.quantidade) AS receitaGerada
FROM peca p
INNER JOIN pecaOS pos ON p.idPeca = pos.idPeca
GROUP BY p.idPeca, p.nomePeca
ORDER BY totalUtilizado DESC;

-- Pergunta: Clientes que mais gastaram
SELECT 
    c.nome,
    c.tipoCliente,
    COUNT(os.idOS) AS totalOS,
    SUM(os.valorTotal) AS totalGasto
FROM cliente c
INNER JOIN veiculo v ON c.idCliente = v.idCliente
INNER JOIN ordemServico os ON v.idVeiculo = os.idVeiculo
WHERE os.statusOS = 'Concluída'
GROUP BY c.idCliente, c.nome, c.tipoCliente
ORDER BY totalGasto DESC;

-- Pergunta: Status das OS por equipe
SELECT 
    e.nomeEquipe,
    os.statusOS,
    COUNT(*) AS quantidade
FROM equipe e
INNER JOIN ordemServico os ON e.idEquipe = os.idEquipe
GROUP BY e.nomeEquipe, os.statusOS
ORDER BY e.nomeEquipe, os.statusOS;

-- Pergunta: Veículos com mais manutenções
SELECT 
    v.placa,
    v.modelo,
    v.marca,
    c.nome AS proprietario,
    COUNT(os.idOS) AS totalManutencoes
FROM veiculo v
INNER JOIN cliente c ON v.idCliente = c.idCliente
LEFT JOIN ordemServico os ON v.idVeiculo = os.idVeiculo
GROUP BY v.idVeiculo, v.placa, v.modelo, v.marca, c.nome
ORDER BY totalManutencoes DESC;
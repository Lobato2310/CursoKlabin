
USE ecommerce;

-- 1. RECUPERAÇÕES SIMPLES COM SELECT

-- Pergunta: Quais são todos os clientes cadastrados?
SELECT * FROM cliente;

-- Pergunta: Quais produtos estão disponíveis?
SELECT idProduto, nomeProduto, categoria, avaliacao FROM produto;

-- 2. FILTROS COM WHERE

-- Pergunta: Quais clientes são Pessoa Física?
SELECT Fname, Lname, CPF, endereco 
FROM cliente 
WHERE tipoCliente = 'PF';

-- Pergunta: Quais produtos são da categoria Eletrônico?
SELECT nomeProduto, categoria, avaliacao 
FROM produto 
WHERE categoria = 'Eletrônico';

-- Pergunta: Quais pedidos estão confirmados?
SELECT idPedido, idCliente, statusPedido, dataPedido 
FROM pedido 
WHERE statusPedido = 'Confirmado';


-- 3. ATRIBUTOS DERIVADOS (EXPRESSÕES)

-- Pergunta: Qual o valor total de cada pedido (com frete)?
SELECT 
    p.idPedido,
    SUM(pp.quantidade * pp.valorUnitario) AS valorProdutos,
    p.frete,
    SUM(pp.quantidade * pp.valorUnitario) + p.frete AS valorTotal
FROM pedido p
INNER JOIN produtoPedido pp ON p.idPedido = pp.idPedido
GROUP BY p.idPedido, p.frete;

-- Pergunta: Qual a quantidade total e valor médio por produto?
SELECT 
    prod.nomeProduto,
    SUM(pp.quantidade) AS quantidadeVendida,
    AVG(pp.valorUnitario) AS valorMedio,
    SUM(pp.quantidade * pp.valorUnitario) AS receitaTotal
FROM produto prod
INNER JOIN produtoPedido pp ON prod.idProduto = pp.idProduto
GROUP BY prod.idProduto, prod.nomeProduto;


-- 4. ORDENAÇÃO COM ORDER BY

-- Pergunta: Produtos mais bem avaliados
SELECT nomeProduto, categoria, avaliacao 
FROM produto 
ORDER BY avaliacao DESC;

-- Pergunta: Clientes ordenados por nome
SELECT Fname, Lname, tipoCliente 
FROM cliente 
ORDER BY Fname, Lname;

-- Pergunta: Pedidos mais recentes primeiro
SELECT idPedido, idCliente, statusPedido, dataPedido 
FROM pedido 
ORDER BY dataPedido DESC;


-- 5. FILTROS DE GRUPO COM HAVING

-- Pergunta: Quais clientes fizeram mais de 1 pedido?
SELECT 
    c.idCliente,
    c.Fname,
    COUNT(p.idPedido) AS totalPedidos
FROM cliente c
INNER JOIN pedido p ON c.idCliente = p.idCliente
GROUP BY c.idCliente, c.Fname
HAVING COUNT(p.idPedido) > 1;

-- Pergunta: Produtos com vendas acima de 100 reais?
SELECT 
    prod.nomeProduto,
    SUM(pp.quantidade * pp.valorUnitario) AS receitaTotal
FROM produto prod
INNER JOIN produtoPedido pp ON prod.idProduto = pp.idProduto
GROUP BY prod.idProduto, prod.nomeProduto
HAVING SUM(pp.quantidade * pp.valorUnitario) > 100;

-- Pergunta: Pedidos com valor total maior que 500?
SELECT 
    p.idPedido,
    SUM(pp.quantidade * pp.valorUnitario) + p.frete AS valorTotal
FROM pedido p
INNER JOIN produtoPedido pp ON p.idPedido = pp.idPedido
GROUP BY p.idPedido, p.frete
HAVING SUM(pp.quantidade * pp.valorUnitario) + p.frete > 500;


-- 6. JUNÇÕES ENTRE TABELAS (JOINS)

-- Pergunta: Quantos pedidos foram feitos por cada cliente?
SELECT 
    c.idCliente,
    c.Fname,
    c.Lname,
    c.tipoCliente,
    COUNT(p.idPedido) AS totalPedidos,
    SUM(CASE WHEN p.statusPedido = 'Confirmado' THEN 1 ELSE 0 END) AS pedidosConfirmados
FROM cliente c
LEFT JOIN pedido p ON c.idCliente = p.idCliente
GROUP BY c.idCliente, c.Fname, c.Lname, c.tipoCliente
ORDER BY totalPedidos DESC;

-- Pergunta: Algum vendedor também é fornecedor?
SELECT 
    v.idVendedor,
    v.razaoSocial AS vendedorRazao,
    v.CNPJ AS vendedorCNPJ,
    f.idFornecedor,
    f.razaoSocial AS fornecedorRazao,
    f.CNPJ AS fornecedorCNPJ
FROM vendedor v
INNER JOIN fornecedor f ON v.CNPJ = f.CNPJ;

-- Pergunta: Relação de produtos, fornecedores e estoques
SELECT 
    prod.nomeProduto,
    f.razaoSocial AS fornecedor,
    pf.quantidade AS qtdFornecedor,
    e.localizacao AS localizacaoEstoque,
    pe.quantidade AS qtdEstoque
FROM produto prod
INNER JOIN produtoFornecedor pf ON prod.idProduto = pf.idProduto
INNER JOIN fornecedor f ON pf.idFornecedor = f.idFornecedor
LEFT JOIN produtoEstoque pe ON prod.idProduto = pe.idProduto
LEFT JOIN estoque e ON pe.idEstoque = e.idEstoque
ORDER BY prod.nomeProduto;

-- Pergunta: Relação de nomes dos fornecedores e nomes dos produtos
SELECT 
    f.razaoSocial AS fornecedor,
    f.CNPJ,
    prod.nomeProduto,
    prod.categoria,
    pf.quantidade AS quantidadeFornecida
FROM fornecedor f
INNER JOIN produtoFornecedor pf ON f.idFornecedor = pf.idFornecedor
INNER JOIN produto prod ON pf.idProduto = prod.idProduto
ORDER BY f.razaoSocial, prod.nomeProduto;


-- Pergunta: Produtos mais vendidos por categoria
SELECT 
    prod.categoria,
    prod.nomeProduto,
    SUM(pp.quantidade) AS totalVendido,
    SUM(pp.quantidade * pp.valorUnitario) AS receitaTotal
FROM produto prod
INNER JOIN produtoPedido pp ON prod.idProduto = pp.idProduto
INNER JOIN pedido p ON pp.idPedido = p.idPedido
WHERE p.statusPedido != 'Cancelado'
GROUP BY prod.categoria, prod.nomeProduto
ORDER BY prod.categoria, totalVendido DESC;

-- Pergunta: Clientes PJ vs PF - volume de compras
SELECT 
    c.tipoCliente,
    COUNT(DISTINCT c.idCliente) AS totalClientes,
    COUNT(p.idPedido) AS totalPedidos,
    SUM(pp.quantidade * pp.valorUnitario) AS valorTotalCompras
FROM cliente c
LEFT JOIN pedido p ON c.idCliente = p.idCliente
LEFT JOIN produtoPedido pp ON p.idPedido = pp.idPedido
GROUP BY c.tipoCliente;

-- Pergunta: Formas de pagamento mais utilizadas
SELECT 
    pag.tipoPagamento,
    COUNT(*) AS quantidadeUso,
    SUM(pag.valorPagamento) AS valorTotal,
    AVG(pag.valorPagamento) AS valorMedio
FROM pagamento pag
GROUP BY pag.tipoPagamento
ORDER BY quantidadeUso DESC;

-- Pergunta: Status das entregas e pedidos
SELECT 
    e.statusEntrega,
    COUNT(*) AS quantidade,
    GROUP_CONCAT(DISTINCT p.statusPedido) AS statusPedidos
FROM entrega e
INNER JOIN pedido p ON e.idPedido = p.idPedido
GROUP BY e.statusEntrega
ORDER BY quantidade DESC;
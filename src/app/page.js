'use client';

import { useEffect, useState } from 'react';

const FORM_INICIAL = {
  nome: '',
  id_municipio: '',
  id_condicao_legal: '',
  area_total: '',
  unidade_medida_area: 'hectares',
  possui_acesso_internet: false,
  possui_energia_eletrica: true,
  possui_dap: false,
  observacoes: '',
  produtor: {
    sexo: 'masculino',
    idade: 45,
    cor_raca: 'parda',
    escolaridade: 'Ensino Médio Completo',
  },
};

const LABELS_CONDICAO = {
  produtor_individual: 'Produtor Individual',
  casal: 'Casal',
  cooperativa: 'Cooperativa',
  governo: 'Governo',
  outra_condi__o: 'Outra Condição',
};

const LABELS_RACA = {
  branca: 'Branca',
  preta: 'Preta',
  amarela: 'Amarela',
  parda: 'Parda',
  ind_gena: 'Indígena',
};

export default function Home() {
  const [estabelecimentos, setEstabelecimentos] = useState([]);
  const [municipios, setMunicipios] = useState([]);
  const [condicoesLegais, setCondicoesLegais] = useState([]);
  const [busca, setBusca] = useState('');
  const [carregando, setCarregando] = useState(true);
  const [salvando, setSalvando] = useState(false);
  const [erro, setErro] = useState('');
  const [modalAberto, setModalAberto] = useState(false);
  const [editandoId, setEditandoId] = useState(null);
  const [form, setForm] = useState(FORM_INICIAL);

  async function carregarDados(termo = '') {
    setCarregando(true);
    try {
      const [resEst, resAux] = await Promise.all([
        fetch(`/api/estabelecimentos?busca=${encodeURIComponent(termo)}`),
        fetch('/api/auxiliares'),
      ]);
      const dadosEst = await resEst.json();
      const dadosAux = await resAux.json();

      if (Array.isArray(dadosEst)) setEstabelecimentos(dadosEst);
      if (dadosAux.municipios) setMunicipios(dadosAux.municipios);
      if (dadosAux.condicoesLegais) setCondicoesLegais(dadosAux.condicoesLegais);
    } catch (e) {
      setErro('Erro ao carregar dados do banco SIGA.');
    } finally {
      setCarregando(false);
    }
  }

  useEffect(() => {
    carregarDados();
  }, []);

  function abrirNovo() {
    setEditandoId(null);
    setErro('');
    setForm({
      ...FORM_INICIAL,
      id_municipio: municipios[0]?.id_municipio || '',
      id_condicao_legal: condicoesLegais[0]?.id_condicao_legal || '',
    });
    setModalAberto(true);
  }

  function abrirEdicao(est) {
    setEditandoId(est.id_estabelecimento);
    setErro('');
    setForm({
      nome: est.nome,
      id_municipio: est.id_municipio,
      id_condicao_legal: est.id_condicao_legal,
      area_total: est.area_total,
      unidade_medida_area: est.unidade_medida_area || 'hectares',
      possui_acesso_internet: est.possui_acesso_internet,
      possui_energia_eletrica: est.possui_energia_eletrica,
      possui_dap: est.possui_dap,
      observacoes: est.observacoes || '',
      produtor: est.PRODUTOR
        ? {
          sexo: est.PRODUTOR.sexo,
          idade: est.PRODUTOR.idade,
          cor_raca: est.PRODUTOR.cor_raca,
          escolaridade: est.PRODUTOR.escolaridade,
        }
        : FORM_INICIAL.produtor,
    });
    setModalAberto(true);
  }

  async function handleSalvar(e) {
    e.preventDefault();
    setSalvando(true);
    setErro('');

    try {
      const url = editandoId
        ? `/api/estabelecimentos/${editandoId}`
        : '/api/estabelecimentos';
      const method = editandoId ? 'PUT' : 'POST';

      const res = await fetch(url, {
        method,
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(form),
      });

      const data = await res.json();
      if (!res.ok) throw new Error(data.error || 'Erro ao salvar registro.');

      setModalAberto(false);
      await carregarDados(busca);
    } catch (err) {
      setErro(err.message);
    } finally {
      setSalvando(false);
    }
  }

  async function handleExcluir(id, nome) {
    if (
      !confirm(
        `Deseja excluir "${nome}"?\nIsso removerá também o Produtor e atividades vinculadas.`
      )
    ) {
      return;
    }

    try {
      const res = await fetch(`/api/estabelecimentos/${id}`, { method: 'DELETE' });
      if (!res.ok) throw new Error('Falha ao excluir.');
      await carregarDados(busca);
    } catch (err) {
      alert(err.message);
    }
  }

  const areaTotalGeral = estabelecimentos.reduce(
    (acc, item) => acc + Number(item.area_total || 0),
    0
  );

  return (
    <div className="min-h-screen bg-slate-50 text-slate-900">
      {/* Cabeçalho */}
      <header className="bg-emerald-800 text-white shadow">
        <div className="max-w-7xl mx-auto px-4 py-5 flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
          <div>
            <h1 className="text-2xl font-bold tracking-tight">
              SIGA — Sistema de Inteligência e Gestão Agropecuária
            </h1>
            <p className="text-emerald-100 text-sm">
              Estabelecimento • Município • Condição Legal • Produtor
            </p>
          </div>
          <button
            onClick={abrirNovo}
            className="bg-white text-emerald-900 hover:bg-emerald-50 font-semibold px-4 py-2.5 rounded-lg shadow-sm transition cursor-pointer"
          >
            + Novo Estabelecimento
          </button>
        </div>
      </header>

      <main className="max-w-7xl mx-auto px-4 py-8 space-y-6">
        {/* Cards de Resumo */}
        <div className="grid grid-cols-1 sm:grid-cols-3 gap-4">
          <div className="bg-white p-5 rounded-xl border border-slate-200 shadow-sm">
            <p className="text-xs uppercase font-semibold text-slate-500">
              Estabelecimentos Cadastrados
            </p>
            <p className="text-3xl font-bold text-emerald-700 mt-1">
              {estabelecimentos.length}
            </p>
          </div>
          <div className="bg-white p-5 rounded-xl border border-slate-200 shadow-sm">
            <p className="text-xs uppercase font-semibold text-slate-500">
              Área Total Mapeada
            </p>
            <p className="text-3xl font-bold text-slate-800 mt-1">
              {areaTotalGeral.toLocaleString('pt-BR', { minimumFractionDigits: 2 })} ha
            </p>
          </div>
          <div className="bg-white p-5 rounded-xl border border-slate-200 shadow-sm">
            <p className="text-xs uppercase font-semibold text-slate-500">
              Municípios Atendidos
            </p>
            <p className="text-3xl font-bold text-slate-800 mt-1">{municipios.length}</p>
          </div>
        </div>

        {/* Barra de Consulta */}
        <form
          onSubmit={(e) => {
            e.preventDefault();
            carregarDados(busca);
          }}
          className="bg-white p-4 rounded-xl border border-slate-200 shadow-sm flex flex-col sm:flex-row gap-3"
        >
          <input
            type="text"
            placeholder="Consultar por nome do estabelecimento ou município..."
            value={busca}
            onChange={(e) => setBusca(e.target.value)}
            className="flex-1 border border-slate-300 rounded-lg px-3.5 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-emerald-600"
          />
          <button
            type="submit"
            className="bg-emerald-700 hover:bg-emerald-800 text-white font-medium px-5 py-2 rounded-lg text-sm transition cursor-pointer"
          >
            Consultar
          </button>
          {busca && (
            <button
              type="button"
              onClick={() => {
                setBusca('');
                carregarDados('');
              }}
              className="border border-slate-300 hover:bg-slate-100 px-4 py-2 rounded-lg text-sm cursor-pointer"
            >
              Limpar
            </button>
          )}
        </form>

        {/* Tabela Principal */}
        <div className="bg-white rounded-xl border border-slate-200 shadow-sm overflow-x-auto">
          <table className="w-full text-left border-collapse text-sm">
            <thead>
              <tr className="bg-slate-100 border-b border-slate-200 text-slate-600 uppercase text-xs">
                <th className="py-3.5 px-4">ID</th>
                <th className="py-3.5 px-4">Estabelecimento</th>
                <th className="py-3.5 px-4">Município / UF</th>
                <th className="py-3.5 px-4">Condição Legal</th>
                <th className="py-3.5 px-4">Área</th>
                <th className="py-3.5 px-4">Produtor Responsável (1:1)</th>
                <th className="py-3.5 px-4">Infraestrutura</th>
                <th className="py-3.5 px-4 text-right">Ações</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-200">
              {carregando ? (
                <tr>
                  <td colSpan={8} className="py-8 text-center text-slate-500">
                    Consultando banco de dados SIGA...
                  </td>
                </tr>
              ) : estabelecimentos.length === 0 ? (
                <tr>
                  <td colSpan={8} className="py-8 text-center text-slate-500">
                    Nenhum estabelecimento encontrado.
                  </td>
                </tr>
              ) : (
                estabelecimentos.map((est) => (
                  <tr key={est.id_estabelecimento} className="hover:bg-slate-50">
                    <td className="py-3 px-4 font-mono text-xs text-slate-500">
                      #{est.id_estabelecimento}
                    </td>
                    <td className="py-3 px-4">
                      <div className="font-semibold text-slate-900">{est.nome}</div>
                      {est.observacoes && (
                        <div className="text-xs text-slate-500 truncate max-w-xs">
                          {est.observacoes}
                        </div>
                      )}
                    </td>
                    <td className="py-3 px-4">
                      {est.MUNICIPIO?.nome} —{' '}
                      <span className="font-semibold">{est.MUNICIPIO?.uf}</span>
                    </td>
                    <td className="py-3 px-4">
                      <span className="inline-block bg-emerald-50 text-emerald-800 border border-emerald-200 text-xs px-2.5 py-0.5 rounded-full">
                        {LABELS_CONDICAO[est.CONDICAO_LEGAL_PRODUTOR?.descricao] ||
                          est.CONDICAO_LEGAL_PRODUTOR?.descricao}
                      </span>
                    </td>
                    <td className="py-3 px-4 whitespace-nowrap">
                      {Number(est.area_total).toLocaleString('pt-BR')} {est.unidade_medida_area}
                    </td>
                    <td className="py-3 px-4">
                      {est.PRODUTOR ? (
                        <div className="text-xs">
                          <span className="font-medium capitalize">{est.PRODUTOR.sexo}</span>,{' '}
                          {est.PRODUTOR.idade} anos (
                          {LABELS_RACA[est.PRODUTOR.cor_raca] || est.PRODUTOR.cor_raca})
                          <div className="text-slate-500">{est.PRODUTOR.escolaridade}</div>
                        </div>
                      ) : (
                        <span className="text-xs text-slate-400">Não vinculado</span>
                      )}
                    </td>
                    <td className="py-3 px-4">
                      <div className="flex flex-wrap gap-1 text-[11px]">
                        {est.possui_energia_eletrica && (
                          <span className="bg-amber-100 text-amber-800 px-2 py-0.5 rounded">
                            Energia
                          </span>
                        )}
                        {est.possui_acesso_internet && (
                          <span className="bg-sky-100 text-sky-800 px-2 py-0.5 rounded">
                            Internet
                          </span>
                        )}
                        {est.possui_dap && (
                          <span className="bg-purple-100 text-purple-800 px-2 py-0.5 rounded">
                            DAP
                          </span>
                        )}
                      </div>
                    </td>
                    <td className="py-3 px-4 text-right whitespace-nowrap space-x-2">
                      <button
                        onClick={() => abrirEdicao(est)}
                        className="text-amber-700 hover:bg-amber-50 border border-amber-300 px-2.5 py-1 rounded text-xs font-medium cursor-pointer"
                      >
                        Alterar
                      </button>
                      <button
                        onClick={() => handleExcluir(est.id_estabelecimento, est.nome)}
                        className="text-red-700 hover:bg-red-50 border border-red-300 px-2.5 py-1 rounded text-xs font-medium cursor-pointer"
                      >
                        Excluir
                      </button>
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>
      </main>

      {/* Modal de Inserção / Edição */}
      {modalAberto && (
        <div className="fixed inset-0 bg-black/50 flex items-center justify-center p-4 z-50">
          <div className="bg-white rounded-2xl max-w-2xl w-full max-h-[90vh] overflow-y-auto p-6 shadow-xl">
            <h2 className="text-xl font-bold text-slate-900 mb-4">
              {editandoId
                ? `Alterar Estabelecimento #${editandoId}`
                : 'Cadastrar Novo Estabelecimento Agropecuário'}
            </h2>

            {erro && (
              <div className="mb-4 p-3 bg-red-50 border border-red-200 text-red-700 text-sm rounded-lg">
                {erro}
              </div>
            )}

            <form onSubmit={handleSalvar} className="space-y-5">
              {/* Dados do Estabelecimento */}
              <div className="space-y-3">
                <h3 className="text-sm font-bold uppercase text-emerald-800 border-b pb-1">
                  1. Dados do Estabelecimento
                </h3>

                <div>
                  <label className="block text-xs font-semibold text-slate-700 mb-1">
                    Nome do Estabelecimento *
                  </label>
                  <input
                    required
                    type="text"
                    value={form.nome}
                    onChange={(e) => setForm({ ...form, nome: e.target.value })}
                    placeholder="Ex: Fazenda Santa Helena"
                    className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm"
                  />
                </div>

                <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                  <div>
                    <label className="block text-xs font-semibold text-slate-700 mb-1">
                      Município (FK) *
                    </label>
                    <select
                      required
                      value={form.id_municipio}
                      onChange={(e) => setForm({ ...form, id_municipio: e.target.value })}
                      className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm"
                    >
                      {municipios.map((m) => (
                        <option key={m.id_municipio} value={m.id_municipio}>
                          {m.nome} ({m.uf})
                        </option>
                      ))}
                    </select>
                  </div>

                  <div>
                    <label className="block text-xs font-semibold text-slate-700 mb-1">
                      Condição Legal do Produtor (FK) *
                    </label>
                    <select
                      required
                      value={form.id_condicao_legal}
                      onChange={(e) =>
                        setForm({ ...form, id_condicao_legal: e.target.value })
                      }
                      className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm"
                    >
                      {condicoesLegais.map((c) => (
                        <option key={c.id_condicao_legal} value={c.id_condicao_legal}>
                          {c.label}
                        </option>
                      ))}
                    </select>
                  </div>
                </div>

                <div className="grid grid-cols-2 gap-3">
                  <div>
                    <label className="block text-xs font-semibold text-slate-700 mb-1">
                      Área Total *
                    </label>
                    <input
                      required
                      type="number"
                      step="0.01"
                      min="0.01"
                      value={form.area_total}
                      onChange={(e) => setForm({ ...form, area_total: e.target.value })}
                      className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm"
                    />
                  </div>
                  <div>
                    <label className="block text-xs font-semibold text-slate-700 mb-1">
                      Unidade de Medida
                    </label>
                    <input
                      type="text"
                      value={form.unidade_medida_area}
                      onChange={(e) =>
                        setForm({ ...form, unidade_medida_area: e.target.value })
                      }
                      className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm"
                    />
                  </div>
                </div>

                <div className="flex flex-wrap gap-6 pt-1">
                  <label className="flex items-center gap-2 text-sm cursor-pointer">
                    <input
                      type="checkbox"
                      checked={form.possui_energia_eletrica}
                      onChange={(e) =>
                        setForm({ ...form, possui_energia_eletrica: e.target.checked })
                      }
                    />
                    Energia Elétrica
                  </label>
                  <label className="flex items-center gap-2 text-sm cursor-pointer">
                    <input
                      type="checkbox"
                      checked={form.possui_acesso_internet}
                      onChange={(e) =>
                        setForm({ ...form, possui_acesso_internet: e.target.checked })
                      }
                    />
                    Acesso à Internet
                  </label>
                  <label className="flex items-center gap-2 text-sm cursor-pointer">
                    <input
                      type="checkbox"
                      checked={form.possui_dap}
                      onChange={(e) => setForm({ ...form, possui_dap: e.target.checked })}
                    />
                    Possui DAP
                  </label>
                </div>

                <div>
                  <label className="block text-xs font-semibold text-slate-700 mb-1">
                    Observações
                  </label>
                  <input
                    type="text"
                    maxLength={255}
                    value={form.observacoes}
                    onChange={(e) => setForm({ ...form, observacoes: e.target.value })}
                    className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm"
                  />
                </div>
              </div>

              {/* Dados do Produtor (Relação 1:1) */}
              <div className="space-y-3">
                <h3 className="text-sm font-bold uppercase text-emerald-800 border-b pb-1">
                  2. Produtor Responsável (Relacionamento 1:1)
                </h3>

                <div className="grid grid-cols-1 sm:grid-cols-3 gap-3">
                  <div>
                    <label className="block text-xs font-semibold text-slate-700 mb-1">
                      Sexo *
                    </label>
                    <select
                      value={form.produtor.sexo}
                      onChange={(e) =>
                        setForm({
                          ...form,
                          produtor: { ...form.produtor, sexo: e.target.value },
                        })
                      }
                      className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm"
                    >
                      <option value="masculino">Masculino</option>
                      <option value="feminino">Feminino</option>
                    </select>
                  </div>

                  <div>
                    <label className="block text-xs font-semibold text-slate-700 mb-1">
                      Idade *
                    </label>
                    <input
                      required
                      type="number"
                      min="18"
                      max="120"
                      value={form.produtor.idade}
                      onChange={(e) =>
                        setForm({
                          ...form,
                          produtor: { ...form.produtor, idade: e.target.value },
                        })
                      }
                      className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm"
                    />
                  </div>

                  <div>
                    <label className="block text-xs font-semibold text-slate-700 mb-1">
                      Cor / Raça *
                    </label>
                    <select
                      value={form.produtor.cor_raca}
                      onChange={(e) =>
                        setForm({
                          ...form,
                          produtor: { ...form.produtor, cor_raca: e.target.value },
                        })
                      }
                      className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm"
                    >
                      <option value="branca">Branca</option>
                      <option value="parda">Parda</option>
                      <option value="preta">Preta</option>
                      <option value="amarela">Amarela</option>
                      <option value="ind_gena">Indígena</option>
                    </select>
                  </div>
                </div>

                <div>
                  <label className="block text-xs font-semibold text-slate-700 mb-1">
                    Escolaridade *
                  </label>
                  <input
                    required
                    type="text"
                    maxLength={80}
                    value={form.produtor.escolaridade}
                    onChange={(e) =>
                      setForm({
                        ...form,
                        produtor: { ...form.produtor, escolaridade: e.target.value },
                      })
                    }
                    placeholder="Ex: Ensino Superior Completo"
                    className="w-full border border-slate-300 rounded-lg px-3 py-2 text-sm"
                  />
                </div>
              </div>

              <div className="flex justify-end gap-3 pt-3 border-t">
                <button
                  type="button"
                  onClick={() => setModalAberto(false)}
                  className="px-4 py-2 border border-slate-300 rounded-lg text-sm hover:bg-slate-50 cursor-pointer"
                >
                  Cancelar
                </button>
                <button
                  type="submit"
                  disabled={salvando}
                  className="px-5 py-2 bg-emerald-700 hover:bg-emerald-800 text-white font-semibold rounded-lg text-sm disabled:opacity-50 cursor-pointer"
                >
                  {salvando ? 'Salvando...' : 'Salvar Registro'}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  );
}
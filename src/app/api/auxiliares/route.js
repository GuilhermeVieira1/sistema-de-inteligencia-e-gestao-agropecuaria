import { NextResponse } from 'next/server';
import { prisma } from '@/lib/prisma';

const LABELS_CONDICAO = {
    produtor_individual: 'Produtor Individual',
    casal: 'Casal',
    cooperativa: 'Cooperativa',
    governo: 'Governo',
    outra_condi__o: 'Outra Condição',
};

export async function GET() {
    try {
        const [municipios, condicoesRaw] = await Promise.all([
            prisma.mUNICIPIO.findMany({ orderBy: { nome: 'asc' } }),
            prisma.cONDICAO_LEGAL_PRODUTOR.findMany({ orderBy: { id_condicao_legal: 'asc' } }),
        ]);

        const condicoesLegais = condicoesRaw.map((c) => ({
            ...c,
            label: LABELS_CONDICAO[c.descricao] || c.descricao,
        }));

        return NextResponse.json({ municipios, condicoesLegais });
    } catch (error) {
        return NextResponse.json({ error: error.message }, { status: 500 });
    }
}
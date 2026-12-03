import { NextResponse } from 'next/server';
import { prisma } from '@/lib/prisma';

export async function GET(request) {
    try {
        const { searchParams } = new URL(request.url);
        const busca = searchParams.get('busca') || '';

        const estabelecimentos = await prisma.eSTABELECIMENTO_AGROPECUARIO.findMany({
            where: busca
                ? {
                    OR: [
                        { nome: { contains: busca } },
                        { MUNICIPIO: { nome: { contains: busca } } },
                    ],
                }
                : undefined,
            include: {
                MUNICIPIO: true,
                CONDICAO_LEGAL_PRODUTOR: true,
                PRODUTOR: true,
                _count: {
                    select: {
                        ATIVIDADE_PECUARIA: true,
                        ATIVIDADE_PRODUCAO_VEGETAL: true,
                        DESPESAS: true,
                    },
                },
            },
            orderBy: { id_estabelecimento: 'desc' },
        });

        return NextResponse.json(estabelecimentos);
    } catch (error) {
        return NextResponse.json({ error: error.message }, { status: 500 });
    }
}

export async function POST(request) {
    try {
        const body = await request.json();

        const novoEstabelecimento = await prisma.eSTABELECIMENTO_AGROPECUARIO.create({
            data: {
                nome: body.nome,
                id_municipio: Number(body.id_municipio),
                id_condicao_legal: Number(body.id_condicao_legal),
                area_total: Number(body.area_total),
                unidade_medida_area: body.unidade_medida_area || 'hectares',
                possui_acesso_internet: Boolean(body.possui_acesso_internet),
                possui_energia_eletrica: Boolean(body.possui_energia_eletrica),
                possui_dap: Boolean(body.possui_dap),
                observacoes: body.observacoes || null,
                PRODUTOR: {
                    create: {
                        sexo: body.produtor.sexo,
                        idade: Number(body.produtor.idade),
                        cor_raca: body.produtor.cor_raca,
                        escolaridade: body.produtor.escolaridade,
                    },
                },
            },
            include: {
                MUNICIPIO: true,
                CONDICAO_LEGAL_PRODUTOR: true,
                PRODUTOR: true,
            },
        });

        return NextResponse.json(novoEstabelecimento, { status: 201 });
    } catch (error) {
        return NextResponse.json({ error: error.message }, { status: 400 });
    }
}
import { NextResponse } from 'next/server';
import { prisma } from '@/lib/prisma';

export async function PUT(request, { params }) {
    try {
        const { id } = await params;
        const idEstabelecimento = Number(id);
        const body = await request.json();

        const atualizado = await prisma.eSTABELECIMENTO_AGROPECUARIO.update({
            where: { id_estabelecimento: idEstabelecimento },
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
                    upsert: {
                        create: {
                            sexo: body.produtor.sexo,
                            idade: Number(body.produtor.idade),
                            cor_raca: body.produtor.cor_raca,
                            escolaridade: body.produtor.escolaridade,
                        },
                        update: {
                            sexo: body.produtor.sexo,
                            idade: Number(body.produtor.idade),
                            cor_raca: body.produtor.cor_raca,
                            escolaridade: body.produtor.escolaridade,
                        },
                    },
                },
            },
            include: {
                MUNICIPIO: true,
                CONDICAO_LEGAL_PRODUTOR: true,
                PRODUTOR: true,
            },
        });

        return NextResponse.json(atualizado);
    } catch (error) {
        return NextResponse.json({ error: error.message }, { status: 400 });
    }
}

export async function DELETE(request, { params }) {
    try {
        const { id } = await params;
        await prisma.eSTABELECIMENTO_AGROPECUARIO.delete({
            where: { id_estabelecimento: Number(id) },
        });

        return NextResponse.json({ message: 'Estabelecimento excluído com sucesso.' });
    } catch (error) {
        return NextResponse.json({ error: error.message }, { status: 400 });
    }
}
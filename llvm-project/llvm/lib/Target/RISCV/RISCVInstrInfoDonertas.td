// RISCVInstrInfoDonertas.td
// Eren Can Donertas - 241101011
// BIL361 Odev 1

// DEGIL.YUKLE - I-type (opcode=1110111, funct3=011)
// rd = ~sign_extend(imm), rs1=x0
let hasSideEffects = 0, mayLoad = 0, mayStore = 0 in
def DEGIL_YUKLE : RVInst<
    (outs GPR:$rd),
    (ins GPR:$rs1, simm12:$imm12),
    "degil.yukle", "$rd, $rs1, $imm12",
    [], InstFormatOther>,
    Sched<[]>, Requires<[HasExtDonertas]>
{
    bits<5>  rd;
    bits<5>  rs1;
    bits<12> imm12;

    let Inst{31-20} = imm12;
    let Inst{19-15} = rs1;
    let Inst{14-12} = 0b011;
    let Inst{11-7}  = rd;
    let Inst{6-0}   = 0b1110111;
}

// YUK.VE.YAZ - R-type (opcode=1110111, funct3=101, funct7=0100010)
// mem[rs1] = mem[rs1] AND rs2
// rd kodlamada var ama kullanilmiyor
let hasSideEffects = 0, mayLoad = 1, mayStore = 1 in
def YUK_VE_YAZ : RVInst<
    (outs GPR:$rd),
    (ins GPR:$rs1, GPR:$rs2),
    "yuk.ve.yaz", "$rd, $rs1, $rs2",
    [], InstFormatOther>,
    Sched<[]>, Requires<[HasExtDonertas]>
{
    bits<5> rd;
    bits<5> rs1;
    bits<5> rs2;

    let Inst{31-25} = 0b0100010;
    let Inst{24-20} = rs2;
    let Inst{19-15} = rs1;
    let Inst{14-12} = 0b101;
    let Inst{11-7}  = rd;
    let Inst{6-0}   = 0b1110111;
}

// DORTKAT.ATLA - J-type (opcode=1111111)
// rd = PC+4, PC = imm * 4
let hasSideEffects = 0, mayLoad = 0, mayStore = 0 in
def DORTKAT_ATLA : RVInst<
    (outs GPR:$rd),
    (ins simm21_lsb0_jal:$imm20),
    "dortkat.atla", "$rd, $imm20",
    [], InstFormatOther>,
    Sched<[]>, Requires<[HasExtDonertas]>
{
    bits<5>  rd;
    bits<21> imm20;

    let Inst{31}    = imm20{20};
    let Inst{30-21} = imm20{10-1};
    let Inst{20}    = imm20{11};
    let Inst{19-12} = imm20{19-12};
    let Inst{11-7}  = rd;
    let Inst{6-0}   = 0b1111111;
}

// BIT.CEVIR - Ozel-tip1 (opcode=1110111, funct3=010)
// s1=1: rd = rs1 bit sirasi tersine cevrilmis
// s1=0: rd = rs1
let hasSideEffects = 0, mayLoad = 0, mayStore = 0 in
def BIT_CEVIR : RVInst<
    (outs GPR:$rd),
    (ins GPR:$rs1, uimm2:$s1),
    "bit.cevir", "$rd, $rs1, $s1",
    [], InstFormatOther>,
    Sched<[]>, Requires<[HasExtDonertas]>
{
    bits<5> rd;
    bits<5> rs1;
    bits<2> s1;

    let Inst{31}    = s1{0};
    let Inst{30-20} = 0b00101010101;
    let Inst{19-15} = rs1;
    let Inst{14-12} = 0b010;
    let Inst{11-7}  = rd;
    let Inst{6-0}   = 0b1110111;
}

// SINIR.KNT - Ozel-tip2 (opcode=1110111, funct3=111)
// veri = mem[imm]
// s2=00: rs1 < veri < rs2 -> 1/0 -> rs1
// s2=01: rs1 > veri > rs2 -> 1/0 -> rs2
// s2=10: rs1 == veri       -> 1/0 -> rs2
// s2=11: rs2 == veri       -> 1/0 -> rs1
let hasSideEffects = 0, mayLoad = 1, mayStore = 0 in
def SINIR_KNT : RVInst<
    (outs),
    (ins GPR:$rs1, GPR:$rs2, simm12:$imm, uimm2:$s2),
    "sinir.knt", "$rs1, $rs2, $imm, $s2",
    [], InstFormatOther>,
    Sched<[]>, Requires<[HasExtDonertas]>
{
    bits<5>  rs1;
    bits<5>  rs2;
    bits<12> imm;
    bits<2>  s2;

    let Inst{31-30} = s2{1-0};
    let Inst{29-25} = imm{9-5};
    let Inst{24-20} = rs2;
    let Inst{19-15} = rs1;
    let Inst{14-12} = 0b111;
    let Inst{11-8}  = imm{4-1};
    let Inst{7}     = imm{10};
    let Inst{6-0}   = 0b1110111;
}

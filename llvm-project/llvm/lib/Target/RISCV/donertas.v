// donertas.v
// Eren Can Donertas - 241101011
// BIL361 Odev 1

module donertas (
    input  wire        saat,
    input  wire        reset,
    input  wire [31:0] buyruk,
    output reg  [31:0] program_sayaci,
    output wire [1023:0] yazmaclar,
    output reg         vb_yaz,
    output reg  [31:0] vb_adres,
    output reg  [31:0] vb_yaz_veri,
    input  wire [31:0] vb_oku_veri
);

    integer i;
    reg [31:0] regs [0:31];

    assign yazmaclar = {
        regs[31], regs[30], regs[29], regs[28],
        regs[27], regs[26], regs[25], regs[24],
        regs[23], regs[22], regs[21], regs[20],
        regs[19], regs[18], regs[17], regs[16],
        regs[15], regs[14], regs[13], regs[12],
        regs[11], regs[10], regs[9],  regs[8],
        regs[7],  regs[6],  regs[5],  regs[4],
        regs[3],  regs[2],  regs[1],  regs[0]
    };

    // little-endian -> big-endian cevirimi
    wire [31:0] instr;
    assign instr = {buyruk[7:0], buyruk[15:8], buyruk[23:16], buyruk[31:24]};

    // buyruk alanlari
    wire [6:0] opcode = instr[6:0];
    wire [4:0] rd_f   = instr[11:7];
    wire [2:0] funct3 = instr[14:12];
    wire [4:0] rs1_f  = instr[19:15];
    wire [4:0] rs2_f  = instr[24:20];
    wire [6:0] funct7 = instr[31:25];

    wire [31:0] rs1_val = regs[rs1_f];
    wire [31:0] rs2_val = regs[rs2_f];

    // immediate degerleri
    wire [31:0] imm_i = {{20{instr[31]}}, instr[31:20]};
    wire [31:0] imm_s = {{20{instr[31]}}, instr[31:25], instr[11:7]};
    wire [31:0] imm_b = {{19{instr[31]}}, instr[31], instr[7], instr[30:25], instr[11:8], 1'b0};
    wire [31:0] imm_u = {instr[31:12], 12'b0};
    wire [31:0] imm_j = {{11{instr[31]}}, instr[31], instr[19:12], instr[20], instr[30:21], 1'b0};

    // BIT.CEVIR secim biti
    wire s1_bit = instr[31];

    // SINIR.KNT secim bitleri ve imm adresi
    wire [1:0] s2_bits  = instr[31:30];
    wire [31:0] imm_sinir = {{21{instr[7]}}, instr[7], instr[29:25], instr[11:8], 1'b0};

    // bellek sinyalleri - kombinasyonel
    always @(*) begin
        vb_yaz      = 1'b0;
        vb_adres    = 32'b0;
        vb_yaz_veri = 32'b0;

        case (opcode)
            7'b0000011: begin // LW
                vb_adres = rs1_val + imm_i;
            end
            7'b0100011: begin // SW
                vb_adres    = rs1_val + imm_s;
                vb_yaz      = 1'b1;
                vb_yaz_veri = rs2_val;
            end
            7'b1110111: begin
                case (funct3)
                    3'b101: begin // YUK.VE.YAZ - oku ve yaz ayni adrese
                        vb_adres    = rs1_val;
                        vb_yaz      = 1'b1;
                        vb_yaz_veri = vb_oku_veri & rs2_val;
                    end
                    3'b111: begin // SINIR.KNT - sadece oku
                        vb_adres = imm_sinir;
                    end
                    default: ;
                endcase
            end
            default: ;
        endcase
    end

    // yazmaç ve PC güncelleme - ardisik
    always @(posedge saat or posedge reset) begin
        if (reset) begin
            program_sayaci <= 32'b0;
            for (i = 0; i < 32; i = i + 1)
                regs[i] <= 32'b0;
        end else begin
            regs[0] <= 32'b0;

            case (opcode)

                7'b0110111: begin // LUI
                    if (rd_f != 0) regs[rd_f] <= imm_u;
                    program_sayaci <= program_sayaci + 4;
                end

                7'b0010111: begin // AUIPC
                    if (rd_f != 0) regs[rd_f] <= program_sayaci + imm_u;
                    program_sayaci <= program_sayaci + 4;
                end

                7'b1101111: begin // JAL
                    if (rd_f != 0) regs[rd_f] <= program_sayaci + 4;
                    program_sayaci <= program_sayaci + imm_j;
                end

                7'b1100111: begin // JALR
                    if (rd_f != 0) regs[rd_f] <= program_sayaci + 4;
                    program_sayaci <= (rs1_val + imm_i) & 32'hFFFFFFFE;
                end

                7'b1100011: begin // dal buyrukları
                    case (funct3)
                        3'b001: begin // BNE
                            if (rs1_val != rs2_val)
                                program_sayaci <= program_sayaci + imm_b;
                            else
                                program_sayaci <= program_sayaci + 4;
                        end
                        3'b100: begin // BLT
                            if ($signed(rs1_val) < $signed(rs2_val))
                                program_sayaci <= program_sayaci + imm_b;
                            else
                                program_sayaci <= program_sayaci + 4;
                        end
                        default: program_sayaci <= program_sayaci + 4;
                    endcase
                end

                7'b0000011: begin // LW
                    if (funct3 == 3'b010)
                        if (rd_f != 0) regs[rd_f] <= vb_oku_veri;
                    program_sayaci <= program_sayaci + 4;
                end

                7'b0100011: begin // SW
                    program_sayaci <= program_sayaci + 4;
                end

                7'b0110011: begin // R-type
                    case ({funct7, funct3})
                        10'b0000000_000: if (rd_f != 0) regs[rd_f] <= rs1_val + rs2_val;           // ADD
                        10'b0100000_000: if (rd_f != 0) regs[rd_f] <= rs1_val - rs2_val;           // SUB
                        10'b0000000_100: if (rd_f != 0) regs[rd_f] <= rs1_val ^ rs2_val;           // XOR
                        10'b0100000_101: if (rd_f != 0) regs[rd_f] <= $signed(rs1_val) >>> rs2_val[4:0]; // SRA
                        10'b0000000_010: if (rd_f != 0) regs[rd_f] <= ($signed(rs1_val) < $signed(rs2_val)) ? 32'b1 : 32'b0; // SLT
                        10'b0000000_011: if (rd_f != 0) regs[rd_f] <= (rs1_val < rs2_val) ? 32'b1 : 32'b0; // SLTU
                        default: ;
                    endcase
                    program_sayaci <= program_sayaci + 4;
                end

                7'b0010011: begin // I-type ALU
                    case (funct3)
                        3'b000: if (rd_f != 0) regs[rd_f] <= rs1_val + imm_i;  // ADDI
                        3'b110: if (rd_f != 0) regs[rd_f] <= rs1_val | imm_i;  // ORI
                        3'b010: if (rd_f != 0) regs[rd_f] <= ($signed(rs1_val) < $signed(imm_i)) ? 32'b1 : 32'b0; // SLTI
                        3'b101: if (funct7 == 7'b0000000) // SRLI
                                    if (rd_f != 0) regs[rd_f] <= rs1_val >> instr[24:20];
                        default: ;
                    endcase
                    program_sayaci <= program_sayaci + 4;
                end

                7'b1110111: begin // ozel buyruklar
                    case (funct3)

                        3'b011: begin // DEGIL.YUKLE
                            if (rd_f != 0) regs[rd_f] <= ~imm_i;
                            program_sayaci <= program_sayaci + 4;
                        end

                        3'b101: begin // YUK.VE.YAZ
                            program_sayaci <= program_sayaci + 4;
                        end

                        3'b010: begin // BIT.CEVIR
                            if (s1_bit) begin
                                // bit sirayi tersine cevir
                                begin : bit_cevir_blok
                                    reg [31:0] gecici;
                                    integer k;
                                    gecici = 32'b0;
                                    for (k = 0; k < 32; k = k + 1)
                                        gecici[k] = rs1_val[31-k];
                                    if (rd_f != 0) regs[rd_f] <= gecici;
                                end
                            end else begin
                                if (rd_f != 0) regs[rd_f] <= rs1_val;
                            end
                            program_sayaci <= program_sayaci + 4;
                        end

                        3'b111: begin // SINIR.KNT
                            case (s2_bits)
                                2'b00: // rs1 < veri < rs2 ise 1 -> rs1
                                    if (rs1_f != 0)
                                        regs[rs1_f] <= ($signed(rs1_val) < $signed(vb_oku_veri) &&
                                                        $signed(vb_oku_veri) < $signed(rs2_val))
                                                       ? 32'b1 : 32'b0;
                                2'b01: // rs1 > veri > rs2 ise 1 -> rs2
                                    if (rs2_f != 0)
                                        regs[rs2_f] <= ($signed(rs1_val) > $signed(vb_oku_veri) &&
                                                        $signed(vb_oku_veri) > $signed(rs2_val))
                                                       ? 32'b1 : 32'b0;
                                2'b10: // rs1 == veri ise 1 -> rs2
                                    if (rs2_f != 0)
                                        regs[rs2_f] <= (rs1_val == vb_oku_veri) ? 32'b1 : 32'b0;
                                2'b11: // rs2 == veri ise 1 -> rs1
                                    if (rs1_f != 0)
                                        regs[rs1_f] <= (rs2_val == vb_oku_veri) ? 32'b1 : 32'b0;
                            endcase
                            program_sayaci <= program_sayaci + 4;
                        end

                        default: program_sayaci <= program_sayaci + 4;
                    endcase
                end

                7'b1111111: begin // DORTKAT.ATLA
                    if (rd_f != 0) regs[rd_f] <= program_sayaci + 4;
                    program_sayaci <= imm_j << 2;
                end

                default: program_sayaci <= program_sayaci + 4;

            endcase
        end
    end

endmodule

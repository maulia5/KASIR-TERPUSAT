const ExcelJS = require('exceljs');

class ExcelService {
  static async generateTransaksiWorkbook(rows) {
    const workbook = new ExcelJS.Workbook();
    workbook.creator = 'KantinHub - Kasir Terpusat';
    workbook.lastModifiedBy = 'Kasir Terpusat';
    workbook.created = new Date();
    workbook.modified = new Date();

    // ----------------------------------------------------
    // SHEET 1: DETAIL TRANSAKSI
    // ----------------------------------------------------
    const sheet1 = workbook.addWorksheet('Laporan Transaksi', {
      views: [{ showGridLines: true, state: 'frozen', ySplit: 6 }]
    });

    // Setup columns
    sheet1.columns = [
      { key: 'no', width: 6 },
      { key: 'token', width: 22 },
      { key: 'date', width: 20 },
      { key: 'customer', width: 18 },
      { key: 'stan', width: 18 },
      { key: 'product', width: 26 },
      { key: 'qty', width: 10 },
      { key: 'price', width: 16 },
      { key: 'subtotal', width: 16 },
      { key: 'total_trx', width: 16 },
      { key: 'payment_method', width: 16 },
      { key: 'status', width: 14 }
    ];

    // Banner Title Block
    // Row 1: App Title
    sheet1.mergeCells('A1:L1');
    const titleCell = sheet1.getCell('A1');
    titleCell.value = 'KANTINHUB — LAPORAN TRANSAKSI KASIR TERPUSAT';
    titleCell.font = { name: 'Calibri', size: 16, bold: true, color: { argb: 'FFFFFFFF' } };
    titleCell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: 'FF006D66' } };
    titleCell.alignment = { vertical: 'middle', horizontal: 'center' };
    sheet1.getRow(1).height = 36;

    // Row 2: Subtitle with Date
    sheet1.mergeCells('A2:L2');
    const subCell = sheet1.getCell('A2');
    const nowStr = new Date().toLocaleString('id-ID', { dateStyle: 'full', timeStyle: 'short' });
    subCell.value = `Dicetak pada: ${nowStr} WIB | Sistem Kasir Terpusat UMKM`;
    subCell.font = { name: 'Calibri', size: 10, italic: true, color: { argb: 'FFE6F4F1' } };
    subCell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: 'FF0E4D48' } };
    subCell.alignment = { vertical: 'middle', horizontal: 'center' };
    sheet1.getRow(2).height = 22;

    // Row 3: Blank separator
    sheet1.getRow(3).height = 8;

    // Calculate quick metrics for KPI summary bar
    let totalItems = 0;
    let totalNominal = 0;
    let totalSuccessNominal = 0;
    const totalTrxCount = new Set(rows.map(r => r.token)).size;
    const successTrxTokens = new Set(rows.filter(r => (r.status || '').toLowerCase() === 'success' || (r.status || '').toLowerCase() === 'paid').map(r => r.token));

    for (const r of rows) {
      totalItems += Number(r.quantity || 0);
      const isSuccess = (r.status || '').toLowerCase() === 'success' || (r.status || '').toLowerCase() === 'paid';
      if (isSuccess) {
        totalSuccessNominal += Number(r.subtotal || 0);
      }
      totalNominal += Number(r.subtotal || 0);
    }

    // Row 4: Summary Cards / Bar
    sheet1.mergeCells('A4:D4');
    const kpi1 = sheet1.getCell('A4');
    kpi1.value = `Total Transaksi: ${totalTrxCount} (${successTrxTokens.size} Berhasil)`;
    kpi1.font = { name: 'Calibri', bold: true, size: 11, color: { argb: 'FF004D40' } };
    kpi1.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: 'FFE0F2F1' } };
    kpi1.alignment = { vertical: 'middle', horizontal: 'center' };

    sheet1.mergeCells('E4:H4');
    const kpi2 = sheet1.getCell('E4');
    kpi2.value = `Total Produk Terjual: ${totalItems} Porsi`;
    kpi2.font = { name: 'Calibri', bold: true, size: 11, color: { argb: 'FF004D40' } };
    kpi2.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: 'FFE0F2F1' } };
    kpi2.alignment = { vertical: 'middle', horizontal: 'center' };

    sheet1.mergeCells('I4:L4');
    const kpi3 = sheet1.getCell('I4');
    kpi3.value = `Total Omzet: Rp ${totalSuccessNominal.toLocaleString('id-ID')}`;
    kpi3.font = { name: 'Calibri', bold: true, size: 11, color: { argb: 'FF004D40' } };
    kpi3.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: 'FFE0F2F1' } };
    kpi3.alignment = { vertical: 'middle', horizontal: 'center' };
    sheet1.getRow(4).height = 26;

    // Add thin border to KPI cells
    ['A4', 'E4', 'I4'].forEach(pos => {
      sheet1.getCell(pos).border = {
        top: { style: 'thin', color: { argb: 'FF80CBC4' } },
        bottom: { style: 'thin', color: { argb: 'FF80CBC4' } },
        left: { style: 'thin', color: { argb: 'FF80CBC4' } },
        right: { style: 'thin', color: { argb: 'FF80CBC4' } }
      };
    });

    // Row 5: Empty space
    sheet1.getRow(5).height = 10;

    // Row 6: Table Headers
    const headers = [
      'No',
      'No. Transaksi',
      'Tanggal & Waktu',
      'Pelanggan',
      'Stan / Kantin',
      'Produk / Menu',
      'Qty',
      'Harga Satuan',
      'Subtotal',
      'Total Transaksi',
      'Metode Bayar',
      'Status'
    ];
    const headerRow = sheet1.getRow(6);
    headerRow.values = headers;
    headerRow.height = 28;

    headerRow.eachCell((cell) => {
      cell.font = { name: 'Calibri', size: 11, bold: true, color: { argb: 'FFFFFFFF' } };
      cell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: 'FF006D66' } };
      cell.alignment = { vertical: 'middle', horizontal: 'center', wrapText: true };
      cell.border = {
        top: { style: 'medium', color: { argb: 'FF004D40' } },
        bottom: { style: 'medium', color: { argb: 'FF004D40' } },
        left: { style: 'thin', color: { argb: 'FFB2DFDB' } },
        right: { style: 'thin', color: { argb: 'FFB2DFDB' } }
      };
    });

    // Data rows
    let rowIndex = 7;
    for (let i = 0; i < rows.length; i++) {
      const r = rows[i];
      const row = sheet1.getRow(rowIndex);

      const d = r.created_at ? new Date(r.created_at) : new Date();
      const dateFormatted = d.toISOString().replace('T', ' ').substring(0, 19);

      const isSuccess = (r.status || '').toLowerCase() === 'success' || (r.status || '').toLowerCase() === 'paid';
      const isPending = (r.status || '').toLowerCase() === 'pending' || (r.status || '').toLowerCase() === 'sent';
      const statusLabel = isSuccess ? 'LUNAS' : isPending ? 'MENUNGGU' : (r.status || 'GAGAL').toUpperCase();

      row.values = [
        i + 1,
        r.token || '-',
        dateFormatted,
        r.customer_name || 'Pelanggan',
        r.stan_name || 'Kantin',
        r.product_name || '-',
        Number(r.quantity || 1),
        Number(r.price || 0),
        Number(r.subtotal || 0),
        Number(r.total || r.subtotal || 0),
        (r.payment_method || 'cash').toUpperCase(),
        statusLabel
      ];

      row.height = 22;

      // Zebra striping
      const isEven = i % 2 === 0;
      const zebraFill = isEven
        ? { type: 'pattern', pattern: 'solid', fgColor: { argb: 'FFFFFFFF' } }
        : { type: 'pattern', pattern: 'solid', fgColor: { argb: 'FFF9FAFB' } };

      row.eachCell({ includeEmpty: true }, (cell, colNumber) => {
        cell.font = { name: 'Calibri', size: 10 };
        cell.fill = zebraFill;
        cell.border = {
          top: { style: 'thin', color: { argb: 'FFE5E7EB' } },
          bottom: { style: 'thin', color: { argb: 'FFE5E7EB' } },
          left: { style: 'thin', color: { argb: 'FFE5E7EB' } },
          right: { style: 'thin', color: { argb: 'FFE5E7EB' } }
        };

        // Alignments & formats
        if (colNumber === 1) { // No
          cell.alignment = { vertical: 'middle', horizontal: 'center' };
        } else if (colNumber === 2) { // Token
          cell.alignment = { vertical: 'middle', horizontal: 'center' };
          cell.font = { name: 'Calibri', size: 10, bold: true };
        } else if (colNumber === 3) { // Date
          cell.alignment = { vertical: 'middle', horizontal: 'center' };
        } else if (colNumber === 4 || colNumber === 5 || colNumber === 6) { // Pelanggan, Stan, Produk
          cell.alignment = { vertical: 'middle', horizontal: 'left' };
        } else if (colNumber === 7) { // Qty
          cell.alignment = { vertical: 'middle', horizontal: 'right' };
          cell.numFmt = '#,##0';
        } else if (colNumber === 8 || colNumber === 9 || colNumber === 10) { // Harga, Subtotal, Total
          cell.alignment = { vertical: 'middle', horizontal: 'right' };
          cell.numFmt = '"Rp"#,##0';
        } else if (colNumber === 11) { // Metode bayar
          cell.alignment = { vertical: 'middle', horizontal: 'center' };
        } else if (colNumber === 12) { // Status
          cell.alignment = { vertical: 'middle', horizontal: 'center' };
          if (isSuccess) {
            cell.font = { bold: true, color: { argb: 'FF065F46' } };
            cell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: 'FFD1FAE5' } };
          } else if (isPending) {
            cell.font = { bold: true, color: { argb: 'FF92400E' } };
            cell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: 'FFFEF3C7' } };
          } else {
            cell.font = { bold: true, color: { argb: 'FF991B1B' } };
            cell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: 'FFFEE2E2' } };
          }
        }
      });

      rowIndex++;
    }

    // Bottom Total Row if rows exist
    if (rows.length > 0) {
      const bottomRow = sheet1.getRow(rowIndex);
      bottomRow.values = [
        '',
        '',
        '',
        '',
        'TOTAL KESELURUHAN',
        '',
        { formula: `SUM(G7:G${rowIndex - 1})` },
        '',
        { formula: `SUM(I7:I${rowIndex - 1})` },
        '',
        '',
        ''
      ];
      bottomRow.height = 26;
      bottomRow.eachCell((cell, colNumber) => {
        cell.font = { name: 'Calibri', size: 11, bold: true, color: { argb: 'FF004D40' } };
        cell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: 'FFE0F2F1' } };
        cell.border = {
          top: { style: 'medium', color: { argb: 'FF004D40' } },
          bottom: { style: 'double', color: { argb: 'FF004D40' } },
          left: { style: 'thin', color: { argb: 'FFB2DFDB' } },
          right: { style: 'thin', color: { argb: 'FFB2DFDB' } }
        };
        if (colNumber === 7) {
          cell.alignment = { vertical: 'middle', horizontal: 'right' };
          cell.numFmt = '#,##0';
        } else if (colNumber === 9) {
          cell.alignment = { vertical: 'middle', horizontal: 'right' };
          cell.numFmt = '"Rp"#,##0';
        } else {
          cell.alignment = { vertical: 'middle', horizontal: 'center' };
        }
      });
    }

    // ----------------------------------------------------
    // SHEET 2: REKAPITULASI & STATISTIK
    // ----------------------------------------------------
    const sheet2 = workbook.addWorksheet('Rekap Penjualan', {
      views: [{ showGridLines: true }]
    });

    sheet2.columns = [
      { key: 'col1', width: 6 },
      { key: 'col2', width: 28 },
      { key: 'col3', width: 16 },
      { key: 'col4', width: 20 },
      { key: 'col5', width: 18 }
    ];

    // Sheet 2 Title
    sheet2.mergeCells('A1:E1');
    const s2Title = sheet2.getCell('A1');
    s2Title.value = 'REKAPITULASI PENJUALAN PER KANTIN / STAN';
    s2Title.font = { name: 'Calibri', size: 14, bold: true, color: { argb: 'FFFFFFFF' } };
    s2Title.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: 'FF006D66' } };
    s2Title.alignment = { vertical: 'middle', horizontal: 'center' };
    sheet2.getRow(1).height = 32;

    // Subtitle
    sheet2.mergeCells('A2:E2');
    const s2Sub = sheet2.getCell('A2');
    s2Sub.value = `Ringkasan performa stan & metode pembayaran per ${nowStr}`;
    s2Sub.font = { name: 'Calibri', size: 10, italic: true, color: { argb: 'FFE6F4F1' } };
    s2Sub.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: 'FF0E4D48' } };
    s2Sub.alignment = { vertical: 'middle', horizontal: 'center' };
    sheet2.getRow(2).height = 20;

    sheet2.getRow(3).height = 10;

    // Table 1 Header: Rekap Stan
    const s2H1 = sheet2.getRow(4);
    s2H1.values = ['No', 'Nama Stan / Kantin', 'Porsi Terjual', 'Total Omzet', 'Porsi %'];
    s2H1.height = 24;
    s2H1.eachCell(cell => {
      cell.font = { name: 'Calibri', size: 10, bold: true, color: { argb: 'FFFFFFFF' } };
      cell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: 'FF006D66' } };
      cell.alignment = { vertical: 'middle', horizontal: 'center' };
    });

    // Group by Stan
    const stanMap = {};
    for (const r of rows) {
      const sName = r.stan_name || 'Kantin Tanpa Nama';
      if (!stanMap[sName]) {
        stanMap[sName] = { porsi: 0, omzet: 0 };
      }
      stanMap[sName].porsi += Number(r.quantity || 0);
      const isSuccess = (r.status || '').toLowerCase() === 'success' || (r.status || '').toLowerCase() === 'paid';
      if (isSuccess) {
        stanMap[sName].omzet += Number(r.subtotal || 0);
      }
    }

    let s2RowIndex = 5;
    let stanIdx = 1;
    for (const [stanName, data] of Object.entries(stanMap)) {
      const row = sheet2.getRow(s2RowIndex);
      const pct = totalSuccessNominal > 0 ? (data.omzet / totalSuccessNominal) : 0;
      row.values = [
        stanIdx++,
        stanName,
        data.porsi,
        data.omzet,
        pct
      ];
      row.height = 20;
      row.eachCell((cell, colNumber) => {
        cell.font = { name: 'Calibri', size: 10 };
        cell.border = {
          top: { style: 'thin', color: { argb: 'FFE5E7EB' } },
          bottom: { style: 'thin', color: { argb: 'FFE5E7EB' } },
          left: { style: 'thin', color: { argb: 'FFE5E7EB' } },
          right: { style: 'thin', color: { argb: 'FFE5E7EB' } }
        };
        if (colNumber === 1) cell.alignment = { vertical: 'middle', horizontal: 'center' };
        if (colNumber === 2) cell.alignment = { vertical: 'middle', horizontal: 'left' };
        if (colNumber === 3) { cell.alignment = { vertical: 'middle', horizontal: 'right' }; cell.numFmt = '#,##0'; }
        if (colNumber === 4) { cell.alignment = { vertical: 'middle', horizontal: 'right' }; cell.numFmt = '"Rp"#,##0'; }
        if (colNumber === 5) { cell.alignment = { vertical: 'middle', horizontal: 'right' }; cell.numFmt = '0.0%'; }
      });
      s2RowIndex++;
    }

    // Spacer
    s2RowIndex += 2;

    // Table 2 Header: Rekap Metode Pembayaran
    sheet2.mergeCells(`A${s2RowIndex}:E${s2RowIndex}`);
    const payTitle = sheet2.getCell(`A${s2RowIndex}`);
    payTitle.value = 'REKAPITULASI METODE PEMBAYARAN';
    payTitle.font = { name: 'Calibri', size: 12, bold: true, color: { argb: 'FF004D40' } };
    payTitle.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: 'FFE0F2F1' } };
    payTitle.alignment = { vertical: 'middle', horizontal: 'center' };
    sheet2.getRow(s2RowIndex).height = 24;
    s2RowIndex++;

    const s2H2 = sheet2.getRow(s2RowIndex);
    s2H2.values = ['No', 'Metode Pembayaran', 'Frekuensi', 'Total Nominal', 'Porsi %'];
    s2H2.height = 24;
    s2H2.eachCell(cell => {
      cell.font = { name: 'Calibri', size: 10, bold: true, color: { argb: 'FFFFFFFF' } };
      cell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: 'FF006D66' } };
      cell.alignment = { vertical: 'middle', horizontal: 'center' };
    });
    s2RowIndex++;

    // Group by Payment Method (from unique transactions)
    const payMap = {};
    const seenTokens = new Set();
    for (const r of rows) {
      if (seenTokens.has(r.token)) continue;
      seenTokens.add(r.token);
      const method = (r.payment_method || 'cash').toUpperCase();
      if (!payMap[method]) {
        payMap[method] = { count: 0, nominal: 0 };
      }
      payMap[method].count += 1;
      const isSuccess = (r.status || '').toLowerCase() === 'success' || (r.status || '').toLowerCase() === 'paid';
      if (isSuccess) {
        payMap[method].nominal += Number(r.total || 0);
      }
    }

    let payIdx = 1;
    for (const [method, data] of Object.entries(payMap)) {
      const row = sheet2.getRow(s2RowIndex);
      const pct = totalSuccessNominal > 0 ? (data.nominal / totalSuccessNominal) : 0;
      row.values = [
        payIdx++,
        method,
        data.count,
        data.nominal,
        pct
      ];
      row.height = 20;
      row.eachCell((cell, colNumber) => {
        cell.font = { name: 'Calibri', size: 10 };
        cell.border = {
          top: { style: 'thin', color: { argb: 'FFE5E7EB' } },
          bottom: { style: 'thin', color: { argb: 'FFE5E7EB' } },
          left: { style: 'thin', color: { argb: 'FFE5E7EB' } },
          right: { style: 'thin', color: { argb: 'FFE5E7EB' } }
        };
        if (colNumber === 1) cell.alignment = { vertical: 'middle', horizontal: 'center' };
        if (colNumber === 2) cell.alignment = { vertical: 'middle', horizontal: 'left' };
        if (colNumber === 3) { cell.alignment = { vertical: 'middle', horizontal: 'right' }; cell.numFmt = '#,##0'; }
        if (colNumber === 4) { cell.alignment = { vertical: 'middle', horizontal: 'right' }; cell.numFmt = '"Rp"#,##0'; }
        if (colNumber === 5) { cell.alignment = { vertical: 'middle', horizontal: 'right' }; cell.numFmt = '0.0%'; }
      });
      s2RowIndex++;
    }

    // ----------------------------------------------------
    // SHEET 3+: SHEET TERPISAH PER MASING-MASING KANTIN / STAN
    // ----------------------------------------------------
    const usedSheetNames = new Set(['laporan transaksi', 'rekap penjualan']);

    // Kelompokkan data transaksi berdasarkan stan
    const stanRowsMap = {};
    for (const r of rows) {
      const sName = r.stan_name || 'Kantin Tanpa Nama';
      if (!stanRowsMap[sName]) {
        stanRowsMap[sName] = [];
      }
      stanRowsMap[sName].push(r);
    }

    for (const [stanName, stanRows] of Object.entries(stanRowsMap)) {
      // Sanitasi nama sheet (Excel max 31 karakter, tidak boleh mengandung karakter terlarang)
      let cleanName = (stanName || 'Stan')
        .replace(/[\\/?*:[\]]/g, '')
        .trim();
      let sheetTitle = `Stan - ${cleanName}`;
      if (sheetTitle.length > 31) {
        sheetTitle = sheetTitle.substring(0, 31).trim();
      }

      let uniqueTitle = sheetTitle;
      let counter = 1;
      while (usedSheetNames.has(uniqueTitle.toLowerCase())) {
        const suffix = ` (${counter})`;
        uniqueTitle = sheetTitle.substring(0, 31 - suffix.length) + suffix;
        counter++;
      }
      usedSheetNames.add(uniqueTitle.toLowerCase());

      const stanSheet = workbook.addWorksheet(uniqueTitle, {
        views: [{ showGridLines: true, state: 'frozen', ySplit: 6 }]
      });

      // Setup kolom
      stanSheet.columns = [
        { key: 'no', width: 6 },
        { key: 'token', width: 22 },
        { key: 'date', width: 20 },
        { key: 'customer', width: 18 },
        { key: 'product', width: 26 },
        { key: 'qty', width: 10 },
        { key: 'price', width: 16 },
        { key: 'subtotal', width: 16 },
        { key: 'payment_method', width: 16 },
        { key: 'status', width: 14 }
      ];

      // Row 1: Banner Header Stan
      stanSheet.mergeCells('A1:J1');
      const sTitleCell = stanSheet.getCell('A1');
      sTitleCell.value = `REKAPAN PENJUALAN — ${stanName.toUpperCase()}`;
      sTitleCell.font = { name: 'Calibri', size: 15, bold: true, color: { argb: 'FFFFFFFF' } };
      sTitleCell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: 'FF006D66' } };
      sTitleCell.alignment = { vertical: 'middle', horizontal: 'center' };
      stanSheet.getRow(1).height = 34;

      // Row 2: Subtitle
      stanSheet.mergeCells('A2:J2');
      const sSubCell = stanSheet.getCell('A2');
      sSubCell.value = `Laporan Khusus Mitra Stan: ${stanName} | Dicetak: ${nowStr} WIB`;
      sSubCell.font = { name: 'Calibri', size: 10, italic: true, color: { argb: 'FFE6F4F1' } };
      sSubCell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: 'FF0E4D48' } };
      sSubCell.alignment = { vertical: 'middle', horizontal: 'center' };
      stanSheet.getRow(2).height = 22;

      // Row 3: Blank separator
      stanSheet.getRow(3).height = 8;

      // Hitung KPI Khusus Stan Ini
      let stanTotalQty = 0;
      let stanTotalOmzet = 0;
      const stanTrxTokens = new Set(stanRows.map(r => r.token));
      const stanSuccessTokens = new Set(
        stanRows
          .filter(r => (r.status || '').toLowerCase() === 'success' || (r.status || '').toLowerCase() === 'paid')
          .map(r => r.token)
      );

      for (const r of stanRows) {
        stanTotalQty += Number(r.quantity || 0);
        const isSuccess = (r.status || '').toLowerCase() === 'success' || (r.status || '').toLowerCase() === 'paid';
        if (isSuccess) {
          stanTotalOmzet += Number(r.subtotal || 0);
        }
      }

      // Row 4: KPI Summary Card Stan
      stanSheet.mergeCells('A4:C4');
      const stKpi1 = stanSheet.getCell('A4');
      stKpi1.value = `Total Pesanan: ${stanTrxTokens.size} (${stanSuccessTokens.size} Lunas)`;
      stKpi1.font = { name: 'Calibri', bold: true, size: 11, color: { argb: 'FF004D40' } };
      stKpi1.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: 'FFE0F2F1' } };
      stKpi1.alignment = { vertical: 'middle', horizontal: 'center' };

      stanSheet.mergeCells('D4:F4');
      const stKpi2 = stanSheet.getCell('D4');
      stKpi2.value = `Menu Terjual: ${stanTotalQty} Porsi`;
      stKpi2.font = { name: 'Calibri', bold: true, size: 11, color: { argb: 'FF004D40' } };
      stKpi2.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: 'FFE0F2F1' } };
      stKpi2.alignment = { vertical: 'middle', horizontal: 'center' };

      stanSheet.mergeCells('G4:J4');
      const stKpi3 = stanSheet.getCell('G4');
      stKpi3.value = `Total Omzet Lunas: Rp ${stanTotalOmzet.toLocaleString('id-ID')}`;
      stKpi3.font = { name: 'Calibri', bold: true, size: 11, color: { argb: 'FF004D40' } };
      stKpi3.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: 'FFE0F2F1' } };
      stKpi3.alignment = { vertical: 'middle', horizontal: 'center' };
      stanSheet.getRow(4).height = 26;

      ['A4', 'D4', 'G4'].forEach(pos => {
        stanSheet.getCell(pos).border = {
          top: { style: 'thin', color: { argb: 'FF80CBC4' } },
          bottom: { style: 'thin', color: { argb: 'FF80CBC4' } },
          left: { style: 'thin', color: { argb: 'FF80CBC4' } },
          right: { style: 'thin', color: { argb: 'FF80CBC4' } }
        };
      });

      // Row 5: Empty space
      stanSheet.getRow(5).height = 10;

      // Row 6: Table Headers
      const stanHeaders = [
        'No',
        'No. Transaksi',
        'Tanggal & Waktu',
        'Pelanggan',
        'Produk / Menu',
        'Qty',
        'Harga Satuan',
        'Subtotal',
        'Metode Bayar',
        'Status'
      ];
      const sHeaderRow = stanSheet.getRow(6);
      sHeaderRow.values = stanHeaders;
      sHeaderRow.height = 26;

      sHeaderRow.eachCell((cell) => {
        cell.font = { name: 'Calibri', size: 10.5, bold: true, color: { argb: 'FFFFFFFF' } };
        cell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: 'FF006D66' } };
        cell.alignment = { vertical: 'middle', horizontal: 'center' };
        cell.border = {
          top: { style: 'medium', color: { argb: 'FF004D40' } },
          bottom: { style: 'medium', color: { argb: 'FF004D40' } },
          left: { style: 'thin', color: { argb: 'FFB2DFDB' } },
          right: { style: 'thin', color: { argb: 'FFB2DFDB' } }
        };
      });

      // Baris Data Transaksi Stan Ini
      let sRowIdx = 7;
      for (let i = 0; i < stanRows.length; i++) {
        const r = stanRows[i];
        const row = stanSheet.getRow(sRowIdx);

        const d = r.created_at ? new Date(r.created_at) : new Date();
        const dateFormatted = d.toISOString().replace('T', ' ').substring(0, 19);

        const isSuccess = (r.status || '').toLowerCase() === 'success' || (r.status || '').toLowerCase() === 'paid';
        const isPending = (r.status || '').toLowerCase() === 'pending' || (r.status || '').toLowerCase() === 'sent';
        const statusLabel = isSuccess ? 'LUNAS' : isPending ? 'MENUNGGU' : (r.status || 'GAGAL').toUpperCase();

        row.values = [
          i + 1,
          r.token || '-',
          dateFormatted,
          r.customer_name || 'Pelanggan',
          r.product_name || '-',
          Number(r.quantity || 1),
          Number(r.price || 0),
          Number(r.subtotal || 0),
          (r.payment_method || 'cash').toUpperCase(),
          statusLabel
        ];

        row.height = 20;

        const isEven = i % 2 === 0;
        const zebraFill = isEven
          ? { type: 'pattern', pattern: 'solid', fgColor: { argb: 'FFFFFFFF' } }
          : { type: 'pattern', pattern: 'solid', fgColor: { argb: 'FFF9FAFB' } };

        row.eachCell({ includeEmpty: true }, (cell, colNumber) => {
          cell.font = { name: 'Calibri', size: 10 };
          cell.fill = zebraFill;
          cell.border = {
            top: { style: 'thin', color: { argb: 'FFE5E7EB' } },
            bottom: { style: 'thin', color: { argb: 'FFE5E7EB' } },
            left: { style: 'thin', color: { argb: 'FFE5E7EB' } },
            right: { style: 'thin', color: { argb: 'FFE5E7EB' } }
          };

          if (colNumber === 1) { // No
            cell.alignment = { vertical: 'middle', horizontal: 'center' };
          } else if (colNumber === 2) { // Token
            cell.alignment = { vertical: 'middle', horizontal: 'center' };
            cell.font = { name: 'Calibri', size: 10, bold: true };
          } else if (colNumber === 3) { // Date
            cell.alignment = { vertical: 'middle', horizontal: 'center' };
          } else if (colNumber === 4 || colNumber === 5) { // Pelanggan, Menu
            cell.alignment = { vertical: 'middle', horizontal: 'left' };
          } else if (colNumber === 6) { // Qty
            cell.alignment = { vertical: 'middle', horizontal: 'right' };
            cell.numFmt = '#,##0';
          } else if (colNumber === 7 || colNumber === 8) { // Harga, Subtotal
            cell.alignment = { vertical: 'middle', horizontal: 'right' };
            cell.numFmt = '"Rp"#,##0';
          } else if (colNumber === 9) { // Metode bayar
            cell.alignment = { vertical: 'middle', horizontal: 'center' };
          } else if (colNumber === 10) { // Status
            cell.alignment = { vertical: 'middle', horizontal: 'center' };
            if (isSuccess) {
              cell.font = { bold: true, color: { argb: 'FF065F46' } };
              cell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: 'FFD1FAE5' } };
            } else if (isPending) {
              cell.font = { bold: true, color: { argb: 'FF92400E' } };
              cell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: 'FFFEF3C7' } };
            } else {
              cell.font = { bold: true, color: { argb: 'FF991B1B' } };
              cell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: 'FFFEE2E2' } };
            }
          }
        });

        sRowIdx++;
      }

      // Baris Total Bawah Stan
      if (stanRows.length > 0) {
        const bottomRow = stanSheet.getRow(sRowIdx);
        bottomRow.values = [
          '',
          '',
          '',
          '',
          `TOTAL ${stanName.toUpperCase()}`,
          { formula: `SUM(F7:F${sRowIdx - 1})` },
          '',
          { formula: `SUM(H7:H${sRowIdx - 1})` },
          '',
          ''
        ];
        bottomRow.height = 24;
        bottomRow.eachCell((cell, colNumber) => {
          cell.font = { name: 'Calibri', size: 10.5, bold: true, color: { argb: 'FF004D40' } };
          cell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: 'FFE0F2F1' } };
          cell.border = {
            top: { style: 'medium', color: { argb: 'FF004D40' } },
            bottom: { style: 'double', color: { argb: 'FF004D40' } },
            left: { style: 'thin', color: { argb: 'FFB2DFDB' } },
            right: { style: 'thin', color: { argb: 'FFB2DFDB' } }
          };
          if (colNumber === 6) {
            cell.alignment = { vertical: 'middle', horizontal: 'right' };
            cell.numFmt = '#,##0';
          } else if (colNumber === 8) {
            cell.alignment = { vertical: 'middle', horizontal: 'right' };
            cell.numFmt = '"Rp"#,##0';
          } else {
            cell.alignment = { vertical: 'middle', horizontal: 'center' };
          }
        });
      }
    }

    return workbook;
  }
}

module.exports = ExcelService;

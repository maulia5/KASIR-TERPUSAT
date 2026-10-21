const pool = require('./database/db');
const Disbursement = require('./models/disbursement');

async function runDisbursementTests() {
  console.log('=== MEMULAI TEST INTEGRASI DISBURSEMENT & AUTO-SETTLEMENT ===');

  try {
    // 1. Menguji Matriks Rekonsiliasi Kasir Pusat
    console.log('1. Menguji Disbursement.getReconciliationMatrix()...');
    const matrix = await Disbursement.getReconciliationMatrix();
    console.log('-> Total Uang Masuk Kasir:', matrix.total_cashier_in);
    console.log('-> Total Omzet Mitra Stan:', matrix.total_stan_gross);
    console.log('-> Total Komisi Platform (Bagi Hasil):', matrix.total_commission);
    console.log('-> Total Net Hak Stan:', matrix.total_net_due);
    console.log('-> Selisih (Discrepancy):', matrix.discrepancy);
    console.log('-> Apakah Pembukuan Seimbang (is_balanced):', matrix.is_balanced);

    if (!matrix.is_balanced) {
      throw new Error(`Matriks pembukuan tidak seimbang! Selisih: ${matrix.discrepancy}`);
    }
    console.log('-> PASS: Matriks rekonsiliasi kasir pusat seimbang 100% (Zero Discrepancy)!');

    // 2. Menguji Detail Stan 1
    console.log('\n2. Menguji Disbursement.getStanDisbursementDetail(1)...');
    const stanDetail = await Disbursement.getStanDisbursementDetail(1);
    console.log('-> Stan:', stanDetail.stan_name);
    console.log('-> Rekening:', `${stanDetail.account.bank_name} ${stanDetail.account.account_number}`);
    console.log('-> Saldo Belum Dicairkan (Gross):', stanDetail.financials.unsettled_gross);
    console.log('-> Komisi Platform (5%):', stanDetail.financials.unsettled_commission);
    console.log('-> Hak Bersih Siap Cair (Net):', stanDetail.financials.unsettled_net);

    // 3. Menguji Eksekusi Pencairan Dana (Disbursement)
    if (stanDetail.financials.can_disburse) {
      console.log('\n3. Menguji eksekusi pencairan dana stan 1...');
      const dsbResult = await Disbursement.executeDisbursement({
        stanId: 1,
        paymentReference: 'TEST-REF-BCA-998811',
        transferMethod: 'transfer_bank',
        notes: 'Uji integrasi pencairan otomatis',
        disbursedBy: 2 // admin
      });
      console.log('-> Pencairan Sukses!');
      console.log('   Kode:', dsbResult.disbursement_code);
      console.log('   Gross:', dsbResult.gross_amount);
      console.log('   Komisi Kasir:', dsbResult.commission_amount);
      console.log('   Net Ditransfer:', dsbResult.net_amount);
      console.log('   No Ref:', dsbResult.payment_reference);
      console.log('   Jumlah Item Ditautkan:', dsbResult.items_count);

      // Verifikasi saldo stan 1 setelah dicairkan
      const updatedStan = await Disbursement.getStanDisbursementDetail(1);
      console.log('-> Saldo unsettled stan 1 setelah pencairan:', updatedStan.financials.unsettled_net);
      console.log('-> Total yang sudah dicairkan (disbursed net):', updatedStan.financials.disbursed_net);

      if (updatedStan.financials.unsettled_net !== 0) {
        throw new Error('Saldo unsettled harus 0 setelah dicairkan penuh!');
      }
      console.log('-> PASS: Saldo unsettled berhasil menjadi 0 dan tercatat sebagai disbursed!');
    } else {
      console.log('\n3. Stan 1 tidak memiliki saldo unsettled (sudah pernah dicairkan).');
    }

    // 4. Menguji Riwayat Pencairan
    console.log('\n4. Menguji Disbursement.getHistory()...');
    const history = await Disbursement.getHistory();
    console.log(`-> Berhasil mengambil riwayat pencairan: ${history.length} transaksi.`);
    if (history.length > 0) {
      console.log('   Transaksi terakhir:', {
        code: history[0].disbursement_code,
        stan: history[0].stan_name,
        net: history[0].net_amount,
        bank: history[0].bank_name,
        ref: history[0].payment_reference
      });
    }

    // 5. Menguji Simpan / Update Rekening Stan
    console.log('\n5. Menguji Disbursement.upsertAccount()...');
    await Disbursement.upsertAccount({
      userId: 1,
      bankName: 'BCA',
      accountNumber: '8720192831',
      accountName: 'Kantin Bu Siti Resmi',
      commissionRate: 5.0
    });
    const acc = await Disbursement.getAccount(1);
    console.log('-> Rekening tersimpan:', `${acc.bank_name} ${acc.account_number} a/n ${acc.account_name} (${acc.commission_rate}%)`);

    console.log('\n=== SEMUA PENGUJIAN DISBURSEMENT & AUTO-SETTLEMENT SUKSES 100%! ===');
  } catch (err) {
    console.error('Pengujian gagal:', err);
    process.exit(1);
  } finally {
    process.exit(0);
  }
}

runDisbursementTests();

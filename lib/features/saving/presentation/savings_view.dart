import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:klip/core/services/savings_service.dart';
import 'package:klip/core/stellar/stellar_provider.dart';
import 'package:klip/gen/assets.gen.dart';
import 'package:klip/gen/colors.gen.dart';
import 'package:klip/shared/style/text_style.dart';
import 'package:klip/shared/widget/klip_app_bar.dart';
import 'package:klip/shared/widget/liquid_glass_texture.dart';

class SavingsView extends ConsumerWidget {
  const SavingsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savingsKeypairAsync = ref.watch(savingsKeypairProvider);
    final address = savingsKeypairAsync.when(
      data: (kp) {
        final id = kp.accountId;
        return '${id.substring(0, 6)}...${id.substring(id.length - 6)}';
      },
      loading: () => 'Loading...',
      error: (_, __) => 'Error',
    );

    return Scaffold(
      appBar: klipsAppBar(),
      body: Padding(
        padding:
            const EdgeInsets.symmetric(horizontal: 18) +
            const EdgeInsets.only(top: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            // ~ Top box texture
            LiquidGlassTexture(
              backgroundColor: ColorName.greenBackground.withValues(alpha: .3),
              width: double.infinity,
              height: 349.h,
              child: Padding(
                padding: EdgeInsets.only(top: 20.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // ~ Wallet address
                    GestureDetector(
                      onTap: () {
                        final full = savingsKeypairAsync.value?.accountId;
                        if (full != null) {
                          Clipboard.setData(ClipboardData(text: full));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Savings address copied'),
                              duration: Duration(seconds: 2),
                            ),
                          );
                        }
                      },
                      child: Row(
                        spacing: 10,
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Assets.svgIcons.walletIcon.svg(),
                          Text(address, style: AppTextStyle.m14),
                        ],
                      ),
                    ),

                    // ~ Saving Chart
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 8.h),
                      child: SizedBox(
                        width: double.infinity,
                        height: 150.h,
                        child: LineChart(
                          LineChartData(
                            gridData: const FlGridData(show: false),
                            titlesData: const FlTitlesData(show: false),
                            borderData: FlBorderData(show: false),
                            lineBarsData: [
                              LineChartBarData(
                                spots: const [
                                  FlSpot(0, 5),
                                  FlSpot(1, 15),
                                  FlSpot(2, 12),
                                  FlSpot(3, 28),
                                  FlSpot(4, 45),
                                  FlSpot(5, 60),
                                  FlSpot(6, 85),
                                ],
                                isCurved: true,
                                color: ColorName.checkLinear2,
                                barWidth: 3,
                                isStrokeCapRound: true,
                                dotData: const FlDotData(show: false),
                                belowBarData: BarAreaData(
                                  show: true,
                                  color: ColorName.checkLinear2.withValues(alpha: 0.25),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 10.h),

                    // ~ Saving Withdrawal button
                    SizedBox(
                      width: 275.w,
                      child: LiquidGlassButton(
                        width: 257.w,
                        onTap: () => _showWithdrawDialog(context, ref),
                        child: Row(
                          spacing: 10,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Assets.svgIcons.walletIcon.svg(),
                            Text(
                              "Withdrawal to Main Wallet",
                              style: AppTextStyle.sb16,
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: 28.h),

                    tag("Total Amount Locked", Color(0xFF551BF9)),
                    tag("Total amount Saved ", ColorName.checkLinear2),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 25),

            LiquidGlassTexture(
              backgroundColor: Color(0xFF8D5D33).withValues(alpha: .2),
              borderRadius: 8,
              width: 291.w,
              height: 60.h,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 10,
                ),
                child: Text(
                  "Stake up to \$2000 in your  Savings wallet to earn 0.3% of your stock",
                  style: AppTextStyle.m12,
                  textAlign: TextAlign.center,
                ),
              ),
            ),

            const SizedBox(height: 50),
            // TODO(5.2): replace with real data from transaction history provider
            _transctionBlock(false),
          ],
        ),
      ),
    );
  }

  Widget tag(String label, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 13,
      children: [
        Container(
          width: 17,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(100),
          ),
        ),
        Text(label),
      ],
    );
  }

  Widget _transctionBlock(bool withTransaction) {
    return !withTransaction
        ? Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 12,
            children: [
              Assets.svgIcons.waitingIcon.svg(),
              Text(
                "No Transactions Yet",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w300,
                ),
              ),
            ],
          )
        : Column(children: []);
  }

  void _showWithdrawDialog(BuildContext context, WidgetRef ref) {
    final amountController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1C2541),
          title: Text("Withdraw to Main Wallet", style: AppTextStyle.b16),
          content: TextField(
            controller: amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: AppTextStyle.r16.copyWith(color: Colors.white),
            decoration: InputDecoration(
              hintText: "Enter XLM amount",
              hintStyle: AppTextStyle.r14.copyWith(color: Colors.white54),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () async {
                final amountStr = amountController.text.trim();
                if (amountStr.isEmpty) return;

                Navigator.pop(ctx);
                try {
                  final savingsKeypair = await ref.read(savingsKeypairProvider.future);
                  final mainKeypair = await ref.read(walletKeypairProvider.future);
                  final service = ref.read(stellarServiceProvider);

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Processing withdrawal...')),
                  );

                  await service.sendPaymentFromKeyPair(
                    senderKeyPair: savingsKeypair,
                    destinationId: mainKeypair.accountId,
                    amount: amountStr,
                    memo: 'Savings Withdrawal',
                  );

                  ref.invalidate(savingsXlmBalanceProvider);
                  ref.invalidate(xlmBalanceProvider);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Successfully withdrew $amountStr XLM to Main Wallet')),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Withdrawal failed: ${e.toString()}')),
                  );
                }
              },
              child: const Text("Withdraw"),
            ),
          ],
        );
      },
    );
  }
}

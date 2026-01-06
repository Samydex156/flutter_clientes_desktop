import 'package:fluent_ui/fluent_ui.dart';
import 'package:community_charts_flutter/community_charts_flutter.dart'
    as charts;

class ReportesScreen extends StatelessWidget {
  const ReportesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ScaffoldPage(
      header: const PageHeader(title: Text('Panel de Análisis Nativo')),
      content: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Estadísticas de Gestión (Motor Nativo Flutter)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),

            // Tarjetas de resumen
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                _buildSummaryCard(
                  'Total Clientes',
                  '1,284',
                  FluentIcons.people,
                  Colors.blue,
                ),
                _buildSummaryCard(
                  'Nuevos (Mes)',
                  '+15%',
                  FluentIcons.add_friend,
                  Colors.green,
                ),
                _buildSummaryCard(
                  'Tasa Retención',
                  '94%',
                  FluentIcons.heart,
                  Colors.red,
                ),
              ],
            ),

            const SizedBox(height: 32),

            // Gráfico de Líneas - Crecimiento Mensual
            _buildChartContainer(
              title: 'Evolución de Registros',
              subtitle: 'Nuevos clientes captados por mes (2025)',
              height: 300,
              chart: charts.TimeSeriesChart(
                _createSampleDataTimeSeries(),
                animate: true,
                dateTimeFactory: const charts.LocalDateTimeFactory(),
                primaryMeasureAxis: const charts.NumericAxisSpec(
                  renderSpec: charts.GridlineRendererSpec(
                    labelStyle: charts.TextStyleSpec(fontSize: 10),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Gráfico de Barras - Segmentación
                Expanded(
                  child: _buildChartContainer(
                    title: 'Clientes por Categoría',
                    subtitle: 'Distribución por tipo de contrato',
                    height: 350,
                    chart: charts.BarChart(
                      _createSampleDataBar(),
                      animate: true,
                      barRendererDecorator: charts.BarLabelDecorator<String>(),
                      domainAxis: const charts.OrdinalAxisSpec(
                        renderSpec: charts.SmallTickRendererSpec(
                          labelRotation: 45,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 24),
                // Gráfico de Pastel - Distribución
                Expanded(
                  child: _buildChartContainer(
                    title: 'Distribución Geográfica',
                    subtitle: 'Presencia por región principal',
                    height: 350,
                    chart: charts.PieChart<String>(
                      _createSampleDataPie(),
                      animate: true,
                      defaultRenderer: charts.ArcRendererConfig(
                        arcWidth: 60,
                        arcRendererDecorators: [charts.ArcLabelDecorator()],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // --- Generación de Datos de Ejemplo ---

  List<charts.Series<TimeSeriesData, DateTime>> _createSampleDataTimeSeries() {
    final data = [
      TimeSeriesData(DateTime(2025, 1, 1), 50),
      TimeSeriesData(DateTime(2025, 2, 1), 85),
      TimeSeriesData(DateTime(2025, 3, 1), 60),
      TimeSeriesData(DateTime(2025, 4, 1), 120),
      TimeSeriesData(DateTime(2025, 5, 1), 145),
      TimeSeriesData(DateTime(2025, 6, 1), 190),
    ];

    return [
      charts.Series<TimeSeriesData, DateTime>(
        id: 'Registros',
        colorFn: (_, _) => charts.MaterialPalette.blue.shadeDefault,
        domainFn: (TimeSeriesData sales, _) => sales.time,
        measureFn: (TimeSeriesData sales, _) => sales.sales,
        data: data,
      ),
    ];
  }

  List<charts.Series<OrdinalData, String>> _createSampleDataBar() {
    final data = [
      OrdinalData('Premium', 450),
      OrdinalData('Standard', 630),
      OrdinalData('Enterprise', 204),
    ];

    return [
      charts.Series<OrdinalData, String>(
        id: 'Categorias',
        colorFn: (OrdinalData series, _) {
          switch (series.domain) {
            case 'Premium':
              return charts.MaterialPalette.indigo.shadeDefault;
            case 'Standard':
              return charts.MaterialPalette.gray.shadeDefault;
            default:
              return charts.MaterialPalette.blue.shadeDefault;
          }
        },
        domainFn: (OrdinalData sales, _) => sales.domain,
        measureFn: (OrdinalData sales, _) => sales.measure,
        data: data,
        labelAccessorFn: (OrdinalData sales, _) => '${sales.measure}',
      ),
    ];
  }

  List<charts.Series<OrdinalData, String>> _createSampleDataPie() {
    final data = [
      OrdinalData('Norte', 40),
      OrdinalData('Sur', 30),
      OrdinalData('Este', 20),
      OrdinalData('Oeste', 10),
    ];

    return [
      charts.Series<OrdinalData, String>(
        id: 'Regiones',
        domainFn: (OrdinalData sales, _) => sales.domain,
        measureFn: (OrdinalData sales, _) => sales.measure,
        data: data,
        labelAccessorFn: (OrdinalData row, _) =>
            '${row.domain}: ${row.measure}%',
      ),
    ];
  }

  // --- Componentes de Interfaz ---

  Widget _buildSummaryCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: Container(
        width: 200,
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(fontSize: 13, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartContainer({
    required String title,
    required String subtitle,
    required double height,
    required Widget chart,
  }) {
    return Card(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 13, color: Colors.grey),
          ),
          const SizedBox(height: 24),
          SizedBox(height: height, child: chart),
        ],
      ),
    );
  }
}

class TimeSeriesData {
  final DateTime time;
  final int sales;
  TimeSeriesData(this.time, this.sales);
}

class OrdinalData {
  final String domain;
  final int measure;
  OrdinalData(this.domain, this.measure);
}

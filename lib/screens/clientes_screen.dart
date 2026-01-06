import 'package:flutter/material.dart' as m;
import 'package:fluent_ui/fluent_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:data_table_2/data_table_2.dart';
import 'dart:async';
import '../models/cliente.dart';
import '../dialogs/add_cliente_dialog.dart';
import 'reportes_screen.dart';

class ClientesScreen extends StatefulWidget {
  const ClientesScreen({super.key});

  @override
  State<ClientesScreen> createState() => _ClientesScreenState();
}

class _ClientesScreenState extends State<ClientesScreen> {
  final SupabaseClient supabase = Supabase.instance.client;
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  int _rowsPerPage = m.PaginatedDataTable.defaultRowsPerPage;
  late ClientesDataSource _dataSource;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _dataSource = ClientesDataSource(supabase: supabase);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _dataSource.updateSearch(query);
    });
  }

  @override
  Widget build(BuildContext context) {
    return NavigationView(
      appBar: const NavigationAppBar(
        automaticallyImplyLeading: false,
        title: Text('Sistema de Clientes - Enterprise Edition'),
      ),
      pane: NavigationPane(
        selected: _currentIndex,
        onChanged: (i) => setState(() => _currentIndex = i),
        displayMode: PaneDisplayMode.compact,
        items: [
          PaneItem(
            icon: const Icon(FluentIcons.people),
            title: const Text('Clientes'),
            body: _buildClientesPage(),
          ),
          PaneItem(
            icon: const Icon(FluentIcons.analytics_report),
            title: const Text('Reportes'),
            body: const ReportesScreen(),
          ),
        ],
        footerItems: [
          PaneItem(
            icon: const Icon(FluentIcons.settings),
            title: const Text('Configuración'),
            body: const Center(child: Text('Configuración')),
          ),
        ],
      ),
    );
  }

  Widget _buildClientesPage() {
    return ScaffoldPage(
      header: PageHeader(
        title: const Text('Directorio de Clientes'),
        commandBar: CommandBar(
          mainAxisAlignment: MainAxisAlignment.end,
          primaryItems: [
            CommandBarButton(
              icon: const Icon(FluentIcons.add),
              label: const Text('Nuevo Cliente'),
              onPressed: () async {
                final result = await showDialog<bool>(
                  context: context,
                  builder: (context) => const AddClienteDialog(),
                );

                if (result == true) {
                  _dataSource.refreshDatasource();
                  if (mounted) {
                    displayInfoBar(
                      context,
                      builder: (context, close) => InfoBar(
                        title: const Text('Éxito'),
                        content: const Text('Cliente registrado correctamente'),
                        severity: InfoBarSeverity.success,
                      ),
                    );
                  }
                }
              },
            ),
            CommandBarButton(
              icon: const Icon(FluentIcons.refresh),
              label: const Text('Actualizar'),
              onPressed: () => _dataSource.refreshDatasource(),
            ),
          ],
        ),
      ),
      content: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Buscador Estilo Fluent
            SizedBox(
              width: 400,
              child: TextBox(
                controller: _searchController,
                placeholder: 'Buscar por nombre o apellido...',
                prefix: const Padding(
                  padding: EdgeInsets.only(left: 8.0),
                  child: Icon(FluentIcons.search),
                ),
                onChanged: _onSearchChanged,
                suffix: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(FluentIcons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _onSearchChanged('');
                          setState(() {});
                        },
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 20),

            // Contenedor de la Tabla con contexto Material
            Expanded(
              child: Card(
                child: m.Material(
                  color: Colors.transparent,
                  child: AsyncPaginatedDataTable2(
                    columnSpacing: 12,
                    horizontalMargin: 12,
                    minWidth: 800,
                    rowsPerPage: _rowsPerPage,
                    onRowsPerPageChanged: (value) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) {
                          setState(() {
                            _rowsPerPage = value!;
                          });
                        }
                      });
                    },
                    source: _dataSource,
                    headingRowColor: m.WidgetStateProperty.all(
                      m.Colors.grey.withAlpha(12),
                    ),
                    headingTextStyle: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                    columns: const [
                      DataColumn2(
                        label: Text('ID'),
                        size: ColumnSize.S,
                        fixedWidth: 70,
                      ),
                      DataColumn2(
                        label: Text('Nombre Completo'),
                        size: ColumnSize.L,
                      ),
                      DataColumn2(label: Text('Teléfono'), size: ColumnSize.M),
                      DataColumn2(
                        label: Text('Fecha Registro'),
                        size: ColumnSize.M,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ClientesDataSource extends AsyncDataTableSource {
  final SupabaseClient supabase;
  String _searchQuery = '';

  ClientesDataSource({required this.supabase});

  void updateSearch(String query) {
    _searchQuery = query;
    refreshDatasource();
  }

  @override
  Future<AsyncRowsResponse> getRows(int startIndex, int count) async {
    try {
      final from = startIndex;
      final to = startIndex + count - 1;

      var query = supabase.from('clientes').select();

      if (_searchQuery.trim().isNotEmpty) {
        final words = _searchQuery.trim().split(' ').where((w) => w.isNotEmpty);
        for (var word in words) {
          final filter =
              'nombre_cliente.ilike.%$word%,'
              'apellido_paterno_cliente.ilike.%$word%,'
              'apellido_materno_cliente.ilike.%$word%';
          query = query.or(filter);
        }
      }

      final response = await query
          .order('cod_cliente', ascending: false)
          .range(from, to)
          .count(CountOption.exact);

      final List<dynamic> data = response.data;
      final int totalCount = response.count;

      final rows = data.map((item) {
        final cliente = Cliente.fromJson(item);
        return DataRow2(
          key: ValueKey(cliente.codCliente),
          cells: [
            m.DataCell(Text('#${cliente.codCliente}')),
            m.DataCell(Text(cliente.nombreCompleto)),
            m.DataCell(Text(cliente.telefonoCliente ?? '-')),
            m.DataCell(
              Text(
                cliente.fechaRegistroCliente != null
                    ? "${cliente.fechaRegistroCliente!.day}/${cliente.fechaRegistroCliente!.month}/${cliente.fechaRegistroCliente!.year}"
                    : '-',
              ),
            ),
          ],
        );
      }).toList();

      return AsyncRowsResponse(totalCount, rows);
    } catch (e) {
      debugPrint('Error en DataSource: $e');
      rethrow;
    }
  }
}

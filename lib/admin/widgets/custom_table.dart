import 'package:flutter/material.dart';
import '../theme/admin_colors.dart';
import '../theme/admin_textstyle.dart';

class CustomTable extends StatelessWidget {
  final List<String> headers;
  final List<DataRow> rows;
  final String title;
  final List<Widget>? actions;

  const CustomTable({
    super.key,
    required this.headers,
    required this.rows,
    required this.title,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AdminColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: AdminTextStyle.subheadline),
                if (actions != null) Row(children: actions!),
              ],
            ),
          ),
          const Divider(height: 1, color: AdminColors.background),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(
                AdminColors.background.withOpacity(0.5),
              ),
              columns: headers
                  .map(
                    (h) => DataColumn(
                      label: Text(
                        h.toUpperCase(),
                        style: AdminTextStyle.tableHeader,
                      ),
                    ),
                  )
                  .toList(),
              rows: rows,
            ),
          ),
        ],
      ),
    );
  }
}

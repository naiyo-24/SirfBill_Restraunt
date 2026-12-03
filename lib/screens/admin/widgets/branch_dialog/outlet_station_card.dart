import 'package:flutter/material.dart';

class OutletStationCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String activeUser;
  final String activePass;
  final Color cardBg;
  final Color borderColor;
  final Color textColor;
  final Color subtitleColor;
  final bool isDark;
  final bool isMobile;
  final void Function(String text, String label) onCopy;
  final VoidCallback onEdit;

  const OutletStationCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.activeUser,
    required this.activePass,
    required this.cardBg,
    required this.borderColor,
    required this.textColor,
    required this.subtitleColor,
    required this.isDark,
    required this.isMobile,
    required this.onCopy,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final iconBox = Container(
      padding: EdgeInsets.all(isMobile ? 8 : 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: color, size: isMobile ? 20 : 22),
    );

    final headerText = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        Text(
          subtitle,
          style: TextStyle(fontSize: 11, color: subtitleColor),
        ),
      ],
    );

    final credentialsWrap = Wrap(
      spacing: 8,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _buildCredentialPill(
          label: 'User ID: ',
          value: activeUser,
          copyLabel: 'User ID',
        ),
        _buildCredentialPill(
          label: 'Password: ',
          value: activePass,
          copyLabel: 'Password',
        ),
      ],
    );

    final editButton = OutlinedButton.icon(
      onPressed: onEdit,
      icon: const Icon(Icons.edit_rounded, size: 14),
      label: const Text('Change', style: TextStyle(fontSize: 12)),
      style: OutlinedButton.styleFrom(
        foregroundColor: const Color(0xFF6366F1),
        side: const BorderSide(color: Color(0xFF6366F1)),
        padding: EdgeInsets.symmetric(horizontal: isMobile ? 10 : 12, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );

    return Container(
      padding: EdgeInsets.all(isMobile ? 12 : 14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    iconBox,
                    const SizedBox(width: 10),
                    Expanded(child: headerText),
                    const SizedBox(width: 8),
                    editButton,
                  ],
                ),
                const SizedBox(height: 10),
                credentialsWrap,
              ],
            )
          : Row(
              children: [
                iconBox,
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      headerText,
                      const SizedBox(height: 8),
                      credentialsWrap,
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                editButton,
              ],
            ),
    );
  }

  Widget _buildCredentialPill({
    required String label,
    required String value,
    required String copyLabel,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 11, color: subtitleColor),
          ),
          Flexible(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 4),
          InkWell(
            onTap: () => onCopy(value, copyLabel),
            child: Icon(
              Icons.copy_rounded,
              size: 12,
              color: subtitleColor,
            ),
          ),
        ],
      ),
    );
  }
}

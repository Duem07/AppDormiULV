import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; 
import 'package:gestion_dormitorios/providers/user_provider.dart'; 

class PerfilScreen extends StatelessWidget {
  const PerfilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final user = Provider.of<UserProvider>(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.colorScheme.primary,
        title: const Text('Perfil', style: TextStyle(color: Colors.white)),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
        children: [
          _buildUserProfileHeader(context, isDark, user),

          const SizedBox(height: 30),

          _buildProfileOption(
            context: context,
            icon: Icons.edit_outlined,
            text: 'Editar perfil',
            isDark: isDark,
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Función "Editar perfil" en desarrollo')),
              );
            },
          ),
          const SizedBox(height: 12),
          _buildProfileOption(
            context: context,
            icon: Icons.lock_outline,
            text: 'Cambiar contraseña',
            isDark: isDark,
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Función "Cambiar contraseña" en desarrollo')),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildUserProfileHeader(BuildContext context, bool isDark, UserProvider user) {
    final theme = Theme.of(context);

    String? subTitulo1;
    String? subTitulo2;
    IconData? icon1;
    IconData? icon2;

    switch (user.idRol) { 
      case 1: // Preceptor
        subTitulo1 = 'Rol: Preceptor';
        icon1 = Icons.supervisor_account_outlined;
        if (user.idDormitorio != null) { // Leemos idDormitorio del provider
          subTitulo2 = 'Dormitorio Asignado: ${user.idDormitorio}';
          icon2 = Icons.business_outlined;
        }
        break;
      case 2: // Monitor
        subTitulo1 = 'Rol: Monitor';
        icon1 = Icons.support_agent_outlined;
        if (user.idPasillo != null) { // Leemos idPasillo del provider
           subTitulo2 = 'Pasillo: ${user.idPasillo}';
           icon2 = Icons.meeting_room_outlined;
        }

        break;
      case 3: // Estudiante
      default: 
        subTitulo1 = user.carrera.isNotEmpty ? user.carrera : 'Carrera no especificada'; 
        icon1 = Icons.school_outlined;
        if (user.numeroCuarto != null) { 
           subTitulo2 = 'Cuarto: ${user.numeroCuarto}';
           icon2 = Icons.bed_outlined;
        }
        break;
    }


    return Column(
      children: [
        const SizedBox(height: 20),

        Center(
          child: Stack(
            alignment: Alignment.bottomRight,
            children: [
              CircleAvatar(
                radius: 60,
         
                backgroundImage: const AssetImage('assets/foto_duilio.jpg'), 
                backgroundColor: Colors.grey.shade300,
                child: user.fotoUrl.isEmpty ? const Icon(Icons.person, size: 60, color: Colors.grey) : null,
              ),
              InkWell(
                onTap: () { },
                child: Container(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: theme.scaffoldBackgroundColor, width: 2),
                  ),
                  padding: const EdgeInsets.all(6),
                  child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        Text(
          user.nombre.isNotEmpty ? user.nombre : 'Usuario', // Leemos nombre del provider
          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Text(
          user.usuarioID, // Leemos usuarioID del provider
          style: TextStyle(
            color: isDark ? Colors.grey[400] : Colors.grey[600],
            fontSize: 14,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16), 

        if (subTitulo1 != null)
           _buildInfoRow(context, icon1 ?? Icons.info_outline, subTitulo1),
        if (subTitulo2 != null)
           _buildInfoRow(context, icon2 ?? Icons.info_outline, subTitulo2),

      ],
    );
  }

  Widget _buildInfoRow(BuildContext context, IconData icon, String text) {
     final theme = Theme.of(context);
     return Padding(
       padding: const EdgeInsets.symmetric(vertical: 4.0),
       child: Row(
         mainAxisAlignment: MainAxisAlignment.center, 
         children: [
           Icon(icon, size: 18, color: theme.colorScheme.primary),
           const SizedBox(width: 8),
           Flexible(child: Text(text, style: theme.textTheme.bodyMedium, textAlign: TextAlign.center,)), 
         ],
       ),
     );
  }

  Widget _buildProfileOption({
    required BuildContext context,
    required IconData icon,
    required String text,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final cardColor = theme.cardColor;
    final iconColor = theme.colorScheme.primary;
    final textColor = theme.textTheme.bodyLarge?.color;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: isDark ? Colors.black.withOpacity(0.3) : Colors.grey.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, color: iconColor),
                const SizedBox(width: 10),
                Text(
                  text,
                  style: TextStyle(
                    fontSize: 16,
                    color: textColor,
                  ),
                ),
              ],
            ),
            Icon(Icons.arrow_forward_ios, size: 18, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }
}


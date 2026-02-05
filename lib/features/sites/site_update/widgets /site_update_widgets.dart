// // widgets/site_update_widgets.dart
// import 'package:flutter/material.dart';
// import 'package:mhpsc/core/theme/app_palette.dart';
//
// class SectionLabel extends StatelessWidget {
//   final String label;
//   final IconData icon;
//   final bool isRequired;
//
//   const SectionLabel({
//     Key? key,
//     required this.label,
//     required this.icon,
//     this.isRequired = false,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: EdgeInsets.only(bottom: 10),
//       child: Row(
//         children: [
//           Icon(icon, size: 18, color: Palette.primary),
//           SizedBox(width: 8),
//           Text(
//             label,
//             style: TextStyle(
//               fontSize: 15,
//               fontWeight: FontWeight.w600,
//               color: Palette.textPrimary,
//             ),
//           ),
//           if (isRequired)
//             Text(
//               ' *',
//               style: TextStyle(
//                 fontSize: 15,
//                 fontWeight: FontWeight.w600,
//                 color: Palette.error,
//               ),
//             ),
//         ],
//       ),
//     );
//   }
// }
//
// class ToggleSwitchWidget extends StatelessWidget {
//   final bool isPendingSelected;
//   final Function(bool) onToggle;
//   final Function() onResetSelection;
//
//   const ToggleSwitchWidget({
//     Key? key,
//     required this.isPendingSelected,
//     required this.onToggle,
//     required this.onResetSelection,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Palette.cardBackground,
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: Palette.cardShadow,
//         border: Border.all(color: Palette.border),
//       ),
//       child: Row(
//         children: [
//           Expanded(
//             child: GestureDetector(
//               onTap: () {
//                 if (!isPendingSelected) {
//                   onToggle(true);
//                   onResetSelection();
//                 }
//               },
//               child: Container(
//                 padding: const EdgeInsets.symmetric(
//                   vertical: 12,
//                   horizontal: 16,
//                 ),
//                 decoration: BoxDecoration(
//                   gradient: isPendingSelected ? Palette.primaryGradient : null,
//                   color: isPendingSelected ? null : Colors.transparent,
//                   borderRadius: const BorderRadius.only(
//                     topLeft: Radius.circular(12),
//                     bottomLeft: Radius.circular(12),
//                   ),
//                 ),
//                 child: Center(
//                   child: Text(
//                     'Ongoing',
//                     style: TextStyle(
//                       fontSize: 14,
//                       fontWeight: FontWeight.w600,
//                       color: isPendingSelected
//                           ? Palette.whiteColor
//                           : Palette.textSecondary,
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//           Container(width: 1, height: 40, color: Palette.border),
//           Expanded(
//             child: GestureDetector(
//               onTap: () {
//                 if (isPendingSelected) {
//                   onToggle(false);
//                   onResetSelection();
//                 }
//               },
//               child: Container(
//                 padding: const EdgeInsets.symmetric(
//                   vertical: 12,
//                   horizontal: 16,
//                 ),
//                 decoration: BoxDecoration(
//                   gradient: !isPendingSelected ? Palette.primaryGradient : null,
//                   color: !isPendingSelected ? null : Colors.transparent,
//                   borderRadius: const BorderRadius.only(
//                     topRight: Radius.circular(12),
//                     bottomRight: Radius.circular(12),
//                   ),
//                 ),
//                 child: Center(
//                   child: Text(
//                     'Completed',
//                     style: TextStyle(
//                       fontSize: 14,
//                       fontWeight: FontWeight.w600,
//                       color: !isPendingSelected
//                           ? Palette.whiteColor
//                           : Palette.textSecondary,
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// class StyledDropdown extends StatelessWidget {
//   final String? value;
//   final List<DropdownMenuItem<String?>> items;
//   final Function(String?) onChanged;
//   final bool isLoading;
//   final String loadingText;
//
//   const StyledDropdown({
//     Key? key,
//     required this.value,
//     required this.items,
//     required this.onChanged,
//     this.isLoading = false,
//     this.loadingText = 'Loading...',
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: double.infinity,
//       padding: EdgeInsets.symmetric(horizontal: 14, vertical: 4),
//       decoration: BoxDecoration(
//         color: Palette.scaffoldBackground,
//         border: Border.all(color: Palette.border, width: 1.5),
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: isLoading
//           ? Padding(
//         padding: EdgeInsets.symmetric(vertical: 12),
//         child: Row(
//           children: [
//             SizedBox(
//               width: 16,
//               height: 16,
//               child: CircularProgressIndicator(
//                 strokeWidth: 2,
//                 color: Palette.primary,
//               ),
//             ),
//             SizedBox(width: 12),
//             Text(
//               loadingText,
//               style: TextStyle(fontSize: 15, color: Palette.textMuted),
//             ),
//           ],
//         ),
//       )
//           : DropdownButtonHideUnderline(
//         child: DropdownButton<String?>(
//           value: value,
//           isExpanded: true,
//           icon: Container(
//             padding: EdgeInsets.all(4),
//             decoration: BoxDecoration(
//               color: Palette.primary.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(6),
//             ),
//             child: Icon(
//               Icons.keyboard_arrow_down_rounded,
//               color: Palette.primary,
//               size: 20,
//             ),
//           ),
//           onChanged: (val) => onChanged(val),
//           items: items,
//         ),
//       ),
//     );
//   }
// }
//
// class SubmitButton extends StatelessWidget {
//   final bool isLoading;
//   final bool isPendingSelected;
//   final String? userId;
//   final Function() onPressed;
//
//   const SubmitButton({
//     Key? key,
//     required this.isLoading,
//     required this.isPendingSelected,
//     required this.userId,
//     required this.onPressed,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: double.infinity,
//       height: 56,
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: isLoading
//               ? [Palette.textMuted, Palette.textMuted]
//               : [Palette.primary, Palette.primaryLight],
//           begin: Alignment.centerLeft,
//           end: Alignment.centerRight,
//         ),
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: isLoading
//             ? []
//             : [
//           BoxShadow(
//             color: Palette.primary.withOpacity(0.4),
//             blurRadius: 12,
//             offset: Offset(0, 6),
//           ),
//         ],
//       ),
//       child: Material(
//         color: Colors.transparent,
//         child: InkWell(
//           onTap: isLoading || userId == null ? null : onPressed,
//           borderRadius: BorderRadius.circular(16),
//           child: Center(
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 if (isLoading)
//                   SizedBox(
//                     width: 22,
//                     height: 22,
//                     child: CircularProgressIndicator(
//                       strokeWidth: 2.5,
//                       color: Palette.textLight,
//                     ),
//                   )
//                 else
//                   Icon(
//                     Icons.add_location_alt_rounded,
//                     color: Palette.textLight,
//                     size: 24,
//                   ),
//                 SizedBox(width: 12),
//                 Text(
//                   isLoading
//                       ? 'Submitting...'
//                       : (isPendingSelected ? 'Add Site Visit' : 'Upload Photo'),
//                   style: TextStyle(
//                     fontSize: 17,
//                     fontWeight: FontWeight.w700,
//                     color: Palette.textLight,
//                     letterSpacing: 0.5,
//                   ),
//                 ),
//               ],
//              ),
//           ),
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';

class ServiceCard extends StatefulWidget {
  final Map<String, dynamic> service;
  final VoidCallback onView;

  const ServiceCard({super.key, required this.service, required this.onView});

  @override
  State<ServiceCard> createState() => _ServiceCardState();
}

class _ServiceCardState extends State<ServiceCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return Material(
      // ✅ REQUIRED FOR TAP DETECTION
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: widget.onView, // ✅ NOW GUARANTEED TO FIRE
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Colors.white,
          ),
          child: Column(
            children: [
              /// IMAGE
              SizedBox(
                height: 140,
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                  child: Image.asset(
                    widget.service['image']?.toString() ??
                        'assets/images/salon.jpg',
                    width: double.infinity,
                    cacheWidth: 400,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey[200],
                        child: const Icon(
                          Icons.image_not_supported_outlined,
                          color: Colors.grey,
                          size: 40,
                        ),
                      );
                    },
                  ),
                ),
              ),

              /// TITLE
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  widget.service['title']?.toString() ?? 'Service',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2C2C2C),
                  ),
                ),
              ),

              /// BUTTON
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: MouseRegion(
                  onEnter: (_) => setState(() => _isHovered = true),
                  onExit: (_) => setState(() => _isHovered = false),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE91E63),
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        if (_isHovered)
                          BoxShadow(
                            color: const Color(0xFFE91E63).withOpacity(0.6),
                            blurRadius: 18,
                          ),
                      ],
                    ),
                    child: TextButton(
                      onPressed: widget.onView, // ✅ ALSO WORKS
                      child: const Text(
                        "View Services",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

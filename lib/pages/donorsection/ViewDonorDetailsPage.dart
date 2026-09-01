import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

class DonorViewPage extends StatefulWidget {
  final Map<String, dynamic> donorData;

  const DonorViewPage({super.key, required this.donorData});

  @override
  State<DonorViewPage> createState() => _DonorViewPageState();
}

class _DonorViewPageState extends State<DonorViewPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bloodGroup = widget.donorData["bloodGroup"]?.toString() ?? "N/A";
    final isDanger = ["O-", "AB-"].contains(bloodGroup);
    final isRare = bloodGroup.contains("AB");

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text(
          "Donor Details",
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 20,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFFD32F2F),
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SlideTransition(
        position: _slideAnimation,
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Card with Blood Group Badge
                _buildHeaderCard(bloodGroup, isDanger, isRare),
                const SizedBox(height: 24),

                // Personal Information Section
                _buildSectionTitle("Personal Information", Icons.person),
                _buildInfoCard(
                  icon: Icons.badge,
                  iconColor: Colors.blue,
                  label: "Full Name",
                  value: widget.donorData["fullName"] ?? "N/A",
                ),
                _buildInfoCard(
                  icon: Icons.cake,
                  iconColor: Colors.purple,
                  label: "Age",
                  value: "${widget.donorData["age"] ?? "N/A"} years",
                ),
                _buildInfoCard(
                  icon: Icons.wc,
                  iconColor: Colors.pink,
                  label: "Gender",
                  value: widget.donorData["gender"] ?? "N/A",
                ),
                _buildInfoCard(
                  icon: Icons.fitness_center,
                  iconColor: Colors.orange,
                  label: "Weight",
                  value: "${widget.donorData["weight"] ?? "N/A"} kg",
                ),
                const SizedBox(height: 20),

                // Contact Information Section
                _buildSectionTitle("Contact Information", Icons.call),
                _buildInfoCard(
                  icon: Icons.phone_iphone,
                  iconColor: Colors.green,
                  label: "Contact",
                  value: widget.donorData["contact"] ?? "N/A",
                ),
                _buildInfoCard(
                  icon: Icons.email_outlined,
                  iconColor: Colors.redAccent,
                  label: "Email",
                  value: widget.donorData["email"] ?? "N/A",
                ),
                _buildInfoCard(
                  icon: Icons.location_on,
                  iconColor: Colors.teal,
                  label: "Address",
                  value: widget.donorData["address"] ?? "N/A",
                ),
                const SizedBox(height: 20),

                // Medical & Identification Section
                _buildSectionTitle("Medical & Identification", Icons.medical_information),
                _buildInfoCard(
                  icon: Icons.credit_card,
                  iconColor: Colors.indigo,
                  label: "Aadhar",
                  value: widget.donorData["aadhar"] ?? "N/A",
                  copyable: true,
                ),
                _buildInfoCard(
                  icon: Icons.local_hospital,
                  iconColor: Colors.amber,
                  label: "Hospital ID",
                  value: widget.donorData["hospitalId"] ?? "N/A",
                ),
                _buildInfoCard(
                  icon: Icons.warning_amber_rounded,
                  iconColor: Colors.red,
                  label: "Medical Conditions",
                  value: widget.donorData["medicalConditions"] ?? "None",
                ),
                const SizedBox(height: 20),

                // Donation History Section
                _buildSectionTitle("Donation History", Icons.bloodtype),
                _buildInfoCard(
                  icon: Icons.opacity,
                  iconColor: Colors.red,
                  label: "Blood Group",
                  value: bloodGroup,
                  isBadge: true,
                  badgeColor: isDanger ? Colors.red : Colors.blue,
                ),
                _buildInfoCard(
                  icon: Icons.show_chart,
                  iconColor: Colors.green,
                  label: "Amount Donated",
                  value: "${widget.donorData["amountDonated"] ?? 0} units",
                ),
                _buildInfoCard(
                  icon: Icons.calendar_today,
                  iconColor: Colors.blue,
                  label: "Last Donation Date",
                  value: widget.donorData["lastDonationDate"] ?? "No donations",
                ),
                const SizedBox(height: 32),

                // Summary Card
                _buildSummaryCard(bloodGroup, isDanger, isRare),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderCard(
      String bloodGroup, bool isDanger, bool isRare) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [const Color(0xFFD32F2F), const Color(0xFFB71C1C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFD32F2F).withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.donorData["fullName"] ?? "N/A",
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          "Donor ID: ${widget.donorData["donorId"] ?? widget.donorData["hospitalId"] ?? "N/A"}",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withValues(alpha: 0.8),
                            fontWeight: FontWeight.w500,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: () async {
                          final id = widget.donorData["donorId"] ?? widget.donorData["hospitalId"] ?? "";
                          if (id.toString().isEmpty) return;
                          await Clipboard.setData(ClipboardData(text: id.toString()));
                          if (mounted) {
                            if (!mounted) return; ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text("Donor ID copied"),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          }
                        },
                        child: SvgPicture.string(
                          '<svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="white" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="9" y="9" width="13" height="13" rx="2" ry="2"/><path d="M5 15H4a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2h9a2 2 0 0 1 2 2v1"/></svg>',
                          semanticsLabel: 'Copy donor ID',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              // Blood Group Badge
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  border: Border.all(color: Colors.white, width: 2),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  bloodGroup,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              if (isDanger)
                Flexible(
                  child: _buildStatusBadge(
                    "⚠️ Rare Blood Type",
                    Colors.red,
                  ),
                ),
              if (isRare)
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: _buildStatusBadge(
                      "High Priority",
                      Colors.amber,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.3),
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFD32F2F).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: const Color(0xFFD32F2F),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF212121),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
    bool copyable = false,
    bool isBadge = false,
    Color? badgeColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                if (isBadge)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: (badgeColor ?? Colors.blue).withValues(alpha: 0.2),
                      border: Border.all(
                        color: badgeColor ?? Colors.blue,
                        width: 1.5,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      value,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: badgeColor ?? Colors.blue,
                      ),
                    ),
                  )
                else
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF212121),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          if (copyable)
            IconButton(
              icon: const Icon(Icons.copy, size: 18),
              color: Colors.grey[400],
              onPressed: () {
                if (!mounted) return; ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("Copied: $value"),
                    duration: const Duration(seconds: 2),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String bloodGroup, bool isDanger, bool isRare) {
    final donated = widget.donorData["amountDonated"] ?? 0;
    final donationCount = donated.toString();

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [const Color(0xFF1976D2), const Color(0xFF1565C0)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1976D2).withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildSummaryItem(
            "🩸",
            donationCount,
            "Units",
            Colors.white,
          ),
          _buildDivider(),
          _buildSummaryItem(
            "📅",
            "Active",
            "Donor",
            Colors.white,
          ),
          _buildDivider(),
          _buildSummaryItem(
            isDanger ? "⚠️" : "✓",
            bloodGroup,
            "Group",
            Colors.white,
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(
      String icon, String value, String label, Color color) {
    return Column(
      children: [
        Text(
          icon,
          style: const TextStyle(fontSize: 28),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: color.withValues(alpha: 0.8),
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(
      width: 1,
      height: 60,
      color: Colors.white.withValues(alpha: 0.3),
    );
  }
}


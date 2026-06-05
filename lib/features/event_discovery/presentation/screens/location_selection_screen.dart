import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class LocationSelectionScreen extends StatefulWidget {
  final String currentCity;
  
  const LocationSelectionScreen({super.key, required this.currentCity});

  @override
  State<LocationSelectionScreen> createState() => _LocationSelectionScreenState();
}

class _LocationSelectionScreenState extends State<LocationSelectionScreen> {
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, dynamic>> _popularCities = [
    {'name': 'Mumbai', 'icon': Icons.location_city_rounded},
    {'name': 'Delhi-NCR', 'icon': Icons.account_balance_rounded},
    {'name': 'Bengaluru', 'icon': Icons.computer_rounded},
    {'name': 'Hyderabad', 'icon': Icons.business_rounded},
    {'name': 'Chandigarh', 'icon': Icons.nature_people_rounded},
    {'name': 'Ahmedabad', 'icon': Icons.factory_rounded},
    {'name': 'Pune', 'icon': Icons.school_rounded},
    {'name': 'Chennai', 'icon': Icons.sailing_rounded},
    {'name': 'Kolkata', 'icon': Icons.tram_rounded},
    {'name': 'Kochi', 'icon': Icons.houseboat_rounded},
  ];

  final List<String> _otherCities = [
    'Aalo', 'Abohar', 'Abu Road', 'Achampet', 'Adilabad', 'Adoni', 'Agartala', 'Agra',
    'Ahmedabad', 'Ahmednagar', 'Aizawl', 'Ajmer', 'Akola', 'Alappuzha', 'Aligarh', 'Allahabad', 'Alwar', 'Ambala', 'Amravati', 'Amritsar', 'Anand', 'Anantapur', 'Asansol', 'Aurangabad',
    'Baddi', 'Badlapur', 'Bagalkot', 'Bahadurgarh', 'Baharampur', 'Balasore', 'Ballari', 'Bally', 'Balrampur', 'Banda', 'Bandikui', 'Bandipore', 'Bangalore', 'Bangaon', 'Banka', 'Bankura', 'Banswara', 'Barabanki', 'Baramati', 'Baramulla', 'Baran', 'Bardhaman', 'Bareilly', 'Bargarh', 'Barmer', 'Barnala', 'Barpeta', 'Barshi', 'Basirhat', 'Basti', 'Batala', 'Bathinda', 'Beawar', 'Beed', 'Begusarai', 'Belagavi', 'Bellary', 'Belur', 'Bettiah', 'Betul', 'Bhadohi', 'Bhadrachalam', 'Bhadrak', 'Bhagalpur', 'Bhandara', 'Bharatpur', 'Bharuch', 'Bhavnagar', 'Bhilai', 'Bhilwara', 'Bhimavaram', 'Bhiwandi', 'Bhiwani', 'Bhopal', 'Bhubaneswar', 'Bhuj', 'Bhusawal', 'Bidar', 'Bihar Sharif', 'Bijnor', 'Bikaner', 'Bilaspur', 'Bokaro', 'Bongaigaon', 'Budaun', 'Bulandshahr', 'Bundi', 'Burhanpur', 'Buxar',
    'Chaibasa', 'Chamba', 'Chamoli', 'Champawat', 'Chamrajnagar', 'Chandannagar', 'Chandigarh', 'Chandrapur', 'Charkhi Dadri', 'Chatra', 'Chennai', 'Chhapra', 'Chhatarpur', 'Chhindwara', 'Chikkaballapur', 'Chikkamagaluru', 'Chiplun', 'Chitradurga', 'Chitrakoot', 'Chittoor', 'Chittorgarh', 'Churachandpur', 'Churu', 'Coimbatore', 'Cooch Behar', 'Cuddalore', 'Cuttack',
    'Dahod', 'Dakshina Kannada', 'Daman', 'Damoh', 'Darbhanga', 'Darjeeling', 'Darrang', 'Datia', 'Dausa', 'Davanagere', 'Dehradun', 'Deoghar', 'Deoria', 'Devangere', 'Dewas', 'Dhalai', 'Dhamtari', 'Dhanbad', 'Dhar', 'Dharmapuri', 'Dharwad', 'Dhemaji', 'Dhenkanal', 'Dholpur', 'Dhubri', 'Dhule', 'Dibang Valley', 'Dibrugarh', 'Dima Hasao', 'Dimapur', 'Dindigul', 'Dindori', 'Doda', 'Dumka', 'Dungarpur', 'Durg', 'Durgapur',
    'East Garo Hills', 'East Godavari', 'East Jaintia Hills', 'East Kameng', 'East Khasi Hills', 'East Siang', 'East Sikkim', 'East Singhbhum', 'Ernakulam', 'Erode', 'Etah', 'Etawah',
    'Faizabad', 'Faridabad', 'Faridkot', 'Farrukhabad', 'Fatehabad', 'Fatehgarh Sahib', 'Fatehpur', 'Fazilka', 'Firozabad', 'Firozpur',
    'Gadag', 'Gadchiroli', 'Gajapati', 'Ganderbal', 'Gandhinagar', 'Ganganagar', 'Gangtok', 'Ganjam', 'Garhwa', 'Gariaband', 'Gauhati', 'Gaya', 'Ghaziabad', 'Ghazipur', 'Giridih', 'Goalpara', 'Godda', 'Golaghat', 'Gonda', 'Gondia', 'Gopalganj', 'Gorakhpur', 'Guntur', 'Gurdaspur', 'Gurugram', 'Guwahati', 'Gwalior',
    'Hailakandi', 'Hajipur', 'Haldia', 'Haldwani', 'Hamirpur', 'Hanamkonda', 'Hanumangarh', 'Hapur', 'Harda', 'Hardoi', 'Haridwar', 'Hassan', 'Hathras', 'Haveri', 'Hazaribagh', 'Hingoli', 'Hisar', 'Hoshangabad', 'Hoshiarpur', 'Howrah', 'Hubli', 'Hugli', 'Hyderabad',
    'Idukki', 'Imphal', 'Indore', 'Itanagar',
    'Jabalpur', 'Jagatsinghpur', 'Jaipur', 'Jaisalmer', 'Jajpur', 'Jalandhar', 'Jalaun', 'Jalgaon', 'Jalna', 'Jalore', 'Jalpaiguri', 'Jammu', 'Jamnagar', 'Jamshedpur', 'Jamtara', 'Jamui', 'Janjgir-Champa', 'Jashpur', 'Jaunpur', 'Jehanabad', 'Jhabua', 'Jhajjar', 'Jhalawar', 'Jhansi', 'Jharsuguda', 'Jhunjhunu', 'Jind', 'Jodhpur', 'Jorhat', 'Junagadh',
    'Kadapa', 'Kakinada', 'Kalyan', 'Kamrup', 'Kanchipuram', 'Kandhamal', 'Kangra', 'Kanker', 'Kannauj', 'Kannur', 'Kanpur', 'Kanyakumari', 'Kapurthala', 'Karaikal', 'Karauli', 'Karbi Anglong', 'Kargil', 'Karimganj', 'Karimnagar', 'Karnal', 'Karur', 'Kasaragod', 'Kathua', 'Katihar', 'Katni', 'Kaushambi', 'Kendrapara', 'Kendujhar', 'Khagaria', 'Khammam', 'Khandwa', 'Khargone', 'Kheda', 'Khordha', 'Khowai', 'Kinnaur', 'Kiphire', 'Kishanganj', 'Kishtwar', 'Kochi', 'Kodagu', 'Koderma', 'Kohima', 'Kokrajhar', 'Kolar', 'Kolasib', 'Kolhapur', 'Kolkata', 'Kollam', 'Koppal', 'Koraput', 'Korba', 'Koriya', 'Kota', 'Kottayam', 'Kozhikode', 'Krishna', 'Krishnagiri', 'Kulgam', 'Kullu', 'Kupwara', 'Kurnool', 'Kurukshetra', 'Kurung Kumey',
    'Lakhimpur', 'Lakhisarai', 'Lakshadweep', 'Lalitpur', 'Latehar', 'Latur', 'Lawngtlai', 'Leh', 'Lohardaga', 'Lohit', 'Longleng', 'Lower Dibang Valley', 'Lower Subansiri', 'Lucknow', 'Ludhiana', 'Lunglei',
    'Madhepura', 'Madhubani', 'Madurai', 'Maharajganj', 'Mahasamund', 'Mahbubnagar', 'Mahe', 'Mahendragarh', 'Mahoba', 'Mainpuri', 'Malappuram', 'Malda', 'Malkangiri', 'Mamit', 'Mandi', 'Mandla', 'Mandsaur', 'Mandya', 'Mangaluru', 'Mansa', 'Mathura', 'Mau', 'Mayurbhanj', 'Medak', 'Meerut', 'Mehsana', 'Mirzapur', 'Moga', 'Mokokchung', 'Mon', 'Moradabad', 'Morbi', 'Morena', 'Muktsar', 'Mumbai', 'Munger', 'Murshidabad', 'Muzaffarnagar', 'Muzaffarpur', 'Mysuru',
    'Nabarangpur', 'Nadia', 'Nagaon', 'Nagapattinam', 'Nagaur', 'Nagpur', 'Nainital', 'Nalanda', 'Nalbari', 'Nalgonda', 'Namakkal', 'Nanded', 'Nandurbar', 'Narayanpur', 'Narmada', 'Narsinghpur', 'Nashik', 'Navsari', 'Nawada', 'Nayagarh', 'Neemuch', 'Nellore', 'New Delhi', 'Nicobar', 'Nizamabad', 'Noida', 'North 24 Parganas', 'North Garo Hills', 'North Goa', 'North Sikkim', 'North Tripura', 'Nuapada',
    'Osmanabad',
    'Pakke Kessang', 'Palakkad', 'Palamu', 'Palghar', 'Pali', 'Palwal', 'Panchkula', 'Panchmahal', 'Panipat', 'Panna', 'Papum Pare', 'Parbhani', 'Paschim Bardhaman', 'Paschim Medinipur', 'Patan', 'Pathanamthitta', 'Pathankot', 'Patiala', 'Patna', 'Pauri Garhwal', 'Perambalur', 'Phek', 'Pilibhit', 'Pithoragarh', 'Pondicherry', 'Poonch', 'Porbandar', 'Prakasam', 'Pratapgarh', 'Pudukkottai', 'Pulwama', 'Pune', 'Purba Bardhaman', 'Purba Medinipur', 'Puri', 'Purnia', 'Purulia',
    'Raebareli', 'Raichur', 'Raigad', 'Raigarh', 'Raipur', 'Raisen', 'Rajahmundry', 'Rajauri', 'Rajgarh', 'Rajkot', 'Rajnandgaon', 'Rajsamand', 'Ramabai Nagar', 'Ramanagara', 'Ramanathapuram', 'Ramban', 'Ramgarh', 'Rampur', 'Ranchi', 'Ratlam', 'Ratnagiri', 'Rayagada', 'Reasi', 'Rewa', 'Rewari', 'Ri Bhoi', 'Rohtak', 'Rohtas', 'Rudraprayag', 'Rupnagar',
    'Sabarkantha', 'Sagar', 'Saharanpur', 'Saharsa', 'Sahibganj', 'Salem', 'Samastipur', 'Samba', 'Sambalpur', 'Sambhal', 'Sangareddy', 'Sangrur', 'Sant Kabir Nagar', 'Sant Ravidas Nagar', 'Saran', 'Satara', 'Satna', 'Sawai Madhopur', 'Seba', 'Senapati', 'Seoni', 'Seraikela Kharsawan', 'Serchhip', 'Shahdol', 'Shahjahanpur', 'Shajapur', 'Shamli', 'Sheikhpura', 'Sheohar', 'Sheopur', 'Shimla', 'Shivamogga', 'Shivpuri', 'Shopian', 'Shravasti', 'Sibsagar', 'Siddharthnagar', 'Sikar', 'Simdega', 'Sindhudurg', 'Singrauli', 'Sirmaur', 'Sirohi', 'Sirsa', 'Sitamarhi', 'Sitapur', 'Sivaganga', 'Siwan', 'Solan', 'Solapur', 'Sonbhadra', 'Sonipat', 'Sonitpur', 'South 24 Parganas', 'South Andaman', 'South Garo Hills', 'South Goa', 'South Salmara-Mankachar', 'South Sikkim', 'South Tripura', 'South West Delhi', 'South West Garo Hills', 'South West Khasi Hills', 'Sri Muktsar Sahib', 'Srikakulam', 'Srinagar', 'Subarnapur', 'Sukma', 'Sultanpur', 'Sundargarh', 'Supaul', 'Surajpur', 'Surat', 'Surendranagar', 'Surguja',
    'Tamenglong', 'Tarn Taran', 'Tawang', 'Tehri Garhwal', 'Tengnoupal', 'Thane', 'Thanjavur', 'Theni', 'Thiruvananthapuram', 'Thoothukudi', 'Thoubal', 'Thrissur', 'Tikamgarh', 'Tinsukia', 'Tirap', 'Tiruchirappalli', 'Tirunelveli', 'Tirupathur', 'Tiruppur', 'Tiruvallur', 'Tiruvannamalai', 'Tiruvarur', 'Tonk', 'Tuensang', 'Tumakuru',
    'Udaipur', 'Udalguri', 'Udham Singh Nagar', 'Udhampur', 'Udupi', 'Ujjain', 'Ukhrul', 'Umaria', 'Una', 'Unnao', 'Upper Siang', 'Upper Subansiri', 'Uttar Dinajpur', 'Uttara Kannada', 'Uttarkashi',
    'Vadodara', 'Vaishali', 'Valsad', 'Varanasi', 'Vellore', 'Vidisha', 'Vijayapura', 'Viluppuram', 'Virudhunagar', 'Visakhapatnam', 'Vizianagaram', 'Vyara',
    'Warangal', 'Wardha', 'Washim', 'Wayanad', 'West Champaran', 'West Delhi', 'West Garo Hills', 'West Godavari', 'West Jaintia Hills', 'West Kameng', 'West Karbi Anglong', 'West Khasi Hills', 'West Siang', 'West Sikkim', 'West Singhbhum', 'West Tripura', 'Wokha',
    'Yadgir', 'Yamunanagar', 'Yanam', 'Yavatmal',
    'Zunheboto'
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _selectCity(String city) {
    Navigator.pop(context, city);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.currentCity,
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search for your city',
                hintStyle: GoogleFonts.inter(color: Colors.grey.shade500, fontSize: 15),
                prefixIcon: Icon(Icons.search_rounded, color: Colors.grey.shade500),
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade400),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ),
          
          // Auto Detect My Location
          InkWell(
            onTap: () {
              // Mock auto detect
              _selectCity('Vadodara');
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
              child: Row(
                children: [
                  const Icon(Icons.my_location_rounded, color: Colors.redAccent, size: 20),
                  const SizedBox(width: 12),
                  Text(
                    'Auto Detect My Location',
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Colors.redAccent,
                    ),
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Popular Cities Header
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    color: Colors.grey.shade100,
                    child: Text(
                      'POPULAR CITIES',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade600,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  
                  // Popular Cities Grid
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      childAspectRatio: 1.0,
                    ),
                    itemCount: _popularCities.length,
                    itemBuilder: (context, index) {
                      final city = _popularCities[index];
                      return InkWell(
                        onTap: () => _selectCity(city['name']),
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border(
                              right: BorderSide(color: Colors.grey.shade200),
                              bottom: BorderSide(color: Colors.grey.shade200),
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                city['icon'] as IconData,
                                color: Colors.grey.shade700,
                                size: 32,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                city['name'],
                                textAlign: TextAlign.center,
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  // Other Cities Header
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    color: Colors.grey.shade100,
                    child: Text(
                      'OTHER CITIES',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade600,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),

                  // Other Cities List
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _otherCities.length,
                    separatorBuilder: (context, index) => Divider(height: 1, color: Colors.grey.shade200),
                    itemBuilder: (context, index) {
                      final city = _otherCities[index];
                      return InkWell(
                        onTap: () => _selectCity(city),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
                          child: Text(
                            city,
                            style: GoogleFonts.inter(
                              fontSize: 15,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

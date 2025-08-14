//Q&A PAGE

import 'package:flutter/material.dart';

class QAOrderedPage extends StatefulWidget {
  const QAOrderedPage({super.key});

  @override
  State<QAOrderedPage> createState() => _QAOrderedPageState();
}

class _QAOrderedPageState extends State<QAOrderedPage> {
  final List<Map<String, String>> qaList = const [
    {
      'question': 'WHAT ARE IMPORTANT TRAVEL TIPS?',
      'answer': '''Excess fare ticket issued by the ticket checking staff will be more expensive than the ticket issued from the booking window. The passengers are requested to buy tickets from booking windows/Reservation Offices.

Tickets are not transferable if a passenger commences journey on a ticket against which reservation for another person has been made and is found traveling. As such he will be considered as traveling without a proper ticket and will be dealt with under Section 113 of the Railway Act.

Before leaving the Reservation Counter, please ensure that Train No. Date of Journey/Berth/Seat No. and Name of passenger is recorded on the ticket.

All passengers are requested not to accept any eatable from any unknown/unauthorized person.''',
    },
    {
      'question': 'CAN I BOOK A TICKET FROM ANYWHERE?',
      'answer': 'Berths/Seats can be reserved from Railway Reservation Offices, PRACS Reservation Offices and online E-ticketing.',
    },
    {
      'question': 'HOW MANY DAYS IN ADVANCE I CAN RESERVE MY TICKET?',
      'answer': 'Seats/Berths can be reserved maximum up to 90 days in advance.',
    },
    {
      'question': 'HOW DO I KNOW THE RESERVATION STATUS OF MY TICKET?',
      'answer': 'From Reservation Offices on a telephone, on personal visit or from Conductor/Guard or from your account dashboard before departure of train.',
    },
    {
      'question': 'WHAT ARE THE FACILITIES FOR COMPUTERIZED RESERVATION?',
      'answer': 'Computerized reservation facilities are provided at online E-ticketing and all main Railway reservation offices including return journey ticket.',
    },
    {
      'question': 'HOW CAN I BOARD A TRAIN IN THE RESERVED COACH IF I AM NOT ABLE TO GET A RESERVED TICKET?',
      'answer': 'By contacting Conductor/Guard subject to availability of accommodation.',
    },
    {
      'question': 'HOW DO I FIND OUT THE CURRENT STATUS OF MY UNCONFIRMED TICKET?',
      'answer': 'By visiting Reservation Office or contacting Conductor/Guard before train departure.',
    },
    {
      'question': 'IS MEDICAL ASSISTANCE AVAILABLE ON TRAINS?',
      'answer': 'Guard Incharge of the train are in possession of First Aid Boxes. However, serious cases may be referred to Railway Hospitals at big stations.',
    },
    {
      'question': 'DO I NEED TO PAY TO USE WAITING ROOM AT A STATION?',
      'answer': 'There are no waiting room charges. However, the type of waiting room that can be used depends upon the class of ticket.',
    },
    {
      'question': 'ARE THERE ANY CAR PARKING FACILITIES AT STATIONS?',
      'answer': 'Yes. But Car Parking fee is charged.',
    },
    {
      'question': 'ARE THERE ANY FACILITIES FOR REGISTERING COMPLAINTS AND THEIR PROMPT REPLY?',
      'answer': 'Printed Complaint Book is available with all Station Masters / Guards.',
    },
    {
      'question': 'ARE CATERING FACILITIES AVAILABLE IN ALL THE TRAINS?',
      'answer': 'Catering facilities are available on selected trains such as Khyber Mail, Tezgam, Awam Express, Millat Express, Quetta Express, Pakistan Express, Karakoram Express, Rawal Express, Islamabad Express, Margala Express, and others.',
    },
    {
      'question': 'WHAT FACILITIES ARE AVAILABLE AT STATIONS?',
      'answer': 'Facilities like waiting room, Refreshment room, vending stall, book stall, drinking water, police help Centre and medical first aid are provided at all important stations.',
    },
    {
      'question': 'WHAT IS THE COMPENSATION IN CASE OF DEATH OR INJURY DUE TO RAILWAY ACCIDENT?',
      'answer': 'Death Rs. 2 lac (Rs. 200,000/-), Grievous injuries upto Rs. 100,000/-',
    },
    {
      'question': 'CAN I BOOK MY TICKETS THROUGH TRAVEL AGENTS?',
      'answer': 'Not allowed.',
    },
    {
      'question': 'CAN I BREAK MY JOURNEY AT ANY INTERMEDIATE STATION?',
      'answer': 'No break journey is allowed after 240 KMs within 24 hours.',
    },
    {
      'question': 'CAN I EXTEND MY JOURNEY BEYOND THE ORIGINAL DESTINATION?',
      'answer': 'Yes subject to availability of accommodation.',
    },
    {
      'question': 'CAN MY CONFIRMED TICKETS BE TRANSFERRED TO SOMEBODY ELSE?',
      'answer': 'Tickets are not transferable.',
    },
    {
      'question': 'WHAT ARE THE RULES OF BREAK JOURNEY IN PAKISTAN RAILWAYS?',
      'answer': 'Holders of single journey tickets for more than 240 kilometres actual distance are allowed to break journey at one or more stations whose distance apart are in excess of 240 kilometres at the rate of one day for every 240 kilometres or part thereof...',
    },
    {
      'question': 'WHAT ARE LICENSED PORTERS?',
      'answer': 'Licensed Porters attend all express and passenger trains at principal stations to carry passenger luggage. They are licensed by railway but not employees. They charge Rs. 30.00 per porter per trip generally and Rs. 40.00 at Lahore, Karachi and Multan.',
    },
  ];

  late List<bool> expandedList;

  @override
  void initState() {
    super.initState();
    expandedList = List.generate(qaList.length, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryGreen = Color(0xFF006D5B);
    const Color lightPistachioBackground = Color(0xFFE6F4EE);
    const Color questionTextColor = Color(0xFF006D5B);
    const Color answerTextColor = Color(0xFF333333);

    return Scaffold(
      backgroundColor: primaryGreen,
      body: Column(
        children: [
          const SizedBox(height: 20),
          // Top Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                const Expanded(
                  child: Text(
                    "FREQUENTLY ASKED QUESTIONS",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // FAQ Content
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30), topRight: Radius.circular(30)),
              ),
              child: ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: qaList.length,
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final qa = qaList[index];
                  final isExpanded = expandedList[index];
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        expandedList[index] = !expandedList[index];
                      });
                    },
                    child: Card(
                      color: lightPistachioBackground,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      shadowColor: Colors.grey.withOpacity(0.3),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: 16, horizontal: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    qa['question'] ?? '',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: questionTextColor,
                                    ),
                                  ),
                                ),
                                Icon(
                                  isExpanded
                                      ? Icons.keyboard_arrow_up
                                      : Icons.keyboard_arrow_down,
                                  color: questionTextColor,
                                ),
                              ],
                            ),
                            if (isExpanded) ...[
                              const SizedBox(height: 12),
                              Text(
                                qa['answer'] ?? '',
                                style: const TextStyle(
                                  fontSize: 14,
                                  height: 1.6,
                                  color: answerTextColor,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}







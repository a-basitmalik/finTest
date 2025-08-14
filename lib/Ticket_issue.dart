import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart'; // ✅ Added import

class OnlineTicketingScreen extends StatefulWidget {
  const OnlineTicketingScreen({Key? key}) : super(key: key);

  @override
  _OnlineTicketingScreenState createState() => _OnlineTicketingScreenState();
}

class _OnlineTicketingScreenState extends State<OnlineTicketingScreen> {
  final _formKey = GlobalKey<FormState>();

  // Passenger & ticket controllers
  final TextEditingController _nameController = TextEditingController(text: "John Doe");
  final TextEditingController _mobileController = TextEditingController(text: "03001234567");
  final TextEditingController _emailController = TextEditingController(text: "johndoe@example.com");
  final TextEditingController _ticketNoController = TextEditingController();

  // Complaint controllers
  String? _selectedType;
  final List<String> _types = ['Payment issues', 'Booking issues', 'Other'];

  String? _selectedPaymentIssue;
  final List<String> _paymentIssues = ['Payment failure', 'Refund delays', 'Double charge', 'Other'];

  String? _selectedBookingIssue;
  final List<String> _bookingIssues = ['Unable to book ticket', 'Incorrect ticket details', 'Seat allocation problems', 'Other'];

  final TextEditingController _typeController = TextEditingController();
  final TextEditingController _paymentIssueController = TextEditingController();
  final TextEditingController _bookingIssueController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  // Attachments
  List<PlatformFile> _selectedFiles = [];
  static const int maxTotalFileSize = 10 * 1024 * 1024;

  int get totalSelectedFileSize {
    int total = 0;
    for (final f in _selectedFiles) total += f.size;
    return total;
  }

  // ----------------- FILE PICKER -----------------
  Future<void> _pickFiles() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['jpg','jpeg','png'],
    );
    if(result != null){
      List<PlatformFile> files = result.files;

      if(_selectedFiles.length + files.length > 5){
        _showMessage('You can upload up to 5 images only.');
        return;
      }

      int newFilesSize = 0;
      for(var f in files) newFilesSize += f.size;
      if(totalSelectedFileSize + newFilesSize > maxTotalFileSize){
        _showMessage('Total attachments size cannot exceed 10 MB.');
        return;
      }

      setState(() {
        _selectedFiles.addAll(files);
      });
    }
  }

  void _removeFile(int index){
    setState(() {
      _selectedFiles.removeAt(index);
    });
  }

  // ----------------- SUBMIT -----------------
  Future<void> _submitComplaint() async {
    if(!_formKey.currentState!.validate()) return;

    if(_selectedType == null){
      _showMessage('Please select a complaint type.');
      return;
    }

    if(_selectedType == 'Payment issues' && _selectedPaymentIssue == null){
      _showMessage('Please select a payment issue.');
      return;
    }

    if(_selectedType == 'Booking issues' && _selectedBookingIssue == null){
      _showMessage('Please select a booking issue.');
      return;
    }

    try{
      _showMessage('Submitting complaint...');

      // Upload attachments
      List<String> attachmentUrls = [];
      for(var file in _selectedFiles){
        final ref = FirebaseStorage.instance.ref()
            .child('ticket_attachments')
            .child(DateTime.now().millisecondsSinceEpoch.toString()+'_'+file.name);
        await ref.putFile(File(file.path!));
        String downloadUrl = await ref.getDownloadURL();
        attachmentUrls.add(downloadUrl);
      }

      // ✅ Save to Firestore in 'complaints' collection with userId & status
      await FirebaseFirestore.instance.collection('complaints').add({
        'userId': FirebaseAuth.instance.currentUser?.uid, // for filtering
        'ticketNo': _ticketNoController.text.trim(),
        'name': _nameController.text.trim(),
        'mobile': _mobileController.text.trim(),
        'email': _emailController.text.trim(),
        'type': _selectedType,
        'paymentIssue': _selectedPaymentIssue,
        'bookingIssue': _selectedBookingIssue,
        'description': _descriptionController.text.trim(),
        'attachments': attachmentUrls,
        'status': 'pending', // default status
        'timestamp': FieldValue.serverTimestamp(),
      });

      _showMessage('Complaint submitted successfully!');

      // Reset
      _formKey.currentState!.reset();
      setState(() {
        _selectedFiles.clear();
        _selectedType = null;
        _selectedPaymentIssue = null;
        _selectedBookingIssue = null;
        _typeController.clear();
        _paymentIssueController.clear();
        _bookingIssueController.clear();
      });

    }catch(e){
      _showMessage('Error submitting complaint: $e');
    }
  }

  void _showMessage(String msg){
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.green.shade700),
    );
  }

  // ----------------- INPUT DECORATION -----------------
  InputDecoration _inputDecoration({required String label, required IconData icon, bool readOnly = false}){
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide(color: Colors.green.shade900,width:2.5)),
      prefixIcon: Icon(icon,color: const Color(0xFF006D5B)),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 16,horizontal: 20),
      suffixIcon: readOnly ? const Icon(Icons.arrow_drop_down) : null,
    );
  }

  // ----------------- DROPDOWN SELECTION -----------------
  Future<void> _showSelectionDialog({required List<String> options, required String title, required Function(String) onSelected}) async {
    await showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context){
        return Container(
          padding: const EdgeInsets.symmetric(vertical:16),
          height: 300,
          child: Column(
            children: [
              Container(height:5,width:40,margin: const EdgeInsets.only(bottom:12),decoration: BoxDecoration(color: Colors.grey.shade300,borderRadius: BorderRadius.circular(10)),),
              Text(title,style: const TextStyle(fontSize:20,fontWeight: FontWeight.bold,color: Color(0xFF006D5B))),
              const Divider(thickness: 1.2,indent: 24,endIndent: 24),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal:24),
                  itemCount: options.length,
                  separatorBuilder: (_,__)=>const Divider(),
                  itemBuilder: (context,index){
                    final option = options[index];
                    return ListTile(
                      title: Text(option,style: const TextStyle(fontWeight: FontWeight.w600,fontSize:16)),
                      trailing: (_getCurrentSelection(title)==option)?const Icon(Icons.check,color: Colors.green):null,
                      onTap: (){
                        onSelected(option);
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              )
            ],
          ),
        );
      },
    );
  }

  String? _getCurrentSelection(String title){
    switch(title){
      case 'Select Type': return _selectedType;
      case 'Select Payment Issue': return _selectedPaymentIssue;
      case 'Select Booking Issue': return _selectedBookingIssue;
      default: return null;
    }
  }


  @override
  Widget build(BuildContext context){
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFF006D5B),
      body: Stack(
        children: [
          Positioned(top:5,left:8,child: SafeArea(child: IconButton(icon: const Icon(Icons.arrow_back,color: Colors.white,size:28),onPressed: ()=>Navigator.pop(context),))),
          Positioned(top:60,left:16,right:24,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start,children: [
                Text('Submit',style: TextStyle(color:Colors.white,fontSize:size.width*0.07,fontWeight: FontWeight.bold,fontStyle: FontStyle.italic,letterSpacing:1.2),),
                const SizedBox(height:1),
                Text('Your Complaints',style: TextStyle(color:Colors.white,fontSize:size.width*0.05,fontWeight: FontWeight.bold,fontStyle: FontStyle.italic,letterSpacing:1.2),)
              ],)
          ),
          Positioned(top:10,right:16,child: SizedBox(height:size.width*0.30,width:size.width*0.30,child: Image.asset('assets/images/railway_logo-removebg.png',fit: BoxFit.contain,))),
          Positioned.fill(top:130,
            child: Container(
              decoration: const BoxDecoration(color:Colors.white,borderRadius: BorderRadius.only(topLeft: Radius.circular(30),topRight: Radius.circular(30))),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal:24,vertical:24),
                child: SingleChildScrollView(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ---------- Ticket Info ----------
                        const Text('Ticket Information',style: TextStyle(fontSize:20,fontWeight: FontWeight.bold,color: Color(0xFF006D5B))),
                        const SizedBox(height:12),
                        TextFormField(controller:_ticketNoController,decoration:_inputDecoration(label:'Ticket No',icon: Icons.confirmation_number),
                          validator:(v)=> (v==null || v.trim().isEmpty)?'Ticket No is required':null,),
                        const SizedBox(height:28),
                        // ---------- Passenger Info ----------
                        const Text('Passenger Information',style: TextStyle(fontSize:20,fontWeight: FontWeight.bold,color: Color(0xFF006D5B))),
                        const SizedBox(height:12),
                        TextFormField(controller:_nameController,decoration:_inputDecoration(label:'Full Name',icon:Icons.person),
                          validator:(v)=> (v==null || v.trim().isEmpty)?'Enter your name':null,),
                        const SizedBox(height:18),
                        TextFormField(controller:_mobileController,keyboardType: TextInputType.phone,
                          decoration:_inputDecoration(label:'Mobile Number',icon:Icons.phone),
                          validator:(v){
                            if(v==null || v.trim().isEmpty) return 'Enter mobile number';
                            if(!RegExp(r'^\d{11}$').hasMatch(v.trim())) return 'Enter valid 11-digit number';
                            return null;
                          },),
                        const SizedBox(height:18),
                        TextFormField(controller:_emailController,keyboardType: TextInputType.emailAddress,
                          decoration:_inputDecoration(label:'Email Address',icon:Icons.email),
                          validator:(v)=> (v!=null && v.contains('@'))?null:'Enter valid email',),
                        const SizedBox(height:28),
                        // ---------- Complaint Type ----------
                        const Text('Complaint Information',style: TextStyle(fontSize:20,fontWeight: FontWeight.bold,color: Color(0xFF006D5B))),
                        const SizedBox(height:12),
                        GestureDetector(
                          onTap: ()=>_showSelectionDialog(options:_types,title:'Select Type',onSelected:(val){setState((){
                            _selectedType = val; _typeController.text = val;
                            if(_selectedType!='Payment issues'){_selectedPaymentIssue=null;_paymentIssueController.clear();}
                            if(_selectedType!='Booking issues'){_selectedBookingIssue=null;_bookingIssueController.clear();}
                          });}),
                          child: AbsorbPointer(
                            child: TextFormField(controller:_typeController,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                              decoration: _inputDecoration(label:'Select Type',icon: Icons.category,readOnly:true),
                              validator:(v)=>_selectedType==null?'Please select a type':null,
                            ),
                          ),
                        ),
                        if(_selectedType=='Payment issues')...[
                          const SizedBox(height:18),
                          GestureDetector(
                            onTap: ()=>_showSelectionDialog(options:_paymentIssues,title:'Select Payment Issue',onSelected:(val){setState((){_selectedPaymentIssue=val;_paymentIssueController.text=val;});}),
                            child: AbsorbPointer(
                              child: TextFormField(controller:_paymentIssueController,
                                style: const TextStyle(fontWeight: FontWeight.bold),
                                decoration:_inputDecoration(label:'Select Payment Issue',icon: Icons.payment,readOnly:true),
                                validator:(v)=> _selectedPaymentIssue==null?'Please select a payment issue':null,
                              ),
                            ),
                          ),
                        ],
                        if(_selectedType=='Booking issues')...[
                          const SizedBox(height:18),
                          GestureDetector(
                            onTap: ()=>_showSelectionDialog(options:_bookingIssues,title:'Select Booking Issue',onSelected:(val){setState((){_selectedBookingIssue=val;_bookingIssueController.text=val;});}),
                            child: AbsorbPointer(
                              child: TextFormField(controller:_bookingIssueController,
                                style: const TextStyle(fontWeight: FontWeight.bold),
                                decoration:_inputDecoration(label:'Select Booking Issue',icon: Icons.book_online,readOnly:true),
                                validator:(v)=> _selectedBookingIssue==null?'Please select a booking issue':null,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height:18),
                        TextFormField(controller:_descriptionController,maxLines:6,maxLength:3000,
                          decoration:_inputDecoration(label:'Description (max 500 words)',icon: Icons.description).copyWith(alignLabelWithHint:true,contentPadding: const EdgeInsets.symmetric(vertical:16,horizontal:20)),
                          validator:(v){
                            if(v==null || v.trim().isEmpty) return 'Please enter description';
                            if(v.trim().length>3000) return 'Description too long';
                            return null;
                          },
                        ),
                        const SizedBox(height:20),
                        const Text('Attachments (optional)',style: TextStyle(fontWeight: FontWeight.bold,color: Color(0xFF006D5B),fontSize:16)),
                        const SizedBox(height:4),
                        const Text('You can upload up to 5 images (jpg, jpeg, png). Max total size: 10MB.',style: TextStyle(fontSize:12,color: Colors.black54)),
                        const SizedBox(height:8),
                        if(_selectedFiles.isNotEmpty)
                          SizedBox(height:100,
                            child: ListView.builder(scrollDirection: Axis.horizontal,itemCount: _selectedFiles.length,
                              itemBuilder:(context,index){
                                final file = _selectedFiles[index];
                                return Stack(children:[
                                  Container(margin: const EdgeInsets.symmetric(horizontal:8),width:100,height:100,decoration: BoxDecoration(borderRadius: BorderRadius.circular(16),boxShadow:[BoxShadow(color: Colors.black26,blurRadius:6,offset: const Offset(0,3))],image: DecorationImage(image: FileImage(File(file.path!)),fit: BoxFit.cover))),
                                  Positioned(top:2,right:2,child: GestureDetector(onTap: ()=>_removeFile(index),child: Container(decoration: const BoxDecoration(color: Colors.black54,shape: BoxShape.circle),child: const Icon(Icons.close,color: Colors.white,size:20))))
                                ]);
                              },
                            ),
                          ),
                        const SizedBox(height:8),
                        GestureDetector(
                          onTap: _selectedFiles.length>=5?null:_pickFiles,
                          child: Container(width:90,height:90,decoration: BoxDecoration(border: Border.all(color: Colors.green.shade700,width:2),borderRadius: BorderRadius.circular(12)),child: Center(child: Icon(Icons.add,size:48,color: Colors.green.shade700))),
                        ),
                        const SizedBox(height:30),
                        SizedBox(width:double.infinity,height:52,
                          child: ElevatedButton(
                            onPressed: _submitComplaint,
                            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF006D5B),foregroundColor: Colors.white,textStyle: const TextStyle(fontSize:18),shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),elevation:6),
                            child: const Text('Submit Complaint'),
                          ),
                        ),
                        const SizedBox(height:30)
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

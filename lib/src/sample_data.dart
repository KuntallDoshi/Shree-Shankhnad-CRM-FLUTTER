const projects = <Map<String, dynamic>>[
  {
    'code': 'AURORA',
    'name': 'Aurora Greens',
    'location': 'Ahmedabad',
    'type': 'Residential plots',
    'plots': '84',
    'available': '31',
    'status': 'Active',
  },
  {
    'code': 'RIVER',
    'name': 'Riverstone Enclave',
    'location': 'Sanand',
    'type': 'Weekend homes',
    'plots': '56',
    'available': '18',
    'status': 'Active',
  },
  {
    'code': 'SKY',
    'name': 'Skyline Industrial Park',
    'location': 'Changodar',
    'type': 'Industrial',
    'plots': '42',
    'available': '0',
    'status': 'Sold out',
  },
];

const plots = <Map<String, dynamic>>[
  {
    'number': 'A-101',
    'project': 'Aurora Greens',
    'size': '1,800 sq ft',
    'rate': '₹1,450',
    'value': '₹26.10L',
    'status': 'Available',
  },
  {
    'number': 'A-102',
    'project': 'Aurora Greens',
    'size': '1,800 sq ft',
    'rate': '₹1,450',
    'value': '₹26.10L',
    'status': 'Booked',
  },
  {
    'number': 'B-208',
    'project': 'Aurora Greens',
    'size': '2,400 sq ft',
    'rate': '₹1,375',
    'value': '₹33.00L',
    'status': 'On hold',
  },
  {
    'number': 'R-07',
    'project': 'Riverstone Enclave',
    'size': '300 sq yd',
    'rate': '₹11,200',
    'value': '₹33.60L',
    'status': 'Sold',
  },
];

const agents = <Map<String, dynamic>>[
  {
    'code': '10000',
    'name': 'Aarav Shah',
    'sponsor': '—',
    'rank': 'General Manager',
    'team': '128',
    'business': '₹3.42Cr',
    'status': 'Active',
  },
  {
    'code': '10001',
    'name': 'Meera Joshi',
    'sponsor': 'Aarav Shah',
    'rank': 'Regional Manager',
    'team': '47',
    'business': '₹1.28Cr',
    'status': 'Active',
  },
  {
    'code': '10002',
    'name': 'Kabir Desai',
    'sponsor': 'Meera Joshi',
    'rank': 'Sales Manager',
    'team': '16',
    'business': '₹62.4L',
    'status': 'Active',
  },
  {
    'code': '10003',
    'name': 'Riya Patel',
    'sponsor': 'Kabir Desai',
    'rank': 'Sales Associate',
    'team': '4',
    'business': '₹26.1L',
    'status': 'Active',
  },
];

const customers = <Map<String, dynamic>>[
  {
    'code': 'CUS-2401',
    'name': 'Nikhil Trivedi',
    'phone': '98250 00101',
    'project': 'Aurora Greens',
    'agent': 'Riya Patel',
    'kyc': 'Verified',
    'stage': 'Booked',
  },
  {
    'code': 'CUS-2402',
    'name': 'Pooja Mehta',
    'phone': '98250 00102',
    'project': 'Riverstone Enclave',
    'agent': 'Kabir Desai',
    'kyc': 'Pending',
    'stage': 'Follow-up',
  },
  {
    'code': 'CUS-2403',
    'name': 'Dev Shah',
    'phone': '98250 00103',
    'project': 'Aurora Greens',
    'agent': 'Meera Joshi',
    'kyc': 'Verified',
    'stage': 'Site visit',
  },
];

const bookings = <Map<String, dynamic>>[
  {
    'booking': 'BK-2026-001',
    'customer': 'Nikhil Trivedi',
    'project': 'Aurora Greens',
    'plot': 'A-102',
    'agent': 'Riya Patel',
    'value': '₹26.10L',
    'paid': '₹2.61L',
    'status': 'Confirmed',
  },
  {
    'booking': 'BK-2026-002',
    'customer': 'Jhanvi Soni',
    'project': 'Riverstone Enclave',
    'plot': 'R-11',
    'agent': 'Kabir Desai',
    'value': '₹34.80L',
    'paid': '₹3.48L',
    'status': 'Pending',
  },
];

const payments = <Map<String, dynamic>>[
  {
    'receipt': 'RCPT-0001',
    'date': '12 Sep 2026',
    'customer': 'Nikhil Trivedi',
    'booking': 'BK-2026-001',
    'type': 'Booking',
    'mode': 'Bank transfer',
    'amount': '₹2,61,000',
    'status': 'Approved',
  },
  {
    'receipt': 'RCPT-0002',
    'date': '21 Sep 2026',
    'customer': 'Jhanvi Soni',
    'booking': 'BK-2026-002',
    'type': 'Advance',
    'mode': 'UPI',
    'amount': '₹3,48,000',
    'status': 'Pending',
  },
];

const commissions = <Map<String, dynamic>>[
  {
    'agent': 'Riya Patel',
    'rank': 'Sales Associate',
    'base': '₹2,61,000',
    'rate': '2.00%',
    'commission': '₹5,220',
    'status': 'Pending',
  },
  {
    'agent': 'Kabir Desai',
    'rank': 'Sales Manager',
    'base': '₹2,61,000',
    'rate': '0.75%',
    'commission': '₹1,958',
    'status': 'Pending',
  },
  {
    'agent': 'Meera Joshi',
    'rank': 'Regional Manager',
    'base': '₹2,61,000',
    'rate': '0.50%',
    'commission': '₹1,305',
    'status': 'Pending',
  },
  {
    'agent': 'Aarav Shah',
    'rank': 'General Manager',
    'base': '₹2,61,000',
    'rate': '0.25%',
    'commission': '₹653',
    'status': 'Pending',
  },
];

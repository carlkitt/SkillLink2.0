module.exports = [
  {
    authorUsername: 'anita_reyes',
    type: 'skill_showcase',
    title: 'Rainproof Bathroom Repipe',
    body: 'Installed a complete rainproof bathroom repipe in Guadalupe, including new fixtures and leak testing. Finished ahead of schedule and left the site clean.',
    images: ['https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=800&q=80'],
    skills: ['Plumbing'],
    category: 'Plumbing',
    location: { type: 'Point', coordinates: [121.0319, 14.5793] },
    likes: ['carlo_tan', 'erika_navarro', 'nina_flores'],
    comments: [
      {
        key: 'comment-1',
        authorUsername: 'miguel_santos',
        text: 'Great work! Do you also handle bathroom fixture installations?',
        replies: [
          {
            authorUsername: 'anita_reyes',
            parentKey: 'comment-1',
            text: 'Yes, I can install sinks, toilets, and showers in the same visit.'
          }
        ]
      },
      {
        key: 'comment-2',
        authorUsername: 'nina_flores',
        text: 'This is the kind of workmanship every homeowner needs. Well done!',
        replies: []
      }
    ]
  },
  {
    authorUsername: 'carlo_tan',
    type: 'skill_showcase',
    title: 'Custom Kitchen Shelf Install',
    body: 'Built and installed custom open shelves for a small kitchen in Mandaluyong. Used durable oak and hidden fasteners for a modern finish.',
    images: ['https://images.unsplash.com/photo-1493809842364-78817add7ffb?auto=format&fit=crop&w=800&q=80'],
    skills: ['Carpentry', 'Woodworking'],
    category: 'Carpentry',
    location: { type: 'Point', coordinates: [121.0440, 14.5823] },
    likes: ['anita_reyes', 'joel_ver'],
    comments: [
      {
        key: 'comment-3',
        authorUsername: 'erika_navarro',
        text: 'Nice finish. Do you also do built-in cabinets?',
        replies: [
          {
            authorUsername: 'carlo_tan',
            parentKey: 'comment-3',
            text: 'Yes, I can design and install cabinets for kitchens and bedrooms.'
          }
        ]
      }
    ]
  },
  {
    authorUsername: 'erika_navarro',
    type: 'availability',
    title: 'Available for Electrical Repairs This Week',
    body: 'Open schedule Thursday and Friday for home lighting maintenance, outlet upgrades, and breaker troubleshooting in Mandaluyong and Makati.',
    images: [],
    skills: ['Electrical'],
    category: 'Electrical',
    location: { type: 'Point', coordinates: [121.0437, 14.5827] },
    likes: ['benjie_ramos'],
    comments: []
  },
  {
    authorUsername: 'liza_cruz',
    type: 'skill_showcase',
    title: 'Launch-Ready E-Commerce Site',
    body: 'Built a responsive online storefront with product pages, checkout, and mobile optimization for a local artisan brand.',
    images: ['https://images.unsplash.com/photo-1498050108023-c5249f4df085?auto=format&fit=crop&w=800&q=80'],
    skills: ['Web Development'],
    category: 'Web Development',
    location: { type: 'Point', coordinates: [121.0763, 14.5794] },
    likes: ['selina_mae', 'miguel_santos'],
    comments: []
  },
  {
    authorUsername: 'miguel_santos',
    type: 'availability',
    title: 'Tutoring Openings for Math and Science',
    body: 'Available evenings for students in Quezon City and nearby areas. I offer exam prep, homework support, and beginner coding lessons.',
    images: [],
    skills: ['Tutoring', 'Math', 'Science'],
    category: 'Tutoring',
    location: { type: 'Point', coordinates: [121.0509, 14.6537] },
    likes: ['liza_cruz'],
    comments: []
  },
  {
    authorUsername: 'benjie_ramos',
    type: 'shop',
    title: 'Handyman Service Package',
    body: 'Affordable handyman package for small repairs and installations. Starts at ₱2,500, includes delivery within San Juan and nearby districts.',
    images: [],
    skills: ['Shop'],
    category: 'Availability',
    location: { type: 'Point', coordinates: [121.0457, 14.6040] },
    likes: ['adam_olano'],
    comments: []
  },
  {
    authorUsername: 'nina_flores',
    type: 'skill_showcase',
    title: 'Slow Leak Detection and Fix',
    body: 'Completed a slow leak detection project with pipe replacement and pressure testing, no disruption to the kitchen.',
    images: ['https://images.unsplash.com/photo-1517841905240-472988babdf9?auto=format&fit=crop&w=800&q=80'],
    skills: ['Plumbing'],
    category: 'Plumbing',
    location: { type: 'Point', coordinates: [121.0349, 14.5766] },
    likes: ['anita_reyes', 'carlo_tan'],
    comments: []
  },
  {
    authorUsername: 'joel_ver',
    type: 'shop',
    title: 'Custom Shelving Quote Available',
    body: 'Get a custom shelving quote for bedrooms, living rooms, and stores. Pricing starts at ₱4,000 depending on materials.',
    images: [],
    skills: ['Carpentry', 'Shop'],
    category: 'Carpentry',
    location: { type: 'Point', coordinates: [121.0598, 14.5769] },
    likes: ['carlo_tan', 'nina_flores'],
    comments: []
  },
  {
    authorUsername: 'adam_olano',
    type: 'announcement',
    title: 'Now Accepting Home Renovation Inquiries',
    body: 'I am accepting new renovation inquiries for living rooms, kitchens, and outdoor spaces. Message me for a free walkthrough estimate.',
    images: [],
    skills: ['General Contracting'],
    category: 'Announcement',
    location: { type: 'Point', coordinates: [121.0334, 14.5784] },
    likes: ['anita_reyes'],
    comments: []
  },
  {
    authorUsername: 'selina_mae',
    type: 'announcement',
    title: 'Local Brands: Book a Marketing Audit',
    body: 'I offer short marketing audits for small service providers who want better online bookings and stronger social presence.',
    images: [],
    skills: ['Marketing'],
    category: 'Marketing',
    location: { type: 'Point', coordinates: [121.0548, 14.6342] },
    likes: ['liza_cruz'],
    comments: []
  },
  {
    authorUsername: 'anita_reyes',
    type: 'wanted_post',
    title: 'Neighborhood Plumbing Help Wanted',
    body: 'Looking for an experienced plumber to fix a leaking kitchen pipe and replace a faucet this week in Guadalupe.',
    images: [],
    skills: ['Plumbing'],
    category: 'Plumbing',
    location: { type: 'Point', coordinates: [121.0320, 14.5781] },
    likes: ['nina_flores'],
    comments: []
  },
  {
    authorUsername: 'liza_cruz',
    type: 'wanted_post',
    title: 'Web Designer Needed for Small Shop',
    body: 'Need a web designer to refresh a one-page portfolio and add contact buttons. Must be available for a quick consult.',
    images: [],
    skills: ['Web Development'],
    category: 'Web Development',
    location: { type: 'Point', coordinates: [121.0761, 14.5799] },
    likes: ['selina_mae'],
    comments: []
  },
  {
    authorUsername: 'miguel_santos',
    type: 'wanted_post',
    title: 'Tutor Needed for High School Chemistry',
    body: 'Seeking a tutor for senior high school chemistry near Quezon City. Prefer evening sessions on weekdays.',
    images: [],
    skills: ['Tutoring', 'Science'],
    category: 'Tutoring',
    location: { type: 'Point', coordinates: [121.0505, 14.6540] },
    likes: ['benjie_ramos'],
    comments: []
  },
  {
    authorUsername: 'erika_navarro',
    type: 'shop',
    title: 'LED Lighting Upgrade Service',
    body: 'Offer includes LED replacement, wiring inspection, and warranty for one month. Available in Mandaluyong and nearby areas.',
    images: [],
    skills: ['Electrical'],
    category: 'Electrical',
    location: { type: 'Point', coordinates: [121.0438, 14.5829] },
    likes: ['carlo_tan'],
    comments: []
  },
  {
    authorUsername: 'benjie_ramos',
    type: 'availability',
    title: 'Saturday Installations and Quick Fixes',
    body: 'Open Saturday afternoon for installation jobs and quick home repairs in San Juan.',
    images: [],
    skills: ['Availability'],
    category: 'Availability',
    location: { type: 'Point', coordinates: [121.0447, 14.6032] },
    likes: ['adam_olano'],
    comments: []
  },
  {
    authorUsername: 'joel_ver',
    type: 'skill_showcase',
    title: 'Bedroom Headboard Install',
    body: 'Installed a floating headboard and LED strip frame for a minimalist bedroom. The homeowner loved the clean finish.',
    images: ['https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?auto=format&fit=crop&w=800&q=80'],
    skills: ['Carpentry'],
    category: 'Carpentry',
    location: { type: 'Point', coordinates: [121.0604, 14.5764] },
    likes: ['carlo_tan'],
    comments: []
  },
  {
    authorUsername: 'nina_flores',
    type: 'wanted_post',
    title: 'Pipe Inspection and Estimate Request',
    body: 'Need someone to inspect a persistent pipe noise and estimate repair costs in Makati.',
    images: [],
    skills: ['Plumbing'],
    category: 'Plumbing',
    location: { type: 'Point', coordinates: [121.0352, 14.5771] },
    likes: ['anita_reyes'],
    comments: []
  },
  {
    authorUsername: 'adam_olano',
    type: 'skill_showcase',
    title: 'Living Room Renovation Preview',
    body: 'Shared progress from a living room renovation. Framing, wall repair, and paint prep completed today.',
    images: ['https://images.unsplash.com/photo-1494526585095-c41746248156?auto=format&fit=crop&w=800&q=80'],
    skills: ['General Contracting'],
    category: 'General Contracting',
    location: { type: 'Point', coordinates: [121.0340, 14.5792] },
    likes: ['benjie_ramos', 'erika_navarro'],
    comments: []
  },
  {
    authorUsername: 'selina_mae',
    type: 'wanted_post',
    title: 'Marketing Copywriter for Local Brand',
    body: 'Looking for a copywriter who can create social posts and ads for a home services audience.',
    images: [],
    skills: ['Marketing'],
    category: 'Marketing',
    location: { type: 'Point', coordinates: [121.0545, 14.6340] },
    likes: ['liza_cruz'],
    comments: []
  },
  {
    authorUsername: 'carlo_tan',
    type: 'availability',
    title: 'Weekday Carpentry Openings',
    body: 'Available weekdays for door repairs, shelf fitting, and small furniture jobs in Mandaluyong.',
    images: [],
    skills: ['Carpentry'],
    category: 'Carpentry',
    location: { type: 'Point', coordinates: [121.0439, 14.5821] },
    likes: ['joel_ver'],
    comments: []
  },
  {
    authorUsername: 'erika_navarro',
    type: 'skill_showcase',
    title: 'Smart Switch Installation',
    body: 'Installed a smart light switch with proper grounding and integration with existing home wiring.',
    images: ['https://images.unsplash.com/photo-1516455590571-18256e5bb9ff?auto=format&fit=crop&w=800&q=80'],
    skills: ['Electrical'],
    category: 'Electrical',
    location: { type: 'Point', coordinates: [121.0441, 14.5824] },
    likes: ['anita_reyes', 'nina_flores'],
    comments: []
  },
  {
    authorUsername: 'benjie_ramos',
    type: 'announcement',
    title: 'Same-Day Small Repairs Available',
    body: 'I can provide same-day small repairs for plumbing, electrical, and carpentry issues in San Juan.',
    images: [],
    skills: ['Handyman'],
    category: 'Announcement',
    location: { type: 'Point', coordinates: [121.0445, 14.6041] },
    likes: ['adam_olano'],
    comments: []
  },
  {
    authorUsername: 'liza_cruz',
    type: 'shop',
    title: 'Website Refresh Package',
    body: 'Fast website refresh package for local service providers. Includes mobile update and contact form.',
    images: [],
    skills: ['Web Development'],
    category: 'Web Development',
    location: { type: 'Point', coordinates: [121.0760, 14.5800] },
    likes: ['selina_mae', 'miguel_santos'],
    comments: []
  }
];

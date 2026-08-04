const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');
const dotenv = require('dotenv');

dotenv.config();

const User = require('./models/user');

async function seed() {
  try {
    await mongoose.connect(process.env.MONGO_URI || 'mongodb://127.0.0.1:27017/skilllink', {
      autoIndex: true
    });

    console.log('Connected to MongoDB');

    // Clear existing users
    await User.deleteMany({});
    console.log('Cleared existing users');

    // Drop any problematic indexes
    try {
      await User.collection.dropIndex('location_2dsphere');
      console.log('Dropped geo index on location');
    } catch (e) {
      // Index might not exist, that's fine
    }

    // Seed test users
    const testUsers = [
      {
        name: 'Juan Dela Cruz',
        username: 'juandelacruz',
        phone: '+639171234567',
        password: 'password123',
        email: 'juan@example.com'
      },
      {
        name: 'Maria Santos',
        username: 'mariasantos',
        phone: '+639981234567',
        password: 'password123',
        email: 'maria@example.com'
      },
      {
        name: 'Rico Lim',
        username: 'ricolim',
        phone: '+639198765432',
        password: 'password123',
        email: 'rico@example.com'
      }
    ];

    for (const userData of testUsers) {
      const user = new User(userData);
      await user.save();
      console.log(`✓ Created user: ${userData.name} (${userData.phone})`);
    }

    console.log('\n✓ Database seeded successfully!');
    console.log('\nTest credentials:');
    testUsers.forEach(u => {
      console.log(`  Phone: ${u.phone} | Password: ${u.password}`);
    });

    await mongoose.connection.close();
    process.exit(0);
  } catch (error) {
    console.error('Seed error:', error.message);
    process.exit(1);
  }
}

seed();

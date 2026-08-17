import { PrismaClient } from '@prisma/client';
import bcrypt from 'bcryptjs';

const prisma = new PrismaClient();

async function main() {
  console.log('Seeding database with roles and users...');

  // Purger la base de données existante pour éviter les conflits de clé primaire
  await prisma.notification.deleteMany({});
  await prisma.grade.deleteMany({});
  await prisma.subject.deleteMany({});
  await prisma.student.deleteMany({});
  await prisma.teacher.deleteMany({});
  await prisma.user.deleteMany({});

  const hashedPassword = await bcrypt.hash('password', 10);

  // 1. Création de l'Administrateur
  const adminUser = await prisma.user.create({
    data: {
      email: 'admin@univ.edu',
      password: hashedPassword,
      role: 'ADMIN',
    },
  });
  console.log(`Admin user created: ${adminUser.email}`);

  // 2. Création de l'Enseignant
  const teacherUser = await prisma.user.create({
    data: {
      email: 'teacher@univ.edu',
      password: hashedPassword,
      role: 'TEACHER',
    },
  });

  const teacher = await prisma.teacher.create({
    data: {
      userId: teacherUser.id,
      firstName: 'Albert',
      lastName: 'Einstein',
      email: 'teacher@univ.edu',
    },
  });
  console.log(`Teacher user and details created: ${teacher.firstName} ${teacher.lastName}`);

  // 3. Création des Étudiants
  const studentUser1 = await prisma.user.create({
    data: {
      email: 'student@univ.edu',
      password: hashedPassword,
      role: 'STUDENT',
    },
  });

  const student1 = await prisma.student.create({
    data: {
      userId: studentUser1.id,
      firstName: 'John',
      lastName: 'Doe',
      email: 'student@univ.edu',
      class: 'Groupe A',
      level: 'Master 1',
    },
  });

  const studentUser2 = await prisma.user.create({
    data: {
      email: 'jane@univ.edu',
      password: hashedPassword,
      role: 'STUDENT',
    },
  });

  const student2 = await prisma.student.create({
    data: {
      userId: studentUser2.id,
      firstName: 'Jane',
      lastName: 'Smith',
      email: 'jane@univ.edu',
      class: 'Groupe B',
      level: 'Master 1',
    },
  });
  console.log(`Student users and details created.`);

  // 4. Création des matières (et assignation de l'enseignant Albert Einstein)
  const mathSubject = await prisma.subject.create({
    data: {
      name: 'Mathématiques',
      credits: 4,
      description: 'Algèbre linéaire et Analyse complexe',
      teacherId: teacher.id,
    },
  });

  const physicsSubject = await prisma.subject.create({
    data: {
      name: 'Physique',
      credits: 3,
      description: 'Thermodynamique et Électromagnétisme',
      teacherId: teacher.id,
    },
  });

  // Une matière sans enseignant pour l'instant (à attribuer par l'admin)
  const mobileSubject = await prisma.subject.create({
    data: {
      name: 'Développement Mobile',
      credits: 5,
      description: 'Programmation Flutter & Dart',
    },
  });
  console.log(`Subjects created and assigned.`);

  // 5. Ajout de quelques notes (dont certaines validées et d'autres non)
  await prisma.grade.create({
    data: {
      value: 14.5,
      type: 'CC',
      studentId: student1.id,
      subjectId: mathSubject.id,
      isValidated: true,
    },
  });

  await prisma.grade.create({
    data: {
      value: 9.0,
      type: 'Examen',
      studentId: student1.id,
      subjectId: mathSubject.id,
      isValidated: false, // En attente de validation admin
    },
  });

  await prisma.grade.create({
    data: {
      value: 16.0,
      type: 'Examen',
      studentId: student1.id,
      subjectId: physicsSubject.id,
      isValidated: true,
    },
  });

  await prisma.grade.create({
    data: {
      value: 12.0,
      type: 'TP',
      studentId: student2.id,
      subjectId: mathSubject.id,
      isValidated: true,
    },
  });

  console.log(`Initial grades seeded.`);

  // 6. Création de notifications
  await prisma.notification.create({
    data: {
      title: 'Nouvelle note ajoutée',
      message: 'Votre note de 16.0 en Physique a été publiée.',
      studentId: student1.id,
    },
  });

  await prisma.notification.create({
    data: {
      title: 'Validation en cours',
      message: 'Votre note d\'Examen en Mathématiques est en cours de validation.',
      studentId: student1.id,
    },
  });

  console.log('Database seeding finished successfully!');
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });

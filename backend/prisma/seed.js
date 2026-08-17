"use strict";
var __awaiter = (this && this.__awaiter) || function (thisArg, _arguments, P, generator) {
    function adopt(value) { return value instanceof P ? value : new P(function (resolve) { resolve(value); }); }
    return new (P || (P = Promise))(function (resolve, reject) {
        function fulfilled(value) { try { step(generator.next(value)); } catch (e) { reject(e); } }
        function rejected(value) { try { step(generator["throw"](value)); } catch (e) { reject(e); } }
        function step(result) { result.done ? resolve(result.value) : adopt(result.value).then(fulfilled, rejected); }
        step((generator = generator.apply(thisArg, _arguments || [])).next());
    });
};
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
const client_1 = require("@prisma/client");
const bcryptjs_1 = __importDefault(require("bcryptjs"));
const prisma = new client_1.PrismaClient();
function main() {
    return __awaiter(this, void 0, void 0, function* () {
        console.log('Seeding database with roles and users...');
        // Purger la base de données existante pour éviter les conflits de clé primaire
        yield prisma.notification.deleteMany({});
        yield prisma.grade.deleteMany({});
        yield prisma.subject.deleteMany({});
        yield prisma.student.deleteMany({});
        yield prisma.teacher.deleteMany({});
        yield prisma.user.deleteMany({});
        const hashedPassword = yield bcryptjs_1.default.hash('password', 10);
        // 1. Création de l'Administrateur
        const adminUser = yield prisma.user.create({
            data: {
                email: 'admin@univ.edu',
                password: hashedPassword,
                role: 'ADMIN',
            },
        });
        console.log(`Admin user created: ${adminUser.email}`);
        // 2. Création de l'Enseignant
        const teacherUser = yield prisma.user.create({
            data: {
                email: 'teacher@univ.edu',
                password: hashedPassword,
                role: 'TEACHER',
            },
        });
        const teacher = yield prisma.teacher.create({
            data: {
                userId: teacherUser.id,
                firstName: 'Albert',
                lastName: 'Einstein',
                email: 'teacher@univ.edu',
            },
        });
        console.log(`Teacher user and details created: ${teacher.firstName} ${teacher.lastName}`);
        // 3. Création des Étudiants
        const studentUser1 = yield prisma.user.create({
            data: {
                email: 'student@univ.edu',
                password: hashedPassword,
                role: 'STUDENT',
            },
        });
        const student1 = yield prisma.student.create({
            data: {
                userId: studentUser1.id,
                firstName: 'John',
                lastName: 'Doe',
                email: 'student@univ.edu',
                class: 'Groupe A',
                level: 'Master 1',
            },
        });
        const studentUser2 = yield prisma.user.create({
            data: {
                email: 'jane@univ.edu',
                password: hashedPassword,
                role: 'STUDENT',
            },
        });
        const student2 = yield prisma.student.create({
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
        const mathSubject = yield prisma.subject.create({
            data: {
                name: 'Mathématiques',
                credits: 4,
                description: 'Algèbre linéaire et Analyse complexe',
                teacherId: teacher.id,
            },
        });
        const physicsSubject = yield prisma.subject.create({
            data: {
                name: 'Physique',
                credits: 3,
                description: 'Thermodynamique et Électromagnétisme',
                teacherId: teacher.id,
            },
        });
        // Une matière sans enseignant pour l'instant (à attribuer par l'admin)
        const mobileSubject = yield prisma.subject.create({
            data: {
                name: 'Développement Mobile',
                credits: 5,
                description: 'Programmation Flutter & Dart',
            },
        });
        console.log(`Subjects created and assigned.`);
        // 5. Ajout de quelques notes (dont certaines validées et d'autres non)
        yield prisma.grade.create({
            data: {
                value: 14.5,
                type: 'CC',
                studentId: student1.id,
                subjectId: mathSubject.id,
                isValidated: true,
            },
        });
        yield prisma.grade.create({
            data: {
                value: 9.0,
                type: 'Examen',
                studentId: student1.id,
                subjectId: mathSubject.id,
                isValidated: false, // En attente de validation admin
            },
        });
        yield prisma.grade.create({
            data: {
                value: 16.0,
                type: 'Examen',
                studentId: student1.id,
                subjectId: physicsSubject.id,
                isValidated: true,
            },
        });
        yield prisma.grade.create({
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
        yield prisma.notification.create({
            data: {
                title: 'Nouvelle note ajoutée',
                message: 'Votre note de 16.0 en Physique a été publiée.',
                studentId: student1.id,
            },
        });
        yield prisma.notification.create({
            data: {
                title: 'Validation en cours',
                message: 'Votre note d\'Examen en Mathématiques est en cours de validation.',
                studentId: student1.id,
            },
        });
        console.log('Database seeding finished successfully!');
    });
}
main()
    .catch((e) => {
    console.error(e);
    process.exit(1);
})
    .finally(() => __awaiter(void 0, void 0, void 0, function* () {
    yield prisma.$disconnect();
}));

import express, { Request, Response, NextFunction } from 'express';
import cors from 'cors';
import dotenv from 'dotenv';
import jwt from 'jsonwebtoken';
import bcrypt from 'bcryptjs';
import { PrismaClient, Role } from '@prisma/client';

dotenv.config();

const app = express();
const prisma = new PrismaClient();
const PORT = process.env.PORT || 3000;
const JWT_SECRET = process.env.JWT_SECRET || 'university-secret-key-12345';

app.use(cors());
app.use(express.json());

// --- TYPES & MIDDLEWARES ---

interface AuthRequest extends Request {
  user?: {
    id: number;
    email: string;
    role: Role;
    studentId?: number;
    teacherId?: number;
  };
}

// Authentification Middleware
const authenticateToken = async (req: AuthRequest, res: Response, next: NextFunction) => {
  const authHeader = req.headers['authorization'];
  const token = authHeader && authHeader.split(' ')[1];

  if (!token) {
    return res.status(401).json({ error: 'Accès non autorisé : Token manquant' });
  }

  try {
    const decoded = jwt.verify(token, JWT_SECRET) as { id: number; email: string; role: Role };
    
    // Récupérer les identifiants spécifiques au rôle
    let studentId: number | undefined;
    let teacherId: number | undefined;

    if (decoded.role === 'STUDENT') {
      const student = await prisma.student.findUnique({ where: { userId: decoded.id } });
      if (student) studentId = student.id;
    } else if (decoded.role === 'TEACHER') {
      const teacher = await prisma.teacher.findUnique({ where: { userId: decoded.id } });
      if (teacher) teacherId = teacher.id;
    }

    req.user = {
      ...decoded,
      studentId,
      teacherId,
    };
    next();
  } catch (error) {
    return res.status(403).json({ error: 'Accès interdit : Token invalide' });
  }
};

// Middleware d'autorisation par rôle
const requireRole = (allowedRoles: Role[]) => {
  return (req: AuthRequest, res: Response, next: NextFunction) => {
    if (!req.user || !allowedRoles.includes(req.user.role)) {
      return res.status(403).json({ error: 'Permission refusée' });
    }
    next();
  };
};

// --- ROUTES AUTHENTIFICATION ---

// Connexion
app.post('/api/auth/login', async (req: Request, res: Response) => {
  const { email, password } = req.body;

  if (!email || !password) {
    return res.status(400).json({ error: 'Veuillez fournir un email et un mot de passe' });
  }

  try {
    const user = await prisma.user.findUnique({
      where: { email },
      include: {
        student: true,
        teacher: true,
      },
    });

    if (!user) {
      return res.status(401).json({ error: 'Identifiants invalides' });
    }

    const isMatch = await bcrypt.compare(password, user.password);
    if (!isMatch) {
      return res.status(401).json({ error: 'Identifiants invalides' });
    }

    const token = jwt.sign(
      { id: user.id, email: user.email, role: user.role },
      JWT_SECRET,
      { expiresIn: '24h' }
    );

    res.json({
      token,
      user: {
        id: user.id,
        email: user.email,
        role: user.role,
        firstName: user.student?.firstName || user.teacher?.firstName || 'Admin',
        lastName: user.student?.lastName || user.teacher?.lastName || '',
        studentId: user.student?.id,
        teacherId: user.teacher?.id,
      },
    });
  } catch (error) {
    res.status(500).json({ error: 'Erreur lors de la connexion' });
  }
});

// Profil connecté
app.get('/api/profile', authenticateToken, async (req: AuthRequest, res: Response) => {
  try {
    const user = await prisma.user.findUnique({
      where: { id: req.user?.id },
      include: {
        student: true,
        teacher: {
          include: { subjects: true },
        },
      },
    });

    if (!user) {
      return res.status(404).json({ error: 'Utilisateur non trouvé' });
    }

    res.json({
      id: user.id,
      email: user.email,
      role: user.role,
      student: user.student,
      teacher: user.teacher,
    });
  } catch (error) {
    res.status(500).json({ error: 'Erreur de récupération du profil' });
  }
});

// --- GESTION DES UTILISATEURS (ADMIN ONLY) ---

// Lister tous les utilisateurs
app.get('/api/users', authenticateToken, requireRole(['ADMIN']), async (req: AuthRequest, res: Response) => {
  try {
    const users = await prisma.user.findMany({
      include: {
        student: true,
        teacher: true,
      },
      orderBy: { id: 'desc' },
    });
    res.json(users);
  } catch (error) {
    res.status(500).json({ error: 'Erreur de récupération des utilisateurs' });
  }
});

// Créer un utilisateur (Étudiant ou Enseignant)
app.post('/api/users', authenticateToken, requireRole(['ADMIN']), async (req: AuthRequest, res: Response) => {
  const { email, password, role, firstName, lastName, className, level } = req.body;

  if (!email || !password || !role || !firstName || !lastName) {
    return res.status(400).json({ error: 'Veuillez remplir tous les champs obligatoires' });
  }

  try {
    const existingUser = await prisma.user.findUnique({ where: { email } });
    if (existingUser) {
      return res.status(400).json({ error: 'Cet email est déjà utilisé' });
    }

    const hashedPassword = await bcrypt.hash(password, 10);

    const newUser = await prisma.user.create({
      data: {
        email,
        password: hashedPassword,
        role: role as Role,
      },
    });

    if (role === 'STUDENT') {
      await prisma.student.create({
        data: {
          userId: newUser.id,
          firstName,
          lastName,
          email,
          class: className || 'Non assigné',
          level: level || 'Non assigné',
        },
      });
    } else if (role === 'TEACHER') {
      await prisma.teacher.create({
        data: {
          userId: newUser.id,
          firstName,
          lastName,
          email,
        },
      });
    }

    const fullUser = await prisma.user.findUnique({
      where: { id: newUser.id },
      include: { student: true, teacher: true },
    });

    res.status(201).json(fullUser);
  } catch (error) {
    res.status(500).json({ error: 'Erreur lors de la création de l\'utilisateur' });
  }
});

// Modifier un utilisateur
app.put('/api/users/:id', authenticateToken, requireRole(['ADMIN']), async (req: AuthRequest, res: Response) => {
  const id = parseInt(req.params.id);
  const { firstName, lastName, className, level, email, password } = req.body;

  try {
    const user = await prisma.user.findUnique({
      where: { id },
      include: { student: true, teacher: true },
    });

    if (!user) {
      return res.status(404).json({ error: 'Utilisateur non trouvé' });
    }

    const updateData: any = {};
    if (email) updateData.email = email;
    if (password) updateData.password = await bcrypt.hash(password, 10);

    if (Object.keys(updateData).length > 0) {
      await prisma.user.update({
        where: { id },
        data: updateData,
      });
    }

    if (user.role === 'STUDENT' && user.student) {
      await prisma.student.update({
        where: { id: user.student.id },
        data: {
          firstName: firstName || user.student.firstName,
          lastName: lastName || user.student.lastName,
          email: email || user.student.email,
          class: className !== undefined ? className : user.student.class,
          level: level !== undefined ? level : user.student.level,
        },
      });
    } else if (user.role === 'TEACHER' && user.teacher) {
      await prisma.teacher.update({
        where: { id: user.teacher.id },
        data: {
          firstName: firstName || user.teacher.firstName,
          lastName: lastName || user.teacher.lastName,
          email: email || user.teacher.email,
        },
      });
    }

    const updatedUser = await prisma.user.findUnique({
      where: { id },
      include: { student: true, teacher: true },
    });

    res.json(updatedUser);
  } catch (error) {
    res.status(500).json({ error: 'Erreur lors de la modification de l\'utilisateur' });
  }
});

// Supprimer un utilisateur
app.delete('/api/users/:id', authenticateToken, requireRole(['ADMIN']), async (req: AuthRequest, res: Response) => {
  const id = parseInt(req.params.id);

  try {
    await prisma.user.delete({ where: { id } });
    res.json({ message: 'Utilisateur supprimé avec succès' });
  } catch (error) {
    res.status(500).json({ error: 'Erreur lors de la suppression de l\'utilisateur' });
  }
});

// --- GESTION DES MATIÈRES (SUBJECTS) ---

// Lister les matières
app.get('/api/subjects', authenticateToken, async (req: AuthRequest, res: Response) => {
  try {
    let subjects;

    if (req.user?.role === 'TEACHER' && req.user.teacherId) {
      // Un enseignant ne voit que ses matières assignées
      subjects = await prisma.subject.findMany({
        where: { teacherId: req.user.teacherId },
        include: { teacher: true },
      });
    } else {
      // Étudiants et Admins voient tout
      subjects = await prisma.subject.findMany({
        include: { teacher: true },
        orderBy: { name: 'asc' },
      });
    }

    res.json(subjects);
  } catch (error) {
    res.status(500).json({ error: 'Erreur de récupération des matières' });
  }
});

// Créer une matière (ADMIN ONLY)
app.post('/api/subjects', authenticateToken, requireRole(['ADMIN']), async (req: AuthRequest, res: Response) => {
  const { name, credits, description, teacherId } = req.body;

  if (!name || !credits) {
    return res.status(400).json({ error: 'Le nom et les crédits sont requis' });
  }

  try {
    const subject = await prisma.subject.create({
      data: {
        name,
        credits: parseInt(credits),
        description,
        teacherId: teacherId ? parseInt(teacherId) : null,
      },
      include: { teacher: true },
    });
    res.status(201).json(subject);
  } catch (error) {
    res.status(500).json({ error: 'Erreur lors de la création de la matière' });
  }
});

// Modifier/Assigner une matière (ADMIN ONLY)
app.put('/api/subjects/:id', authenticateToken, requireRole(['ADMIN']), async (req: AuthRequest, res: Response) => {
  const id = parseInt(req.params.id);
  const { name, credits, description, teacherId } = req.body;

  try {
    const subject = await prisma.subject.update({
      where: { id },
      data: {
        name,
        credits: credits ? parseInt(credits) : undefined,
        description,
        teacherId: teacherId !== undefined ? (teacherId ? parseInt(teacherId) : null) : undefined,
      },
      include: { teacher: true },
    });
    res.json(subject);
  } catch (error) {
    res.status(500).json({ error: 'Erreur lors de la mise à jour de la matière' });
  }
});

// Archiver/Supprimer une matière (ADMIN ONLY)
app.delete('/api/subjects/:id', authenticateToken, requireRole(['ADMIN']), async (req: AuthRequest, res: Response) => {
  const id = parseInt(req.params.id);
  try {
    await prisma.subject.delete({ where: { id } });
    res.json({ message: 'Matière supprimée avec succès' });
  } catch (error) {
    res.status(500).json({ error: 'Erreur lors de la suppression de la matière' });
  }
});

// --- GESTION DES NOTES (GRADES) ---

// Lister les notes
app.get('/api/grades', authenticateToken, async (req: AuthRequest, res: Response) => {
  try {
    let grades;

    if (req.user?.role === 'STUDENT' && req.user.studentId) {
      // Un étudiant ne voit que ses propres notes VALIDÉES par l'admin
      grades = await prisma.grade.findMany({
        where: { studentId: req.user.studentId, isValidated: true },
        include: { subject: { include: { teacher: true } } },
        orderBy: { date: 'desc' },
      });
    } else if (req.user?.role === 'TEACHER' && req.user.teacherId) {
      // Un enseignant voit toutes les notes des matières qui lui sont assignées
      grades = await prisma.grade.findMany({
        where: {
          subject: { teacherId: req.user.teacherId },
        },
        include: {
          subject: true,
          student: true,
        },
        orderBy: { date: 'desc' },
      });
    } else {
      // Un admin voit toutes les notes
      grades = await prisma.grade.findMany({
        include: {
          subject: true,
          student: true,
        },
        orderBy: { date: 'desc' },
      });
    }

    res.json(grades);
  } catch (error) {
    res.status(500).json({ error: 'Erreur lors du chargement des notes' });
  }
});

// Ajouter une note (TEACHER ou ADMIN)
app.post('/api/grades', authenticateToken, requireRole(['TEACHER', 'ADMIN']), async (req: AuthRequest, res: Response) => {
  const { value, type, studentId, subjectId } = req.body;

  if (value === undefined || !type || !studentId || !subjectId) {
    return res.status(400).json({ error: 'Veuillez remplir tous les champs de la note' });
  }

  try {
    const subject = await prisma.subject.findUnique({ where: { id: parseInt(subjectId) } });
    if (!subject) {
      return res.status(404).json({ error: 'Matière non trouvée' });
    }

    // Sécurité : Un enseignant ne peut ajouter des notes que dans sa propre matière
    if (req.user?.role === 'TEACHER' && subject.teacherId !== req.user.teacherId) {
      return res.status(403).json({ error: 'Vous n\'êtes pas assigné à cette matière' });
    }

    // Par défaut, la note créée par l'enseignant n'est pas validée.
    // Si créée par l'admin, elle est validée d'office.
    const isValidated = req.user?.role === 'ADMIN';

    const grade = await prisma.grade.create({
      data: {
        value: parseFloat(value),
        type,
        studentId: parseInt(studentId),
        subjectId: parseInt(subjectId),
        isValidated,
      },
      include: {
        subject: true,
        student: true,
      },
    });

    // Si l'admin crée directement, on notifie l'étudiant
    if (isValidated) {
      await prisma.notification.create({
        data: {
          title: 'Nouvelle note publiée',
          message: `Votre note de ${value} en ${subject.name} (${type}) a été publiée.`,
          studentId: parseInt(studentId),
        },
      });
    }

    res.status(201).json(grade);
  } catch (error) {
    res.status(500).json({ error: 'Erreur lors de l\'ajout de la note' });
  }
});

// Modifier une note (TEACHER ou ADMIN)
app.put('/api/grades/:id', authenticateToken, requireRole(['TEACHER', 'ADMIN']), async (req: AuthRequest, res: Response) => {
  const id = parseInt(req.params.id);
  const { value, type } = req.body;

  try {
    const existingGrade = await prisma.grade.findUnique({
      where: { id },
      include: { subject: true },
    });

    if (!existingGrade) {
      return res.status(404).json({ error: 'Note non trouvée' });
    }

    // Sécurité : Un enseignant ne peut modifier que les notes de sa propre matière
    if (req.user?.role === 'TEACHER' && existingGrade.subject.teacherId !== req.user.teacherId) {
      return res.status(403).json({ error: 'Vous n\'êtes pas autorisé à modifier cette note' });
    }

    // Sécurité : Un enseignant ne peut modifier une note si elle a déjà été validée par l'admin
    if (req.user?.role === 'TEACHER' && existingGrade.isValidated) {
      return res.status(403).json({ error: 'Cette note a déjà été validée par la scolarité et ne peut plus être modifiée' });
    }

    const updatedGrade = await prisma.grade.update({
      where: { id },
      data: {
        value: value !== undefined ? parseFloat(value) : undefined,
        type: type || undefined,
      },
      include: {
        subject: true,
        student: true,
      },
    });

    res.json(updatedGrade);
  } catch (error) {
    res.status(500).json({ error: 'Erreur lors de la modification de la note' });
  }
});

// Valider une note (ADMIN ONLY)
app.post('/api/grades/:id/validate', authenticateToken, requireRole(['ADMIN']), async (req: AuthRequest, res: Response) => {
  const id = parseInt(req.params.id);

  try {
    const grade = await prisma.grade.update({
      where: { id },
      data: { isValidated: true },
      include: { subject: true },
    });

    // Envoyer une notification à l'étudiant
    await prisma.notification.create({
      data: {
        title: 'Note validée et publiée',
        message: `Votre note de ${grade.value} en ${grade.subject.name} (${grade.type}) est désormais disponible.`,
        studentId: grade.studentId,
      },
    });

    res.json({ message: 'Note validée et publiée avec succès', grade });
  } catch (error) {
    res.status(500).json({ error: 'Erreur lors de la validation de la note' });
  }
});

// --- RÉSULTATS & MOYENNES (RESULTS) ---

app.get('/api/results', authenticateToken, async (req: AuthRequest, res: Response) => {
  try {
    let targetStudentId = req.user?.studentId;

    // Si c'est un admin ou un enseignant, ils peuvent passer un ?studentId en query parameter
    if (req.user?.role !== 'STUDENT' && req.query.studentId) {
      targetStudentId = parseInt(req.query.studentId as string);
    }

    if (!targetStudentId) {
      return res.status(400).json({ error: 'Aucun étudiant spécifié' });
    }

    // Récupérer uniquement les notes validées par l'admin pour le calcul des moyennes
    const grades = await prisma.grade.findMany({
      where: { studentId: targetStudentId, isValidated: true },
      include: { subject: true },
    });

    const student = await prisma.student.findUnique({
      where: { id: targetStudentId },
    });

    let totalPoints = 0;
    let totalCredits = 0;
    let validatedCredits = 0;

    // Regrouper les notes par matière pour calculer la moyenne par matière
    const subjectGrades: Record<number, { sum: number, count: number, credits: number, name: string }> = {};

    grades.forEach(grade => {
      if (!subjectGrades[grade.subjectId]) {
        subjectGrades[grade.subjectId] = { sum: 0, count: 0, credits: grade.subject.credits, name: grade.subject.name };
        totalCredits += grade.subject.credits;
      }
      subjectGrades[grade.subjectId].sum += grade.value;
      subjectGrades[grade.subjectId].count += 1;
    });

    const details: any[] = [];

    for (const subjectId in subjectGrades) {
      const data = subjectGrades[subjectId];
      const avg = data.sum / data.count;
      totalPoints += avg * data.credits;
      
      const isValid = avg >= 10;
      if (isValid) {
        validatedCredits += data.credits;
      }

      details.push({
        subjectId: parseInt(subjectId),
        subjectName: data.name,
        average: Number(avg.toFixed(2)),
        credits: data.credits,
        isValidated: isValid,
      });
    }

    const globalAverage = totalCredits > 0 ? (totalPoints / totalCredits).toFixed(2) : 0;
    
    // Statut Académique
    let academicStatus = 'En attente';
    if (totalCredits > 0) {
      if (validatedCredits === totalCredits) {
        academicStatus = 'Admis';
      } else if (Number(globalAverage) >= 10) {
        academicStatus = 'Admis par compensation';
      } else {
        academicStatus = 'Ajourné';
      }
    }

    res.json({
      student,
      globalAverage: Number(globalAverage),
      validatedCredits,
      totalCredits,
      academicStatus,
      subjectsDetails: details,
    });
  } catch (error) {
    res.status(500).json({ error: 'Erreur lors du calcul des résultats' });
  }
});

// --- NOTIFICATIONS ---

// Récupérer les notifications de l'étudiant connecté
app.get('/api/notifications', authenticateToken, async (req: AuthRequest, res: Response) => {
  try {
    if (req.user?.role !== 'STUDENT' || !req.user.studentId) {
      // Les non-étudiants reçoivent un tableau vide ou toutes
      const notifications = await prisma.notification.findMany({
        orderBy: { date: 'desc' },
      });
      return res.json(notifications);
    }

    const notifications = await prisma.notification.findMany({
      where: { studentId: req.user.studentId },
      orderBy: { date: 'desc' },
    });
    res.json(notifications);
  } catch (error) {
    res.status(500).json({ error: 'Erreur de récupération des notifications' });
  }
});

// Marquer une notification comme lue
app.put('/api/notifications/:id/read', authenticateToken, async (req: AuthRequest, res: Response) => {
  const id = parseInt(req.params.id);

  try {
    const notification = await prisma.notification.update({
      where: { id },
      data: { isRead: true },
    });
    res.json(notification);
  } catch (error) {
    res.status(500).json({ error: 'Erreur de mise à jour de la notification' });
  }
});

// Envoyer une notification (ADMIN ou TEACHER)
app.post('/api/notifications', authenticateToken, requireRole(['ADMIN', 'TEACHER']), async (req: AuthRequest, res: Response) => {
  const { title, message, studentId } = req.body;

  if (!title || !message || !studentId) {
    return res.status(400).json({ error: 'Champs manquants' });
  }

  try {
    const notif = await prisma.notification.create({
      data: {
        title,
        message,
        studentId: parseInt(studentId),
      },
    });
    res.status(201).json(notif);
  } catch (error) {
    res.status(500).json({ error: 'Erreur de création de la notification' });
  }
});

// --- LISTE DES PROFS (ADMIN ONLY - POUR ASSIGNATION) ---
app.get('/api/teachers', authenticateToken, requireRole(['ADMIN']), async (req: AuthRequest, res: Response) => {
  try {
    const teachers = await prisma.teacher.findMany({
      orderBy: { lastName: 'asc' },
    });
    res.json(teachers);
  } catch (error) {
    res.status(500).json({ error: 'Erreur de récupération des enseignants' });
  }
});

// --- LISTE DES ÉTUDIANTS (ADMIN ET TEACHER) ---
app.get('/api/students', authenticateToken, requireRole(['ADMIN', 'TEACHER']), async (req: AuthRequest, res: Response) => {
  try {
    const students = await prisma.student.findMany({
      orderBy: { lastName: 'asc' },
    });
    res.json(students);
  } catch (error) {
    res.status(500).json({ error: 'Erreur de récupération des étudiants' });
  }
});

app.listen(PORT, () => {
  console.log(`Server is running on http://localhost:${PORT}`);
});

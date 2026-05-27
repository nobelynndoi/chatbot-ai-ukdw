package com.chatbot.informatika.dao;

import com.chatbot.informatika.model.Course;
import java.util.ArrayList;
import java.util.List;
import java.util.stream.Collectors;

public class CourseRepository {
    private final List<Course> courses = new ArrayList<>();

    public CourseRepository() {

        courses.add(new Course("EL1133", "English for Going Global", 1, "-", false));
        courses.add(new Course("MH1013", "Pendidikan Agama Kristen", 1, "-", false));
        courses.add(new Course("MH1033", "Bahasa Indonesia", 1, "-", false));
        courses.add(new Course("TI0203", "Interaksi Manusia dan Komputer", 1, "-", false));
        courses.add(new Course("TI0012", "Teknologi Komputer", 1, "-", false));
        courses.add(new Course("TI0021", "Praktikum Teknologi Komputer", 1, "Sedang ambil TeKom-TI0012 OR TeKom >= E", false));
        courses.add(new Course("TI0033", "Matematika Teknik", 1, "-", false));
        courses.add(new Course("TI0043", "Logika Matematika", 1, "-", false));
        courses.add(new Course("MH1083", "Pendidikan Kewarganegaraan", 1, "-", false));

        courses.add(new Course("TI0052", "Jaringan Komputer", 2, "-", false));
        courses.add(new Course("TI0061", "Praktikum Jaringan Komputer", 2, "Sedang ambil JarKom-TI0052 OR JarKom >= E", false));
        courses.add(new Course("TI0073", "Algoritma dan Pemrograman", 2, "-", false));
        courses.add(new Course("TI0082", "Praktikum Algoritma dan Pemrograman", 2, "Sedang ambil AlPro-TI0073 OR AlPro >= E", false));
        courses.add(new Course("TI0093", "Matematika Diskrit", 2, "-", false));
        courses.add(new Course("TI0103", "Arsitektur dan Organisasi Komputer", 2, "-", false));
        courses.add(new Course("TI0113", "Statistik", 2, "-", false));

        courses.add(new Course("TI0133", "Struktur Data", 3, "AlPro >= D", false));
        courses.add(new Course("TI0141", "Praktikum Struktur Data", 3, "Sedang ambil StrukDat-TI0133 OR StrukDat >= E", false));
        courses.add(new Course("TI0153", "Infrastruktur LAN", 3, "JarKom-TI0052 >= D", false));
        courses.add(new Course("TI0161", "Praktikum Infrastruktur LAN", 3, "Sedang ambil InLAN-TI0153 OR InLAN >= E", false));
        courses.add(new Course("TI0173", "Sistem Basis Data", 3, "SKS tempuh >= 30", false));
        courses.add(new Course("TI0181", "Praktikum Sistem Basis Data", 3, "Sedang ambil SBD-TI0173 OR SBD >= E", false));
        courses.add(new Course("TI0193", "Riset Operasi", 3, "SKS tempuh >= 30", false));
        courses.add(new Course("TI0213", "Sistem Operasi", 3, "SKS tempuh >= 30", false));

        courses.add(new Course("MH1073", "Pendidikan Pancasila", 4, "SKS Tempuh >= 40", false));
        courses.add(new Course("TI0243", "Pemrograman Web", 4, "AlPro >= D & SBD >= D", false));
        courses.add(new Course("TI0251", "Praktikum Pemrograman Web", 4, "Sedang ambil ProgWeb-TI0243 OR ProgWeb-TI0243 >= E", false));
        courses.add(new Course("TI0263", "Kecerdasan Buatan", 4, "SKS Tempuh >= 47", false));
        courses.add(new Course("TI0273", "Keamanan Komputer", 4, "SKS Tempuh >= 47", false));
        courses.add(new Course("TI0302", "Etika Profesi Teknologi Informasi", 4, "SKS Tempuh >= 47", false));
        courses.add(new Course("TI0373", "Rekayasa Perangkat Lunak Berorientasi Obyek", 4, "StrukDat >= D", false));
        courses.add(new Course("TI0382", "Praktikum Rekayasa Perangkat Lunak Berorientasi Obyek", 4, "Sedang ambil RPL-BO-TI0373 OR RPL-BO-TI0373 >= E", false));

        courses.add(new Course("TI0313", "Manajemen Proyek Teknologi Informasi", 5, "SKS tempuh >= 73", false));

        courses.add(new Course("TI5013", "Pola Desain Antarmuka Pengguna", 5, "IMK >= C", true));
        courses.add(new Course("TI5023", "Desain Eksperimental", 5, "SKS tempuh >= 70", true));
        courses.add(new Course("TI5033", "Desain dan Evaluasi Antarmuka", 5, "IMK >= D & Statistik >= D", true));
        courses.add(new Course("TI4023", "Pemodelan Proses Bisnis", 5, "RPL >= C", true));
        courses.add(new Course("TI4033", "Test Engineering", 5, "RPL >= C", true));

        courses.add(new Course("TI0323", "Riset Teknologi Informasi", 6, "SKS lulus >= 100 & BhsInd >= D", false));
        courses.add(new Course("TI0333", "Kuliah Kerja Nyata", 6, "SKS lulus >= 90 tanpa nilai E", false));

        courses.add(new Course("TI6033", "Internet of Things", 6, "AlPro >= C & JarKom >= C", true));
        courses.add(new Course("TI6043", "Machine Learning", 6, "AI >= C", true));
        courses.add(new Course("TI6053", "Jaringan Syaraf Tiruan", 6, "AI >= C", true));
        courses.add(new Course("TI6063", "Knowledge-Based System", 6, "AI >= C", true));
        courses.add(new Course("TI6073", "Pemrosesan Bahasa Natural", 6, "SKS tempuh >= 51", true));
        courses.add(new Course("TI6083", "Pemrosesan Citra Digital", 6, "SKS tempuh >= 51", true));
        courses.add(new Course("TI6093", "Pemrosesan Sinyal Digital", 6, "SKS tempuh >= 51", true));
        courses.add(new Course("TI6103", "Game Engine", 6, "SKS tempuh >= 51", true));
        courses.add(new Course("TI6113", "Pemrograman Perangkat Bergerak Berbasis Android", 6, "PBO >= C OR RPL-BO >= C", true));
        courses.add(new Course("TI6123", "Pemrograman Perangkat Bergerak Berbasis iOS", 6, "PBO >= C OR RPL-BO >= C", true));
        courses.add(new Course("TI6133", "Pemrograman Perangkat Bergerak Berbasis Hybrid", 6, "PBO >= C OR RPL-BO >= C", true));
        courses.add(new Course("TI6143", "Pemrograman Desktop", 6, "StrukDat >= D", true));
        courses.add(new Course("TI6153", "Pemrograman Web Lanjut", 6, "ProgWeb >= C", true));

        courses.add(new Course("TI0353", "Kerja Praktik", 7, "SKS lulus >= 100", false));

        courses.add(new Course("TI3013", "Administrasi Basis Data", 7, "SBD >= C & PrSBD >= C", true));
        courses.add(new Course("TI3033", "Data Warehouse", 7, "SBD >= C & PrSBD >= C", true));
        courses.add(new Course("TI3043", "Basis Data Terdistribusi", 7, "SBD >= C", true));
        courses.add(new Course("TI3053", "Keamanan Basis Data", 7, "SBD >= C", true));
        courses.add(new Course("TI3063", "Administrasi Basis Data Non Relasional", 7, "SBD >= C", true));
        courses.add(new Course("TI8023", "Enterprise Network", 7, "InLAN >= C OR RS-TI0153 >= C", true));
        courses.add(new Course("TI8033", "Cloud Infrastructure", 7, "SKS lulus >= 51 & JarKom >= C & SO >= C", true));
        courses.add(new Course("TI8043", "Pengantar Keamanan Jaringan", 7, "JarKom >= C", true));
        courses.add(new Course("TI8053", "Jaringan Nir Kabel", 7, "InLAN >= D OR RS >= D", true));
        courses.add(new Course("TI8063", "Otomasi Jaringan", 7, "JarKom >= C", true));
        courses.add(new Course("TI8073", "Teknologi WAN", 7, "EN >= C", true));
        courses.add(new Course("TI8083", "Keamanan Jaringan", 7, "PeKamJar >= E", true));

        courses.add(new Course("TI0366", "Skripsi", 8, "SKS lulus >= 100 & RTI >= C", false));
    }

    public List<Course> getAllCourses() {
        return new ArrayList<>(courses);
    }

    public List<Course> getCoursesBySemester(int semester) {
        return courses.stream()
                .filter(c -> c.getSemester() == semester)
                .collect(Collectors.toList());
    }
}
